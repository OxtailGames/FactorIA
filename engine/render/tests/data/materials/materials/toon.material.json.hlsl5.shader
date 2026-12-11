{
  "format": "factoria.shader/1",
  "engine": "0.55.0",
  "template": "1b17f85e66d62f33f6fb898f0b6ade923de7878e63787bba1e71c134113eaf73",
  "slang": "hlsl5",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _48_fa_view_proj : packoffset(c0);\n    row_major float4x4 _48_fa_light_vp : packoffset(c4);\n    float4 _48_fa_uv_scale : packoffset(c8);\n    float4 _48_fa_time : packoffset(c9);\n    float4 _48_fa_lm_so : packoffset(c10);\n    float4 _48_fa_retro : packoffset(c11);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _150 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _150) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _341 = { mul(float4(position, 1.0f), model).xyz, (((_150 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * _48_fa_uv_scale.xy, color, position };\n    return _341;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _57 = _48_fa_retro.x > 0.0f;\n    bool _65;\n    if (_57)\n    {\n        _65 = p.w > 0.0f;\n    }\n    else\n    {\n        _65 = _57;\n    }\n    if (_65)\n    {\n        float2 _79 = float2(_48_fa_retro.x * _48_fa_retro.y, _48_fa_retro.x) * 0.5f;\n        float4 _80 = p;\n        float _83 = p.w;\n        float _94 = p.w;\n        float2 _95 = (floor(((_80.xy / _83.xx) * _79) + 0.5f.xx) / _79) * _94;\n        p.x = _95.x;\n        p.y = _95.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _107;\n    if (_48_fa_retro.z > 0.5f)\n    {\n        _107 = uv * p.w;\n    }\n    else\n    {\n        _107 = uv;\n    }\n    return _107;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _230 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _348 = _230.world_pos;\n    fa_world_pos = _348;\n    fa_world_normal = _230.world_normal;\n    fa_world_tangent = _230.world_tangent;\n    fa_vertex_color = _230.color;\n    float4 param_6 = mul(float4(_348, 1.0f), _48_fa_view_proj);\n    float4 _259 = fa_retro_snap(param_6);\n    float2 param_7 = _230.uv;\n    float4 param_8 = _259;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _259;\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    float4x4 param = float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _443_fa_camera_pos : packoffset(c0);\n    float4 _443_fa_ambient : packoffset(c1);\n    float4 _443_fa_base_color : packoffset(c2);\n    float4 _443_fa_emissive : packoffset(c3);\n    float4 _443_fa_model_emissive : packoffset(c4);\n    float4 _443_fa_pbr : packoffset(c5);\n    float4 _443_fa_maps : packoffset(c6);\n    float4 _443_fa_fog : packoffset(c7);\n    float4 _443_fa_fog_b : packoffset(c8);\n    float4 _443_fa_fog_c : packoffset(c9);\n    float4 _443_fa_counts : packoffset(c10);\n    float4 _443_fa_env_sky : packoffset(c11);\n    float4 _443_fa_env_horizon : packoffset(c12);\n    float4 _443_fa_time : packoffset(c13);\n    float4 _443_fa_cl_vpx : packoffset(c14);\n    float4 _443_fa_cl_vpy : packoffset(c15);\n    float4 _443_fa_cl_vpw : packoffset(c16);\n    float4 _443_fa_cl_fwd : packoffset(c17);\n    float4 _443_fa_cl_grid : packoffset(c18);\n    float4 _443_fa_cl_info : packoffset(c19);\n    float4 _443_fa_layers_a : packoffset(c20);\n    float4 _443_fa_layers_b : packoffset(c21);\n    float4 _443_fa_layers_c : packoffset(c22);\n    float4 _443_fa_layers_d : packoffset(c23);\n    float4 _443_fa_ct_a : packoffset(c24);\n    float4 _443_fa_ct_b : packoffset(c25);\n    float4 _443_fa_ct_vpx : packoffset(c26);\n    float4 _443_fa_ct_vpy : packoffset(c27);\n    float4 _443_fa_ct_vpw : packoffset(c28);\n    float4 _443_fa_ct_fwd : packoffset(c29);\n    float4 _443_fa_tr_a : packoffset(c30);\n    float4 _443_fa_tr_b : packoffset(c31);\n    float4 _443_fa_probe_sh[9] : packoffset(c32);\n    float4 _443_fa_atlas : packoffset(c41);\n    float4 _443_fa_rpa_tile : packoffset(c42);\n    float4 _443_fa_rpa_pos : packoffset(c43);\n    float4 _443_fa_rpa_bx : packoffset(c44);\n    float4 _443_fa_rpa_by : packoffset(c45);\n    float4 _443_fa_rpa_bz : packoffset(c46);\n    float4 _443_fa_rpb_tile : packoffset(c47);\n    float4 _443_fa_rpb_pos : packoffset(c48);\n    float4 _443_fa_rpb_bx : packoffset(c49);\n    float4 _443_fa_rpb_by : packoffset(c50);\n    float4 _443_fa_rpb_bz : packoffset(c51);\n    float4 _443_fa_gi : packoffset(c52);\n    float4 _443_fa_gi_px : packoffset(c53);\n    float4 _443_fa_retro : packoffset(c54);\n    float4 _443_fa_retro_b : packoffset(c55);\n    float4 _443_fa_layers_e : packoffset(c56);\n    float4 _443_fa_layers_f : packoffset(c57);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2095_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2095_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2095_fa_shadow_info[4] : packoffset(c20);\n    float4 _2095_fa_shadow_split : packoffset(c24);\n    float4 _2095_fa_shadow_cfg : packoffset(c25);\n    float4 _2095_fa_shadow_bias : packoffset(c26);\n    float4 _2095_fa_shadow_eye : packoffset(c27);\n    float4 _2095_fa_shadow_fwd : packoffset(c28);\n    float4 _2095_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _4533_dark : packoffset(c0);\n    float _4533_fa_pad0 : packoffset(c0.y);\n    float _4533_fa_pad1 : packoffset(c0.z);\n    float _4533_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _4598;\n    if (_443_fa_retro_b.z > 0.5f)\n    {\n        _4598 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4598 = uv;\n    }\n    return _4598;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1371 = _443_fa_cl_info.x < 0.0f;\n    bool _1378;\n    if (!_1371)\n    {\n        _1378 = _443_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1378 = _1371;\n    }\n    bool _1386;\n    if (!_1378)\n    {\n        _1386 = _443_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1393;\n    if (!_1386)\n    {\n        _1393 = _443_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1393 = _1386;\n    }\n    bool _1400;\n    if (!_1393)\n    {\n        _1400 = _443_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1400 = _1393;\n    }\n    if (_1400)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1410 = float4(world_pos, 1.0f);\n    float _1416 = dot(_443_fa_cl_vpw, _1410);\n    if (!(_1416 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1438 = float2(dot(_443_fa_cl_vpx, _1410), dot(_443_fa_cl_vpy, _1410)) / _1416.xx;\n    int _1442 = int(_443_fa_cl_grid.x);\n    int _1446 = int(_443_fa_cl_grid.y);\n    int param = (int(_443_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_443_fa_cl_fwd.xyz, world_pos) + _443_fa_cl_fwd.w, _443_fa_cl_grid.w) / _443_fa_cl_grid.w) * _443_fa_cl_grid.z)), 0, int(_443_fa_cl_info.y) - 1) * _1446) + clamp(int(floor(((_1438.y * 0.5f) + 0.5f) * _443_fa_cl_grid.y)), 0, _1446 - 1)) * _1442)) + clamp(int(floor(((_1438.x * 0.5f) + 0.5f) * _443_fa_cl_grid.x)), 0, _1442 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1522 = fa_cluster_texel(param);\n    return int2(int(_1522.x), int(_1522.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _4322 = dot(_443_fa_ct_fwd.xyz, world_pos) + _443_fa_ct_fwd.w;\n    float _4325 = fwidth(_4322);\n    bool _4328 = _443_fa_ct_b.y > 0.5f;\n    bool _4335;\n    if (!_4328)\n    {\n        _4335 = _443_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _4335 = _4328;\n    }\n    if (_4335)\n    {\n        fa_rt_slope = min(1.5f * _4325, 0.100000001490116119384765625f * _4322);\n    }\n    fa_cl_ndir = int(_443_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _4351 = fa_cluster_lookup(param);\n    fa_cl_slot = _4351.x;\n    fa_cl_local = _4351.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _4582 = fa_linear_to_srgb(param);\n        c = _4582;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _4590 = fa_srgb_to_linear(param_1);\n            c = _4590;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _326;\n    if (i.front_facing)\n    {\n        _326 = i.world_normal;\n    }\n    else\n    {\n        _326 = -i.world_normal;\n    }\n    float3 _350 = normalize(i.world_tangent.xyz - (_326 * dot(_326, i.world_tangent.xyz)));\n    float3 _377 = normalize(((_350 * m.x) + ((cross(_326, _350) * i.world_tangent.w) * m.y)) + (_326 * m.z));\n    float3 _380;\n    if (i.front_facing)\n    {\n        _380 = _377;\n    }\n    else\n    {\n        _380 = -_377;\n    }\n    return _380;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param = _443_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _4730 = fa_tex_fix(param_2, param_3);\n    float4 _6718 = base_t;\n    _6718.x = _4730.x;\n    _6718.y = _4730.y;\n    _6718.z = _4730.z;\n    base_t = _6718;\n    float4 _4744 = (_6718 * _443_fa_base_color) * i.vertex_color;\n    float3 _6514 = i.world_normal;\n    float2 _6537 = 0.0f.xx;\n    if (_443_fa_maps.z > 0.5f)\n    {\n        float param_4 = _443_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _4780 = fa_tex_fix(param_6, param_7);\n        float3 m = (_4780 * 2.0f) - 1.0f.xxx;\n        bool _4787 = _443_fa_layers_f.w > 0.5f;\n        bool _4794;\n        if (_4787)\n        {\n            _4794 = _443_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _4794 = _4787;\n        }\n        if (_4794)\n        {\n            _6537 = m.xy;\n        }\n        else\n        {\n            float3 _4803 = m;\n            float2 _4805 = _4803.xy * _443_fa_maps.x;\n            float3 _6726 = _4803;\n            _6726.x = _4805.x;\n            _6726.y = _4805.y;\n            m = _6726;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _6726;\n            _6514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param_10 = _443_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _4835 = fa_tex_fix(param_12, param_13);\n    float4 _6729 = mrt;\n    _6729.x = _4835.x;\n    _6729.y = _4835.y;\n    _6729.z = _4835.z;\n    mrt = _6729;\n    float4 _4865 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param_14 = _443_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _4865.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _4876 = fa_tex_fix(param_16, param_17);\n    float param_18 = _443_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _4908 = fa_tex_fix(param_20, param_21);\n    float _6519 = _443_fa_layers_a.x;\n    float _6520 = _443_fa_layers_a.y;\n    float _6523 = _443_fa_layers_a.z;\n    float _6522 = _443_fa_layers_b.w;\n    float _6525 = _443_fa_layers_c.x;\n    if (_443_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_443_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _6519 *= _4876.y;\n            _6520 *= _4876.z;\n            _6522 *= _4865.w;\n        }\n        if (_443_fa_layers_c.z > 1.5f)\n        {\n            _6523 *= mrt.x;\n            _6525 *= mrt.w;\n        }\n    }\n    Surface _6564 = { _4744.xyz, _4744.w, _6514, clamp(_443_fa_pbr.x * _4835.z, 0.0f, 1.0f), clamp(_443_fa_pbr.y * _4835.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_443_fa_maps.y * (_4876.x - 1.0f)), _443_fa_emissive.xyz + (_443_fa_model_emissive.xyz * _4908), _6519, _6520, _443_fa_layers_b.xyz, _6522, _6523, _443_fa_layers_a.w, _6525, _443_fa_layers_c.y, _443_fa_layers_d.xyz, _443_fa_tr_a.x, _443_fa_tr_a.y, _443_fa_tr_b.xyz, _443_fa_tr_a.z, _443_fa_layers_e.x, _443_fa_layers_e.y, _443_fa_layers_e.z, _443_fa_layers_f.xyz, _443_fa_layers_e.w, _6537 };\n    return _6564;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1602 = rect.zw - rect.xy;\n    float2 _1606 = _1602 * atlas;\n    float2 _1610 = ddx * _1606;\n    float2 _1614 = ddy * _1606;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1602), clamp(0.5f * log2(max(max(dot(_1610, _1610), dot(_1614, _1614)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1647 = _443_fa_counts.y < 0.5f;\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = _443_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return;\n    }\n    float3 _1660 = ddx(world_pos);\n    float3 _1663 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1667 = fa_cluster_texel(param);\n    int _1671 = int(_1667.w);\n    if (_1671 < 1)\n    {\n        return;\n    }\n    int _1681 = int(_443_fa_counts.y + 0.5f);\n    int param_1 = _1681;\n    float4 _1685 = fa_light_texel(param_1);\n    float2 _1688 = _1685.yz;\n    int _1692 = int(_1685.w);\n    int param_2 = _1681 + 1;\n    float4 _1697 = fa_light_texel(param_2);\n    float _1698 = _1697.x;\n    int _1704 = int(_443_fa_counts.w + 0.5f) - 1;\n    int _1708 = int(_1667.z);\n    float3 _1973;\n    for (int k = 0; k < _1671; k++)\n    {\n        int _1721 = _1708 + k;\n        int param_3 = _1692 + (_1721 >> 2);\n        int _1738 = (_1681 + 2) + (int(fa_light_texel(param_3)[_1721 & 3]) * 7);\n        int param_4 = _1738 + 6;\n        float4 _1743 = fa_light_texel(param_4);\n        if (((int(_1743.w + 0.5f) >> _1704) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1738;\n        float4 _1758 = fa_light_texel(param_5);\n        int param_6 = _1738 + 1;\n        float4 _1763 = fa_light_texel(param_6);\n        int param_7 = _1738 + 2;\n        float4 _1768 = fa_light_texel(param_7);\n        float3 _1771 = _1758.xyz;\n        float _1776 = dot(_1771, world_pos) + _1758.w;\n        float3 _1778 = _1763.xyz;\n        float _1783 = dot(_1778, world_pos) + _1763.w;\n        float3 _1785 = _1768.xyz;\n        float _1790 = dot(_1785, world_pos) + _1768.w;\n        bool _1795 = abs(_1776) > 0.5f;\n        bool _1803;\n        if (!_1795)\n        {\n            _1803 = abs(_1783) > 0.5f;\n        }\n        else\n        {\n            _1803 = _1795;\n        }\n        bool _1811;\n        if (!_1803)\n        {\n            _1811 = abs(_1790) > 0.5f;\n        }\n        else\n        {\n            _1811 = _1803;\n        }\n        if (_1811)\n        {\n            continue;\n        }\n        float _1826 = clamp(dot(geo_normal, normalize(_1785)) * _1743.z, 0.0f, 1.0f);\n        if (_1826 <= 0.0f)\n        {\n            continue;\n        }\n        float _1846 = (clamp((0.5f - abs(_1790)) * 10.0f, 0.0f, 1.0f) * _1826) * _1743.x;\n        float2 _1854 = float2(_1776 + 0.5f, 0.5f - _1783);\n        float2 _1864 = float2(dot(_1771, _1660), dot(_1778, _1660));\n        float2 _1874 = float2(dot(_1771, _1663), dot(_1778, _1663));\n        int param_8 = _1738 + 5;\n        float4 _1879 = fa_light_texel(param_8);\n        int param_9 = _1738 + 3;\n        float4 _1884 = fa_light_texel(param_9);\n        int param_10 = _1738 + 4;\n        float4 _1889 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1879.xyz;\n        bool _1899 = _1884.z > _1884.x;\n        if (_1899)\n        {\n            float4 param_11 = _1884;\n            float2 param_12 = _1854;\n            float2 param_13 = _1688;\n            float2 param_14 = _1864;\n            float2 param_15 = _1874;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1698 > 0.5f) && (_1698 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1925 = fa_dc_to_linear(param_16);\n                float4 _6614 = tx;\n                _6614.x = _1925.x;\n                _6614.y = _1925.y;\n                _6614.z = _1925.z;\n                tx = _6614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1846 * tex_a) * _1879.w, 0.0f, 1.0f).xxx);\n        if (_1889.z > _1889.x)\n        {\n            float4 param_17 = _1889;\n            float2 param_18 = _1854;\n            float2 param_19 = _1688;\n            float2 param_20 = _1864;\n            float2 param_21 = _1874;\n            float4 _1969 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1698 > 1.5f)\n            {\n                float3 param_22 = _1969.xyz;\n                float3 _1979 = fa_dc_to_srgb(param_22);\n                _1973 = _1979;\n            }\n            else\n            {\n                _1973 = _1969.xyz;\n            }\n            float3 _1988 = (_1973 * 2.0f) - 1.0f.xxx;\n            float2 _1993 = _1988.xy * _1743.y;\n            float3 _2015 = (normalize(_1771) * _1993.x) + (normalize(_1778) * _1993.y);\n            float3 _2018 = normalize(normal);\n            normal = normalize(lerp(_2018, normalize((_2018 * max(_1988.z, 0.0500000007450580596923828125f)) + (_2015 - (_2018 * dot(_2018, _2015)))), clamp(_1846 * (_1899 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3844_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3844_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_443_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3785 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3785;\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _3894 = (1.0f - _443_fa_rpa_tile.w) - _443_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _3900 = _443_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_3894 > 0.0005000000237487256526947021484375f)\n    {\n        if (_3900)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _443_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3894;\n            }\n        }\n        else\n        {\n            amb = _443_fa_ambient.xyz * _3894;\n        }\n    }\n    bool _3952 = _443_fa_rpa_tile.w > 0.0f;\n    if (_3952)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _443_fa_rpa_tile.xy;\n            float param_4 = _443_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _443_fa_rpa_tile.w);\n        }\n    }\n    bool _3983 = _443_fa_rpb_tile.w > 0.0f;\n    if (_3983)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _443_fa_rpb_tile.xy;\n            float param_7 = _443_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _443_fa_rpb_tile.w);\n        }\n    }\n    if ((_3900 || _3952) || _3983)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _3805 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _3808 = _3805.x;\n    float _3810 = _3805.z;\n    float2 e = float2(_3808, _3810);\n    if (_3805.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_3810)) * ((_3808 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_3808)) * ((_3810 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _5038 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _5043 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _5048 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _5053 = fa_light_texel(param_3);\n    bool _5056 = _5053.z < 0.5f;\n    bool _5064;\n    if (!_5056)\n    {\n        _5064 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _5064 = _5056;\n    }\n    if (_5064)\n    {\n        return 0.0f.xxx;\n    }\n    float _5071 = max(_5038.w, 9.9999997473787516355514526367188e-05f);\n    float3 _5074 = _5043.xyz;\n    float3 _5078 = _5038.xyz;\n    float3 _5082 = (fa_world_pos - _5078) / _5071.xxx;\n    float3 _5091 = min(_5082 + 0.5f.xxx, (_5074 - 0.5f.xxx) - _5082);\n    float _5100 = min(_5091.x, min(_5091.y, _5091.z));\n    if (!(_5100 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _5115 = _5074 - 1.0f.xxx;\n    float3 _5116 = clamp(_5082, 0.0f.xxx, _5115);\n    float3 _5124 = min(floor(_5116), max(_5074 - 2.0f.xxx, 0.0f.xxx));\n    float3 _5128 = _5116 - _5124;\n    float3 _5140 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _5071));\n    int _5145 = int(_5048.y + 0.5f);\n    float _5150 = 0.3257350027561187744140625f * n.y;\n    float _5154 = 0.3257350027561187744140625f * n.z;\n    float _5158 = 0.3257350027561187744140625f * n.x;\n    float _5165 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _5172 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _5181 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _5188 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _5201 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _5208 = 8 + int(_5053.w);\n    float _5235;\n    float _5248;\n    float _5262;\n    for (int k = 0; k < _5208; k++)\n    {\n        float _5221 = float(k & 1);\n        float _5225 = float((k >> 1) & 1);\n        float _5229 = float((k >> 2) & 1);\n        if (_5221 > 0.5f)\n        {\n            _5235 = _5128.x;\n        }\n        else\n        {\n            _5235 = 1.0f - _5128.x;\n        }\n        if (_5225 > 0.5f)\n        {\n            _5248 = _5128.y;\n        }\n        else\n        {\n            _5248 = 1.0f - _5128.y;\n        }\n        if (_5229 > 0.5f)\n        {\n            _5262 = _5128.z;\n        }\n        else\n        {\n            _5262 = 1.0f - _5128.z;\n        }\n        float _5272 = (_5235 * _5248) * _5262;\n        if (!(_5272 > 0.0f))\n        {\n            continue;\n        }\n        float3 _5285 = min(_5124 + float3(_5221, _5225, _5229), _5115);\n        int _5305 = int(((_5048.x + _5285.x) + (_5043.x * (_5285.y + (_5043.y * _5285.z)))) + 0.5f);\n        float2 _5320 = float2(float(_5305 % _5145) * 10.0f, 1024.0f + (float(_5305 / _5145) * 11.0f));\n        float2 param_4 = _5320 + float2(9.5f, 10.5f);\n        float4 _5328 = fa_gi_fetch(param_4);\n        bool _5331 = _5328.y < 0.5f;\n        bool _5340;\n        if (!_5331)\n        {\n            _5340 = _5328.x > _5053.y;\n        }\n        else\n        {\n            _5340 = _5331;\n        }\n        if (_5340)\n        {\n            continue;\n        }\n        float3 _5352 = _5140 - (_5078 + (_5285 * _5071));\n        float _5355 = length(_5352);\n        float3 _5361 = _5352 / max(_5355, 9.9999997473787516355514526367188e-05f).xxx;\n        float _5371 = max(9.9999997473787516355514526367188e-05f, (dot(-_5361, n) + 1.0f) * 0.5f);\n        float w = _5272 * (_5371 * _5371);\n        float3 param_5 = _5361;\n        float2 param_6 = (_5320 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _5391 = fa_gi_fetch(param_6);\n        float _5398 = _5355 / max(_5048.z, 9.9999997473787516355514526367188e-05f);\n        float _5401 = _5391.x;\n        if (_5398 > _5401)\n        {\n            float _5414 = max(_5391.y - (_5401 * _5401), 0.0f);\n            float _5419 = _5398 - _5401;\n            float _5428 = _5414 / max(_5414 + (_5419 * _5419), 9.9999999600419720025001879548654e-13f);\n            w *= ((_5428 * _5428) * _5428);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _5320 + float2(0.5f, 10.5f);\n        float2 param_8 = _5320 + float2(1.5f, 10.5f);\n        float2 param_9 = _5320 + float2(2.5f, 10.5f);\n        float2 param_10 = _5320 + float2(3.5f, 10.5f);\n        float2 param_11 = _5320 + float2(4.5f, 10.5f);\n        float2 param_12 = _5320 + float2(5.5f, 10.5f);\n        float2 param_13 = _5320 + float2(6.5f, 10.5f);\n        float2 param_14 = _5320 + float2(7.5f, 10.5f);\n        float2 param_15 = _5320 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _5150)) + (fa_gi_fetch(param_9).xyz * _5154)) + (fa_gi_fetch(param_10).xyz * _5158)) + (fa_gi_fetch(param_11).xyz * _5165)) + (fa_gi_fetch(param_12).xyz * _5172)) + (fa_gi_fetch(param_13).xyz * _5181)) + (fa_gi_fetch(param_14).xyz * _5188)) + (fa_gi_fetch(param_15).xyz * _5201)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_5100 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _5556;\n    if (_443_fa_gi.z > 0.5f)\n    {\n        _5556 = _5053.x;\n    }\n    else\n    {\n        _5556 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_5048.w * _5556);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _5580 = normalize(_443_fa_camera_pos.xyz - fa_world_pos);\n    int _5585 = int(_443_fa_gi.x + 0.5f);\n    int _5590 = int(_443_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _5590) && (k < 8); k++)\n    {\n        int param = _5585 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _5580;\n        float3 _5615 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5620 = param_3 * left;\n        acc += (_5615 * _5620);\n        left -= _5620;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_443_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _5649 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5649;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_443_fa_gi_px.x > 0.5f)\n    {\n        float4 _5691 = float4(fa_world_pos, 1.0f);\n        float2 _5710 = float2(dot(_443_fa_ct_vpx, _5691), dot(_443_fa_ct_vpy, _5691)) / max(dot(_443_fa_ct_vpw, _5691), 9.9999997473787516355514526367188e-05f).xx;\n        float _5719;\n        if (_443_fa_ct_a.y > 0.5f)\n        {\n            _5719 = (_5710.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5719 = 0.5f - (_5710.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_5710.x * 0.5f) + 0.5f, _5719) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_443_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _443_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_443_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_443_fa_cl_info.x) + int(_443_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_443_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4292;\n    if (fa_lm.z > 0.5f)\n    {\n        _4292 = 0.0f;\n    }\n    else\n    {\n        _4292 = 1.0f - clamp(_443_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _4303 = _4292 < 1.0f;\n    bool _4309;\n    if (_4303)\n    {\n        int param = li;\n        _4309 = fa_light_baked(param);\n    }\n    else\n    {\n        _4309 = _4303;\n    }\n    return _4309 ? _4292 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _621 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _634 = (c - (ru * hx)) - p;\n        float3 _640 = ru * (2.0f * hx);\n        float _646 = max(dot(_640, _640), 9.9999999392252902907785028219223e-09f);\n        float _650 = dot(_634, _640);\n        float t = clamp((-_650) / _646, 0.0f, 1.0f);\n        if (_621)\n        {\n            float _665 = dot(r, _640);\n            float _671 = _646 - (_665 * _665);\n            if (abs(_671) > (9.9999997473787516355514526367188e-06f * _646))\n            {\n                t = clamp(((dot(r, _634) * _665) - _650) / _671, 0.0f, 1.0f);\n            }\n        }\n        return (p + _634) + (_640 * t);\n    }\n    float3 q = p;\n    float _703 = dot(r, axis);\n    bool _711;\n    if (_621)\n    {\n        _711 = abs(_703) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _711 = _621;\n    }\n    if (_711)\n    {\n        float _721 = dot(c - p, axis) / _703;\n        if (_721 > 0.0f)\n        {\n            q = p + (r * _721);\n        }\n    }\n    float3 _734 = q - c;\n    float2 xy = float2(dot(_734, ru), dot(_734, uu));\n    if (shape > 0.5f)\n    {\n        float _749 = length(xy);\n        if (_749 > hx)\n        {\n            xy *= (hx / _749);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _502_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _502_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _541 = dot(d, right);\n    float _545 = dot(d, up);\n    float _556;\n    if (((_541 * _541) + (_545 * _545)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _556 = atan2(_545, _541) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _556 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_556 - floor(_556)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _392 = abs(d);\n    float _394 = _392.x;\n    float _396 = _392.y;\n    bool _397 = _394 >= _396;\n    bool _405;\n    if (_397)\n    {\n        _405 = _394 >= _392.z;\n    }\n    else\n    {\n        _405 = _397;\n    }\n    int _406;\n    if (_405)\n    {\n        _406 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _420;\n        if (_396 >= _392.z)\n        {\n            _420 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _420 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _406 = _420;\n    }\n    return _406;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _787 = fa_light_base(param);\n    bool _791 = _443_fa_ambient.w > 4.5f;\n    int param_1 = _787;\n    float4 _795 = fa_light_texel(param_1);\n    int param_2 = _787 + 1;\n    float4 _800 = fa_light_texel(param_2);\n    float _803 = _800.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _815 = _791 && (_803 > 2.5f);\n    fa_light_is_area = _815;\n    bool _817 = _803 < 0.5f;\n    float3 l;\n    if (_817)\n    {\n        l = normalize(_795.xyz);\n        if (_791)\n        {\n            int param_3 = _787 + 6;\n            float4 _831 = fa_light_texel(param_3);\n            if (_831.z > 0.5f)\n            {\n                int param_4 = _787 + 4;\n                float4 _841 = fa_light_texel(param_4);\n                int param_5 = _787 + 5;\n                float4 _846 = fa_light_texel(param_5);\n                float2 param_6 = _831.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _841.xyz) * _841.w, (-dot(world_pos, _846.xyz)) * _846.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _876 = _795.xyz;\n        float3 _878 = _876 - world_pos;\n        float3 to_light = _878;\n        float _881 = length(_878);\n        float reach = _881;\n        bool front = true;\n        if (_815)\n        {\n            int param_8 = _787 + 7;\n            reach = max(_881 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _787 + 4;\n            float4 _905 = fa_light_texel(param_9);\n            int param_10 = _787 + 5;\n            float4 _910 = fa_light_texel(param_10);\n            int param_11 = _787 + 6;\n            float4 _915 = fa_light_texel(param_11);\n            float _916 = _915.w;\n            int param_12 = _787 + 2;\n            float3 _923 = normalize(fa_light_texel(param_12).xyz);\n            bool _925 = _916 > 1.5f;\n            bool _933;\n            if (!_925)\n            {\n                _933 = dot(_923, to_light) < 0.0f;\n            }\n            else\n            {\n                _933 = _925;\n            }\n            front = _933;\n            float3 r = 0.0f.xxx;\n            float3 _942 = _443_fa_camera_pos.xyz - world_pos;\n            bool _946 = dot(n, n) > 0.5f;\n            bool _954;\n            if (_946)\n            {\n                _954 = dot(_942, _942) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _954 = _946;\n            }\n            if (_954)\n            {\n                r = reflect(-normalize(_942), normalize(n));\n            }\n            float3 param_13 = _876;\n            float3 param_14 = _923;\n            float3 param_15 = _905.xyz;\n            float3 param_16 = _910.xyz;\n            float param_17 = _905.w;\n            float param_18 = _910.w;\n            float param_19 = _916;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _990 = length(to_light);\n        dist = _990;\n        l = to_light / max(_990, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1004 = reach / max(_795.w, 0.001000000047497451305389404296875f);\n        float _1010 = clamp(1.0f - (_1004 * _1004), 0.0f, 1.0f);\n        float _1012;\n        if (front)\n        {\n            _1012 = _1010 * _1010;\n        }\n        else\n        {\n            _1012 = 0.0f;\n        }\n        atten = _1012;\n        bool _1023 = _803 < 2.5f;\n        if ((_803 > 1.5f) && _1023)\n        {\n            int param_22 = _787 + 2;\n            float4 _1031 = fa_light_texel(param_22);\n            float _1041 = _1031.w;\n            int param_23 = _787 + 3;\n            float4 _1046 = fa_light_texel(param_23);\n            float _1047 = _1046.x;\n            float cos_inner = _1047;\n            if (_1047 > 1.5f)\n            {\n                cos_inner = lerp(_1041, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1041, cos_inner, dot(-l, normalize(_1031.xyz)));\n        }\n        if (_791 && (_803 < 1.5f))\n        {\n            int param_24 = _787 + 6;\n            float4 _1071 = fa_light_texel(param_24);\n            if (_1071.z > 0.5f)\n            {\n                float3 _1079 = -to_light;\n                int param_25 = _787 + 4;\n                int param_26 = _787 + 5;\n                float3 _1093 = fa_light_texel(param_25).xyz;\n                float3 _1097 = fa_light_texel(param_26).xyz;\n                float3 _1106 = float3(dot(_1079, _1093), dot(_1079, _1097), dot(_1079, cross(_1093, _1097)));\n                float3 param_27 = _1106;\n                int _1110 = fa_cube_face(param_27);\n                int param_28 = _1110;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1137 = float2(dot(_1106, cross(param_29, param_30)), dot(_1106, param_30)) / max(dot(_1106, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1141 = _1110 / 3;\n                float2 param_31 = _1071.xy + (float2(float(_1110 - (_1141 * 3)), float(_1141)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1137.x), 0.5f - (0.5f * _1137.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _787 + 7;\n            float4 _1171 = fa_light_texel(param_33);\n            if (_1171.z > 0.5f)\n            {\n                int param_34 = _787 + 2;\n                int param_35 = _787 + 4;\n                int param_36 = _787 + 5;\n                float2 param_37 = _1171.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_791 && _1023)\n            {\n                int param_42 = _787 + 6;\n                float4 _1218 = fa_light_texel(param_42);\n                int param_43 = _787 + 7;\n                float4 _1223 = fa_light_texel(param_43);\n                bool _1226 = _1218.z > 0.5f;\n                bool _1233;\n                if (!_1226)\n                {\n                    _1233 = _1223.z > 0.5f;\n                }\n                else\n                {\n                    _1233 = _1226;\n                }\n                if (_1233)\n                {\n                    int param_44 = _787 + 2;\n                    float4 _1240 = fa_light_texel(param_44);\n                    float3 _1244 = normalize(_1240.xyz);\n                    int param_45 = _787 + 4;\n                    float4 _1249 = fa_light_texel(param_45);\n                    int param_46 = _787 + 5;\n                    float4 _1254 = fa_light_texel(param_46);\n                    if (_1226)\n                    {\n                        float3 _1262 = -to_light;\n                        float _1269 = _1240.w;\n                        float _1285 = 0.5f / max(dot(_1262, _1244) * (sqrt(max(1.0f - (_1269 * _1269), 0.0f)) / max(_1269, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1218.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1262, _1249.xyz) * _1285), 0.5f - (dot(_1262, _1254.xyz) * _1285));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1223.z > 0.5f)\n                    {\n                        float2 param_49 = _1223.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1244;\n                        float3 param_52 = _1249.xyz;\n                        float3 param_53 = _1254.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _6468 = _800.xyz * atten;\n    if (_791)\n    {\n        _6468 *= fa_light_tint;\n    }\n    int _1353;\n    if (_817)\n    {\n        _1353 = 0;\n    }\n    else\n    {\n        _1353 = ((_803 > 1.5f) && (_803 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _6479 = { l, _6468, atten, 1.0f, dist, _1353 };\n    return _6479;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3327 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3330 = _3327.w > 0.5f;\n    bool _3340;\n    if (_3330)\n    {\n        _3340 = abs(d - _3327.x) <= tol;\n    }\n    else\n    {\n        _3340 = _3330;\n    }\n    if (_3340)\n    {\n        best = min(best, mod(floor(_3327.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2142 = fa_shadow_depth(param, param_1);\n    float _2146;\n    if (conv.x < 0.5f)\n    {\n        _2146 = _2142;\n    }\n    else\n    {\n        _2146 = (conv.y * conv.z) / (conv.z - (_2142 * (conv.z - conv.y)));\n    }\n    return _2146;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2192 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2198 = float2(cos(_2192), sin(_2192));\n    float2 dir = _2198;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2207;\n        if (k < 0.0f)\n        {\n            _2207 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2207 = k;\n        }\n        float _2226 = clamp((_2207 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2245 = sqrt((float(i) + 0.5f) * 0.0625f) * _2226;\n            float2 param_3 = uv + (dir * (_2095_fa_shadow_bias.zw * _2245));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2259 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2259 < (zr - (_2245 * plane)))\n            {\n                sum += _2259;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2287 = sum / cnt;\n        float _2297;\n        if (k < 0.0f)\n        {\n            _2297 = (-k) / max(_2287, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2297 = k;\n        }\n        radius = clamp(((max(zr - _2287, 0.0f) * unit) * _2297) / texel_m, 1.5f, 16.0f);\n        dir = _2198;\n    }\n    float lit = 0.0f;\n    int _2323 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2323; i_1++)\n    {\n        float _2342 = sqrt((float(i_1) + 0.5f) / float(_2323)) * radius;\n        float2 param_7 = uv + (dir * (_2095_fa_shadow_bias.zw * _2342));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2342 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2323);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2547 = _443_fa_pbr.z < 0.5f;\n    bool _2554;\n    if (!_2547)\n    {\n        _2554 = _2095_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2554 = _2547;\n    }\n    if (_2554)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2567 = fa_light_texel(param);\n    float _2568 = _2567.x;\n    if (_2568 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2577 = int(_2568 + 0.5f);\n    int param_1 = _2577;\n    float4 _2581 = fa_light_texel(param_1);\n    int param_2 = _2577 + 1;\n    float4 _2586 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2589 = _2581.y;\n    if (_2589 > 0.0f)\n    {\n        float _2606 = 1.0f - smoothstep(0.75f * _2589, _2589, length(world - _2095_fa_shadow_eye.xyz));\n        fade = _2606;\n        if (_2606 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2581.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2630 = (_2577 + 2) + (face * 6);\n    int param_4 = _2630;\n    int param_5 = _2630 + 1;\n    int param_6 = _2630 + 3;\n    float4 _2644 = fa_light_texel(param_6);\n    int param_7 = _2630 + 4;\n    float4 _2649 = fa_light_texel(param_7);\n    int param_8 = _2630 + 5;\n    float4 _2654 = fa_light_texel(param_8);\n    float _2666 = _2654.x * max(dot(_2644, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2671 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2694 = clamp(dot(n, _2644.xyz), -1.0f, 1.0f);\n    float _2713 = min(sqrt(1.0f - (_2694 * _2694)) / max(abs(dot(n, world - lpos)) / max(dot(_2644, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2716 = _2586.y;\n    float _2718;\n    if (_2716 > 0.0f)\n    {\n        _2718 = _2716;\n    }\n    else\n    {\n        _2718 = 1.5f * _2666;\n    }\n    float4 _2738 = float4(world + (n * (_2718 * sqrt(1.0f - (_2671 * _2671)))), 1.0f);\n    float _2742 = dot(_2644, _2738);\n    float _2745 = _2654.y;\n    if (_2742 < _2745)\n    {\n        return 1.0f;\n    }\n    float2 _2760 = float2(dot(fa_light_texel(param_4), _2738), dot(fa_light_texel(param_5), _2738)) / _2742.xx;\n    float _2762 = _2760.x;\n    bool _2765 = _2762 < _2649.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > _2649.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2760.y < _2649.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2760.y > _2649.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    if (_2792)\n    {\n        return 1.0f;\n    }\n    float _2798 = _2586.x;\n    float _2800;\n    if (_2798 > 0.0f)\n    {\n        _2800 = _2798;\n    }\n    else\n    {\n        _2800 = 1.5f * _2666;\n    }\n    float2 param_9 = _2760;\n    float4 param_10 = _2649;\n    float param_11 = _2742 - (_2800 * (1.0f + (0.5f * _2713)));\n    float param_12 = _2666;\n    float param_13 = 1.0f;\n    float param_14 = _2654.z * 0.25f;\n    float param_15 = (_2666 * min(_2713, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2745, _2654.z);\n    int param_17 = int(_2581.z + 0.5f);\n    float param_18 = _2581.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3360 = _443_fa_ct_b.w > 0.5f;\n    bool _3366;\n    if (_3360)\n    {\n        _3366 = _443_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3366 = _3360;\n    }\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = _2095_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    if (_3372)\n    {\n        int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3384 = fa_light_texel(param);\n        float _3385 = _3384.z;\n        if (_3385 > 0.5f)\n        {\n            traced = true;\n            float _3398 = dot(_443_fa_ct_fwd.xyz, world) + _443_fa_ct_fwd.w;\n            float _3404 = ((0.00200000009499490261077880859375f * _3398) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3410 = float4(world, 1.0f);\n            float _3415 = dot(_443_fa_ct_vpw, _3410);\n            if (_3415 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3432 = float2(dot(_443_fa_ct_vpx, _3410), dot(_443_fa_ct_vpy, _3410)) / _3415.xx;\n                float _3437 = (_3432.x * 0.5f) + 0.5f;\n                float _3441;\n                if (_443_fa_ct_a.y > 0.5f)\n                {\n                    _3441 = (_3432.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3441 = 0.5f - (_3432.y * 0.5f);\n                }\n                bool _3457 = _3437 >= 0.0f;\n                bool _3463;\n                if (_3457)\n                {\n                    _3463 = _3437 < 1.0f;\n                }\n                else\n                {\n                    _3463 = _3457;\n                }\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3441 >= 0.0f;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3441 < 1.0f;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                if (_3475)\n                {\n                    int2 _3482 = int2(_443_fa_ct_a.zw);\n                    int2 _3493 = clamp(int2(float2(_3437, _3441) * _443_fa_ct_a.zw), int2(0, 0), _3482 - int2(1, 1));\n                    float _3497;\n                    if (_3385 < 1.5f)\n                    {\n                        _3497 = 1.0f;\n                    }\n                    else\n                    {\n                        _3497 = (_3385 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3512 = fa_screen_tex.Load(int3(_3493, 0));\n                    bool _3515 = _3512.w > 0.5f;\n                    bool _3525;\n                    if (_3515)\n                    {\n                        _3525 = abs(_3398 - _3512.x) <= _3404;\n                    }\n                    else\n                    {\n                        _3525 = _3515;\n                    }\n                    if (_3525)\n                    {\n                        best = mod(floor(_3512.z / _3497), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3493 + int2(-1, -1);\n                        int2 param_2 = _3482;\n                        float param_3 = _3398;\n                        float param_4 = _3404;\n                        float param_5 = _3497;\n                        float param_6 = best;\n                        float _3551 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3551;\n                        int2 param_7 = _3493 + int2(0, -1);\n                        int2 param_8 = _3482;\n                        float param_9 = _3398;\n                        float param_10 = _3404;\n                        float param_11 = _3497;\n                        float param_12 = _3551;\n                        float _3566 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3566;\n                        int2 param_13 = _3493 + int2(1, -1);\n                        int2 param_14 = _3482;\n                        float param_15 = _3398;\n                        float param_16 = _3404;\n                        float param_17 = _3497;\n                        float param_18 = _3566;\n                        float _3581 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3581;\n                        int2 param_19 = _3493 + int2(-1, 0);\n                        int2 param_20 = _3482;\n                        float param_21 = _3398;\n                        float param_22 = _3404;\n                        float param_23 = _3497;\n                        float param_24 = _3581;\n                        float _3596 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3596;\n                        int2 param_25 = _3493 + int2(1, 0);\n                        int2 param_26 = _3482;\n                        float param_27 = _3398;\n                        float param_28 = _3404;\n                        float param_29 = _3497;\n                        float param_30 = _3596;\n                        float _3611 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3611;\n                        int2 param_31 = _3493 + int2(-1, 1);\n                        int2 param_32 = _3482;\n                        float param_33 = _3398;\n                        float param_34 = _3404;\n                        float param_35 = _3497;\n                        float param_36 = _3611;\n                        float _3626 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3626;\n                        int2 param_37 = _3493 + int2(0, 1);\n                        int2 param_38 = _3482;\n                        float param_39 = _3398;\n                        float param_40 = _3404;\n                        float param_41 = _3497;\n                        float param_42 = _3626;\n                        float _3641 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3641;\n                        int2 param_43 = _3493 + int2(1, 1);\n                        int2 param_44 = _3482;\n                        float param_45 = _3398;\n                        float param_46 = _3404;\n                        float param_47 = _3497;\n                        float param_48 = _3641;\n                        float _3656 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3656;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3659 = !traced;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = _443_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    if (_3666)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2085;\n    if (i == 0)\n    {\n        _2085 = _2095_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2101;\n        if (i == 1)\n        {\n            _2101 = _2095_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2109;\n            if (i == 2)\n            {\n                _2109 = _2095_fa_shadow_split.z;\n            }\n            else\n            {\n                _2109 = _2095_fa_shadow_split.w;\n            }\n            _2101 = _2109;\n        }\n        _2085 = _2101;\n    }\n    return _2085;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2388 = max(_2095_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2393 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2399 = sqrt(1.0f - (_2393 * _2393));\n    float _2407 = min(_2399 / max(_2393, 0.20000000298023223876953125f), 4.0f);\n    float _2412;\n    if (_2095_fa_shadow_bias.y > 0.0f)\n    {\n        _2412 = _2095_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2412 = 1.5f * _2095_fa_shadow_info[ci].x;\n    }\n    float4 _2437 = mul(float4(world + (n * (_2412 * _2399)), 1.0f), _2095_fa_shadow_mat[ci]);\n    float _2444 = _2437.x;\n    bool _2447 = _2444 < _2095_fa_shadow_rect[ci].x;\n    bool _2456;\n    if (!_2447)\n    {\n        _2456 = _2444 > _2095_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2456 = _2447;\n    }\n    bool _2465;\n    if (!_2456)\n    {\n        _2465 = _2437.y < _2095_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2465 = _2456;\n    }\n    bool _2474;\n    if (!_2465)\n    {\n        _2474 = _2437.y > _2095_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2474 = _2465;\n    }\n    bool _2481;\n    if (!_2474)\n    {\n        _2481 = _2437.z > 1.0f;\n    }\n    else\n    {\n        _2481 = _2474;\n    }\n    if (_2481)\n    {\n        return -1.0f;\n    }\n    float _2489;\n    if (_2095_fa_shadow_bias.x > 0.0f)\n    {\n        _2489 = _2095_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2489 = 1.5f * _2095_fa_shadow_info[ci].x;\n    }\n    float2 param = _2437.xy;\n    float4 param_1 = _2095_fa_shadow_rect[ci];\n    float param_2 = _2437.z - ((_2489 * (1.0f + (0.5f * _2407))) / _2388);\n    float param_3 = _2095_fa_shadow_info[ci].x;\n    float param_4 = _2388;\n    float param_5 = _2388 * 0.25f;\n    float param_6 = ((_2095_fa_shadow_info[ci].x * min(_2407, 3.0f)) * 0.5f) / _2388;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2095_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2095_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_443_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2867 = int(_2095_fa_shadow_cfg.x + 0.5f);\n    if (_2867 < 1)\n    {\n        return 1.0f;\n    }\n    float _2882 = dot(world - _2095_fa_shadow_eye.xyz, _2095_fa_shadow_fwd.xyz);\n    int param = _2867 - 1;\n    if (_2882 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2894 = _2867 > 1;\n    bool _2901;\n    if (_2894)\n    {\n        _2901 = _2882 > _2095_fa_shadow_split.x;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    if (_2901)\n    {\n        ci = 1;\n    }\n    bool _2905 = _2867 > 2;\n    bool _2912;\n    if (_2905)\n    {\n        _2912 = _2882 > _2095_fa_shadow_split.y;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        ci = 2;\n    }\n    bool _2916 = _2867 > 3;\n    bool _2923;\n    if (_2916)\n    {\n        _2923 = _2882 > _2095_fa_shadow_split.z;\n    }\n    else\n    {\n        _2923 = _2916;\n    }\n    if (_2923)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2934 = min(_2867, 4);\n    float _2975;\n    for (int c = ci; c < _2934; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2954 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _2954;\n            break;\n        }\n        if (_2954 < 0.0f)\n        {\n            continue;\n        }\n        s = _2954;\n        ci = c;\n        if (_2095_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2975 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2975 = _2095_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _2994 = _2095_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _2975, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2882 - (fa_shadow_split_at(param_7) - _2994)) / _2994, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3026;\n        if ((ci + 1) < _2867)\n        {\n            _3026 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3026 = 1.0f;\n        }\n        s = lerp(s, _3026, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3134 = _443_fa_ct_b.y > 0.5f;\n    bool _3140;\n    if (_3134)\n    {\n        _3140 = _443_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3140 = _3134;\n    }\n    if (_3140)\n    {\n        float _3154 = dot(_443_fa_ct_fwd.xyz, fa_world_pos) + _443_fa_ct_fwd.w;\n        float4 _3162 = float4(fa_world_pos, 1.0f);\n        float _3168 = dot(_443_fa_ct_vpw, _3162);\n        if (_3168 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3187 = float2(dot(_443_fa_ct_vpx, _3162), dot(_443_fa_ct_vpy, _3162)) / _3168.xx;\n            float _3192 = (_3187.x * 0.5f) + 0.5f;\n            float _3196;\n            if (_443_fa_ct_a.y > 0.5f)\n            {\n                _3196 = (_3187.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3196 = 0.5f - (_3187.y * 0.5f);\n            }\n            bool _3212 = _3192 >= 0.0f;\n            bool _3218;\n            if (_3212)\n            {\n                _3218 = _3192 < 1.0f;\n            }\n            else\n            {\n                _3218 = _3212;\n            }\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3196 >= 0.0f;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3196 < 1.0f;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            if (_3230)\n            {\n                float4 _3255 = fa_screen_tex.Load(int3(clamp(int2(float2(_3192, _3196) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3258 = _3255.w > 0.5f;\n                bool _3274;\n                if (_3258)\n                {\n                    _3274 = abs(_3154 - _3255.x) <= (((0.00200000009499490261077880859375f * _3154) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3274 = _3258;\n                }\n                if (_3274)\n                {\n                    rt_hit = true;\n                    rt_vis = _3255.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3281 = !rt_hit;\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = _443_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    if (_3288)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3304;\n        if (_443_fa_ct_b.z > 0.5f)\n        {\n            _3304 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3304 = rt_vis;\n        }\n        return _3304;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _4034 = _443_fa_ct_a.x < 0.5f;\n    bool _4041;\n    if (!_4034)\n    {\n        _4041 = _2095_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4041 = _4034;\n    }\n    if (_4041)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4054 = fa_light_texel(param);\n    float _4055 = _4054.y;\n    float len = _4055;\n    if (_4055 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4067 = length(world - _443_fa_camera_pos.xyz);\n    float _4076 = 1.0f - smoothstep(0.5f * _443_fa_ct_b.x, _443_fa_ct_b.x, _4067);\n    if (_4076 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4082 = len;\n    float _4085 = min(_4082, 0.89999997615814208984375f * dist);\n    len = _4085;\n    float _4091 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _4067);\n    float _4096 = _4091 + (0.5f * _4085);\n    float3 _4102 = world + (gn * _4091);\n    float _4104 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _4166;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4120 = (float(k) + _4104) * 0.083333335816860198974609375f;\n        float3 _4128 = _4102 + (l * (_4120 * len));\n        float4 _4134 = float4(_4128, 1.0f);\n        float _4139 = dot(_443_fa_ct_vpw, _4134);\n        if (_4139 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _4157 = float2(dot(_443_fa_ct_vpx, _4134), dot(_443_fa_ct_vpy, _4134)) / _4139.xx;\n        float _4161 = _4157.x * 0.5f;\n        float _4162 = _4161 + 0.5f;\n        if (_443_fa_ct_a.y > 0.5f)\n        {\n            _4166 = (_4157.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _4166 = 0.5f - (_4157.y * 0.5f);\n        }\n        bool _4182 = _4162 < 0.0f;\n        bool _4189;\n        if (!_4182)\n        {\n            _4189 = _4162 >= 1.0f;\n        }\n        else\n        {\n            _4189 = _4182;\n        }\n        bool _4196;\n        if (!_4189)\n        {\n            _4196 = _4166 < 0.0f;\n        }\n        else\n        {\n            _4196 = _4189;\n        }\n        bool _4203;\n        if (!_4196)\n        {\n            _4203 = _4166 >= 1.0f;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        if (_4203)\n        {\n            break;\n        }\n        float4 _4227 = fa_screen_tex.Load(int3(clamp(int2(float2(_4162, _4166) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_4227.w < 0.5f)\n        {\n            continue;\n        }\n        float _4245 = (dot(_443_fa_ct_fwd.xyz, _4128) + _443_fa_ct_fwd.w) - _4227.x;\n        if ((_4245 > _4091) && (_4245 < _4096))\n        {\n            occ = max(occ, (1.0f - (_4120 * _4120)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_4162, 0.5f - _4161), min(_4166, 1.0f - _4166))));\n        }\n    }\n    return 1.0f - (occ * _4076);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _4377 = fa_baked_keep(param);\n    if (_4377 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _6492 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _6492;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _4403 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _6494 = _4403.color;\n    float _6495 = _4403.attenuation;\n    float _6496 = _4403.shadow;\n    bool _4406 = _4403.type == 0;\n    if (_4406 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _4403.direction;\n        float _4417 = fa_shadow_factor(param_5, param_6);\n        _6496 = _4417;\n        _6494 *= _4417;\n    }\n    else\n    {\n        bool _4428 = _4403.type != 0;\n        bool _4434;\n        if (_4428)\n        {\n            _4434 = _6495 > 0.0f;\n        }\n        else\n        {\n            _4434 = _4428;\n        }\n        if (_4434)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _4403.direction;\n            float _4453 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6496 = _4453;\n            _6494 *= _4453;\n        }\n    }\n    bool _4463 = _443_fa_ct_a.x > 0.5f;\n    bool _4469;\n    if (_4463)\n    {\n        _4469 = _6495 > 0.0f;\n    }\n    else\n    {\n        _4469 = _4463;\n    }\n    if (_4469)\n    {\n        float _4476;\n        if (_4406)\n        {\n            _4476 = 1000000000.0f;\n        }\n        else\n        {\n            _4476 = _4403._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _4403.direction;\n        float param_18 = _4476;\n        float _4494 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6496 *= _4494;\n        _6494 *= _4494;\n    }\n    float _4507 = _6495;\n    float _4508 = _4507 * _4377;\n    _6495 = _4508;\n    float3 _4512 = _6494;\n    float3 _4513 = _4512 * _4377;\n    _6494 = _4513;\n    LightSample _6511 = { _4403.direction, _4513, _4508, _6496, _4403._distance, _4403.type };\n    return _6511;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4527;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _4527 = 1.0f;\n    }\n    else\n    {\n        _4527 = _4533_dark;\n    }\n    return (s.albedo * l.color) * _4527;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2095_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3054 = int(_2095_fa_shadow_cfg.x + 0.5f);\n    float _3064 = dot(world - _2095_fa_shadow_eye.xyz, _2095_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3069 = _3054 > 0;\n    bool _3078;\n    if (_3069)\n    {\n        int param = _3054 - 1;\n        _3078 = _3064 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3078 = _3069;\n    }\n    if (_3078)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3084 = _3054 > 1;\n        bool _3091;\n        if (_3084)\n        {\n            _3091 = _3064 > _2095_fa_shadow_split.x;\n        }\n        else\n        {\n            _3091 = _3084;\n        }\n        if (_3091)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3097 = _3054 > 2;\n        bool _3104;\n        if (_3097)\n        {\n            _3104 = _3064 > _2095_fa_shadow_split.y;\n        }\n        else\n        {\n            _3104 = _3097;\n        }\n        if (_3104)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3110 = _3054 > 3;\n        bool _3117;\n        if (_3110)\n        {\n            _3117 = _3064 > _2095_fa_shadow_split.z;\n        }\n        else\n        {\n            _3117 = _3110;\n        }\n        if (_3117)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _4614 = int2(frag) & int2(3, 3);\n    int _4617 = _4614.x;\n    int _4620 = _4614.y;\n    int _4621 = _4620 & 1;\n    int _4634 = _4620 >> 1;\n    return (float((4 * ((2 * ((_4617 & 1) ^ _4621)) + _4621)) + ((2 * ((_4617 >> 1) ^ _4634)) + _4634)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _4657 = _443_fa_retro.z > 0.5f;\n    if (_4657)\n    {\n        float3 param = c;\n        float3 _4662 = fa_linear_to_srgb(param);\n        c = _4662;\n    }\n    float _4667 = exp2(_443_fa_retro.x) - 1.0f;\n    float _4672;\n    if (_443_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _4672 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4672 = 0.5f;\n    }\n    c = floor((c * _4667) + _4672.xxx) / _4667.xxx;\n    if (_4657)\n    {\n        float3 param_2 = c;\n        float3 _4698 = fa_srgb_to_linear(param_2);\n        c = _4698;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _6285 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6285 = -_6285;\n    }\n    float2 param = fa_uv;\n    float2 _5824 = fa_retro_uv(param);\n    float3 _5834 = normalize(_443_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _6298 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n    SurfaceInput param_2 = _6298;\n    Surface _5842 = fa_standard_surface(param_2);\n    float3 _6316 = _5842.albedo;\n    float _6317 = _5842.alpha;\n    float3 _6318 = _5842.normal;\n    float _6319 = _5842.metallic;\n    float _6320 = _5842.roughness;\n    float _6321 = _5842.occlusion;\n    float3 _6322 = _5842.emission;\n    float _6323 = _5842.clearcoat;\n    float _6324 = _5842.clearcoat_roughness;\n    float3 _6325 = _5842.sheen_color;\n    float _6326 = _5842.sheen_roughness;\n    float _6327 = _5842.anisotropy;\n    float _6328 = _5842.anisotropy_rotation;\n    float _6329 = _5842.specular;\n    float _6330 = _5842.ior;\n    float3 _6331 = _5842.specular_color;\n    float _6332 = _5842.transmission;\n    float _6333 = _5842.thickness;\n    float3 _6334 = _5842.attenuation_color;\n    float _6335 = _5842.attenuation_distance;\n    float _6336 = _5842.hair;\n    float _6337 = _5842.hair_shift;\n    float _6338 = _5842.hair_secondary_shift;\n    float3 _6339 = _5842.hair_secondary_color;\n    float _6340 = _5842.hair_wrap;\n    float2 _6341 = _5842.hair_flow;\n    SurfaceInput _6306 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n    SurfaceInput param_3 = _6306;\n    Surface param_4 = _5842;\n    surface(param_3, param_4);\n    _6316 = param_4.albedo;\n    _6317 = param_4.alpha;\n    _6318 = param_4.normal;\n    _6319 = param_4.metallic;\n    _6320 = param_4.roughness;\n    _6321 = param_4.occlusion;\n    _6322 = param_4.emission;\n    _6323 = param_4.clearcoat;\n    _6324 = param_4.clearcoat_roughness;\n    _6325 = param_4.sheen_color;\n    _6326 = param_4.sheen_roughness;\n    _6327 = param_4.anisotropy;\n    _6328 = param_4.anisotropy_rotation;\n    _6329 = param_4.specular;\n    _6330 = param_4.ior;\n    _6331 = param_4.specular_color;\n    _6332 = param_4.transmission;\n    _6333 = param_4.thickness;\n    _6334 = param_4.attenuation_color;\n    _6335 = param_4.attenuation_distance;\n    _6336 = param_4.hair;\n    _6337 = param_4.hair_shift;\n    _6338 = param_4.hair_secondary_shift;\n    _6339 = param_4.hair_secondary_color;\n    _6340 = param_4.hair_wrap;\n    _6341 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _6285;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6316 = param_7;\n    _6318 = param_8;\n    float3 result;\n    if (_443_fa_emissive.w > 0.5f)\n    {\n        result = _6316;\n    }\n    else\n    {\n        float3 _5881 = _6318;\n        float3 _5882 = normalize(_5881);\n        _6318 = _5882;\n        float3 param_9 = _5882;\n        float3 lit = (fa_indirect_diffuse(param_9) * _6316) * _6321;\n        int _5901 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5901; ln++)\n        {\n            int param_10 = ln;\n            int _5914 = fa_cl_light(param_10);\n            int param_11 = _5914;\n            if (fa_baked_keep(param_11) <= 0.0f)\n            {\n                continue;\n            }\n            int param_12 = _5914;\n            float3 param_13 = fa_world_pos;\n            float3 param_14 = _6285;\n            LightSample _5930 = fa_light_shadowed(param_12, param_13, param_14);\n            SurfaceInput _6314 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n            SurfaceInput param_15 = _6314;\n            Surface _6447 = { _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334, _6335, _6336, _6337, _6338, _6339, _6340, _6341 };\n            Surface param_16 = _6447;\n            LightSample param_17 = _5930;\n            lit += light(param_15, param_16, param_17);\n        }\n        result = lit;\n    }\n    float3 _5945 = result;\n    float3 _5946 = _5945 + _6322;\n    result = _5946;\n    float3 param_18 = _5946;\n    float3 param_19 = fa_world_pos;\n    result = fa_shadow_debug(param_18, param_19);\n    bool _5955 = _443_fa_fog.w > 0.0f;\n    bool _5962;\n    if (!_5955)\n    {\n        _5962 = _443_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _5962 = _5955;\n    }\n    if (_5962)\n    {\n        float3 _5971 = fa_world_pos - _443_fa_camera_pos.xyz;\n        float _5977 = dot(_5971, _443_fa_fog_c.xyz);\n        bool _5981 = _443_fa_fog_c.w > 0.5f;\n        float _5982;\n        if (_5981)\n        {\n            _5982 = _5977;\n        }\n        else\n        {\n            _5982 = length(_5971);\n        }\n        float _5994 = _5982 - _443_fa_fog_b.x;\n        if (_5994 > 0.0f)\n        {\n            float _6003 = _443_fa_fog.w * _5994;\n            float tau = _6003 * _6003;\n            if (_443_fa_fog_b.y > 0.0f)\n            {\n                float _6019;\n                if (_5981)\n                {\n                    _6019 = fa_world_pos.y - (_443_fa_fog_c.y * _5977);\n                }\n                else\n                {\n                    _6019 = _443_fa_camera_pos.y;\n                }\n                float _6040 = lerp(_6019, fa_world_pos.y, clamp(_443_fa_fog_b.x / _5982, 0.0f, 1.0f));\n                float _6044 = fa_world_pos.y - _6040;\n                float _6049 = _6040 - _443_fa_fog_b.z;\n                float _6054 = fa_world_pos.y - _443_fa_fog_b.z;\n                bool _6057 = _6049 <= 0.0f;\n                bool _6058 = !_6057;\n                bool _6064;\n                if (_6058)\n                {\n                    _6064 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6064 = _6057;\n                }\n                float _6065;\n                if (_6064)\n                {\n                    _6065 = _443_fa_fog_b.y;\n                }\n                else\n                {\n                    _6065 = _443_fa_fog_b.y * exp(-min(_443_fa_fog_b.w * _6049, 80.0f));\n                }\n                bool _6092;\n                if (_6058)\n                {\n                    _6092 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6092 = _6057;\n                }\n                float _6093;\n                if (_6092)\n                {\n                    _6093 = _443_fa_fog_b.y * _6049;\n                }\n                else\n                {\n                    _6093 = (_443_fa_fog_b.y * (1.0f - exp(-min(_443_fa_fog_b.w * _6049, 80.0f)))) / _443_fa_fog_b.w;\n                }\n                bool _6118 = _6054 <= 0.0f;\n                bool _6125;\n                if (!_6118)\n                {\n                    _6125 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6125 = _6118;\n                }\n                float _6126;\n                if (_6125)\n                {\n                    _6126 = _443_fa_fog_b.y * _6054;\n                }\n                else\n                {\n                    _6126 = (_443_fa_fog_b.y * (1.0f - exp(-min(_443_fa_fog_b.w * _6054, 80.0f)))) / _443_fa_fog_b.w;\n                }\n                float _6153;\n                if (abs(_6044) < 0.001000000047497451305389404296875f)\n                {\n                    _6153 = _6065;\n                }\n                else\n                {\n                    _6153 = (_6126 - _6093) / _6044;\n                }\n                tau += (_5994 * max(_6153, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_443_fa_retro.w > 0.5f)\n            {\n                f = clamp((_5982 - _443_fa_retro_b.x) / max(_443_fa_retro_b.y - _443_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _443_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_443_fa_retro.x > 0.0f)\n    {\n        float3 param_20 = result;\n        float3 _6223 = fa_retro_depth(param_20);\n        result = _6223;\n    }\n    fa_frag_color = float4(result, _6317);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_48",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_443",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2095",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_4533",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _73_fa_view_proj : packoffset(c0);\n    row_major float4x4 _73_fa_light_vp : packoffset(c4);\n    float4 _73_fa_uv_scale : packoffset(c8);\n    float4 _73_fa_time : packoffset(c9);\n    float4 _73_fa_lm_so : packoffset(c10);\n    float4 _73_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _281_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _284 = int(_281_fa_skin_info.y);\n    if (_284 < 0)\n    {\n        return;\n    }\n    int param = _284;\n    float4 _293 = fa_pal_texel(param);\n    int _299 = min(int(_293.x), 64);\n    int _303 = int(_293.y);\n    int _308 = max(int(_293.z), 1);\n    int _312 = int(_293.w);\n    int _315 = _312 & 1;\n    int _316 = 1 + _315;\n    int _320 = _316 + ((_312 >> 1) & 1);\n    if (gl_VertexIndex >= _303)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _360;\n    for (int i = 0; i < _299; i++)\n    {\n        int param_1 = (_284 + 1) + (i >> 1);\n        float4 _355 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _360 = _355.xy;\n        }\n        else\n        {\n            _360 = _355.zw;\n        }\n        int _378 = ((int(_360.x) * _303) + gl_VertexIndex) * _320;\n        int param_2 = _378;\n        int param_3 = _308;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _360.y);\n        if (shading)\n        {\n            if (_315 != 0)\n            {\n                int param_4 = _378 + 1;\n                int param_5 = _308;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _360.y);\n            }\n            if ((_312 & 2) != 0)\n            {\n                int param_6 = _378 + _316;\n                int param_7 = _308;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _360.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _437 = tangent;\n    float3 _439 = _437.xyz + dt;\n    tangent.x = _439.x;\n    tangent.y = _439.y;\n    tangent.z = _439.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _174 = cross(model[1].xyz, model[2].xyz);\n    float _178 = (dot(model[0].xyz, _174) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _597 = { mul(float4(position, 1.0f), model).xyz, (((_174 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _178, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _178), texcoord0 * _73_fa_uv_scale.xy, color, position };\n    return _597;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _81 = _73_fa_retro.x > 0.0f;\n    bool _89;\n    if (_81)\n    {\n        _89 = p.w > 0.0f;\n    }\n    else\n    {\n        _89 = _81;\n    }\n    if (_89)\n    {\n        float2 _103 = float2(_73_fa_retro.x * _73_fa_retro.y, _73_fa_retro.x) * 0.5f;\n        float4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        float2 _119 = (floor(((_104.xy / _107.xx) * _103) + 0.5f.xx) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _131;\n    if (_73_fa_retro.z > 0.5f)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _471 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _604 = _471.world_pos;\n    fa_world_pos = _604;\n    fa_world_normal = _471.world_normal;\n    fa_world_tangent = _471.world_tangent;\n    fa_vertex_color = _471.color;\n    float4 param_6 = mul(float4(_604, 1.0f), _73_fa_view_proj);\n    float4 _500 = fa_retro_snap(param_6);\n    float2 param_7 = _471.uv;\n    float4 param_8 = _500;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _500;\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _443_fa_camera_pos : packoffset(c0);\n    float4 _443_fa_ambient : packoffset(c1);\n    float4 _443_fa_base_color : packoffset(c2);\n    float4 _443_fa_emissive : packoffset(c3);\n    float4 _443_fa_model_emissive : packoffset(c4);\n    float4 _443_fa_pbr : packoffset(c5);\n    float4 _443_fa_maps : packoffset(c6);\n    float4 _443_fa_fog : packoffset(c7);\n    float4 _443_fa_fog_b : packoffset(c8);\n    float4 _443_fa_fog_c : packoffset(c9);\n    float4 _443_fa_counts : packoffset(c10);\n    float4 _443_fa_env_sky : packoffset(c11);\n    float4 _443_fa_env_horizon : packoffset(c12);\n    float4 _443_fa_time : packoffset(c13);\n    float4 _443_fa_cl_vpx : packoffset(c14);\n    float4 _443_fa_cl_vpy : packoffset(c15);\n    float4 _443_fa_cl_vpw : packoffset(c16);\n    float4 _443_fa_cl_fwd : packoffset(c17);\n    float4 _443_fa_cl_grid : packoffset(c18);\n    float4 _443_fa_cl_info : packoffset(c19);\n    float4 _443_fa_layers_a : packoffset(c20);\n    float4 _443_fa_layers_b : packoffset(c21);\n    float4 _443_fa_layers_c : packoffset(c22);\n    float4 _443_fa_layers_d : packoffset(c23);\n    float4 _443_fa_ct_a : packoffset(c24);\n    float4 _443_fa_ct_b : packoffset(c25);\n    float4 _443_fa_ct_vpx : packoffset(c26);\n    float4 _443_fa_ct_vpy : packoffset(c27);\n    float4 _443_fa_ct_vpw : packoffset(c28);\n    float4 _443_fa_ct_fwd : packoffset(c29);\n    float4 _443_fa_tr_a : packoffset(c30);\n    float4 _443_fa_tr_b : packoffset(c31);\n    float4 _443_fa_probe_sh[9] : packoffset(c32);\n    float4 _443_fa_atlas : packoffset(c41);\n    float4 _443_fa_rpa_tile : packoffset(c42);\n    float4 _443_fa_rpa_pos : packoffset(c43);\n    float4 _443_fa_rpa_bx : packoffset(c44);\n    float4 _443_fa_rpa_by : packoffset(c45);\n    float4 _443_fa_rpa_bz : packoffset(c46);\n    float4 _443_fa_rpb_tile : packoffset(c47);\n    float4 _443_fa_rpb_pos : packoffset(c48);\n    float4 _443_fa_rpb_bx : packoffset(c49);\n    float4 _443_fa_rpb_by : packoffset(c50);\n    float4 _443_fa_rpb_bz : packoffset(c51);\n    float4 _443_fa_gi : packoffset(c52);\n    float4 _443_fa_gi_px : packoffset(c53);\n    float4 _443_fa_retro : packoffset(c54);\n    float4 _443_fa_retro_b : packoffset(c55);\n    float4 _443_fa_layers_e : packoffset(c56);\n    float4 _443_fa_layers_f : packoffset(c57);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2095_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2095_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2095_fa_shadow_info[4] : packoffset(c20);\n    float4 _2095_fa_shadow_split : packoffset(c24);\n    float4 _2095_fa_shadow_cfg : packoffset(c25);\n    float4 _2095_fa_shadow_bias : packoffset(c26);\n    float4 _2095_fa_shadow_eye : packoffset(c27);\n    float4 _2095_fa_shadow_fwd : packoffset(c28);\n    float4 _2095_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _4533_dark : packoffset(c0);\n    float _4533_fa_pad0 : packoffset(c0.y);\n    float _4533_fa_pad1 : packoffset(c0.z);\n    float _4533_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _4598;\n    if (_443_fa_retro_b.z > 0.5f)\n    {\n        _4598 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4598 = uv;\n    }\n    return _4598;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1371 = _443_fa_cl_info.x < 0.0f;\n    bool _1378;\n    if (!_1371)\n    {\n        _1378 = _443_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1378 = _1371;\n    }\n    bool _1386;\n    if (!_1378)\n    {\n        _1386 = _443_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1393;\n    if (!_1386)\n    {\n        _1393 = _443_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1393 = _1386;\n    }\n    bool _1400;\n    if (!_1393)\n    {\n        _1400 = _443_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1400 = _1393;\n    }\n    if (_1400)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1410 = float4(world_pos, 1.0f);\n    float _1416 = dot(_443_fa_cl_vpw, _1410);\n    if (!(_1416 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1438 = float2(dot(_443_fa_cl_vpx, _1410), dot(_443_fa_cl_vpy, _1410)) / _1416.xx;\n    int _1442 = int(_443_fa_cl_grid.x);\n    int _1446 = int(_443_fa_cl_grid.y);\n    int param = (int(_443_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_443_fa_cl_fwd.xyz, world_pos) + _443_fa_cl_fwd.w, _443_fa_cl_grid.w) / _443_fa_cl_grid.w) * _443_fa_cl_grid.z)), 0, int(_443_fa_cl_info.y) - 1) * _1446) + clamp(int(floor(((_1438.y * 0.5f) + 0.5f) * _443_fa_cl_grid.y)), 0, _1446 - 1)) * _1442)) + clamp(int(floor(((_1438.x * 0.5f) + 0.5f) * _443_fa_cl_grid.x)), 0, _1442 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1522 = fa_cluster_texel(param);\n    return int2(int(_1522.x), int(_1522.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _4322 = dot(_443_fa_ct_fwd.xyz, world_pos) + _443_fa_ct_fwd.w;\n    float _4325 = fwidth(_4322);\n    bool _4328 = _443_fa_ct_b.y > 0.5f;\n    bool _4335;\n    if (!_4328)\n    {\n        _4335 = _443_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _4335 = _4328;\n    }\n    if (_4335)\n    {\n        fa_rt_slope = min(1.5f * _4325, 0.100000001490116119384765625f * _4322);\n    }\n    fa_cl_ndir = int(_443_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _4351 = fa_cluster_lookup(param);\n    fa_cl_slot = _4351.x;\n    fa_cl_local = _4351.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _4582 = fa_linear_to_srgb(param);\n        c = _4582;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _4590 = fa_srgb_to_linear(param_1);\n            c = _4590;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _326;\n    if (i.front_facing)\n    {\n        _326 = i.world_normal;\n    }\n    else\n    {\n        _326 = -i.world_normal;\n    }\n    float3 _350 = normalize(i.world_tangent.xyz - (_326 * dot(_326, i.world_tangent.xyz)));\n    float3 _377 = normalize(((_350 * m.x) + ((cross(_326, _350) * i.world_tangent.w) * m.y)) + (_326 * m.z));\n    float3 _380;\n    if (i.front_facing)\n    {\n        _380 = _377;\n    }\n    else\n    {\n        _380 = -_377;\n    }\n    return _380;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param = _443_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _4730 = fa_tex_fix(param_2, param_3);\n    float4 _6718 = base_t;\n    _6718.x = _4730.x;\n    _6718.y = _4730.y;\n    _6718.z = _4730.z;\n    base_t = _6718;\n    float4 _4744 = (_6718 * _443_fa_base_color) * i.vertex_color;\n    float3 _6514 = i.world_normal;\n    float2 _6537 = 0.0f.xx;\n    if (_443_fa_maps.z > 0.5f)\n    {\n        float param_4 = _443_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _4780 = fa_tex_fix(param_6, param_7);\n        float3 m = (_4780 * 2.0f) - 1.0f.xxx;\n        bool _4787 = _443_fa_layers_f.w > 0.5f;\n        bool _4794;\n        if (_4787)\n        {\n            _4794 = _443_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _4794 = _4787;\n        }\n        if (_4794)\n        {\n            _6537 = m.xy;\n        }\n        else\n        {\n            float3 _4803 = m;\n            float2 _4805 = _4803.xy * _443_fa_maps.x;\n            float3 _6726 = _4803;\n            _6726.x = _4805.x;\n            _6726.y = _4805.y;\n            m = _6726;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _6726;\n            _6514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param_10 = _443_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _4835 = fa_tex_fix(param_12, param_13);\n    float4 _6729 = mrt;\n    _6729.x = _4835.x;\n    _6729.y = _4835.y;\n    _6729.z = _4835.z;\n    mrt = _6729;\n    float4 _4865 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param_14 = _443_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _4865.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _4876 = fa_tex_fix(param_16, param_17);\n    float param_18 = _443_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _4908 = fa_tex_fix(param_20, param_21);\n    float _6519 = _443_fa_layers_a.x;\n    float _6520 = _443_fa_layers_a.y;\n    float _6523 = _443_fa_layers_a.z;\n    float _6522 = _443_fa_layers_b.w;\n    float _6525 = _443_fa_layers_c.x;\n    if (_443_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_443_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _6519 *= _4876.y;\n            _6520 *= _4876.z;\n            _6522 *= _4865.w;\n        }\n        if (_443_fa_layers_c.z > 1.5f)\n        {\n            _6523 *= mrt.x;\n            _6525 *= mrt.w;\n        }\n    }\n    Surface _6564 = { _4744.xyz, _4744.w, _6514, clamp(_443_fa_pbr.x * _4835.z, 0.0f, 1.0f), clamp(_443_fa_pbr.y * _4835.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_443_fa_maps.y * (_4876.x - 1.0f)), _443_fa_emissive.xyz + (_443_fa_model_emissive.xyz * _4908), _6519, _6520, _443_fa_layers_b.xyz, _6522, _6523, _443_fa_layers_a.w, _6525, _443_fa_layers_c.y, _443_fa_layers_d.xyz, _443_fa_tr_a.x, _443_fa_tr_a.y, _443_fa_tr_b.xyz, _443_fa_tr_a.z, _443_fa_layers_e.x, _443_fa_layers_e.y, _443_fa_layers_e.z, _443_fa_layers_f.xyz, _443_fa_layers_e.w, _6537 };\n    return _6564;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1602 = rect.zw - rect.xy;\n    float2 _1606 = _1602 * atlas;\n    float2 _1610 = ddx * _1606;\n    float2 _1614 = ddy * _1606;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1602), clamp(0.5f * log2(max(max(dot(_1610, _1610), dot(_1614, _1614)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1647 = _443_fa_counts.y < 0.5f;\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = _443_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return;\n    }\n    float3 _1660 = ddx(world_pos);\n    float3 _1663 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1667 = fa_cluster_texel(param);\n    int _1671 = int(_1667.w);\n    if (_1671 < 1)\n    {\n        return;\n    }\n    int _1681 = int(_443_fa_counts.y + 0.5f);\n    int param_1 = _1681;\n    float4 _1685 = fa_light_texel(param_1);\n    float2 _1688 = _1685.yz;\n    int _1692 = int(_1685.w);\n    int param_2 = _1681 + 1;\n    float4 _1697 = fa_light_texel(param_2);\n    float _1698 = _1697.x;\n    int _1704 = int(_443_fa_counts.w + 0.5f) - 1;\n    int _1708 = int(_1667.z);\n    float3 _1973;\n    for (int k = 0; k < _1671; k++)\n    {\n        int _1721 = _1708 + k;\n        int param_3 = _1692 + (_1721 >> 2);\n        int _1738 = (_1681 + 2) + (int(fa_light_texel(param_3)[_1721 & 3]) * 7);\n        int param_4 = _1738 + 6;\n        float4 _1743 = fa_light_texel(param_4);\n        if (((int(_1743.w + 0.5f) >> _1704) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1738;\n        float4 _1758 = fa_light_texel(param_5);\n        int param_6 = _1738 + 1;\n        float4 _1763 = fa_light_texel(param_6);\n        int param_7 = _1738 + 2;\n        float4 _1768 = fa_light_texel(param_7);\n        float3 _1771 = _1758.xyz;\n        float _1776 = dot(_1771, world_pos) + _1758.w;\n        float3 _1778 = _1763.xyz;\n        float _1783 = dot(_1778, world_pos) + _1763.w;\n        float3 _1785 = _1768.xyz;\n        float _1790 = dot(_1785, world_pos) + _1768.w;\n        bool _1795 = abs(_1776) > 0.5f;\n        bool _1803;\n        if (!_1795)\n        {\n            _1803 = abs(_1783) > 0.5f;\n        }\n        else\n        {\n            _1803 = _1795;\n        }\n        bool _1811;\n        if (!_1803)\n        {\n            _1811 = abs(_1790) > 0.5f;\n        }\n        else\n        {\n            _1811 = _1803;\n        }\n        if (_1811)\n        {\n            continue;\n        }\n        float _1826 = clamp(dot(geo_normal, normalize(_1785)) * _1743.z, 0.0f, 1.0f);\n        if (_1826 <= 0.0f)\n        {\n            continue;\n        }\n        float _1846 = (clamp((0.5f - abs(_1790)) * 10.0f, 0.0f, 1.0f) * _1826) * _1743.x;\n        float2 _1854 = float2(_1776 + 0.5f, 0.5f - _1783);\n        float2 _1864 = float2(dot(_1771, _1660), dot(_1778, _1660));\n        float2 _1874 = float2(dot(_1771, _1663), dot(_1778, _1663));\n        int param_8 = _1738 + 5;\n        float4 _1879 = fa_light_texel(param_8);\n        int param_9 = _1738 + 3;\n        float4 _1884 = fa_light_texel(param_9);\n        int param_10 = _1738 + 4;\n        float4 _1889 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1879.xyz;\n        bool _1899 = _1884.z > _1884.x;\n        if (_1899)\n        {\n            float4 param_11 = _1884;\n            float2 param_12 = _1854;\n            float2 param_13 = _1688;\n            float2 param_14 = _1864;\n            float2 param_15 = _1874;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1698 > 0.5f) && (_1698 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1925 = fa_dc_to_linear(param_16);\n                float4 _6614 = tx;\n                _6614.x = _1925.x;\n                _6614.y = _1925.y;\n                _6614.z = _1925.z;\n                tx = _6614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1846 * tex_a) * _1879.w, 0.0f, 1.0f).xxx);\n        if (_1889.z > _1889.x)\n        {\n            float4 param_17 = _1889;\n            float2 param_18 = _1854;\n            float2 param_19 = _1688;\n            float2 param_20 = _1864;\n            float2 param_21 = _1874;\n            float4 _1969 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1698 > 1.5f)\n            {\n                float3 param_22 = _1969.xyz;\n                float3 _1979 = fa_dc_to_srgb(param_22);\n                _1973 = _1979;\n            }\n            else\n            {\n                _1973 = _1969.xyz;\n            }\n            float3 _1988 = (_1973 * 2.0f) - 1.0f.xxx;\n            float2 _1993 = _1988.xy * _1743.y;\n            float3 _2015 = (normalize(_1771) * _1993.x) + (normalize(_1778) * _1993.y);\n            float3 _2018 = normalize(normal);\n            normal = normalize(lerp(_2018, normalize((_2018 * max(_1988.z, 0.0500000007450580596923828125f)) + (_2015 - (_2018 * dot(_2018, _2015)))), clamp(_1846 * (_1899 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3844_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3844_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_443_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3785 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3785;\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _3894 = (1.0f - _443_fa_rpa_tile.w) - _443_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _3900 = _443_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_3894 > 0.0005000000237487256526947021484375f)\n    {\n        if (_3900)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _443_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3894;\n            }\n        }\n        else\n        {\n            amb = _443_fa_ambient.xyz * _3894;\n        }\n    }\n    bool _3952 = _443_fa_rpa_tile.w > 0.0f;\n    if (_3952)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _443_fa_rpa_tile.xy;\n            float param_4 = _443_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _443_fa_rpa_tile.w);\n        }\n    }\n    bool _3983 = _443_fa_rpb_tile.w > 0.0f;\n    if (_3983)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _443_fa_rpb_tile.xy;\n            float param_7 = _443_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _443_fa_rpb_tile.w);\n        }\n    }\n    if ((_3900 || _3952) || _3983)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _3805 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _3808 = _3805.x;\n    float _3810 = _3805.z;\n    float2 e = float2(_3808, _3810);\n    if (_3805.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_3810)) * ((_3808 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_3808)) * ((_3810 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _5038 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _5043 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _5048 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _5053 = fa_light_texel(param_3);\n    bool _5056 = _5053.z < 0.5f;\n    bool _5064;\n    if (!_5056)\n    {\n        _5064 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _5064 = _5056;\n    }\n    if (_5064)\n    {\n        return 0.0f.xxx;\n    }\n    float _5071 = max(_5038.w, 9.9999997473787516355514526367188e-05f);\n    float3 _5074 = _5043.xyz;\n    float3 _5078 = _5038.xyz;\n    float3 _5082 = (fa_world_pos - _5078) / _5071.xxx;\n    float3 _5091 = min(_5082 + 0.5f.xxx, (_5074 - 0.5f.xxx) - _5082);\n    float _5100 = min(_5091.x, min(_5091.y, _5091.z));\n    if (!(_5100 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _5115 = _5074 - 1.0f.xxx;\n    float3 _5116 = clamp(_5082, 0.0f.xxx, _5115);\n    float3 _5124 = min(floor(_5116), max(_5074 - 2.0f.xxx, 0.0f.xxx));\n    float3 _5128 = _5116 - _5124;\n    float3 _5140 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _5071));\n    int _5145 = int(_5048.y + 0.5f);\n    float _5150 = 0.3257350027561187744140625f * n.y;\n    float _5154 = 0.3257350027561187744140625f * n.z;\n    float _5158 = 0.3257350027561187744140625f * n.x;\n    float _5165 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _5172 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _5181 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _5188 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _5201 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _5208 = 8 + int(_5053.w);\n    float _5235;\n    float _5248;\n    float _5262;\n    for (int k = 0; k < _5208; k++)\n    {\n        float _5221 = float(k & 1);\n        float _5225 = float((k >> 1) & 1);\n        float _5229 = float((k >> 2) & 1);\n        if (_5221 > 0.5f)\n        {\n            _5235 = _5128.x;\n        }\n        else\n        {\n            _5235 = 1.0f - _5128.x;\n        }\n        if (_5225 > 0.5f)\n        {\n            _5248 = _5128.y;\n        }\n        else\n        {\n            _5248 = 1.0f - _5128.y;\n        }\n        if (_5229 > 0.5f)\n        {\n            _5262 = _5128.z;\n        }\n        else\n        {\n            _5262 = 1.0f - _5128.z;\n        }\n        float _5272 = (_5235 * _5248) * _5262;\n        if (!(_5272 > 0.0f))\n        {\n            continue;\n        }\n        float3 _5285 = min(_5124 + float3(_5221, _5225, _5229), _5115);\n        int _5305 = int(((_5048.x + _5285.x) + (_5043.x * (_5285.y + (_5043.y * _5285.z)))) + 0.5f);\n        float2 _5320 = float2(float(_5305 % _5145) * 10.0f, 1024.0f + (float(_5305 / _5145) * 11.0f));\n        float2 param_4 = _5320 + float2(9.5f, 10.5f);\n        float4 _5328 = fa_gi_fetch(param_4);\n        bool _5331 = _5328.y < 0.5f;\n        bool _5340;\n        if (!_5331)\n        {\n            _5340 = _5328.x > _5053.y;\n        }\n        else\n        {\n            _5340 = _5331;\n        }\n        if (_5340)\n        {\n            continue;\n        }\n        float3 _5352 = _5140 - (_5078 + (_5285 * _5071));\n        float _5355 = length(_5352);\n        float3 _5361 = _5352 / max(_5355, 9.9999997473787516355514526367188e-05f).xxx;\n        float _5371 = max(9.9999997473787516355514526367188e-05f, (dot(-_5361, n) + 1.0f) * 0.5f);\n        float w = _5272 * (_5371 * _5371);\n        float3 param_5 = _5361;\n        float2 param_6 = (_5320 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _5391 = fa_gi_fetch(param_6);\n        float _5398 = _5355 / max(_5048.z, 9.9999997473787516355514526367188e-05f);\n        float _5401 = _5391.x;\n        if (_5398 > _5401)\n        {\n            float _5414 = max(_5391.y - (_5401 * _5401), 0.0f);\n            float _5419 = _5398 - _5401;\n            float _5428 = _5414 / max(_5414 + (_5419 * _5419), 9.9999999600419720025001879548654e-13f);\n            w *= ((_5428 * _5428) * _5428);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _5320 + float2(0.5f, 10.5f);\n        float2 param_8 = _5320 + float2(1.5f, 10.5f);\n        float2 param_9 = _5320 + float2(2.5f, 10.5f);\n        float2 param_10 = _5320 + float2(3.5f, 10.5f);\n        float2 param_11 = _5320 + float2(4.5f, 10.5f);\n        float2 param_12 = _5320 + float2(5.5f, 10.5f);\n        float2 param_13 = _5320 + float2(6.5f, 10.5f);\n        float2 param_14 = _5320 + float2(7.5f, 10.5f);\n        float2 param_15 = _5320 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _5150)) + (fa_gi_fetch(param_9).xyz * _5154)) + (fa_gi_fetch(param_10).xyz * _5158)) + (fa_gi_fetch(param_11).xyz * _5165)) + (fa_gi_fetch(param_12).xyz * _5172)) + (fa_gi_fetch(param_13).xyz * _5181)) + (fa_gi_fetch(param_14).xyz * _5188)) + (fa_gi_fetch(param_15).xyz * _5201)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_5100 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _5556;\n    if (_443_fa_gi.z > 0.5f)\n    {\n        _5556 = _5053.x;\n    }\n    else\n    {\n        _5556 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_5048.w * _5556);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _5580 = normalize(_443_fa_camera_pos.xyz - fa_world_pos);\n    int _5585 = int(_443_fa_gi.x + 0.5f);\n    int _5590 = int(_443_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _5590) && (k < 8); k++)\n    {\n        int param = _5585 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _5580;\n        float3 _5615 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5620 = param_3 * left;\n        acc += (_5615 * _5620);\n        left -= _5620;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_443_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _5649 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5649;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_443_fa_gi_px.x > 0.5f)\n    {\n        float4 _5691 = float4(fa_world_pos, 1.0f);\n        float2 _5710 = float2(dot(_443_fa_ct_vpx, _5691), dot(_443_fa_ct_vpy, _5691)) / max(dot(_443_fa_ct_vpw, _5691), 9.9999997473787516355514526367188e-05f).xx;\n        float _5719;\n        if (_443_fa_ct_a.y > 0.5f)\n        {\n            _5719 = (_5710.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5719 = 0.5f - (_5710.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_5710.x * 0.5f) + 0.5f, _5719) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_443_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _443_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_443_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_443_fa_cl_info.x) + int(_443_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_443_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4292;\n    if (fa_lm.z > 0.5f)\n    {\n        _4292 = 0.0f;\n    }\n    else\n    {\n        _4292 = 1.0f - clamp(_443_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _4303 = _4292 < 1.0f;\n    bool _4309;\n    if (_4303)\n    {\n        int param = li;\n        _4309 = fa_light_baked(param);\n    }\n    else\n    {\n        _4309 = _4303;\n    }\n    return _4309 ? _4292 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _621 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _634 = (c - (ru * hx)) - p;\n        float3 _640 = ru * (2.0f * hx);\n        float _646 = max(dot(_640, _640), 9.9999999392252902907785028219223e-09f);\n        float _650 = dot(_634, _640);\n        float t = clamp((-_650) / _646, 0.0f, 1.0f);\n        if (_621)\n        {\n            float _665 = dot(r, _640);\n            float _671 = _646 - (_665 * _665);\n            if (abs(_671) > (9.9999997473787516355514526367188e-06f * _646))\n            {\n                t = clamp(((dot(r, _634) * _665) - _650) / _671, 0.0f, 1.0f);\n            }\n        }\n        return (p + _634) + (_640 * t);\n    }\n    float3 q = p;\n    float _703 = dot(r, axis);\n    bool _711;\n    if (_621)\n    {\n        _711 = abs(_703) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _711 = _621;\n    }\n    if (_711)\n    {\n        float _721 = dot(c - p, axis) / _703;\n        if (_721 > 0.0f)\n        {\n            q = p + (r * _721);\n        }\n    }\n    float3 _734 = q - c;\n    float2 xy = float2(dot(_734, ru), dot(_734, uu));\n    if (shape > 0.5f)\n    {\n        float _749 = length(xy);\n        if (_749 > hx)\n        {\n            xy *= (hx / _749);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _502_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _502_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _541 = dot(d, right);\n    float _545 = dot(d, up);\n    float _556;\n    if (((_541 * _541) + (_545 * _545)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _556 = atan2(_545, _541) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _556 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_556 - floor(_556)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _392 = abs(d);\n    float _394 = _392.x;\n    float _396 = _392.y;\n    bool _397 = _394 >= _396;\n    bool _405;\n    if (_397)\n    {\n        _405 = _394 >= _392.z;\n    }\n    else\n    {\n        _405 = _397;\n    }\n    int _406;\n    if (_405)\n    {\n        _406 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _420;\n        if (_396 >= _392.z)\n        {\n            _420 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _420 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _406 = _420;\n    }\n    return _406;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _787 = fa_light_base(param);\n    bool _791 = _443_fa_ambient.w > 4.5f;\n    int param_1 = _787;\n    float4 _795 = fa_light_texel(param_1);\n    int param_2 = _787 + 1;\n    float4 _800 = fa_light_texel(param_2);\n    float _803 = _800.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _815 = _791 && (_803 > 2.5f);\n    fa_light_is_area = _815;\n    bool _817 = _803 < 0.5f;\n    float3 l;\n    if (_817)\n    {\n        l = normalize(_795.xyz);\n        if (_791)\n        {\n            int param_3 = _787 + 6;\n            float4 _831 = fa_light_texel(param_3);\n            if (_831.z > 0.5f)\n            {\n                int param_4 = _787 + 4;\n                float4 _841 = fa_light_texel(param_4);\n                int param_5 = _787 + 5;\n                float4 _846 = fa_light_texel(param_5);\n                float2 param_6 = _831.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _841.xyz) * _841.w, (-dot(world_pos, _846.xyz)) * _846.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _876 = _795.xyz;\n        float3 _878 = _876 - world_pos;\n        float3 to_light = _878;\n        float _881 = length(_878);\n        float reach = _881;\n        bool front = true;\n        if (_815)\n        {\n            int param_8 = _787 + 7;\n            reach = max(_881 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _787 + 4;\n            float4 _905 = fa_light_texel(param_9);\n            int param_10 = _787 + 5;\n            float4 _910 = fa_light_texel(param_10);\n            int param_11 = _787 + 6;\n            float4 _915 = fa_light_texel(param_11);\n            float _916 = _915.w;\n            int param_12 = _787 + 2;\n            float3 _923 = normalize(fa_light_texel(param_12).xyz);\n            bool _925 = _916 > 1.5f;\n            bool _933;\n            if (!_925)\n            {\n                _933 = dot(_923, to_light) < 0.0f;\n            }\n            else\n            {\n                _933 = _925;\n            }\n            front = _933;\n            float3 r = 0.0f.xxx;\n            float3 _942 = _443_fa_camera_pos.xyz - world_pos;\n            bool _946 = dot(n, n) > 0.5f;\n            bool _954;\n            if (_946)\n            {\n                _954 = dot(_942, _942) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _954 = _946;\n            }\n            if (_954)\n            {\n                r = reflect(-normalize(_942), normalize(n));\n            }\n            float3 param_13 = _876;\n            float3 param_14 = _923;\n            float3 param_15 = _905.xyz;\n            float3 param_16 = _910.xyz;\n            float param_17 = _905.w;\n            float param_18 = _910.w;\n            float param_19 = _916;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _990 = length(to_light);\n        dist = _990;\n        l = to_light / max(_990, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1004 = reach / max(_795.w, 0.001000000047497451305389404296875f);\n        float _1010 = clamp(1.0f - (_1004 * _1004), 0.0f, 1.0f);\n        float _1012;\n        if (front)\n        {\n            _1012 = _1010 * _1010;\n        }\n        else\n        {\n            _1012 = 0.0f;\n        }\n        atten = _1012;\n        bool _1023 = _803 < 2.5f;\n        if ((_803 > 1.5f) && _1023)\n        {\n            int param_22 = _787 + 2;\n            float4 _1031 = fa_light_texel(param_22);\n            float _1041 = _1031.w;\n            int param_23 = _787 + 3;\n            float4 _1046 = fa_light_texel(param_23);\n            float _1047 = _1046.x;\n            float cos_inner = _1047;\n            if (_1047 > 1.5f)\n            {\n                cos_inner = lerp(_1041, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1041, cos_inner, dot(-l, normalize(_1031.xyz)));\n        }\n        if (_791 && (_803 < 1.5f))\n        {\n            int param_24 = _787 + 6;\n            float4 _1071 = fa_light_texel(param_24);\n            if (_1071.z > 0.5f)\n            {\n                float3 _1079 = -to_light;\n                int param_25 = _787 + 4;\n                int param_26 = _787 + 5;\n                float3 _1093 = fa_light_texel(param_25).xyz;\n                float3 _1097 = fa_light_texel(param_26).xyz;\n                float3 _1106 = float3(dot(_1079, _1093), dot(_1079, _1097), dot(_1079, cross(_1093, _1097)));\n                float3 param_27 = _1106;\n                int _1110 = fa_cube_face(param_27);\n                int param_28 = _1110;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1137 = float2(dot(_1106, cross(param_29, param_30)), dot(_1106, param_30)) / max(dot(_1106, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1141 = _1110 / 3;\n                float2 param_31 = _1071.xy + (float2(float(_1110 - (_1141 * 3)), float(_1141)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1137.x), 0.5f - (0.5f * _1137.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _787 + 7;\n            float4 _1171 = fa_light_texel(param_33);\n            if (_1171.z > 0.5f)\n            {\n                int param_34 = _787 + 2;\n                int param_35 = _787 + 4;\n                int param_36 = _787 + 5;\n                float2 param_37 = _1171.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_791 && _1023)\n            {\n                int param_42 = _787 + 6;\n                float4 _1218 = fa_light_texel(param_42);\n                int param_43 = _787 + 7;\n                float4 _1223 = fa_light_texel(param_43);\n                bool _1226 = _1218.z > 0.5f;\n                bool _1233;\n                if (!_1226)\n                {\n                    _1233 = _1223.z > 0.5f;\n                }\n                else\n                {\n                    _1233 = _1226;\n                }\n                if (_1233)\n                {\n                    int param_44 = _787 + 2;\n                    float4 _1240 = fa_light_texel(param_44);\n                    float3 _1244 = normalize(_1240.xyz);\n                    int param_45 = _787 + 4;\n                    float4 _1249 = fa_light_texel(param_45);\n                    int param_46 = _787 + 5;\n                    float4 _1254 = fa_light_texel(param_46);\n                    if (_1226)\n                    {\n                        float3 _1262 = -to_light;\n                        float _1269 = _1240.w;\n                        float _1285 = 0.5f / max(dot(_1262, _1244) * (sqrt(max(1.0f - (_1269 * _1269), 0.0f)) / max(_1269, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1218.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1262, _1249.xyz) * _1285), 0.5f - (dot(_1262, _1254.xyz) * _1285));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1223.z > 0.5f)\n                    {\n                        float2 param_49 = _1223.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1244;\n                        float3 param_52 = _1249.xyz;\n                        float3 param_53 = _1254.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _6468 = _800.xyz * atten;\n    if (_791)\n    {\n        _6468 *= fa_light_tint;\n    }\n    int _1353;\n    if (_817)\n    {\n        _1353 = 0;\n    }\n    else\n    {\n        _1353 = ((_803 > 1.5f) && (_803 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _6479 = { l, _6468, atten, 1.0f, dist, _1353 };\n    return _6479;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3327 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3330 = _3327.w > 0.5f;\n    bool _3340;\n    if (_3330)\n    {\n        _3340 = abs(d - _3327.x) <= tol;\n    }\n    else\n    {\n        _3340 = _3330;\n    }\n    if (_3340)\n    {\n        best = min(best, mod(floor(_3327.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2142 = fa_shadow_depth(param, param_1);\n    float _2146;\n    if (conv.x < 0.5f)\n    {\n        _2146 = _2142;\n    }\n    else\n    {\n        _2146 = (conv.y * conv.z) / (conv.z - (_2142 * (conv.z - conv.y)));\n    }\n    return _2146;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2192 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2198 = float2(cos(_2192), sin(_2192));\n    float2 dir = _2198;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2207;\n        if (k < 0.0f)\n        {\n            _2207 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2207 = k;\n        }\n        float _2226 = clamp((_2207 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2245 = sqrt((float(i) + 0.5f) * 0.0625f) * _2226;\n            float2 param_3 = uv + (dir * (_2095_fa_shadow_bias.zw * _2245));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2259 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2259 < (zr - (_2245 * plane)))\n            {\n                sum += _2259;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2287 = sum / cnt;\n        float _2297;\n        if (k < 0.0f)\n        {\n            _2297 = (-k) / max(_2287, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2297 = k;\n        }\n        radius = clamp(((max(zr - _2287, 0.0f) * unit) * _2297) / texel_m, 1.5f, 16.0f);\n        dir = _2198;\n    }\n    float lit = 0.0f;\n    int _2323 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2323; i_1++)\n    {\n        float _2342 = sqrt((float(i_1) + 0.5f) / float(_2323)) * radius;\n        float2 param_7 = uv + (dir * (_2095_fa_shadow_bias.zw * _2342));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2342 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2323);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2547 = _443_fa_pbr.z < 0.5f;\n    bool _2554;\n    if (!_2547)\n    {\n        _2554 = _2095_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2554 = _2547;\n    }\n    if (_2554)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2567 = fa_light_texel(param);\n    float _2568 = _2567.x;\n    if (_2568 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2577 = int(_2568 + 0.5f);\n    int param_1 = _2577;\n    float4 _2581 = fa_light_texel(param_1);\n    int param_2 = _2577 + 1;\n    float4 _2586 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2589 = _2581.y;\n    if (_2589 > 0.0f)\n    {\n        float _2606 = 1.0f - smoothstep(0.75f * _2589, _2589, length(world - _2095_fa_shadow_eye.xyz));\n        fade = _2606;\n        if (_2606 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2581.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2630 = (_2577 + 2) + (face * 6);\n    int param_4 = _2630;\n    int param_5 = _2630 + 1;\n    int param_6 = _2630 + 3;\n    float4 _2644 = fa_light_texel(param_6);\n    int param_7 = _2630 + 4;\n    float4 _2649 = fa_light_texel(param_7);\n    int param_8 = _2630 + 5;\n    float4 _2654 = fa_light_texel(param_8);\n    float _2666 = _2654.x * max(dot(_2644, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2671 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2694 = clamp(dot(n, _2644.xyz), -1.0f, 1.0f);\n    float _2713 = min(sqrt(1.0f - (_2694 * _2694)) / max(abs(dot(n, world - lpos)) / max(dot(_2644, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2716 = _2586.y;\n    float _2718;\n    if (_2716 > 0.0f)\n    {\n        _2718 = _2716;\n    }\n    else\n    {\n        _2718 = 1.5f * _2666;\n    }\n    float4 _2738 = float4(world + (n * (_2718 * sqrt(1.0f - (_2671 * _2671)))), 1.0f);\n    float _2742 = dot(_2644, _2738);\n    float _2745 = _2654.y;\n    if (_2742 < _2745)\n    {\n        return 1.0f;\n    }\n    float2 _2760 = float2(dot(fa_light_texel(param_4), _2738), dot(fa_light_texel(param_5), _2738)) / _2742.xx;\n    float _2762 = _2760.x;\n    bool _2765 = _2762 < _2649.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > _2649.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2760.y < _2649.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2760.y > _2649.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    if (_2792)\n    {\n        return 1.0f;\n    }\n    float _2798 = _2586.x;\n    float _2800;\n    if (_2798 > 0.0f)\n    {\n        _2800 = _2798;\n    }\n    else\n    {\n        _2800 = 1.5f * _2666;\n    }\n    float2 param_9 = _2760;\n    float4 param_10 = _2649;\n    float param_11 = _2742 - (_2800 * (1.0f + (0.5f * _2713)));\n    float param_12 = _2666;\n    float param_13 = 1.0f;\n    float param_14 = _2654.z * 0.25f;\n    float param_15 = (_2666 * min(_2713, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2745, _2654.z);\n    int param_17 = int(_2581.z + 0.5f);\n    float param_18 = _2581.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3360 = _443_fa_ct_b.w > 0.5f;\n    bool _3366;\n    if (_3360)\n    {\n        _3366 = _443_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3366 = _3360;\n    }\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = _2095_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    if (_3372)\n    {\n        int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3384 = fa_light_texel(param);\n        float _3385 = _3384.z;\n        if (_3385 > 0.5f)\n        {\n            traced = true;\n            float _3398 = dot(_443_fa_ct_fwd.xyz, world) + _443_fa_ct_fwd.w;\n            float _3404 = ((0.00200000009499490261077880859375f * _3398) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3410 = float4(world, 1.0f);\n            float _3415 = dot(_443_fa_ct_vpw, _3410);\n            if (_3415 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3432 = float2(dot(_443_fa_ct_vpx, _3410), dot(_443_fa_ct_vpy, _3410)) / _3415.xx;\n                float _3437 = (_3432.x * 0.5f) + 0.5f;\n                float _3441;\n                if (_443_fa_ct_a.y > 0.5f)\n                {\n                    _3441 = (_3432.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3441 = 0.5f - (_3432.y * 0.5f);\n                }\n                bool _3457 = _3437 >= 0.0f;\n                bool _3463;\n                if (_3457)\n                {\n                    _3463 = _3437 < 1.0f;\n                }\n                else\n                {\n                    _3463 = _3457;\n                }\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3441 >= 0.0f;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3441 < 1.0f;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                if (_3475)\n                {\n                    int2 _3482 = int2(_443_fa_ct_a.zw);\n                    int2 _3493 = clamp(int2(float2(_3437, _3441) * _443_fa_ct_a.zw), int2(0, 0), _3482 - int2(1, 1));\n                    float _3497;\n                    if (_3385 < 1.5f)\n                    {\n                        _3497 = 1.0f;\n                    }\n                    else\n                    {\n                        _3497 = (_3385 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3512 = fa_screen_tex.Load(int3(_3493, 0));\n                    bool _3515 = _3512.w > 0.5f;\n                    bool _3525;\n                    if (_3515)\n                    {\n                        _3525 = abs(_3398 - _3512.x) <= _3404;\n                    }\n                    else\n                    {\n                        _3525 = _3515;\n                    }\n                    if (_3525)\n                    {\n                        best = mod(floor(_3512.z / _3497), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3493 + int2(-1, -1);\n                        int2 param_2 = _3482;\n                        float param_3 = _3398;\n                        float param_4 = _3404;\n                        float param_5 = _3497;\n                        float param_6 = best;\n                        float _3551 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3551;\n                        int2 param_7 = _3493 + int2(0, -1);\n                        int2 param_8 = _3482;\n                        float param_9 = _3398;\n                        float param_10 = _3404;\n                        float param_11 = _3497;\n                        float param_12 = _3551;\n                        float _3566 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3566;\n                        int2 param_13 = _3493 + int2(1, -1);\n                        int2 param_14 = _3482;\n                        float param_15 = _3398;\n                        float param_16 = _3404;\n                        float param_17 = _3497;\n                        float param_18 = _3566;\n                        float _3581 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3581;\n                        int2 param_19 = _3493 + int2(-1, 0);\n                        int2 param_20 = _3482;\n                        float param_21 = _3398;\n                        float param_22 = _3404;\n                        float param_23 = _3497;\n                        float param_24 = _3581;\n                        float _3596 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3596;\n                        int2 param_25 = _3493 + int2(1, 0);\n                        int2 param_26 = _3482;\n                        float param_27 = _3398;\n                        float param_28 = _3404;\n                        float param_29 = _3497;\n                        float param_30 = _3596;\n                        float _3611 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3611;\n                        int2 param_31 = _3493 + int2(-1, 1);\n                        int2 param_32 = _3482;\n                        float param_33 = _3398;\n                        float param_34 = _3404;\n                        float param_35 = _3497;\n                        float param_36 = _3611;\n                        float _3626 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3626;\n                        int2 param_37 = _3493 + int2(0, 1);\n                        int2 param_38 = _3482;\n                        float param_39 = _3398;\n                        float param_40 = _3404;\n                        float param_41 = _3497;\n                        float param_42 = _3626;\n                        float _3641 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3641;\n                        int2 param_43 = _3493 + int2(1, 1);\n                        int2 param_44 = _3482;\n                        float param_45 = _3398;\n                        float param_46 = _3404;\n                        float param_47 = _3497;\n                        float param_48 = _3641;\n                        float _3656 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3656;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3659 = !traced;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = _443_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    if (_3666)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2085;\n    if (i == 0)\n    {\n        _2085 = _2095_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2101;\n        if (i == 1)\n        {\n            _2101 = _2095_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2109;\n            if (i == 2)\n            {\n                _2109 = _2095_fa_shadow_split.z;\n            }\n            else\n            {\n                _2109 = _2095_fa_shadow_split.w;\n            }\n            _2101 = _2109;\n        }\n        _2085 = _2101;\n    }\n    return _2085;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2388 = max(_2095_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2393 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2399 = sqrt(1.0f - (_2393 * _2393));\n    float _2407 = min(_2399 / max(_2393, 0.20000000298023223876953125f), 4.0f);\n    float _2412;\n    if (_2095_fa_shadow_bias.y > 0.0f)\n    {\n        _2412 = _2095_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2412 = 1.5f * _2095_fa_shadow_info[ci].x;\n    }\n    float4 _2437 = mul(float4(world + (n * (_2412 * _2399)), 1.0f), _2095_fa_shadow_mat[ci]);\n    float _2444 = _2437.x;\n    bool _2447 = _2444 < _2095_fa_shadow_rect[ci].x;\n    bool _2456;\n    if (!_2447)\n    {\n        _2456 = _2444 > _2095_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2456 = _2447;\n    }\n    bool _2465;\n    if (!_2456)\n    {\n        _2465 = _2437.y < _2095_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2465 = _2456;\n    }\n    bool _2474;\n    if (!_2465)\n    {\n        _2474 = _2437.y > _2095_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2474 = _2465;\n    }\n    bool _2481;\n    if (!_2474)\n    {\n        _2481 = _2437.z > 1.0f;\n    }\n    else\n    {\n        _2481 = _2474;\n    }\n    if (_2481)\n    {\n        return -1.0f;\n    }\n    float _2489;\n    if (_2095_fa_shadow_bias.x > 0.0f)\n    {\n        _2489 = _2095_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2489 = 1.5f * _2095_fa_shadow_info[ci].x;\n    }\n    float2 param = _2437.xy;\n    float4 param_1 = _2095_fa_shadow_rect[ci];\n    float param_2 = _2437.z - ((_2489 * (1.0f + (0.5f * _2407))) / _2388);\n    float param_3 = _2095_fa_shadow_info[ci].x;\n    float param_4 = _2388;\n    float param_5 = _2388 * 0.25f;\n    float param_6 = ((_2095_fa_shadow_info[ci].x * min(_2407, 3.0f)) * 0.5f) / _2388;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2095_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2095_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_443_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2867 = int(_2095_fa_shadow_cfg.x + 0.5f);\n    if (_2867 < 1)\n    {\n        return 1.0f;\n    }\n    float _2882 = dot(world - _2095_fa_shadow_eye.xyz, _2095_fa_shadow_fwd.xyz);\n    int param = _2867 - 1;\n    if (_2882 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2894 = _2867 > 1;\n    bool _2901;\n    if (_2894)\n    {\n        _2901 = _2882 > _2095_fa_shadow_split.x;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    if (_2901)\n    {\n        ci = 1;\n    }\n    bool _2905 = _2867 > 2;\n    bool _2912;\n    if (_2905)\n    {\n        _2912 = _2882 > _2095_fa_shadow_split.y;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        ci = 2;\n    }\n    bool _2916 = _2867 > 3;\n    bool _2923;\n    if (_2916)\n    {\n        _2923 = _2882 > _2095_fa_shadow_split.z;\n    }\n    else\n    {\n        _2923 = _2916;\n    }\n    if (_2923)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2934 = min(_2867, 4);\n    float _2975;\n    for (int c = ci; c < _2934; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2954 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _2954;\n            break;\n        }\n        if (_2954 < 0.0f)\n        {\n            continue;\n        }\n        s = _2954;\n        ci = c;\n        if (_2095_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2975 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2975 = _2095_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _2994 = _2095_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _2975, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2882 - (fa_shadow_split_at(param_7) - _2994)) / _2994, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3026;\n        if ((ci + 1) < _2867)\n        {\n            _3026 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3026 = 1.0f;\n        }\n        s = lerp(s, _3026, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3134 = _443_fa_ct_b.y > 0.5f;\n    bool _3140;\n    if (_3134)\n    {\n        _3140 = _443_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3140 = _3134;\n    }\n    if (_3140)\n    {\n        float _3154 = dot(_443_fa_ct_fwd.xyz, fa_world_pos) + _443_fa_ct_fwd.w;\n        float4 _3162 = float4(fa_world_pos, 1.0f);\n        float _3168 = dot(_443_fa_ct_vpw, _3162);\n        if (_3168 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3187 = float2(dot(_443_fa_ct_vpx, _3162), dot(_443_fa_ct_vpy, _3162)) / _3168.xx;\n            float _3192 = (_3187.x * 0.5f) + 0.5f;\n            float _3196;\n            if (_443_fa_ct_a.y > 0.5f)\n            {\n                _3196 = (_3187.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3196 = 0.5f - (_3187.y * 0.5f);\n            }\n            bool _3212 = _3192 >= 0.0f;\n            bool _3218;\n            if (_3212)\n            {\n                _3218 = _3192 < 1.0f;\n            }\n            else\n            {\n                _3218 = _3212;\n            }\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3196 >= 0.0f;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3196 < 1.0f;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            if (_3230)\n            {\n                float4 _3255 = fa_screen_tex.Load(int3(clamp(int2(float2(_3192, _3196) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3258 = _3255.w > 0.5f;\n                bool _3274;\n                if (_3258)\n                {\n                    _3274 = abs(_3154 - _3255.x) <= (((0.00200000009499490261077880859375f * _3154) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3274 = _3258;\n                }\n                if (_3274)\n                {\n                    rt_hit = true;\n                    rt_vis = _3255.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3281 = !rt_hit;\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = _443_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    if (_3288)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3304;\n        if (_443_fa_ct_b.z > 0.5f)\n        {\n            _3304 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3304 = rt_vis;\n        }\n        return _3304;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _4034 = _443_fa_ct_a.x < 0.5f;\n    bool _4041;\n    if (!_4034)\n    {\n        _4041 = _2095_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4041 = _4034;\n    }\n    if (_4041)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4054 = fa_light_texel(param);\n    float _4055 = _4054.y;\n    float len = _4055;\n    if (_4055 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4067 = length(world - _443_fa_camera_pos.xyz);\n    float _4076 = 1.0f - smoothstep(0.5f * _443_fa_ct_b.x, _443_fa_ct_b.x, _4067);\n    if (_4076 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4082 = len;\n    float _4085 = min(_4082, 0.89999997615814208984375f * dist);\n    len = _4085;\n    float _4091 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _4067);\n    float _4096 = _4091 + (0.5f * _4085);\n    float3 _4102 = world + (gn * _4091);\n    float _4104 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _4166;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4120 = (float(k) + _4104) * 0.083333335816860198974609375f;\n        float3 _4128 = _4102 + (l * (_4120 * len));\n        float4 _4134 = float4(_4128, 1.0f);\n        float _4139 = dot(_443_fa_ct_vpw, _4134);\n        if (_4139 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _4157 = float2(dot(_443_fa_ct_vpx, _4134), dot(_443_fa_ct_vpy, _4134)) / _4139.xx;\n        float _4161 = _4157.x * 0.5f;\n        float _4162 = _4161 + 0.5f;\n        if (_443_fa_ct_a.y > 0.5f)\n        {\n            _4166 = (_4157.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _4166 = 0.5f - (_4157.y * 0.5f);\n        }\n        bool _4182 = _4162 < 0.0f;\n        bool _4189;\n        if (!_4182)\n        {\n            _4189 = _4162 >= 1.0f;\n        }\n        else\n        {\n            _4189 = _4182;\n        }\n        bool _4196;\n        if (!_4189)\n        {\n            _4196 = _4166 < 0.0f;\n        }\n        else\n        {\n            _4196 = _4189;\n        }\n        bool _4203;\n        if (!_4196)\n        {\n            _4203 = _4166 >= 1.0f;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        if (_4203)\n        {\n            break;\n        }\n        float4 _4227 = fa_screen_tex.Load(int3(clamp(int2(float2(_4162, _4166) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_4227.w < 0.5f)\n        {\n            continue;\n        }\n        float _4245 = (dot(_443_fa_ct_fwd.xyz, _4128) + _443_fa_ct_fwd.w) - _4227.x;\n        if ((_4245 > _4091) && (_4245 < _4096))\n        {\n            occ = max(occ, (1.0f - (_4120 * _4120)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_4162, 0.5f - _4161), min(_4166, 1.0f - _4166))));\n        }\n    }\n    return 1.0f - (occ * _4076);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _4377 = fa_baked_keep(param);\n    if (_4377 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _6492 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _6492;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _4403 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _6494 = _4403.color;\n    float _6495 = _4403.attenuation;\n    float _6496 = _4403.shadow;\n    bool _4406 = _4403.type == 0;\n    if (_4406 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _4403.direction;\n        float _4417 = fa_shadow_factor(param_5, param_6);\n        _6496 = _4417;\n        _6494 *= _4417;\n    }\n    else\n    {\n        bool _4428 = _4403.type != 0;\n        bool _4434;\n        if (_4428)\n        {\n            _4434 = _6495 > 0.0f;\n        }\n        else\n        {\n            _4434 = _4428;\n        }\n        if (_4434)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _4403.direction;\n            float _4453 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6496 = _4453;\n            _6494 *= _4453;\n        }\n    }\n    bool _4463 = _443_fa_ct_a.x > 0.5f;\n    bool _4469;\n    if (_4463)\n    {\n        _4469 = _6495 > 0.0f;\n    }\n    else\n    {\n        _4469 = _4463;\n    }\n    if (_4469)\n    {\n        float _4476;\n        if (_4406)\n        {\n            _4476 = 1000000000.0f;\n        }\n        else\n        {\n            _4476 = _4403._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _4403.direction;\n        float param_18 = _4476;\n        float _4494 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6496 *= _4494;\n        _6494 *= _4494;\n    }\n    float _4507 = _6495;\n    float _4508 = _4507 * _4377;\n    _6495 = _4508;\n    float3 _4512 = _6494;\n    float3 _4513 = _4512 * _4377;\n    _6494 = _4513;\n    LightSample _6511 = { _4403.direction, _4513, _4508, _6496, _4403._distance, _4403.type };\n    return _6511;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4527;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _4527 = 1.0f;\n    }\n    else\n    {\n        _4527 = _4533_dark;\n    }\n    return (s.albedo * l.color) * _4527;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2095_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3054 = int(_2095_fa_shadow_cfg.x + 0.5f);\n    float _3064 = dot(world - _2095_fa_shadow_eye.xyz, _2095_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3069 = _3054 > 0;\n    bool _3078;\n    if (_3069)\n    {\n        int param = _3054 - 1;\n        _3078 = _3064 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3078 = _3069;\n    }\n    if (_3078)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3084 = _3054 > 1;\n        bool _3091;\n        if (_3084)\n        {\n            _3091 = _3064 > _2095_fa_shadow_split.x;\n        }\n        else\n        {\n            _3091 = _3084;\n        }\n        if (_3091)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3097 = _3054 > 2;\n        bool _3104;\n        if (_3097)\n        {\n            _3104 = _3064 > _2095_fa_shadow_split.y;\n        }\n        else\n        {\n            _3104 = _3097;\n        }\n        if (_3104)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3110 = _3054 > 3;\n        bool _3117;\n        if (_3110)\n        {\n            _3117 = _3064 > _2095_fa_shadow_split.z;\n        }\n        else\n        {\n            _3117 = _3110;\n        }\n        if (_3117)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _4614 = int2(frag) & int2(3, 3);\n    int _4617 = _4614.x;\n    int _4620 = _4614.y;\n    int _4621 = _4620 & 1;\n    int _4634 = _4620 >> 1;\n    return (float((4 * ((2 * ((_4617 & 1) ^ _4621)) + _4621)) + ((2 * ((_4617 >> 1) ^ _4634)) + _4634)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _4657 = _443_fa_retro.z > 0.5f;\n    if (_4657)\n    {\n        float3 param = c;\n        float3 _4662 = fa_linear_to_srgb(param);\n        c = _4662;\n    }\n    float _4667 = exp2(_443_fa_retro.x) - 1.0f;\n    float _4672;\n    if (_443_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _4672 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4672 = 0.5f;\n    }\n    c = floor((c * _4667) + _4672.xxx) / _4667.xxx;\n    if (_4657)\n    {\n        float3 param_2 = c;\n        float3 _4698 = fa_srgb_to_linear(param_2);\n        c = _4698;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _6285 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6285 = -_6285;\n    }\n    float2 param = fa_uv;\n    float2 _5824 = fa_retro_uv(param);\n    float3 _5834 = normalize(_443_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _6298 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n    SurfaceInput param_2 = _6298;\n    Surface _5842 = fa_standard_surface(param_2);\n    float3 _6316 = _5842.albedo;\n    float _6317 = _5842.alpha;\n    float3 _6318 = _5842.normal;\n    float _6319 = _5842.metallic;\n    float _6320 = _5842.roughness;\n    float _6321 = _5842.occlusion;\n    float3 _6322 = _5842.emission;\n    float _6323 = _5842.clearcoat;\n    float _6324 = _5842.clearcoat_roughness;\n    float3 _6325 = _5842.sheen_color;\n    float _6326 = _5842.sheen_roughness;\n    float _6327 = _5842.anisotropy;\n    float _6328 = _5842.anisotropy_rotation;\n    float _6329 = _5842.specular;\n    float _6330 = _5842.ior;\n    float3 _6331 = _5842.specular_color;\n    float _6332 = _5842.transmission;\n    float _6333 = _5842.thickness;\n    float3 _6334 = _5842.attenuation_color;\n    float _6335 = _5842.attenuation_distance;\n    float _6336 = _5842.hair;\n    float _6337 = _5842.hair_shift;\n    float _6338 = _5842.hair_secondary_shift;\n    float3 _6339 = _5842.hair_secondary_color;\n    float _6340 = _5842.hair_wrap;\n    float2 _6341 = _5842.hair_flow;\n    SurfaceInput _6306 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n    SurfaceInput param_3 = _6306;\n    Surface param_4 = _5842;\n    surface(param_3, param_4);\n    _6316 = param_4.albedo;\n    _6317 = param_4.alpha;\n    _6318 = param_4.normal;\n    _6319 = param_4.metallic;\n    _6320 = param_4.roughness;\n    _6321 = param_4.occlusion;\n    _6322 = param_4.emission;\n    _6323 = param_4.clearcoat;\n    _6324 = param_4.clearcoat_roughness;\n    _6325 = param_4.sheen_color;\n    _6326 = param_4.sheen_roughness;\n    _6327 = param_4.anisotropy;\n    _6328 = param_4.anisotropy_rotation;\n    _6329 = param_4.specular;\n    _6330 = param_4.ior;\n    _6331 = param_4.specular_color;\n    _6332 = param_4.transmission;\n    _6333 = param_4.thickness;\n    _6334 = param_4.attenuation_color;\n    _6335 = param_4.attenuation_distance;\n    _6336 = param_4.hair;\n    _6337 = param_4.hair_shift;\n    _6338 = param_4.hair_secondary_shift;\n    _6339 = param_4.hair_secondary_color;\n    _6340 = param_4.hair_wrap;\n    _6341 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _6285;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6316 = param_7;\n    _6318 = param_8;\n    float3 result;\n    if (_443_fa_emissive.w > 0.5f)\n    {\n        result = _6316;\n    }\n    else\n    {\n        float3 _5881 = _6318;\n        float3 _5882 = normalize(_5881);\n        _6318 = _5882;\n        float3 param_9 = _5882;\n        float3 lit = (fa_indirect_diffuse(param_9) * _6316) * _6321;\n        int _5901 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5901; ln++)\n        {\n            int param_10 = ln;\n            int _5914 = fa_cl_light(param_10);\n            int param_11 = _5914;\n            if (fa_baked_keep(param_11) <= 0.0f)\n            {\n                continue;\n            }\n            int param_12 = _5914;\n            float3 param_13 = fa_world_pos;\n            float3 param_14 = _6285;\n            LightSample _5930 = fa_light_shadowed(param_12, param_13, param_14);\n            SurfaceInput _6314 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n            SurfaceInput param_15 = _6314;\n            Surface _6447 = { _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334, _6335, _6336, _6337, _6338, _6339, _6340, _6341 };\n            Surface param_16 = _6447;\n            LightSample param_17 = _5930;\n            lit += light(param_15, param_16, param_17);\n        }\n        result = lit;\n    }\n    float3 _5945 = result;\n    float3 _5946 = _5945 + _6322;\n    result = _5946;\n    float3 param_18 = _5946;\n    float3 param_19 = fa_world_pos;\n    result = fa_shadow_debug(param_18, param_19);\n    bool _5955 = _443_fa_fog.w > 0.0f;\n    bool _5962;\n    if (!_5955)\n    {\n        _5962 = _443_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _5962 = _5955;\n    }\n    if (_5962)\n    {\n        float3 _5971 = fa_world_pos - _443_fa_camera_pos.xyz;\n        float _5977 = dot(_5971, _443_fa_fog_c.xyz);\n        bool _5981 = _443_fa_fog_c.w > 0.5f;\n        float _5982;\n        if (_5981)\n        {\n            _5982 = _5977;\n        }\n        else\n        {\n            _5982 = length(_5971);\n        }\n        float _5994 = _5982 - _443_fa_fog_b.x;\n        if (_5994 > 0.0f)\n        {\n            float _6003 = _443_fa_fog.w * _5994;\n            float tau = _6003 * _6003;\n            if (_443_fa_fog_b.y > 0.0f)\n            {\n                float _6019;\n                if (_5981)\n                {\n                    _6019 = fa_world_pos.y - (_443_fa_fog_c.y * _5977);\n                }\n                else\n                {\n                    _6019 = _443_fa_camera_pos.y;\n                }\n                float _6040 = lerp(_6019, fa_world_pos.y, clamp(_443_fa_fog_b.x / _5982, 0.0f, 1.0f));\n                float _6044 = fa_world_pos.y - _6040;\n                float _6049 = _6040 - _443_fa_fog_b.z;\n                float _6054 = fa_world_pos.y - _443_fa_fog_b.z;\n                bool _6057 = _6049 <= 0.0f;\n                bool _6058 = !_6057;\n                bool _6064;\n                if (_6058)\n                {\n                    _6064 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6064 = _6057;\n                }\n                float _6065;\n                if (_6064)\n                {\n                    _6065 = _443_fa_fog_b.y;\n                }\n                else\n                {\n                    _6065 = _443_fa_fog_b.y * exp(-min(_443_fa_fog_b.w * _6049, 80.0f));\n                }\n                bool _6092;\n                if (_6058)\n                {\n                    _6092 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6092 = _6057;\n                }\n                float _6093;\n                if (_6092)\n                {\n                    _6093 = _443_fa_fog_b.y * _6049;\n                }\n                else\n                {\n                    _6093 = (_443_fa_fog_b.y * (1.0f - exp(-min(_443_fa_fog_b.w * _6049, 80.0f)))) / _443_fa_fog_b.w;\n                }\n                bool _6118 = _6054 <= 0.0f;\n                bool _6125;\n                if (!_6118)\n                {\n                    _6125 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6125 = _6118;\n                }\n                float _6126;\n                if (_6125)\n                {\n                    _6126 = _443_fa_fog_b.y * _6054;\n                }\n                else\n                {\n                    _6126 = (_443_fa_fog_b.y * (1.0f - exp(-min(_443_fa_fog_b.w * _6054, 80.0f)))) / _443_fa_fog_b.w;\n                }\n                float _6153;\n                if (abs(_6044) < 0.001000000047497451305389404296875f)\n                {\n                    _6153 = _6065;\n                }\n                else\n                {\n                    _6153 = (_6126 - _6093) / _6044;\n                }\n                tau += (_5994 * max(_6153, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_443_fa_retro.w > 0.5f)\n            {\n                f = clamp((_5982 - _443_fa_retro_b.x) / max(_443_fa_retro_b.y - _443_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _443_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_443_fa_retro.x > 0.0f)\n    {\n        float3 param_20 = result;\n        float3 _6223 = fa_retro_depth(param_20);\n        result = _6223;\n    }\n    fa_frag_color = float4(result, _6317);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_73",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_281",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_443",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2095",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_4533",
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
      }
    },
    "mesh_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _59_fa_view_proj : packoffset(c0);\n    row_major float4x4 _59_fa_light_vp : packoffset(c4);\n    float4 _59_fa_uv_scale : packoffset(c8);\n    float4 _59_fa_time : packoffset(c9);\n    float4 _59_fa_lm_so : packoffset(c10);\n    float4 _59_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _252_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights)\n{\n    int _255 = int(_252_fa_skin_info.x);\n    if (_255 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _290 = _255 + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _290;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _290 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _290 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _164 = (dot(model[0].xyz, _160) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _503 = { mul(float4(position, 1.0f), model).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _164, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _164), texcoord0 * _59_fa_uv_scale.xy, color, position };\n    return _503;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _67 = _59_fa_retro.x > 0.0f;\n    bool _75;\n    if (_67)\n    {\n        _75 = p.w > 0.0f;\n    }\n    else\n    {\n        _75 = _67;\n    }\n    if (_75)\n    {\n        float2 _89 = float2(_59_fa_retro.x * _59_fa_retro.y, _59_fa_retro.x) * 0.5f;\n        float4 _90 = p;\n        float _93 = p.w;\n        float _104 = p.w;\n        float2 _105 = (floor(((_90.xy / _93.xx) * _89) + 0.5f.xx) / _89) * _104;\n        p.x = _105.x;\n        p.y = _105.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _117;\n    if (_59_fa_retro.z > 0.5f)\n    {\n        _117 = uv * p.w;\n    }\n    else\n    {\n        _117 = uv;\n    }\n    return _117;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _384 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _510 = _384.world_pos;\n    fa_world_pos = _510;\n    fa_world_normal = _384.world_normal;\n    fa_world_tangent = _384.world_tangent;\n    fa_vertex_color = _384.color;\n    float4 param_6 = mul(float4(_510, 1.0f), _59_fa_view_proj);\n    float4 _413 = fa_retro_snap(param_6);\n    float2 param_7 = _384.uv;\n    float4 param_8 = _413;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _413;\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    float4x4 param_2 = mul(fa_skin_matrix(param, param_1), float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3));\n    float3 param_3 = fa_position;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    float2 param_6 = fa_texcoord0;\n    float4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _443_fa_camera_pos : packoffset(c0);\n    float4 _443_fa_ambient : packoffset(c1);\n    float4 _443_fa_base_color : packoffset(c2);\n    float4 _443_fa_emissive : packoffset(c3);\n    float4 _443_fa_model_emissive : packoffset(c4);\n    float4 _443_fa_pbr : packoffset(c5);\n    float4 _443_fa_maps : packoffset(c6);\n    float4 _443_fa_fog : packoffset(c7);\n    float4 _443_fa_fog_b : packoffset(c8);\n    float4 _443_fa_fog_c : packoffset(c9);\n    float4 _443_fa_counts : packoffset(c10);\n    float4 _443_fa_env_sky : packoffset(c11);\n    float4 _443_fa_env_horizon : packoffset(c12);\n    float4 _443_fa_time : packoffset(c13);\n    float4 _443_fa_cl_vpx : packoffset(c14);\n    float4 _443_fa_cl_vpy : packoffset(c15);\n    float4 _443_fa_cl_vpw : packoffset(c16);\n    float4 _443_fa_cl_fwd : packoffset(c17);\n    float4 _443_fa_cl_grid : packoffset(c18);\n    float4 _443_fa_cl_info : packoffset(c19);\n    float4 _443_fa_layers_a : packoffset(c20);\n    float4 _443_fa_layers_b : packoffset(c21);\n    float4 _443_fa_layers_c : packoffset(c22);\n    float4 _443_fa_layers_d : packoffset(c23);\n    float4 _443_fa_ct_a : packoffset(c24);\n    float4 _443_fa_ct_b : packoffset(c25);\n    float4 _443_fa_ct_vpx : packoffset(c26);\n    float4 _443_fa_ct_vpy : packoffset(c27);\n    float4 _443_fa_ct_vpw : packoffset(c28);\n    float4 _443_fa_ct_fwd : packoffset(c29);\n    float4 _443_fa_tr_a : packoffset(c30);\n    float4 _443_fa_tr_b : packoffset(c31);\n    float4 _443_fa_probe_sh[9] : packoffset(c32);\n    float4 _443_fa_atlas : packoffset(c41);\n    float4 _443_fa_rpa_tile : packoffset(c42);\n    float4 _443_fa_rpa_pos : packoffset(c43);\n    float4 _443_fa_rpa_bx : packoffset(c44);\n    float4 _443_fa_rpa_by : packoffset(c45);\n    float4 _443_fa_rpa_bz : packoffset(c46);\n    float4 _443_fa_rpb_tile : packoffset(c47);\n    float4 _443_fa_rpb_pos : packoffset(c48);\n    float4 _443_fa_rpb_bx : packoffset(c49);\n    float4 _443_fa_rpb_by : packoffset(c50);\n    float4 _443_fa_rpb_bz : packoffset(c51);\n    float4 _443_fa_gi : packoffset(c52);\n    float4 _443_fa_gi_px : packoffset(c53);\n    float4 _443_fa_retro : packoffset(c54);\n    float4 _443_fa_retro_b : packoffset(c55);\n    float4 _443_fa_layers_e : packoffset(c56);\n    float4 _443_fa_layers_f : packoffset(c57);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2095_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2095_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2095_fa_shadow_info[4] : packoffset(c20);\n    float4 _2095_fa_shadow_split : packoffset(c24);\n    float4 _2095_fa_shadow_cfg : packoffset(c25);\n    float4 _2095_fa_shadow_bias : packoffset(c26);\n    float4 _2095_fa_shadow_eye : packoffset(c27);\n    float4 _2095_fa_shadow_fwd : packoffset(c28);\n    float4 _2095_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _4533_dark : packoffset(c0);\n    float _4533_fa_pad0 : packoffset(c0.y);\n    float _4533_fa_pad1 : packoffset(c0.z);\n    float _4533_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _4598;\n    if (_443_fa_retro_b.z > 0.5f)\n    {\n        _4598 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4598 = uv;\n    }\n    return _4598;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1371 = _443_fa_cl_info.x < 0.0f;\n    bool _1378;\n    if (!_1371)\n    {\n        _1378 = _443_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1378 = _1371;\n    }\n    bool _1386;\n    if (!_1378)\n    {\n        _1386 = _443_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1393;\n    if (!_1386)\n    {\n        _1393 = _443_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1393 = _1386;\n    }\n    bool _1400;\n    if (!_1393)\n    {\n        _1400 = _443_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1400 = _1393;\n    }\n    if (_1400)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1410 = float4(world_pos, 1.0f);\n    float _1416 = dot(_443_fa_cl_vpw, _1410);\n    if (!(_1416 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1438 = float2(dot(_443_fa_cl_vpx, _1410), dot(_443_fa_cl_vpy, _1410)) / _1416.xx;\n    int _1442 = int(_443_fa_cl_grid.x);\n    int _1446 = int(_443_fa_cl_grid.y);\n    int param = (int(_443_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_443_fa_cl_fwd.xyz, world_pos) + _443_fa_cl_fwd.w, _443_fa_cl_grid.w) / _443_fa_cl_grid.w) * _443_fa_cl_grid.z)), 0, int(_443_fa_cl_info.y) - 1) * _1446) + clamp(int(floor(((_1438.y * 0.5f) + 0.5f) * _443_fa_cl_grid.y)), 0, _1446 - 1)) * _1442)) + clamp(int(floor(((_1438.x * 0.5f) + 0.5f) * _443_fa_cl_grid.x)), 0, _1442 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1522 = fa_cluster_texel(param);\n    return int2(int(_1522.x), int(_1522.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _4322 = dot(_443_fa_ct_fwd.xyz, world_pos) + _443_fa_ct_fwd.w;\n    float _4325 = fwidth(_4322);\n    bool _4328 = _443_fa_ct_b.y > 0.5f;\n    bool _4335;\n    if (!_4328)\n    {\n        _4335 = _443_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _4335 = _4328;\n    }\n    if (_4335)\n    {\n        fa_rt_slope = min(1.5f * _4325, 0.100000001490116119384765625f * _4322);\n    }\n    fa_cl_ndir = int(_443_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _4351 = fa_cluster_lookup(param);\n    fa_cl_slot = _4351.x;\n    fa_cl_local = _4351.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _4582 = fa_linear_to_srgb(param);\n        c = _4582;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _4590 = fa_srgb_to_linear(param_1);\n            c = _4590;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _326;\n    if (i.front_facing)\n    {\n        _326 = i.world_normal;\n    }\n    else\n    {\n        _326 = -i.world_normal;\n    }\n    float3 _350 = normalize(i.world_tangent.xyz - (_326 * dot(_326, i.world_tangent.xyz)));\n    float3 _377 = normalize(((_350 * m.x) + ((cross(_326, _350) * i.world_tangent.w) * m.y)) + (_326 * m.z));\n    float3 _380;\n    if (i.front_facing)\n    {\n        _380 = _377;\n    }\n    else\n    {\n        _380 = -_377;\n    }\n    return _380;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param = _443_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _4730 = fa_tex_fix(param_2, param_3);\n    float4 _6718 = base_t;\n    _6718.x = _4730.x;\n    _6718.y = _4730.y;\n    _6718.z = _4730.z;\n    base_t = _6718;\n    float4 _4744 = (_6718 * _443_fa_base_color) * i.vertex_color;\n    float3 _6514 = i.world_normal;\n    float2 _6537 = 0.0f.xx;\n    if (_443_fa_maps.z > 0.5f)\n    {\n        float param_4 = _443_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _4780 = fa_tex_fix(param_6, param_7);\n        float3 m = (_4780 * 2.0f) - 1.0f.xxx;\n        bool _4787 = _443_fa_layers_f.w > 0.5f;\n        bool _4794;\n        if (_4787)\n        {\n            _4794 = _443_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _4794 = _4787;\n        }\n        if (_4794)\n        {\n            _6537 = m.xy;\n        }\n        else\n        {\n            float3 _4803 = m;\n            float2 _4805 = _4803.xy * _443_fa_maps.x;\n            float3 _6726 = _4803;\n            _6726.x = _4805.x;\n            _6726.y = _4805.y;\n            m = _6726;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _6726;\n            _6514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param_10 = _443_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _4835 = fa_tex_fix(param_12, param_13);\n    float4 _6729 = mrt;\n    _6729.x = _4835.x;\n    _6729.y = _4835.y;\n    _6729.z = _4835.z;\n    mrt = _6729;\n    float4 _4865 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param_14 = _443_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _4865.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _4876 = fa_tex_fix(param_16, param_17);\n    float param_18 = _443_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _4908 = fa_tex_fix(param_20, param_21);\n    float _6519 = _443_fa_layers_a.x;\n    float _6520 = _443_fa_layers_a.y;\n    float _6523 = _443_fa_layers_a.z;\n    float _6522 = _443_fa_layers_b.w;\n    float _6525 = _443_fa_layers_c.x;\n    if (_443_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_443_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _6519 *= _4876.y;\n            _6520 *= _4876.z;\n            _6522 *= _4865.w;\n        }\n        if (_443_fa_layers_c.z > 1.5f)\n        {\n            _6523 *= mrt.x;\n            _6525 *= mrt.w;\n        }\n    }\n    Surface _6564 = { _4744.xyz, _4744.w, _6514, clamp(_443_fa_pbr.x * _4835.z, 0.0f, 1.0f), clamp(_443_fa_pbr.y * _4835.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_443_fa_maps.y * (_4876.x - 1.0f)), _443_fa_emissive.xyz + (_443_fa_model_emissive.xyz * _4908), _6519, _6520, _443_fa_layers_b.xyz, _6522, _6523, _443_fa_layers_a.w, _6525, _443_fa_layers_c.y, _443_fa_layers_d.xyz, _443_fa_tr_a.x, _443_fa_tr_a.y, _443_fa_tr_b.xyz, _443_fa_tr_a.z, _443_fa_layers_e.x, _443_fa_layers_e.y, _443_fa_layers_e.z, _443_fa_layers_f.xyz, _443_fa_layers_e.w, _6537 };\n    return _6564;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1602 = rect.zw - rect.xy;\n    float2 _1606 = _1602 * atlas;\n    float2 _1610 = ddx * _1606;\n    float2 _1614 = ddy * _1606;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1602), clamp(0.5f * log2(max(max(dot(_1610, _1610), dot(_1614, _1614)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1647 = _443_fa_counts.y < 0.5f;\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = _443_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return;\n    }\n    float3 _1660 = ddx(world_pos);\n    float3 _1663 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1667 = fa_cluster_texel(param);\n    int _1671 = int(_1667.w);\n    if (_1671 < 1)\n    {\n        return;\n    }\n    int _1681 = int(_443_fa_counts.y + 0.5f);\n    int param_1 = _1681;\n    float4 _1685 = fa_light_texel(param_1);\n    float2 _1688 = _1685.yz;\n    int _1692 = int(_1685.w);\n    int param_2 = _1681 + 1;\n    float4 _1697 = fa_light_texel(param_2);\n    float _1698 = _1697.x;\n    int _1704 = int(_443_fa_counts.w + 0.5f) - 1;\n    int _1708 = int(_1667.z);\n    float3 _1973;\n    for (int k = 0; k < _1671; k++)\n    {\n        int _1721 = _1708 + k;\n        int param_3 = _1692 + (_1721 >> 2);\n        int _1738 = (_1681 + 2) + (int(fa_light_texel(param_3)[_1721 & 3]) * 7);\n        int param_4 = _1738 + 6;\n        float4 _1743 = fa_light_texel(param_4);\n        if (((int(_1743.w + 0.5f) >> _1704) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1738;\n        float4 _1758 = fa_light_texel(param_5);\n        int param_6 = _1738 + 1;\n        float4 _1763 = fa_light_texel(param_6);\n        int param_7 = _1738 + 2;\n        float4 _1768 = fa_light_texel(param_7);\n        float3 _1771 = _1758.xyz;\n        float _1776 = dot(_1771, world_pos) + _1758.w;\n        float3 _1778 = _1763.xyz;\n        float _1783 = dot(_1778, world_pos) + _1763.w;\n        float3 _1785 = _1768.xyz;\n        float _1790 = dot(_1785, world_pos) + _1768.w;\n        bool _1795 = abs(_1776) > 0.5f;\n        bool _1803;\n        if (!_1795)\n        {\n            _1803 = abs(_1783) > 0.5f;\n        }\n        else\n        {\n            _1803 = _1795;\n        }\n        bool _1811;\n        if (!_1803)\n        {\n            _1811 = abs(_1790) > 0.5f;\n        }\n        else\n        {\n            _1811 = _1803;\n        }\n        if (_1811)\n        {\n            continue;\n        }\n        float _1826 = clamp(dot(geo_normal, normalize(_1785)) * _1743.z, 0.0f, 1.0f);\n        if (_1826 <= 0.0f)\n        {\n            continue;\n        }\n        float _1846 = (clamp((0.5f - abs(_1790)) * 10.0f, 0.0f, 1.0f) * _1826) * _1743.x;\n        float2 _1854 = float2(_1776 + 0.5f, 0.5f - _1783);\n        float2 _1864 = float2(dot(_1771, _1660), dot(_1778, _1660));\n        float2 _1874 = float2(dot(_1771, _1663), dot(_1778, _1663));\n        int param_8 = _1738 + 5;\n        float4 _1879 = fa_light_texel(param_8);\n        int param_9 = _1738 + 3;\n        float4 _1884 = fa_light_texel(param_9);\n        int param_10 = _1738 + 4;\n        float4 _1889 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1879.xyz;\n        bool _1899 = _1884.z > _1884.x;\n        if (_1899)\n        {\n            float4 param_11 = _1884;\n            float2 param_12 = _1854;\n            float2 param_13 = _1688;\n            float2 param_14 = _1864;\n            float2 param_15 = _1874;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1698 > 0.5f) && (_1698 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1925 = fa_dc_to_linear(param_16);\n                float4 _6614 = tx;\n                _6614.x = _1925.x;\n                _6614.y = _1925.y;\n                _6614.z = _1925.z;\n                tx = _6614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1846 * tex_a) * _1879.w, 0.0f, 1.0f).xxx);\n        if (_1889.z > _1889.x)\n        {\n            float4 param_17 = _1889;\n            float2 param_18 = _1854;\n            float2 param_19 = _1688;\n            float2 param_20 = _1864;\n            float2 param_21 = _1874;\n            float4 _1969 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1698 > 1.5f)\n            {\n                float3 param_22 = _1969.xyz;\n                float3 _1979 = fa_dc_to_srgb(param_22);\n                _1973 = _1979;\n            }\n            else\n            {\n                _1973 = _1969.xyz;\n            }\n            float3 _1988 = (_1973 * 2.0f) - 1.0f.xxx;\n            float2 _1993 = _1988.xy * _1743.y;\n            float3 _2015 = (normalize(_1771) * _1993.x) + (normalize(_1778) * _1993.y);\n            float3 _2018 = normalize(normal);\n            normal = normalize(lerp(_2018, normalize((_2018 * max(_1988.z, 0.0500000007450580596923828125f)) + (_2015 - (_2018 * dot(_2018, _2015)))), clamp(_1846 * (_1899 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3844_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3844_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_443_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3785 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3785;\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _3894 = (1.0f - _443_fa_rpa_tile.w) - _443_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _3900 = _443_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_3894 > 0.0005000000237487256526947021484375f)\n    {\n        if (_3900)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _443_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3894;\n            }\n        }\n        else\n        {\n            amb = _443_fa_ambient.xyz * _3894;\n        }\n    }\n    bool _3952 = _443_fa_rpa_tile.w > 0.0f;\n    if (_3952)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _443_fa_rpa_tile.xy;\n            float param_4 = _443_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _443_fa_rpa_tile.w);\n        }\n    }\n    bool _3983 = _443_fa_rpb_tile.w > 0.0f;\n    if (_3983)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _443_fa_rpb_tile.xy;\n            float param_7 = _443_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _443_fa_rpb_tile.w);\n        }\n    }\n    if ((_3900 || _3952) || _3983)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _3805 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _3808 = _3805.x;\n    float _3810 = _3805.z;\n    float2 e = float2(_3808, _3810);\n    if (_3805.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_3810)) * ((_3808 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_3808)) * ((_3810 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _5038 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _5043 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _5048 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _5053 = fa_light_texel(param_3);\n    bool _5056 = _5053.z < 0.5f;\n    bool _5064;\n    if (!_5056)\n    {\n        _5064 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _5064 = _5056;\n    }\n    if (_5064)\n    {\n        return 0.0f.xxx;\n    }\n    float _5071 = max(_5038.w, 9.9999997473787516355514526367188e-05f);\n    float3 _5074 = _5043.xyz;\n    float3 _5078 = _5038.xyz;\n    float3 _5082 = (fa_world_pos - _5078) / _5071.xxx;\n    float3 _5091 = min(_5082 + 0.5f.xxx, (_5074 - 0.5f.xxx) - _5082);\n    float _5100 = min(_5091.x, min(_5091.y, _5091.z));\n    if (!(_5100 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _5115 = _5074 - 1.0f.xxx;\n    float3 _5116 = clamp(_5082, 0.0f.xxx, _5115);\n    float3 _5124 = min(floor(_5116), max(_5074 - 2.0f.xxx, 0.0f.xxx));\n    float3 _5128 = _5116 - _5124;\n    float3 _5140 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _5071));\n    int _5145 = int(_5048.y + 0.5f);\n    float _5150 = 0.3257350027561187744140625f * n.y;\n    float _5154 = 0.3257350027561187744140625f * n.z;\n    float _5158 = 0.3257350027561187744140625f * n.x;\n    float _5165 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _5172 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _5181 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _5188 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _5201 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _5208 = 8 + int(_5053.w);\n    float _5235;\n    float _5248;\n    float _5262;\n    for (int k = 0; k < _5208; k++)\n    {\n        float _5221 = float(k & 1);\n        float _5225 = float((k >> 1) & 1);\n        float _5229 = float((k >> 2) & 1);\n        if (_5221 > 0.5f)\n        {\n            _5235 = _5128.x;\n        }\n        else\n        {\n            _5235 = 1.0f - _5128.x;\n        }\n        if (_5225 > 0.5f)\n        {\n            _5248 = _5128.y;\n        }\n        else\n        {\n            _5248 = 1.0f - _5128.y;\n        }\n        if (_5229 > 0.5f)\n        {\n            _5262 = _5128.z;\n        }\n        else\n        {\n            _5262 = 1.0f - _5128.z;\n        }\n        float _5272 = (_5235 * _5248) * _5262;\n        if (!(_5272 > 0.0f))\n        {\n            continue;\n        }\n        float3 _5285 = min(_5124 + float3(_5221, _5225, _5229), _5115);\n        int _5305 = int(((_5048.x + _5285.x) + (_5043.x * (_5285.y + (_5043.y * _5285.z)))) + 0.5f);\n        float2 _5320 = float2(float(_5305 % _5145) * 10.0f, 1024.0f + (float(_5305 / _5145) * 11.0f));\n        float2 param_4 = _5320 + float2(9.5f, 10.5f);\n        float4 _5328 = fa_gi_fetch(param_4);\n        bool _5331 = _5328.y < 0.5f;\n        bool _5340;\n        if (!_5331)\n        {\n            _5340 = _5328.x > _5053.y;\n        }\n        else\n        {\n            _5340 = _5331;\n        }\n        if (_5340)\n        {\n            continue;\n        }\n        float3 _5352 = _5140 - (_5078 + (_5285 * _5071));\n        float _5355 = length(_5352);\n        float3 _5361 = _5352 / max(_5355, 9.9999997473787516355514526367188e-05f).xxx;\n        float _5371 = max(9.9999997473787516355514526367188e-05f, (dot(-_5361, n) + 1.0f) * 0.5f);\n        float w = _5272 * (_5371 * _5371);\n        float3 param_5 = _5361;\n        float2 param_6 = (_5320 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _5391 = fa_gi_fetch(param_6);\n        float _5398 = _5355 / max(_5048.z, 9.9999997473787516355514526367188e-05f);\n        float _5401 = _5391.x;\n        if (_5398 > _5401)\n        {\n            float _5414 = max(_5391.y - (_5401 * _5401), 0.0f);\n            float _5419 = _5398 - _5401;\n            float _5428 = _5414 / max(_5414 + (_5419 * _5419), 9.9999999600419720025001879548654e-13f);\n            w *= ((_5428 * _5428) * _5428);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _5320 + float2(0.5f, 10.5f);\n        float2 param_8 = _5320 + float2(1.5f, 10.5f);\n        float2 param_9 = _5320 + float2(2.5f, 10.5f);\n        float2 param_10 = _5320 + float2(3.5f, 10.5f);\n        float2 param_11 = _5320 + float2(4.5f, 10.5f);\n        float2 param_12 = _5320 + float2(5.5f, 10.5f);\n        float2 param_13 = _5320 + float2(6.5f, 10.5f);\n        float2 param_14 = _5320 + float2(7.5f, 10.5f);\n        float2 param_15 = _5320 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _5150)) + (fa_gi_fetch(param_9).xyz * _5154)) + (fa_gi_fetch(param_10).xyz * _5158)) + (fa_gi_fetch(param_11).xyz * _5165)) + (fa_gi_fetch(param_12).xyz * _5172)) + (fa_gi_fetch(param_13).xyz * _5181)) + (fa_gi_fetch(param_14).xyz * _5188)) + (fa_gi_fetch(param_15).xyz * _5201)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_5100 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _5556;\n    if (_443_fa_gi.z > 0.5f)\n    {\n        _5556 = _5053.x;\n    }\n    else\n    {\n        _5556 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_5048.w * _5556);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _5580 = normalize(_443_fa_camera_pos.xyz - fa_world_pos);\n    int _5585 = int(_443_fa_gi.x + 0.5f);\n    int _5590 = int(_443_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _5590) && (k < 8); k++)\n    {\n        int param = _5585 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _5580;\n        float3 _5615 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5620 = param_3 * left;\n        acc += (_5615 * _5620);\n        left -= _5620;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_443_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _5649 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5649;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_443_fa_gi_px.x > 0.5f)\n    {\n        float4 _5691 = float4(fa_world_pos, 1.0f);\n        float2 _5710 = float2(dot(_443_fa_ct_vpx, _5691), dot(_443_fa_ct_vpy, _5691)) / max(dot(_443_fa_ct_vpw, _5691), 9.9999997473787516355514526367188e-05f).xx;\n        float _5719;\n        if (_443_fa_ct_a.y > 0.5f)\n        {\n            _5719 = (_5710.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5719 = 0.5f - (_5710.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_5710.x * 0.5f) + 0.5f, _5719) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_443_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _443_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_443_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_443_fa_cl_info.x) + int(_443_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_443_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4292;\n    if (fa_lm.z > 0.5f)\n    {\n        _4292 = 0.0f;\n    }\n    else\n    {\n        _4292 = 1.0f - clamp(_443_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _4303 = _4292 < 1.0f;\n    bool _4309;\n    if (_4303)\n    {\n        int param = li;\n        _4309 = fa_light_baked(param);\n    }\n    else\n    {\n        _4309 = _4303;\n    }\n    return _4309 ? _4292 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _621 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _634 = (c - (ru * hx)) - p;\n        float3 _640 = ru * (2.0f * hx);\n        float _646 = max(dot(_640, _640), 9.9999999392252902907785028219223e-09f);\n        float _650 = dot(_634, _640);\n        float t = clamp((-_650) / _646, 0.0f, 1.0f);\n        if (_621)\n        {\n            float _665 = dot(r, _640);\n            float _671 = _646 - (_665 * _665);\n            if (abs(_671) > (9.9999997473787516355514526367188e-06f * _646))\n            {\n                t = clamp(((dot(r, _634) * _665) - _650) / _671, 0.0f, 1.0f);\n            }\n        }\n        return (p + _634) + (_640 * t);\n    }\n    float3 q = p;\n    float _703 = dot(r, axis);\n    bool _711;\n    if (_621)\n    {\n        _711 = abs(_703) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _711 = _621;\n    }\n    if (_711)\n    {\n        float _721 = dot(c - p, axis) / _703;\n        if (_721 > 0.0f)\n        {\n            q = p + (r * _721);\n        }\n    }\n    float3 _734 = q - c;\n    float2 xy = float2(dot(_734, ru), dot(_734, uu));\n    if (shape > 0.5f)\n    {\n        float _749 = length(xy);\n        if (_749 > hx)\n        {\n            xy *= (hx / _749);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _502_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _502_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _541 = dot(d, right);\n    float _545 = dot(d, up);\n    float _556;\n    if (((_541 * _541) + (_545 * _545)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _556 = atan2(_545, _541) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _556 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_556 - floor(_556)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _392 = abs(d);\n    float _394 = _392.x;\n    float _396 = _392.y;\n    bool _397 = _394 >= _396;\n    bool _405;\n    if (_397)\n    {\n        _405 = _394 >= _392.z;\n    }\n    else\n    {\n        _405 = _397;\n    }\n    int _406;\n    if (_405)\n    {\n        _406 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _420;\n        if (_396 >= _392.z)\n        {\n            _420 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _420 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _406 = _420;\n    }\n    return _406;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _787 = fa_light_base(param);\n    bool _791 = _443_fa_ambient.w > 4.5f;\n    int param_1 = _787;\n    float4 _795 = fa_light_texel(param_1);\n    int param_2 = _787 + 1;\n    float4 _800 = fa_light_texel(param_2);\n    float _803 = _800.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _815 = _791 && (_803 > 2.5f);\n    fa_light_is_area = _815;\n    bool _817 = _803 < 0.5f;\n    float3 l;\n    if (_817)\n    {\n        l = normalize(_795.xyz);\n        if (_791)\n        {\n            int param_3 = _787 + 6;\n            float4 _831 = fa_light_texel(param_3);\n            if (_831.z > 0.5f)\n            {\n                int param_4 = _787 + 4;\n                float4 _841 = fa_light_texel(param_4);\n                int param_5 = _787 + 5;\n                float4 _846 = fa_light_texel(param_5);\n                float2 param_6 = _831.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _841.xyz) * _841.w, (-dot(world_pos, _846.xyz)) * _846.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _876 = _795.xyz;\n        float3 _878 = _876 - world_pos;\n        float3 to_light = _878;\n        float _881 = length(_878);\n        float reach = _881;\n        bool front = true;\n        if (_815)\n        {\n            int param_8 = _787 + 7;\n            reach = max(_881 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _787 + 4;\n            float4 _905 = fa_light_texel(param_9);\n            int param_10 = _787 + 5;\n            float4 _910 = fa_light_texel(param_10);\n            int param_11 = _787 + 6;\n            float4 _915 = fa_light_texel(param_11);\n            float _916 = _915.w;\n            int param_12 = _787 + 2;\n            float3 _923 = normalize(fa_light_texel(param_12).xyz);\n            bool _925 = _916 > 1.5f;\n            bool _933;\n            if (!_925)\n            {\n                _933 = dot(_923, to_light) < 0.0f;\n            }\n            else\n            {\n                _933 = _925;\n            }\n            front = _933;\n            float3 r = 0.0f.xxx;\n            float3 _942 = _443_fa_camera_pos.xyz - world_pos;\n            bool _946 = dot(n, n) > 0.5f;\n            bool _954;\n            if (_946)\n            {\n                _954 = dot(_942, _942) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _954 = _946;\n            }\n            if (_954)\n            {\n                r = reflect(-normalize(_942), normalize(n));\n            }\n            float3 param_13 = _876;\n            float3 param_14 = _923;\n            float3 param_15 = _905.xyz;\n            float3 param_16 = _910.xyz;\n            float param_17 = _905.w;\n            float param_18 = _910.w;\n            float param_19 = _916;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _990 = length(to_light);\n        dist = _990;\n        l = to_light / max(_990, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1004 = reach / max(_795.w, 0.001000000047497451305389404296875f);\n        float _1010 = clamp(1.0f - (_1004 * _1004), 0.0f, 1.0f);\n        float _1012;\n        if (front)\n        {\n            _1012 = _1010 * _1010;\n        }\n        else\n        {\n            _1012 = 0.0f;\n        }\n        atten = _1012;\n        bool _1023 = _803 < 2.5f;\n        if ((_803 > 1.5f) && _1023)\n        {\n            int param_22 = _787 + 2;\n            float4 _1031 = fa_light_texel(param_22);\n            float _1041 = _1031.w;\n            int param_23 = _787 + 3;\n            float4 _1046 = fa_light_texel(param_23);\n            float _1047 = _1046.x;\n            float cos_inner = _1047;\n            if (_1047 > 1.5f)\n            {\n                cos_inner = lerp(_1041, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1041, cos_inner, dot(-l, normalize(_1031.xyz)));\n        }\n        if (_791 && (_803 < 1.5f))\n        {\n            int param_24 = _787 + 6;\n            float4 _1071 = fa_light_texel(param_24);\n            if (_1071.z > 0.5f)\n            {\n                float3 _1079 = -to_light;\n                int param_25 = _787 + 4;\n                int param_26 = _787 + 5;\n                float3 _1093 = fa_light_texel(param_25).xyz;\n                float3 _1097 = fa_light_texel(param_26).xyz;\n                float3 _1106 = float3(dot(_1079, _1093), dot(_1079, _1097), dot(_1079, cross(_1093, _1097)));\n                float3 param_27 = _1106;\n                int _1110 = fa_cube_face(param_27);\n                int param_28 = _1110;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1137 = float2(dot(_1106, cross(param_29, param_30)), dot(_1106, param_30)) / max(dot(_1106, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1141 = _1110 / 3;\n                float2 param_31 = _1071.xy + (float2(float(_1110 - (_1141 * 3)), float(_1141)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1137.x), 0.5f - (0.5f * _1137.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _787 + 7;\n            float4 _1171 = fa_light_texel(param_33);\n            if (_1171.z > 0.5f)\n            {\n                int param_34 = _787 + 2;\n                int param_35 = _787 + 4;\n                int param_36 = _787 + 5;\n                float2 param_37 = _1171.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_791 && _1023)\n            {\n                int param_42 = _787 + 6;\n                float4 _1218 = fa_light_texel(param_42);\n                int param_43 = _787 + 7;\n                float4 _1223 = fa_light_texel(param_43);\n                bool _1226 = _1218.z > 0.5f;\n                bool _1233;\n                if (!_1226)\n                {\n                    _1233 = _1223.z > 0.5f;\n                }\n                else\n                {\n                    _1233 = _1226;\n                }\n                if (_1233)\n                {\n                    int param_44 = _787 + 2;\n                    float4 _1240 = fa_light_texel(param_44);\n                    float3 _1244 = normalize(_1240.xyz);\n                    int param_45 = _787 + 4;\n                    float4 _1249 = fa_light_texel(param_45);\n                    int param_46 = _787 + 5;\n                    float4 _1254 = fa_light_texel(param_46);\n                    if (_1226)\n                    {\n                        float3 _1262 = -to_light;\n                        float _1269 = _1240.w;\n                        float _1285 = 0.5f / max(dot(_1262, _1244) * (sqrt(max(1.0f - (_1269 * _1269), 0.0f)) / max(_1269, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1218.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1262, _1249.xyz) * _1285), 0.5f - (dot(_1262, _1254.xyz) * _1285));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1223.z > 0.5f)\n                    {\n                        float2 param_49 = _1223.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1244;\n                        float3 param_52 = _1249.xyz;\n                        float3 param_53 = _1254.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _6468 = _800.xyz * atten;\n    if (_791)\n    {\n        _6468 *= fa_light_tint;\n    }\n    int _1353;\n    if (_817)\n    {\n        _1353 = 0;\n    }\n    else\n    {\n        _1353 = ((_803 > 1.5f) && (_803 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _6479 = { l, _6468, atten, 1.0f, dist, _1353 };\n    return _6479;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3327 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3330 = _3327.w > 0.5f;\n    bool _3340;\n    if (_3330)\n    {\n        _3340 = abs(d - _3327.x) <= tol;\n    }\n    else\n    {\n        _3340 = _3330;\n    }\n    if (_3340)\n    {\n        best = min(best, mod(floor(_3327.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2142 = fa_shadow_depth(param, param_1);\n    float _2146;\n    if (conv.x < 0.5f)\n    {\n        _2146 = _2142;\n    }\n    else\n    {\n        _2146 = (conv.y * conv.z) / (conv.z - (_2142 * (conv.z - conv.y)));\n    }\n    return _2146;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2192 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2198 = float2(cos(_2192), sin(_2192));\n    float2 dir = _2198;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2207;\n        if (k < 0.0f)\n        {\n            _2207 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2207 = k;\n        }\n        float _2226 = clamp((_2207 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2245 = sqrt((float(i) + 0.5f) * 0.0625f) * _2226;\n            float2 param_3 = uv + (dir * (_2095_fa_shadow_bias.zw * _2245));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2259 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2259 < (zr - (_2245 * plane)))\n            {\n                sum += _2259;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2287 = sum / cnt;\n        float _2297;\n        if (k < 0.0f)\n        {\n            _2297 = (-k) / max(_2287, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2297 = k;\n        }\n        radius = clamp(((max(zr - _2287, 0.0f) * unit) * _2297) / texel_m, 1.5f, 16.0f);\n        dir = _2198;\n    }\n    float lit = 0.0f;\n    int _2323 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2323; i_1++)\n    {\n        float _2342 = sqrt((float(i_1) + 0.5f) / float(_2323)) * radius;\n        float2 param_7 = uv + (dir * (_2095_fa_shadow_bias.zw * _2342));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2342 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2323);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2547 = _443_fa_pbr.z < 0.5f;\n    bool _2554;\n    if (!_2547)\n    {\n        _2554 = _2095_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2554 = _2547;\n    }\n    if (_2554)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2567 = fa_light_texel(param);\n    float _2568 = _2567.x;\n    if (_2568 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2577 = int(_2568 + 0.5f);\n    int param_1 = _2577;\n    float4 _2581 = fa_light_texel(param_1);\n    int param_2 = _2577 + 1;\n    float4 _2586 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2589 = _2581.y;\n    if (_2589 > 0.0f)\n    {\n        float _2606 = 1.0f - smoothstep(0.75f * _2589, _2589, length(world - _2095_fa_shadow_eye.xyz));\n        fade = _2606;\n        if (_2606 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2581.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2630 = (_2577 + 2) + (face * 6);\n    int param_4 = _2630;\n    int param_5 = _2630 + 1;\n    int param_6 = _2630 + 3;\n    float4 _2644 = fa_light_texel(param_6);\n    int param_7 = _2630 + 4;\n    float4 _2649 = fa_light_texel(param_7);\n    int param_8 = _2630 + 5;\n    float4 _2654 = fa_light_texel(param_8);\n    float _2666 = _2654.x * max(dot(_2644, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2671 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2694 = clamp(dot(n, _2644.xyz), -1.0f, 1.0f);\n    float _2713 = min(sqrt(1.0f - (_2694 * _2694)) / max(abs(dot(n, world - lpos)) / max(dot(_2644, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2716 = _2586.y;\n    float _2718;\n    if (_2716 > 0.0f)\n    {\n        _2718 = _2716;\n    }\n    else\n    {\n        _2718 = 1.5f * _2666;\n    }\n    float4 _2738 = float4(world + (n * (_2718 * sqrt(1.0f - (_2671 * _2671)))), 1.0f);\n    float _2742 = dot(_2644, _2738);\n    float _2745 = _2654.y;\n    if (_2742 < _2745)\n    {\n        return 1.0f;\n    }\n    float2 _2760 = float2(dot(fa_light_texel(param_4), _2738), dot(fa_light_texel(param_5), _2738)) / _2742.xx;\n    float _2762 = _2760.x;\n    bool _2765 = _2762 < _2649.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > _2649.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2760.y < _2649.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2760.y > _2649.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    if (_2792)\n    {\n        return 1.0f;\n    }\n    float _2798 = _2586.x;\n    float _2800;\n    if (_2798 > 0.0f)\n    {\n        _2800 = _2798;\n    }\n    else\n    {\n        _2800 = 1.5f * _2666;\n    }\n    float2 param_9 = _2760;\n    float4 param_10 = _2649;\n    float param_11 = _2742 - (_2800 * (1.0f + (0.5f * _2713)));\n    float param_12 = _2666;\n    float param_13 = 1.0f;\n    float param_14 = _2654.z * 0.25f;\n    float param_15 = (_2666 * min(_2713, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2745, _2654.z);\n    int param_17 = int(_2581.z + 0.5f);\n    float param_18 = _2581.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3360 = _443_fa_ct_b.w > 0.5f;\n    bool _3366;\n    if (_3360)\n    {\n        _3366 = _443_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3366 = _3360;\n    }\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = _2095_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    if (_3372)\n    {\n        int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3384 = fa_light_texel(param);\n        float _3385 = _3384.z;\n        if (_3385 > 0.5f)\n        {\n            traced = true;\n            float _3398 = dot(_443_fa_ct_fwd.xyz, world) + _443_fa_ct_fwd.w;\n            float _3404 = ((0.00200000009499490261077880859375f * _3398) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3410 = float4(world, 1.0f);\n            float _3415 = dot(_443_fa_ct_vpw, _3410);\n            if (_3415 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3432 = float2(dot(_443_fa_ct_vpx, _3410), dot(_443_fa_ct_vpy, _3410)) / _3415.xx;\n                float _3437 = (_3432.x * 0.5f) + 0.5f;\n                float _3441;\n                if (_443_fa_ct_a.y > 0.5f)\n                {\n                    _3441 = (_3432.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3441 = 0.5f - (_3432.y * 0.5f);\n                }\n                bool _3457 = _3437 >= 0.0f;\n                bool _3463;\n                if (_3457)\n                {\n                    _3463 = _3437 < 1.0f;\n                }\n                else\n                {\n                    _3463 = _3457;\n                }\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3441 >= 0.0f;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3441 < 1.0f;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                if (_3475)\n                {\n                    int2 _3482 = int2(_443_fa_ct_a.zw);\n                    int2 _3493 = clamp(int2(float2(_3437, _3441) * _443_fa_ct_a.zw), int2(0, 0), _3482 - int2(1, 1));\n                    float _3497;\n                    if (_3385 < 1.5f)\n                    {\n                        _3497 = 1.0f;\n                    }\n                    else\n                    {\n                        _3497 = (_3385 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3512 = fa_screen_tex.Load(int3(_3493, 0));\n                    bool _3515 = _3512.w > 0.5f;\n                    bool _3525;\n                    if (_3515)\n                    {\n                        _3525 = abs(_3398 - _3512.x) <= _3404;\n                    }\n                    else\n                    {\n                        _3525 = _3515;\n                    }\n                    if (_3525)\n                    {\n                        best = mod(floor(_3512.z / _3497), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3493 + int2(-1, -1);\n                        int2 param_2 = _3482;\n                        float param_3 = _3398;\n                        float param_4 = _3404;\n                        float param_5 = _3497;\n                        float param_6 = best;\n                        float _3551 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3551;\n                        int2 param_7 = _3493 + int2(0, -1);\n                        int2 param_8 = _3482;\n                        float param_9 = _3398;\n                        float param_10 = _3404;\n                        float param_11 = _3497;\n                        float param_12 = _3551;\n                        float _3566 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3566;\n                        int2 param_13 = _3493 + int2(1, -1);\n                        int2 param_14 = _3482;\n                        float param_15 = _3398;\n                        float param_16 = _3404;\n                        float param_17 = _3497;\n                        float param_18 = _3566;\n                        float _3581 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3581;\n                        int2 param_19 = _3493 + int2(-1, 0);\n                        int2 param_20 = _3482;\n                        float param_21 = _3398;\n                        float param_22 = _3404;\n                        float param_23 = _3497;\n                        float param_24 = _3581;\n                        float _3596 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3596;\n                        int2 param_25 = _3493 + int2(1, 0);\n                        int2 param_26 = _3482;\n                        float param_27 = _3398;\n                        float param_28 = _3404;\n                        float param_29 = _3497;\n                        float param_30 = _3596;\n                        float _3611 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3611;\n                        int2 param_31 = _3493 + int2(-1, 1);\n                        int2 param_32 = _3482;\n                        float param_33 = _3398;\n                        float param_34 = _3404;\n                        float param_35 = _3497;\n                        float param_36 = _3611;\n                        float _3626 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3626;\n                        int2 param_37 = _3493 + int2(0, 1);\n                        int2 param_38 = _3482;\n                        float param_39 = _3398;\n                        float param_40 = _3404;\n                        float param_41 = _3497;\n                        float param_42 = _3626;\n                        float _3641 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3641;\n                        int2 param_43 = _3493 + int2(1, 1);\n                        int2 param_44 = _3482;\n                        float param_45 = _3398;\n                        float param_46 = _3404;\n                        float param_47 = _3497;\n                        float param_48 = _3641;\n                        float _3656 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3656;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3659 = !traced;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = _443_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    if (_3666)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2085;\n    if (i == 0)\n    {\n        _2085 = _2095_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2101;\n        if (i == 1)\n        {\n            _2101 = _2095_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2109;\n            if (i == 2)\n            {\n                _2109 = _2095_fa_shadow_split.z;\n            }\n            else\n            {\n                _2109 = _2095_fa_shadow_split.w;\n            }\n            _2101 = _2109;\n        }\n        _2085 = _2101;\n    }\n    return _2085;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2388 = max(_2095_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2393 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2399 = sqrt(1.0f - (_2393 * _2393));\n    float _2407 = min(_2399 / max(_2393, 0.20000000298023223876953125f), 4.0f);\n    float _2412;\n    if (_2095_fa_shadow_bias.y > 0.0f)\n    {\n        _2412 = _2095_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2412 = 1.5f * _2095_fa_shadow_info[ci].x;\n    }\n    float4 _2437 = mul(float4(world + (n * (_2412 * _2399)), 1.0f), _2095_fa_shadow_mat[ci]);\n    float _2444 = _2437.x;\n    bool _2447 = _2444 < _2095_fa_shadow_rect[ci].x;\n    bool _2456;\n    if (!_2447)\n    {\n        _2456 = _2444 > _2095_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2456 = _2447;\n    }\n    bool _2465;\n    if (!_2456)\n    {\n        _2465 = _2437.y < _2095_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2465 = _2456;\n    }\n    bool _2474;\n    if (!_2465)\n    {\n        _2474 = _2437.y > _2095_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2474 = _2465;\n    }\n    bool _2481;\n    if (!_2474)\n    {\n        _2481 = _2437.z > 1.0f;\n    }\n    else\n    {\n        _2481 = _2474;\n    }\n    if (_2481)\n    {\n        return -1.0f;\n    }\n    float _2489;\n    if (_2095_fa_shadow_bias.x > 0.0f)\n    {\n        _2489 = _2095_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2489 = 1.5f * _2095_fa_shadow_info[ci].x;\n    }\n    float2 param = _2437.xy;\n    float4 param_1 = _2095_fa_shadow_rect[ci];\n    float param_2 = _2437.z - ((_2489 * (1.0f + (0.5f * _2407))) / _2388);\n    float param_3 = _2095_fa_shadow_info[ci].x;\n    float param_4 = _2388;\n    float param_5 = _2388 * 0.25f;\n    float param_6 = ((_2095_fa_shadow_info[ci].x * min(_2407, 3.0f)) * 0.5f) / _2388;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2095_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2095_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_443_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2867 = int(_2095_fa_shadow_cfg.x + 0.5f);\n    if (_2867 < 1)\n    {\n        return 1.0f;\n    }\n    float _2882 = dot(world - _2095_fa_shadow_eye.xyz, _2095_fa_shadow_fwd.xyz);\n    int param = _2867 - 1;\n    if (_2882 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2894 = _2867 > 1;\n    bool _2901;\n    if (_2894)\n    {\n        _2901 = _2882 > _2095_fa_shadow_split.x;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    if (_2901)\n    {\n        ci = 1;\n    }\n    bool _2905 = _2867 > 2;\n    bool _2912;\n    if (_2905)\n    {\n        _2912 = _2882 > _2095_fa_shadow_split.y;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        ci = 2;\n    }\n    bool _2916 = _2867 > 3;\n    bool _2923;\n    if (_2916)\n    {\n        _2923 = _2882 > _2095_fa_shadow_split.z;\n    }\n    else\n    {\n        _2923 = _2916;\n    }\n    if (_2923)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2934 = min(_2867, 4);\n    float _2975;\n    for (int c = ci; c < _2934; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2954 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _2954;\n            break;\n        }\n        if (_2954 < 0.0f)\n        {\n            continue;\n        }\n        s = _2954;\n        ci = c;\n        if (_2095_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2975 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2975 = _2095_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _2994 = _2095_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _2975, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2882 - (fa_shadow_split_at(param_7) - _2994)) / _2994, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3026;\n        if ((ci + 1) < _2867)\n        {\n            _3026 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3026 = 1.0f;\n        }\n        s = lerp(s, _3026, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3134 = _443_fa_ct_b.y > 0.5f;\n    bool _3140;\n    if (_3134)\n    {\n        _3140 = _443_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3140 = _3134;\n    }\n    if (_3140)\n    {\n        float _3154 = dot(_443_fa_ct_fwd.xyz, fa_world_pos) + _443_fa_ct_fwd.w;\n        float4 _3162 = float4(fa_world_pos, 1.0f);\n        float _3168 = dot(_443_fa_ct_vpw, _3162);\n        if (_3168 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3187 = float2(dot(_443_fa_ct_vpx, _3162), dot(_443_fa_ct_vpy, _3162)) / _3168.xx;\n            float _3192 = (_3187.x * 0.5f) + 0.5f;\n            float _3196;\n            if (_443_fa_ct_a.y > 0.5f)\n            {\n                _3196 = (_3187.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3196 = 0.5f - (_3187.y * 0.5f);\n            }\n            bool _3212 = _3192 >= 0.0f;\n            bool _3218;\n            if (_3212)\n            {\n                _3218 = _3192 < 1.0f;\n            }\n            else\n            {\n                _3218 = _3212;\n            }\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3196 >= 0.0f;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3196 < 1.0f;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            if (_3230)\n            {\n                float4 _3255 = fa_screen_tex.Load(int3(clamp(int2(float2(_3192, _3196) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3258 = _3255.w > 0.5f;\n                bool _3274;\n                if (_3258)\n                {\n                    _3274 = abs(_3154 - _3255.x) <= (((0.00200000009499490261077880859375f * _3154) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3274 = _3258;\n                }\n                if (_3274)\n                {\n                    rt_hit = true;\n                    rt_vis = _3255.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3281 = !rt_hit;\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = _443_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    if (_3288)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3304;\n        if (_443_fa_ct_b.z > 0.5f)\n        {\n            _3304 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3304 = rt_vis;\n        }\n        return _3304;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _4034 = _443_fa_ct_a.x < 0.5f;\n    bool _4041;\n    if (!_4034)\n    {\n        _4041 = _2095_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4041 = _4034;\n    }\n    if (_4041)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4054 = fa_light_texel(param);\n    float _4055 = _4054.y;\n    float len = _4055;\n    if (_4055 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4067 = length(world - _443_fa_camera_pos.xyz);\n    float _4076 = 1.0f - smoothstep(0.5f * _443_fa_ct_b.x, _443_fa_ct_b.x, _4067);\n    if (_4076 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4082 = len;\n    float _4085 = min(_4082, 0.89999997615814208984375f * dist);\n    len = _4085;\n    float _4091 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _4067);\n    float _4096 = _4091 + (0.5f * _4085);\n    float3 _4102 = world + (gn * _4091);\n    float _4104 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _4166;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4120 = (float(k) + _4104) * 0.083333335816860198974609375f;\n        float3 _4128 = _4102 + (l * (_4120 * len));\n        float4 _4134 = float4(_4128, 1.0f);\n        float _4139 = dot(_443_fa_ct_vpw, _4134);\n        if (_4139 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _4157 = float2(dot(_443_fa_ct_vpx, _4134), dot(_443_fa_ct_vpy, _4134)) / _4139.xx;\n        float _4161 = _4157.x * 0.5f;\n        float _4162 = _4161 + 0.5f;\n        if (_443_fa_ct_a.y > 0.5f)\n        {\n            _4166 = (_4157.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _4166 = 0.5f - (_4157.y * 0.5f);\n        }\n        bool _4182 = _4162 < 0.0f;\n        bool _4189;\n        if (!_4182)\n        {\n            _4189 = _4162 >= 1.0f;\n        }\n        else\n        {\n            _4189 = _4182;\n        }\n        bool _4196;\n        if (!_4189)\n        {\n            _4196 = _4166 < 0.0f;\n        }\n        else\n        {\n            _4196 = _4189;\n        }\n        bool _4203;\n        if (!_4196)\n        {\n            _4203 = _4166 >= 1.0f;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        if (_4203)\n        {\n            break;\n        }\n        float4 _4227 = fa_screen_tex.Load(int3(clamp(int2(float2(_4162, _4166) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_4227.w < 0.5f)\n        {\n            continue;\n        }\n        float _4245 = (dot(_443_fa_ct_fwd.xyz, _4128) + _443_fa_ct_fwd.w) - _4227.x;\n        if ((_4245 > _4091) && (_4245 < _4096))\n        {\n            occ = max(occ, (1.0f - (_4120 * _4120)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_4162, 0.5f - _4161), min(_4166, 1.0f - _4166))));\n        }\n    }\n    return 1.0f - (occ * _4076);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _4377 = fa_baked_keep(param);\n    if (_4377 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _6492 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _6492;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _4403 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _6494 = _4403.color;\n    float _6495 = _4403.attenuation;\n    float _6496 = _4403.shadow;\n    bool _4406 = _4403.type == 0;\n    if (_4406 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _4403.direction;\n        float _4417 = fa_shadow_factor(param_5, param_6);\n        _6496 = _4417;\n        _6494 *= _4417;\n    }\n    else\n    {\n        bool _4428 = _4403.type != 0;\n        bool _4434;\n        if (_4428)\n        {\n            _4434 = _6495 > 0.0f;\n        }\n        else\n        {\n            _4434 = _4428;\n        }\n        if (_4434)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _4403.direction;\n            float _4453 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6496 = _4453;\n            _6494 *= _4453;\n        }\n    }\n    bool _4463 = _443_fa_ct_a.x > 0.5f;\n    bool _4469;\n    if (_4463)\n    {\n        _4469 = _6495 > 0.0f;\n    }\n    else\n    {\n        _4469 = _4463;\n    }\n    if (_4469)\n    {\n        float _4476;\n        if (_4406)\n        {\n            _4476 = 1000000000.0f;\n        }\n        else\n        {\n            _4476 = _4403._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _4403.direction;\n        float param_18 = _4476;\n        float _4494 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6496 *= _4494;\n        _6494 *= _4494;\n    }\n    float _4507 = _6495;\n    float _4508 = _4507 * _4377;\n    _6495 = _4508;\n    float3 _4512 = _6494;\n    float3 _4513 = _4512 * _4377;\n    _6494 = _4513;\n    LightSample _6511 = { _4403.direction, _4513, _4508, _6496, _4403._distance, _4403.type };\n    return _6511;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4527;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _4527 = 1.0f;\n    }\n    else\n    {\n        _4527 = _4533_dark;\n    }\n    return (s.albedo * l.color) * _4527;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2095_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3054 = int(_2095_fa_shadow_cfg.x + 0.5f);\n    float _3064 = dot(world - _2095_fa_shadow_eye.xyz, _2095_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3069 = _3054 > 0;\n    bool _3078;\n    if (_3069)\n    {\n        int param = _3054 - 1;\n        _3078 = _3064 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3078 = _3069;\n    }\n    if (_3078)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3084 = _3054 > 1;\n        bool _3091;\n        if (_3084)\n        {\n            _3091 = _3064 > _2095_fa_shadow_split.x;\n        }\n        else\n        {\n            _3091 = _3084;\n        }\n        if (_3091)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3097 = _3054 > 2;\n        bool _3104;\n        if (_3097)\n        {\n            _3104 = _3064 > _2095_fa_shadow_split.y;\n        }\n        else\n        {\n            _3104 = _3097;\n        }\n        if (_3104)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3110 = _3054 > 3;\n        bool _3117;\n        if (_3110)\n        {\n            _3117 = _3064 > _2095_fa_shadow_split.z;\n        }\n        else\n        {\n            _3117 = _3110;\n        }\n        if (_3117)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _4614 = int2(frag) & int2(3, 3);\n    int _4617 = _4614.x;\n    int _4620 = _4614.y;\n    int _4621 = _4620 & 1;\n    int _4634 = _4620 >> 1;\n    return (float((4 * ((2 * ((_4617 & 1) ^ _4621)) + _4621)) + ((2 * ((_4617 >> 1) ^ _4634)) + _4634)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _4657 = _443_fa_retro.z > 0.5f;\n    if (_4657)\n    {\n        float3 param = c;\n        float3 _4662 = fa_linear_to_srgb(param);\n        c = _4662;\n    }\n    float _4667 = exp2(_443_fa_retro.x) - 1.0f;\n    float _4672;\n    if (_443_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _4672 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4672 = 0.5f;\n    }\n    c = floor((c * _4667) + _4672.xxx) / _4667.xxx;\n    if (_4657)\n    {\n        float3 param_2 = c;\n        float3 _4698 = fa_srgb_to_linear(param_2);\n        c = _4698;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _6285 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6285 = -_6285;\n    }\n    float2 param = fa_uv;\n    float2 _5824 = fa_retro_uv(param);\n    float3 _5834 = normalize(_443_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _6298 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n    SurfaceInput param_2 = _6298;\n    Surface _5842 = fa_standard_surface(param_2);\n    float3 _6316 = _5842.albedo;\n    float _6317 = _5842.alpha;\n    float3 _6318 = _5842.normal;\n    float _6319 = _5842.metallic;\n    float _6320 = _5842.roughness;\n    float _6321 = _5842.occlusion;\n    float3 _6322 = _5842.emission;\n    float _6323 = _5842.clearcoat;\n    float _6324 = _5842.clearcoat_roughness;\n    float3 _6325 = _5842.sheen_color;\n    float _6326 = _5842.sheen_roughness;\n    float _6327 = _5842.anisotropy;\n    float _6328 = _5842.anisotropy_rotation;\n    float _6329 = _5842.specular;\n    float _6330 = _5842.ior;\n    float3 _6331 = _5842.specular_color;\n    float _6332 = _5842.transmission;\n    float _6333 = _5842.thickness;\n    float3 _6334 = _5842.attenuation_color;\n    float _6335 = _5842.attenuation_distance;\n    float _6336 = _5842.hair;\n    float _6337 = _5842.hair_shift;\n    float _6338 = _5842.hair_secondary_shift;\n    float3 _6339 = _5842.hair_secondary_color;\n    float _6340 = _5842.hair_wrap;\n    float2 _6341 = _5842.hair_flow;\n    SurfaceInput _6306 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n    SurfaceInput param_3 = _6306;\n    Surface param_4 = _5842;\n    surface(param_3, param_4);\n    _6316 = param_4.albedo;\n    _6317 = param_4.alpha;\n    _6318 = param_4.normal;\n    _6319 = param_4.metallic;\n    _6320 = param_4.roughness;\n    _6321 = param_4.occlusion;\n    _6322 = param_4.emission;\n    _6323 = param_4.clearcoat;\n    _6324 = param_4.clearcoat_roughness;\n    _6325 = param_4.sheen_color;\n    _6326 = param_4.sheen_roughness;\n    _6327 = param_4.anisotropy;\n    _6328 = param_4.anisotropy_rotation;\n    _6329 = param_4.specular;\n    _6330 = param_4.ior;\n    _6331 = param_4.specular_color;\n    _6332 = param_4.transmission;\n    _6333 = param_4.thickness;\n    _6334 = param_4.attenuation_color;\n    _6335 = param_4.attenuation_distance;\n    _6336 = param_4.hair;\n    _6337 = param_4.hair_shift;\n    _6338 = param_4.hair_secondary_shift;\n    _6339 = param_4.hair_secondary_color;\n    _6340 = param_4.hair_wrap;\n    _6341 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _6285;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6316 = param_7;\n    _6318 = param_8;\n    float3 result;\n    if (_443_fa_emissive.w > 0.5f)\n    {\n        result = _6316;\n    }\n    else\n    {\n        float3 _5881 = _6318;\n        float3 _5882 = normalize(_5881);\n        _6318 = _5882;\n        float3 param_9 = _5882;\n        float3 lit = (fa_indirect_diffuse(param_9) * _6316) * _6321;\n        int _5901 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5901; ln++)\n        {\n            int param_10 = ln;\n            int _5914 = fa_cl_light(param_10);\n            int param_11 = _5914;\n            if (fa_baked_keep(param_11) <= 0.0f)\n            {\n                continue;\n            }\n            int param_12 = _5914;\n            float3 param_13 = fa_world_pos;\n            float3 param_14 = _6285;\n            LightSample _5930 = fa_light_shadowed(param_12, param_13, param_14);\n            SurfaceInput _6314 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n            SurfaceInput param_15 = _6314;\n            Surface _6447 = { _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334, _6335, _6336, _6337, _6338, _6339, _6340, _6341 };\n            Surface param_16 = _6447;\n            LightSample param_17 = _5930;\n            lit += light(param_15, param_16, param_17);\n        }\n        result = lit;\n    }\n    float3 _5945 = result;\n    float3 _5946 = _5945 + _6322;\n    result = _5946;\n    float3 param_18 = _5946;\n    float3 param_19 = fa_world_pos;\n    result = fa_shadow_debug(param_18, param_19);\n    bool _5955 = _443_fa_fog.w > 0.0f;\n    bool _5962;\n    if (!_5955)\n    {\n        _5962 = _443_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _5962 = _5955;\n    }\n    if (_5962)\n    {\n        float3 _5971 = fa_world_pos - _443_fa_camera_pos.xyz;\n        float _5977 = dot(_5971, _443_fa_fog_c.xyz);\n        bool _5981 = _443_fa_fog_c.w > 0.5f;\n        float _5982;\n        if (_5981)\n        {\n            _5982 = _5977;\n        }\n        else\n        {\n            _5982 = length(_5971);\n        }\n        float _5994 = _5982 - _443_fa_fog_b.x;\n        if (_5994 > 0.0f)\n        {\n            float _6003 = _443_fa_fog.w * _5994;\n            float tau = _6003 * _6003;\n            if (_443_fa_fog_b.y > 0.0f)\n            {\n                float _6019;\n                if (_5981)\n                {\n                    _6019 = fa_world_pos.y - (_443_fa_fog_c.y * _5977);\n                }\n                else\n                {\n                    _6019 = _443_fa_camera_pos.y;\n                }\n                float _6040 = lerp(_6019, fa_world_pos.y, clamp(_443_fa_fog_b.x / _5982, 0.0f, 1.0f));\n                float _6044 = fa_world_pos.y - _6040;\n                float _6049 = _6040 - _443_fa_fog_b.z;\n                float _6054 = fa_world_pos.y - _443_fa_fog_b.z;\n                bool _6057 = _6049 <= 0.0f;\n                bool _6058 = !_6057;\n                bool _6064;\n                if (_6058)\n                {\n                    _6064 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6064 = _6057;\n                }\n                float _6065;\n                if (_6064)\n                {\n                    _6065 = _443_fa_fog_b.y;\n                }\n                else\n                {\n                    _6065 = _443_fa_fog_b.y * exp(-min(_443_fa_fog_b.w * _6049, 80.0f));\n                }\n                bool _6092;\n                if (_6058)\n                {\n                    _6092 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6092 = _6057;\n                }\n                float _6093;\n                if (_6092)\n                {\n                    _6093 = _443_fa_fog_b.y * _6049;\n                }\n                else\n                {\n                    _6093 = (_443_fa_fog_b.y * (1.0f - exp(-min(_443_fa_fog_b.w * _6049, 80.0f)))) / _443_fa_fog_b.w;\n                }\n                bool _6118 = _6054 <= 0.0f;\n                bool _6125;\n                if (!_6118)\n                {\n                    _6125 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6125 = _6118;\n                }\n                float _6126;\n                if (_6125)\n                {\n                    _6126 = _443_fa_fog_b.y * _6054;\n                }\n                else\n                {\n                    _6126 = (_443_fa_fog_b.y * (1.0f - exp(-min(_443_fa_fog_b.w * _6054, 80.0f)))) / _443_fa_fog_b.w;\n                }\n                float _6153;\n                if (abs(_6044) < 0.001000000047497451305389404296875f)\n                {\n                    _6153 = _6065;\n                }\n                else\n                {\n                    _6153 = (_6126 - _6093) / _6044;\n                }\n                tau += (_5994 * max(_6153, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_443_fa_retro.w > 0.5f)\n            {\n                f = clamp((_5982 - _443_fa_retro_b.x) / max(_443_fa_retro_b.y - _443_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _443_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_443_fa_retro.x > 0.0f)\n    {\n        float3 param_20 = result;\n        float3 _6223 = fa_retro_depth(param_20);\n        result = _6223;\n    }\n    fa_frag_color = float4(result, _6317);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_59",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_252",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_443",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2095",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_4533",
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
      }
    },
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _271_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _408 = int(_271_fa_skin_info.y);\n    if (_408 < 0)\n    {\n        return;\n    }\n    int param = _408;\n    float4 _417 = fa_pal_texel(param);\n    int _423 = min(int(_417.x), 64);\n    int _427 = int(_417.y);\n    int _432 = max(int(_417.z), 1);\n    int _436 = int(_417.w);\n    int _439 = _436 & 1;\n    int _440 = 1 + _439;\n    int _444 = _440 + ((_436 >> 1) & 1);\n    if (gl_VertexIndex >= _427)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _484;\n    for (int i = 0; i < _423; i++)\n    {\n        int param_1 = (_408 + 1) + (i >> 1);\n        float4 _479 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _484 = _479.xy;\n        }\n        else\n        {\n            _484 = _479.zw;\n        }\n        int _502 = ((int(_484.x) * _427) + gl_VertexIndex) * _444;\n        int param_2 = _502;\n        int param_3 = _432;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _484.y);\n        if (shading)\n        {\n            if (_439 != 0)\n            {\n                int param_4 = _502 + 1;\n                int param_5 = _432;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _484.y);\n            }\n            if ((_436 & 2) != 0)\n            {\n                int param_6 = _502 + _440;\n                int param_7 = _432;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _484.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _561 = tangent;\n    float3 _563 = _561.xyz + dt;\n    tangent.x = _563.x;\n    tangent.y = _563.y;\n    tangent.z = _563.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights)\n{\n    int _274 = int(_271_fa_skin_info.x);\n    if (_274 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _309 = _274 + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _309;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _309 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _309 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _179 = cross(model[1].xyz, model[2].xyz);\n    float _183 = (dot(model[0].xyz, _179) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _729 = { mul(float4(position, 1.0f), model).xyz, (((_179 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _183, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _183), texcoord0 * _78_fa_uv_scale.xy, color, position };\n    return _729;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _86 = _78_fa_retro.x > 0.0f;\n    bool _94;\n    if (_86)\n    {\n        _94 = p.w > 0.0f;\n    }\n    else\n    {\n        _94 = _86;\n    }\n    if (_94)\n    {\n        float2 _108 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _109 = p;\n        float _112 = p.w;\n        float _123 = p.w;\n        float2 _124 = (floor(((_109.xy / _112.xx) * _108) + 0.5f.xx) / _108) * _123;\n        p.x = _124.x;\n        p.y = _124.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _136;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _136 = uv * p.w;\n    }\n    else\n    {\n        _136 = uv;\n    }\n    return _136;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _736 = _595.world_pos;\n    fa_world_pos = _736;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    float4 param_6 = mul(float4(_736, 1.0f), _78_fa_view_proj);\n    float4 _624 = fa_retro_snap(param_6);\n    float2 param_7 = _595.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = _624;\n}\n\nvoid vert_main()\n{\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    float4x4 param_5 = mul(fa_skin_matrix(param_3, param_4), float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3));\n    float3 param_6 = p;\n    float3 param_7 = n;\n    float4 param_8 = t;\n    float2 param_9 = fa_texcoord0;\n    float4 param_10 = fa_color;\n    fa_shade_vertex(param_5, param_6, param_7, param_8, param_9, param_10);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _443_fa_camera_pos : packoffset(c0);\n    float4 _443_fa_ambient : packoffset(c1);\n    float4 _443_fa_base_color : packoffset(c2);\n    float4 _443_fa_emissive : packoffset(c3);\n    float4 _443_fa_model_emissive : packoffset(c4);\n    float4 _443_fa_pbr : packoffset(c5);\n    float4 _443_fa_maps : packoffset(c6);\n    float4 _443_fa_fog : packoffset(c7);\n    float4 _443_fa_fog_b : packoffset(c8);\n    float4 _443_fa_fog_c : packoffset(c9);\n    float4 _443_fa_counts : packoffset(c10);\n    float4 _443_fa_env_sky : packoffset(c11);\n    float4 _443_fa_env_horizon : packoffset(c12);\n    float4 _443_fa_time : packoffset(c13);\n    float4 _443_fa_cl_vpx : packoffset(c14);\n    float4 _443_fa_cl_vpy : packoffset(c15);\n    float4 _443_fa_cl_vpw : packoffset(c16);\n    float4 _443_fa_cl_fwd : packoffset(c17);\n    float4 _443_fa_cl_grid : packoffset(c18);\n    float4 _443_fa_cl_info : packoffset(c19);\n    float4 _443_fa_layers_a : packoffset(c20);\n    float4 _443_fa_layers_b : packoffset(c21);\n    float4 _443_fa_layers_c : packoffset(c22);\n    float4 _443_fa_layers_d : packoffset(c23);\n    float4 _443_fa_ct_a : packoffset(c24);\n    float4 _443_fa_ct_b : packoffset(c25);\n    float4 _443_fa_ct_vpx : packoffset(c26);\n    float4 _443_fa_ct_vpy : packoffset(c27);\n    float4 _443_fa_ct_vpw : packoffset(c28);\n    float4 _443_fa_ct_fwd : packoffset(c29);\n    float4 _443_fa_tr_a : packoffset(c30);\n    float4 _443_fa_tr_b : packoffset(c31);\n    float4 _443_fa_probe_sh[9] : packoffset(c32);\n    float4 _443_fa_atlas : packoffset(c41);\n    float4 _443_fa_rpa_tile : packoffset(c42);\n    float4 _443_fa_rpa_pos : packoffset(c43);\n    float4 _443_fa_rpa_bx : packoffset(c44);\n    float4 _443_fa_rpa_by : packoffset(c45);\n    float4 _443_fa_rpa_bz : packoffset(c46);\n    float4 _443_fa_rpb_tile : packoffset(c47);\n    float4 _443_fa_rpb_pos : packoffset(c48);\n    float4 _443_fa_rpb_bx : packoffset(c49);\n    float4 _443_fa_rpb_by : packoffset(c50);\n    float4 _443_fa_rpb_bz : packoffset(c51);\n    float4 _443_fa_gi : packoffset(c52);\n    float4 _443_fa_gi_px : packoffset(c53);\n    float4 _443_fa_retro : packoffset(c54);\n    float4 _443_fa_retro_b : packoffset(c55);\n    float4 _443_fa_layers_e : packoffset(c56);\n    float4 _443_fa_layers_f : packoffset(c57);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2095_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2095_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2095_fa_shadow_info[4] : packoffset(c20);\n    float4 _2095_fa_shadow_split : packoffset(c24);\n    float4 _2095_fa_shadow_cfg : packoffset(c25);\n    float4 _2095_fa_shadow_bias : packoffset(c26);\n    float4 _2095_fa_shadow_eye : packoffset(c27);\n    float4 _2095_fa_shadow_fwd : packoffset(c28);\n    float4 _2095_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _4533_dark : packoffset(c0);\n    float _4533_fa_pad0 : packoffset(c0.y);\n    float _4533_fa_pad1 : packoffset(c0.z);\n    float _4533_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _4598;\n    if (_443_fa_retro_b.z > 0.5f)\n    {\n        _4598 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _4598 = uv;\n    }\n    return _4598;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1371 = _443_fa_cl_info.x < 0.0f;\n    bool _1378;\n    if (!_1371)\n    {\n        _1378 = _443_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1378 = _1371;\n    }\n    bool _1386;\n    if (!_1378)\n    {\n        _1386 = _443_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1386 = _1378;\n    }\n    bool _1393;\n    if (!_1386)\n    {\n        _1393 = _443_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1393 = _1386;\n    }\n    bool _1400;\n    if (!_1393)\n    {\n        _1400 = _443_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1400 = _1393;\n    }\n    if (_1400)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1410 = float4(world_pos, 1.0f);\n    float _1416 = dot(_443_fa_cl_vpw, _1410);\n    if (!(_1416 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1438 = float2(dot(_443_fa_cl_vpx, _1410), dot(_443_fa_cl_vpy, _1410)) / _1416.xx;\n    int _1442 = int(_443_fa_cl_grid.x);\n    int _1446 = int(_443_fa_cl_grid.y);\n    int param = (int(_443_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_443_fa_cl_fwd.xyz, world_pos) + _443_fa_cl_fwd.w, _443_fa_cl_grid.w) / _443_fa_cl_grid.w) * _443_fa_cl_grid.z)), 0, int(_443_fa_cl_info.y) - 1) * _1446) + clamp(int(floor(((_1438.y * 0.5f) + 0.5f) * _443_fa_cl_grid.y)), 0, _1446 - 1)) * _1442)) + clamp(int(floor(((_1438.x * 0.5f) + 0.5f) * _443_fa_cl_grid.x)), 0, _1442 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1522 = fa_cluster_texel(param);\n    return int2(int(_1522.x), int(_1522.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _4322 = dot(_443_fa_ct_fwd.xyz, world_pos) + _443_fa_ct_fwd.w;\n    float _4325 = fwidth(_4322);\n    bool _4328 = _443_fa_ct_b.y > 0.5f;\n    bool _4335;\n    if (!_4328)\n    {\n        _4335 = _443_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _4335 = _4328;\n    }\n    if (_4335)\n    {\n        fa_rt_slope = min(1.5f * _4325, 0.100000001490116119384765625f * _4322);\n    }\n    fa_cl_ndir = int(_443_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _4351 = fa_cluster_lookup(param);\n    fa_cl_slot = _4351.x;\n    fa_cl_local = _4351.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _4582 = fa_linear_to_srgb(param);\n        c = _4582;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _4590 = fa_srgb_to_linear(param_1);\n            c = _4590;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _326;\n    if (i.front_facing)\n    {\n        _326 = i.world_normal;\n    }\n    else\n    {\n        _326 = -i.world_normal;\n    }\n    float3 _350 = normalize(i.world_tangent.xyz - (_326 * dot(_326, i.world_tangent.xyz)));\n    float3 _377 = normalize(((_350 * m.x) + ((cross(_326, _350) * i.world_tangent.w) * m.y)) + (_326 * m.z));\n    float3 _380;\n    if (i.front_facing)\n    {\n        _380 = _377;\n    }\n    else\n    {\n        _380 = -_377;\n    }\n    return _380;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param = _443_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _4730 = fa_tex_fix(param_2, param_3);\n    float4 _6718 = base_t;\n    _6718.x = _4730.x;\n    _6718.y = _4730.y;\n    _6718.z = _4730.z;\n    base_t = _6718;\n    float4 _4744 = (_6718 * _443_fa_base_color) * i.vertex_color;\n    float3 _6514 = i.world_normal;\n    float2 _6537 = 0.0f.xx;\n    if (_443_fa_maps.z > 0.5f)\n    {\n        float param_4 = _443_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _4780 = fa_tex_fix(param_6, param_7);\n        float3 m = (_4780 * 2.0f) - 1.0f.xxx;\n        bool _4787 = _443_fa_layers_f.w > 0.5f;\n        bool _4794;\n        if (_4787)\n        {\n            _4794 = _443_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _4794 = _4787;\n        }\n        if (_4794)\n        {\n            _6537 = m.xy;\n        }\n        else\n        {\n            float3 _4803 = m;\n            float2 _4805 = _4803.xy * _443_fa_maps.x;\n            float3 _6726 = _4803;\n            _6726.x = _4805.x;\n            _6726.y = _4805.y;\n            m = _6726;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _6726;\n            _6514 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param_10 = _443_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _4835 = fa_tex_fix(param_12, param_13);\n    float4 _6729 = mrt;\n    _6729.x = _4835.x;\n    _6729.y = _4835.y;\n    _6729.z = _4835.z;\n    mrt = _6729;\n    float4 _4865 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w);\n    float param_14 = _443_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _4865.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _4876 = fa_tex_fix(param_16, param_17);\n    float param_18 = _443_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _443_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _4908 = fa_tex_fix(param_20, param_21);\n    float _6519 = _443_fa_layers_a.x;\n    float _6520 = _443_fa_layers_a.y;\n    float _6523 = _443_fa_layers_a.z;\n    float _6522 = _443_fa_layers_b.w;\n    float _6525 = _443_fa_layers_c.x;\n    if (_443_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_443_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _6519 *= _4876.y;\n            _6520 *= _4876.z;\n            _6522 *= _4865.w;\n        }\n        if (_443_fa_layers_c.z > 1.5f)\n        {\n            _6523 *= mrt.x;\n            _6525 *= mrt.w;\n        }\n    }\n    Surface _6564 = { _4744.xyz, _4744.w, _6514, clamp(_443_fa_pbr.x * _4835.z, 0.0f, 1.0f), clamp(_443_fa_pbr.y * _4835.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_443_fa_maps.y * (_4876.x - 1.0f)), _443_fa_emissive.xyz + (_443_fa_model_emissive.xyz * _4908), _6519, _6520, _443_fa_layers_b.xyz, _6522, _6523, _443_fa_layers_a.w, _6525, _443_fa_layers_c.y, _443_fa_layers_d.xyz, _443_fa_tr_a.x, _443_fa_tr_a.y, _443_fa_tr_b.xyz, _443_fa_tr_a.z, _443_fa_layers_e.x, _443_fa_layers_e.y, _443_fa_layers_e.z, _443_fa_layers_f.xyz, _443_fa_layers_e.w, _6537 };\n    return _6564;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1602 = rect.zw - rect.xy;\n    float2 _1606 = _1602 * atlas;\n    float2 _1610 = ddx * _1606;\n    float2 _1614 = ddy * _1606;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1602), clamp(0.5f * log2(max(max(dot(_1610, _1610), dot(_1614, _1614)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1647 = _443_fa_counts.y < 0.5f;\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = _443_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return;\n    }\n    float3 _1660 = ddx(world_pos);\n    float3 _1663 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1667 = fa_cluster_texel(param);\n    int _1671 = int(_1667.w);\n    if (_1671 < 1)\n    {\n        return;\n    }\n    int _1681 = int(_443_fa_counts.y + 0.5f);\n    int param_1 = _1681;\n    float4 _1685 = fa_light_texel(param_1);\n    float2 _1688 = _1685.yz;\n    int _1692 = int(_1685.w);\n    int param_2 = _1681 + 1;\n    float4 _1697 = fa_light_texel(param_2);\n    float _1698 = _1697.x;\n    int _1704 = int(_443_fa_counts.w + 0.5f) - 1;\n    int _1708 = int(_1667.z);\n    float3 _1973;\n    for (int k = 0; k < _1671; k++)\n    {\n        int _1721 = _1708 + k;\n        int param_3 = _1692 + (_1721 >> 2);\n        int _1738 = (_1681 + 2) + (int(fa_light_texel(param_3)[_1721 & 3]) * 7);\n        int param_4 = _1738 + 6;\n        float4 _1743 = fa_light_texel(param_4);\n        if (((int(_1743.w + 0.5f) >> _1704) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1738;\n        float4 _1758 = fa_light_texel(param_5);\n        int param_6 = _1738 + 1;\n        float4 _1763 = fa_light_texel(param_6);\n        int param_7 = _1738 + 2;\n        float4 _1768 = fa_light_texel(param_7);\n        float3 _1771 = _1758.xyz;\n        float _1776 = dot(_1771, world_pos) + _1758.w;\n        float3 _1778 = _1763.xyz;\n        float _1783 = dot(_1778, world_pos) + _1763.w;\n        float3 _1785 = _1768.xyz;\n        float _1790 = dot(_1785, world_pos) + _1768.w;\n        bool _1795 = abs(_1776) > 0.5f;\n        bool _1803;\n        if (!_1795)\n        {\n            _1803 = abs(_1783) > 0.5f;\n        }\n        else\n        {\n            _1803 = _1795;\n        }\n        bool _1811;\n        if (!_1803)\n        {\n            _1811 = abs(_1790) > 0.5f;\n        }\n        else\n        {\n            _1811 = _1803;\n        }\n        if (_1811)\n        {\n            continue;\n        }\n        float _1826 = clamp(dot(geo_normal, normalize(_1785)) * _1743.z, 0.0f, 1.0f);\n        if (_1826 <= 0.0f)\n        {\n            continue;\n        }\n        float _1846 = (clamp((0.5f - abs(_1790)) * 10.0f, 0.0f, 1.0f) * _1826) * _1743.x;\n        float2 _1854 = float2(_1776 + 0.5f, 0.5f - _1783);\n        float2 _1864 = float2(dot(_1771, _1660), dot(_1778, _1660));\n        float2 _1874 = float2(dot(_1771, _1663), dot(_1778, _1663));\n        int param_8 = _1738 + 5;\n        float4 _1879 = fa_light_texel(param_8);\n        int param_9 = _1738 + 3;\n        float4 _1884 = fa_light_texel(param_9);\n        int param_10 = _1738 + 4;\n        float4 _1889 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _1879.xyz;\n        bool _1899 = _1884.z > _1884.x;\n        if (_1899)\n        {\n            float4 param_11 = _1884;\n            float2 param_12 = _1854;\n            float2 param_13 = _1688;\n            float2 param_14 = _1864;\n            float2 param_15 = _1874;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1698 > 0.5f) && (_1698 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1925 = fa_dc_to_linear(param_16);\n                float4 _6614 = tx;\n                _6614.x = _1925.x;\n                _6614.y = _1925.y;\n                _6614.z = _1925.z;\n                tx = _6614;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_1846 * tex_a) * _1879.w, 0.0f, 1.0f).xxx);\n        if (_1889.z > _1889.x)\n        {\n            float4 param_17 = _1889;\n            float2 param_18 = _1854;\n            float2 param_19 = _1688;\n            float2 param_20 = _1864;\n            float2 param_21 = _1874;\n            float4 _1969 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1698 > 1.5f)\n            {\n                float3 param_22 = _1969.xyz;\n                float3 _1979 = fa_dc_to_srgb(param_22);\n                _1973 = _1979;\n            }\n            else\n            {\n                _1973 = _1969.xyz;\n            }\n            float3 _1988 = (_1973 * 2.0f) - 1.0f.xxx;\n            float2 _1993 = _1988.xy * _1743.y;\n            float3 _2015 = (normalize(_1771) * _1993.x) + (normalize(_1778) * _1993.y);\n            float3 _2018 = normalize(normal);\n            normal = normalize(lerp(_2018, normalize((_2018 * max(_1988.z, 0.0500000007450580596923828125f)) + (_2015 - (_2018 * dot(_2018, _2015)))), clamp(_1846 * (_1899 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _3844_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _3844_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_443_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _3785 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _3785;\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _3894 = (1.0f - _443_fa_rpa_tile.w) - _443_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _3900 = _443_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_3894 > 0.0005000000237487256526947021484375f)\n    {\n        if (_3900)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _443_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _3894;\n            }\n        }\n        else\n        {\n            amb = _443_fa_ambient.xyz * _3894;\n        }\n    }\n    bool _3952 = _443_fa_rpa_tile.w > 0.0f;\n    if (_3952)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _443_fa_rpa_tile.xy;\n            float param_4 = _443_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _443_fa_rpa_tile.w);\n        }\n    }\n    bool _3983 = _443_fa_rpb_tile.w > 0.0f;\n    if (_3983)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _443_fa_rpb_tile.xy;\n            float param_7 = _443_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _443_fa_rpb_tile.w);\n        }\n    }\n    if ((_3900 || _3952) || _3983)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _3805 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _3808 = _3805.x;\n    float _3810 = _3805.z;\n    float2 e = float2(_3808, _3810);\n    if (_3805.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_3810)) * ((_3808 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_3808)) * ((_3810 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _5038 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _5043 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _5048 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _5053 = fa_light_texel(param_3);\n    bool _5056 = _5053.z < 0.5f;\n    bool _5064;\n    if (!_5056)\n    {\n        _5064 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _5064 = _5056;\n    }\n    if (_5064)\n    {\n        return 0.0f.xxx;\n    }\n    float _5071 = max(_5038.w, 9.9999997473787516355514526367188e-05f);\n    float3 _5074 = _5043.xyz;\n    float3 _5078 = _5038.xyz;\n    float3 _5082 = (fa_world_pos - _5078) / _5071.xxx;\n    float3 _5091 = min(_5082 + 0.5f.xxx, (_5074 - 0.5f.xxx) - _5082);\n    float _5100 = min(_5091.x, min(_5091.y, _5091.z));\n    if (!(_5100 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _5115 = _5074 - 1.0f.xxx;\n    float3 _5116 = clamp(_5082, 0.0f.xxx, _5115);\n    float3 _5124 = min(floor(_5116), max(_5074 - 2.0f.xxx, 0.0f.xxx));\n    float3 _5128 = _5116 - _5124;\n    float3 _5140 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _5071));\n    int _5145 = int(_5048.y + 0.5f);\n    float _5150 = 0.3257350027561187744140625f * n.y;\n    float _5154 = 0.3257350027561187744140625f * n.z;\n    float _5158 = 0.3257350027561187744140625f * n.x;\n    float _5165 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _5172 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _5181 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _5188 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _5201 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _5208 = 8 + int(_5053.w);\n    float _5235;\n    float _5248;\n    float _5262;\n    for (int k = 0; k < _5208; k++)\n    {\n        float _5221 = float(k & 1);\n        float _5225 = float((k >> 1) & 1);\n        float _5229 = float((k >> 2) & 1);\n        if (_5221 > 0.5f)\n        {\n            _5235 = _5128.x;\n        }\n        else\n        {\n            _5235 = 1.0f - _5128.x;\n        }\n        if (_5225 > 0.5f)\n        {\n            _5248 = _5128.y;\n        }\n        else\n        {\n            _5248 = 1.0f - _5128.y;\n        }\n        if (_5229 > 0.5f)\n        {\n            _5262 = _5128.z;\n        }\n        else\n        {\n            _5262 = 1.0f - _5128.z;\n        }\n        float _5272 = (_5235 * _5248) * _5262;\n        if (!(_5272 > 0.0f))\n        {\n            continue;\n        }\n        float3 _5285 = min(_5124 + float3(_5221, _5225, _5229), _5115);\n        int _5305 = int(((_5048.x + _5285.x) + (_5043.x * (_5285.y + (_5043.y * _5285.z)))) + 0.5f);\n        float2 _5320 = float2(float(_5305 % _5145) * 10.0f, 1024.0f + (float(_5305 / _5145) * 11.0f));\n        float2 param_4 = _5320 + float2(9.5f, 10.5f);\n        float4 _5328 = fa_gi_fetch(param_4);\n        bool _5331 = _5328.y < 0.5f;\n        bool _5340;\n        if (!_5331)\n        {\n            _5340 = _5328.x > _5053.y;\n        }\n        else\n        {\n            _5340 = _5331;\n        }\n        if (_5340)\n        {\n            continue;\n        }\n        float3 _5352 = _5140 - (_5078 + (_5285 * _5071));\n        float _5355 = length(_5352);\n        float3 _5361 = _5352 / max(_5355, 9.9999997473787516355514526367188e-05f).xxx;\n        float _5371 = max(9.9999997473787516355514526367188e-05f, (dot(-_5361, n) + 1.0f) * 0.5f);\n        float w = _5272 * (_5371 * _5371);\n        float3 param_5 = _5361;\n        float2 param_6 = (_5320 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _5391 = fa_gi_fetch(param_6);\n        float _5398 = _5355 / max(_5048.z, 9.9999997473787516355514526367188e-05f);\n        float _5401 = _5391.x;\n        if (_5398 > _5401)\n        {\n            float _5414 = max(_5391.y - (_5401 * _5401), 0.0f);\n            float _5419 = _5398 - _5401;\n            float _5428 = _5414 / max(_5414 + (_5419 * _5419), 9.9999999600419720025001879548654e-13f);\n            w *= ((_5428 * _5428) * _5428);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _5320 + float2(0.5f, 10.5f);\n        float2 param_8 = _5320 + float2(1.5f, 10.5f);\n        float2 param_9 = _5320 + float2(2.5f, 10.5f);\n        float2 param_10 = _5320 + float2(3.5f, 10.5f);\n        float2 param_11 = _5320 + float2(4.5f, 10.5f);\n        float2 param_12 = _5320 + float2(5.5f, 10.5f);\n        float2 param_13 = _5320 + float2(6.5f, 10.5f);\n        float2 param_14 = _5320 + float2(7.5f, 10.5f);\n        float2 param_15 = _5320 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _5150)) + (fa_gi_fetch(param_9).xyz * _5154)) + (fa_gi_fetch(param_10).xyz * _5158)) + (fa_gi_fetch(param_11).xyz * _5165)) + (fa_gi_fetch(param_12).xyz * _5172)) + (fa_gi_fetch(param_13).xyz * _5181)) + (fa_gi_fetch(param_14).xyz * _5188)) + (fa_gi_fetch(param_15).xyz * _5201)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_5100 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _5556;\n    if (_443_fa_gi.z > 0.5f)\n    {\n        _5556 = _5053.x;\n    }\n    else\n    {\n        _5556 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_5048.w * _5556);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _5580 = normalize(_443_fa_camera_pos.xyz - fa_world_pos);\n    int _5585 = int(_443_fa_gi.x + 0.5f);\n    int _5590 = int(_443_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _5590) && (k < 8); k++)\n    {\n        int param = _5585 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _5580;\n        float3 _5615 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _5620 = param_3 * left;\n        acc += (_5615 * _5620);\n        left -= _5620;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_443_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _5649 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _5649;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_443_fa_gi_px.x > 0.5f)\n    {\n        float4 _5691 = float4(fa_world_pos, 1.0f);\n        float2 _5710 = float2(dot(_443_fa_ct_vpx, _5691), dot(_443_fa_ct_vpy, _5691)) / max(dot(_443_fa_ct_vpw, _5691), 9.9999997473787516355514526367188e-05f).xx;\n        float _5719;\n        if (_443_fa_ct_a.y > 0.5f)\n        {\n            _5719 = (_5710.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5719 = 0.5f - (_5710.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_5710.x * 0.5f) + 0.5f, _5719) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_443_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _443_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_443_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_443_fa_cl_info.x) + int(_443_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_443_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _4292;\n    if (fa_lm.z > 0.5f)\n    {\n        _4292 = 0.0f;\n    }\n    else\n    {\n        _4292 = 1.0f - clamp(_443_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _4303 = _4292 < 1.0f;\n    bool _4309;\n    if (_4303)\n    {\n        int param = li;\n        _4309 = fa_light_baked(param);\n    }\n    else\n    {\n        _4309 = _4303;\n    }\n    return _4309 ? _4292 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _621 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _634 = (c - (ru * hx)) - p;\n        float3 _640 = ru * (2.0f * hx);\n        float _646 = max(dot(_640, _640), 9.9999999392252902907785028219223e-09f);\n        float _650 = dot(_634, _640);\n        float t = clamp((-_650) / _646, 0.0f, 1.0f);\n        if (_621)\n        {\n            float _665 = dot(r, _640);\n            float _671 = _646 - (_665 * _665);\n            if (abs(_671) > (9.9999997473787516355514526367188e-06f * _646))\n            {\n                t = clamp(((dot(r, _634) * _665) - _650) / _671, 0.0f, 1.0f);\n            }\n        }\n        return (p + _634) + (_640 * t);\n    }\n    float3 q = p;\n    float _703 = dot(r, axis);\n    bool _711;\n    if (_621)\n    {\n        _711 = abs(_703) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _711 = _621;\n    }\n    if (_711)\n    {\n        float _721 = dot(c - p, axis) / _703;\n        if (_721 > 0.0f)\n        {\n            q = p + (r * _721);\n        }\n    }\n    float3 _734 = q - c;\n    float2 xy = float2(dot(_734, ru), dot(_734, uu));\n    if (shape > 0.5f)\n    {\n        float _749 = length(xy);\n        if (_749 > hx)\n        {\n            xy *= (hx / _749);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _502_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _502_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _541 = dot(d, right);\n    float _545 = dot(d, up);\n    float _556;\n    if (((_541 * _541) + (_545 * _545)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _556 = atan2(_545, _541) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _556 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_556 - floor(_556)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _392 = abs(d);\n    float _394 = _392.x;\n    float _396 = _392.y;\n    bool _397 = _394 >= _396;\n    bool _405;\n    if (_397)\n    {\n        _405 = _394 >= _392.z;\n    }\n    else\n    {\n        _405 = _397;\n    }\n    int _406;\n    if (_405)\n    {\n        _406 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _420;\n        if (_396 >= _392.z)\n        {\n            _420 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _420 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _406 = _420;\n    }\n    return _406;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _787 = fa_light_base(param);\n    bool _791 = _443_fa_ambient.w > 4.5f;\n    int param_1 = _787;\n    float4 _795 = fa_light_texel(param_1);\n    int param_2 = _787 + 1;\n    float4 _800 = fa_light_texel(param_2);\n    float _803 = _800.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _815 = _791 && (_803 > 2.5f);\n    fa_light_is_area = _815;\n    bool _817 = _803 < 0.5f;\n    float3 l;\n    if (_817)\n    {\n        l = normalize(_795.xyz);\n        if (_791)\n        {\n            int param_3 = _787 + 6;\n            float4 _831 = fa_light_texel(param_3);\n            if (_831.z > 0.5f)\n            {\n                int param_4 = _787 + 4;\n                float4 _841 = fa_light_texel(param_4);\n                int param_5 = _787 + 5;\n                float4 _846 = fa_light_texel(param_5);\n                float2 param_6 = _831.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _841.xyz) * _841.w, (-dot(world_pos, _846.xyz)) * _846.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _876 = _795.xyz;\n        float3 _878 = _876 - world_pos;\n        float3 to_light = _878;\n        float _881 = length(_878);\n        float reach = _881;\n        bool front = true;\n        if (_815)\n        {\n            int param_8 = _787 + 7;\n            reach = max(_881 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _787 + 4;\n            float4 _905 = fa_light_texel(param_9);\n            int param_10 = _787 + 5;\n            float4 _910 = fa_light_texel(param_10);\n            int param_11 = _787 + 6;\n            float4 _915 = fa_light_texel(param_11);\n            float _916 = _915.w;\n            int param_12 = _787 + 2;\n            float3 _923 = normalize(fa_light_texel(param_12).xyz);\n            bool _925 = _916 > 1.5f;\n            bool _933;\n            if (!_925)\n            {\n                _933 = dot(_923, to_light) < 0.0f;\n            }\n            else\n            {\n                _933 = _925;\n            }\n            front = _933;\n            float3 r = 0.0f.xxx;\n            float3 _942 = _443_fa_camera_pos.xyz - world_pos;\n            bool _946 = dot(n, n) > 0.5f;\n            bool _954;\n            if (_946)\n            {\n                _954 = dot(_942, _942) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _954 = _946;\n            }\n            if (_954)\n            {\n                r = reflect(-normalize(_942), normalize(n));\n            }\n            float3 param_13 = _876;\n            float3 param_14 = _923;\n            float3 param_15 = _905.xyz;\n            float3 param_16 = _910.xyz;\n            float param_17 = _905.w;\n            float param_18 = _910.w;\n            float param_19 = _916;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _990 = length(to_light);\n        dist = _990;\n        l = to_light / max(_990, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1004 = reach / max(_795.w, 0.001000000047497451305389404296875f);\n        float _1010 = clamp(1.0f - (_1004 * _1004), 0.0f, 1.0f);\n        float _1012;\n        if (front)\n        {\n            _1012 = _1010 * _1010;\n        }\n        else\n        {\n            _1012 = 0.0f;\n        }\n        atten = _1012;\n        bool _1023 = _803 < 2.5f;\n        if ((_803 > 1.5f) && _1023)\n        {\n            int param_22 = _787 + 2;\n            float4 _1031 = fa_light_texel(param_22);\n            float _1041 = _1031.w;\n            int param_23 = _787 + 3;\n            float4 _1046 = fa_light_texel(param_23);\n            float _1047 = _1046.x;\n            float cos_inner = _1047;\n            if (_1047 > 1.5f)\n            {\n                cos_inner = lerp(_1041, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1041, cos_inner, dot(-l, normalize(_1031.xyz)));\n        }\n        if (_791 && (_803 < 1.5f))\n        {\n            int param_24 = _787 + 6;\n            float4 _1071 = fa_light_texel(param_24);\n            if (_1071.z > 0.5f)\n            {\n                float3 _1079 = -to_light;\n                int param_25 = _787 + 4;\n                int param_26 = _787 + 5;\n                float3 _1093 = fa_light_texel(param_25).xyz;\n                float3 _1097 = fa_light_texel(param_26).xyz;\n                float3 _1106 = float3(dot(_1079, _1093), dot(_1079, _1097), dot(_1079, cross(_1093, _1097)));\n                float3 param_27 = _1106;\n                int _1110 = fa_cube_face(param_27);\n                int param_28 = _1110;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1137 = float2(dot(_1106, cross(param_29, param_30)), dot(_1106, param_30)) / max(dot(_1106, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1141 = _1110 / 3;\n                float2 param_31 = _1071.xy + (float2(float(_1110 - (_1141 * 3)), float(_1141)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1137.x), 0.5f - (0.5f * _1137.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _787 + 7;\n            float4 _1171 = fa_light_texel(param_33);\n            if (_1171.z > 0.5f)\n            {\n                int param_34 = _787 + 2;\n                int param_35 = _787 + 4;\n                int param_36 = _787 + 5;\n                float2 param_37 = _1171.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_791 && _1023)\n            {\n                int param_42 = _787 + 6;\n                float4 _1218 = fa_light_texel(param_42);\n                int param_43 = _787 + 7;\n                float4 _1223 = fa_light_texel(param_43);\n                bool _1226 = _1218.z > 0.5f;\n                bool _1233;\n                if (!_1226)\n                {\n                    _1233 = _1223.z > 0.5f;\n                }\n                else\n                {\n                    _1233 = _1226;\n                }\n                if (_1233)\n                {\n                    int param_44 = _787 + 2;\n                    float4 _1240 = fa_light_texel(param_44);\n                    float3 _1244 = normalize(_1240.xyz);\n                    int param_45 = _787 + 4;\n                    float4 _1249 = fa_light_texel(param_45);\n                    int param_46 = _787 + 5;\n                    float4 _1254 = fa_light_texel(param_46);\n                    if (_1226)\n                    {\n                        float3 _1262 = -to_light;\n                        float _1269 = _1240.w;\n                        float _1285 = 0.5f / max(dot(_1262, _1244) * (sqrt(max(1.0f - (_1269 * _1269), 0.0f)) / max(_1269, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1218.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1262, _1249.xyz) * _1285), 0.5f - (dot(_1262, _1254.xyz) * _1285));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1223.z > 0.5f)\n                    {\n                        float2 param_49 = _1223.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1244;\n                        float3 param_52 = _1249.xyz;\n                        float3 param_53 = _1254.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _6468 = _800.xyz * atten;\n    if (_791)\n    {\n        _6468 *= fa_light_tint;\n    }\n    int _1353;\n    if (_817)\n    {\n        _1353 = 0;\n    }\n    else\n    {\n        _1353 = ((_803 > 1.5f) && (_803 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _6479 = { l, _6468, atten, 1.0f, dist, _1353 };\n    return _6479;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3327 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3330 = _3327.w > 0.5f;\n    bool _3340;\n    if (_3330)\n    {\n        _3340 = abs(d - _3327.x) <= tol;\n    }\n    else\n    {\n        _3340 = _3330;\n    }\n    if (_3340)\n    {\n        best = min(best, mod(floor(_3327.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2142 = fa_shadow_depth(param, param_1);\n    float _2146;\n    if (conv.x < 0.5f)\n    {\n        _2146 = _2142;\n    }\n    else\n    {\n        _2146 = (conv.y * conv.z) / (conv.z - (_2142 * (conv.z - conv.y)));\n    }\n    return _2146;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2192 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2198 = float2(cos(_2192), sin(_2192));\n    float2 dir = _2198;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2207;\n        if (k < 0.0f)\n        {\n            _2207 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2207 = k;\n        }\n        float _2226 = clamp((_2207 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2245 = sqrt((float(i) + 0.5f) * 0.0625f) * _2226;\n            float2 param_3 = uv + (dir * (_2095_fa_shadow_bias.zw * _2245));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2259 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2259 < (zr - (_2245 * plane)))\n            {\n                sum += _2259;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2287 = sum / cnt;\n        float _2297;\n        if (k < 0.0f)\n        {\n            _2297 = (-k) / max(_2287, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2297 = k;\n        }\n        radius = clamp(((max(zr - _2287, 0.0f) * unit) * _2297) / texel_m, 1.5f, 16.0f);\n        dir = _2198;\n    }\n    float lit = 0.0f;\n    int _2323 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2323; i_1++)\n    {\n        float _2342 = sqrt((float(i_1) + 0.5f) / float(_2323)) * radius;\n        float2 param_7 = uv + (dir * (_2095_fa_shadow_bias.zw * _2342));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2342 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2323);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2547 = _443_fa_pbr.z < 0.5f;\n    bool _2554;\n    if (!_2547)\n    {\n        _2554 = _2095_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2554 = _2547;\n    }\n    if (_2554)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2567 = fa_light_texel(param);\n    float _2568 = _2567.x;\n    if (_2568 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2577 = int(_2568 + 0.5f);\n    int param_1 = _2577;\n    float4 _2581 = fa_light_texel(param_1);\n    int param_2 = _2577 + 1;\n    float4 _2586 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2589 = _2581.y;\n    if (_2589 > 0.0f)\n    {\n        float _2606 = 1.0f - smoothstep(0.75f * _2589, _2589, length(world - _2095_fa_shadow_eye.xyz));\n        fade = _2606;\n        if (_2606 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2581.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2630 = (_2577 + 2) + (face * 6);\n    int param_4 = _2630;\n    int param_5 = _2630 + 1;\n    int param_6 = _2630 + 3;\n    float4 _2644 = fa_light_texel(param_6);\n    int param_7 = _2630 + 4;\n    float4 _2649 = fa_light_texel(param_7);\n    int param_8 = _2630 + 5;\n    float4 _2654 = fa_light_texel(param_8);\n    float _2666 = _2654.x * max(dot(_2644, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2671 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2694 = clamp(dot(n, _2644.xyz), -1.0f, 1.0f);\n    float _2713 = min(sqrt(1.0f - (_2694 * _2694)) / max(abs(dot(n, world - lpos)) / max(dot(_2644, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2716 = _2586.y;\n    float _2718;\n    if (_2716 > 0.0f)\n    {\n        _2718 = _2716;\n    }\n    else\n    {\n        _2718 = 1.5f * _2666;\n    }\n    float4 _2738 = float4(world + (n * (_2718 * sqrt(1.0f - (_2671 * _2671)))), 1.0f);\n    float _2742 = dot(_2644, _2738);\n    float _2745 = _2654.y;\n    if (_2742 < _2745)\n    {\n        return 1.0f;\n    }\n    float2 _2760 = float2(dot(fa_light_texel(param_4), _2738), dot(fa_light_texel(param_5), _2738)) / _2742.xx;\n    float _2762 = _2760.x;\n    bool _2765 = _2762 < _2649.x;\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2762 > _2649.z;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2760.y < _2649.y;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2792;\n    if (!_2783)\n    {\n        _2792 = _2760.y > _2649.w;\n    }\n    else\n    {\n        _2792 = _2783;\n    }\n    if (_2792)\n    {\n        return 1.0f;\n    }\n    float _2798 = _2586.x;\n    float _2800;\n    if (_2798 > 0.0f)\n    {\n        _2800 = _2798;\n    }\n    else\n    {\n        _2800 = 1.5f * _2666;\n    }\n    float2 param_9 = _2760;\n    float4 param_10 = _2649;\n    float param_11 = _2742 - (_2800 * (1.0f + (0.5f * _2713)));\n    float param_12 = _2666;\n    float param_13 = 1.0f;\n    float param_14 = _2654.z * 0.25f;\n    float param_15 = (_2666 * min(_2713, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _2745, _2654.z);\n    int param_17 = int(_2581.z + 0.5f);\n    float param_18 = _2581.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3360 = _443_fa_ct_b.w > 0.5f;\n    bool _3366;\n    if (_3360)\n    {\n        _3366 = _443_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3366 = _3360;\n    }\n    bool _3372;\n    if (_3366)\n    {\n        _3372 = _2095_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3372 = _3366;\n    }\n    if (_3372)\n    {\n        int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3384 = fa_light_texel(param);\n        float _3385 = _3384.z;\n        if (_3385 > 0.5f)\n        {\n            traced = true;\n            float _3398 = dot(_443_fa_ct_fwd.xyz, world) + _443_fa_ct_fwd.w;\n            float _3404 = ((0.00200000009499490261077880859375f * _3398) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3410 = float4(world, 1.0f);\n            float _3415 = dot(_443_fa_ct_vpw, _3410);\n            if (_3415 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3432 = float2(dot(_443_fa_ct_vpx, _3410), dot(_443_fa_ct_vpy, _3410)) / _3415.xx;\n                float _3437 = (_3432.x * 0.5f) + 0.5f;\n                float _3441;\n                if (_443_fa_ct_a.y > 0.5f)\n                {\n                    _3441 = (_3432.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3441 = 0.5f - (_3432.y * 0.5f);\n                }\n                bool _3457 = _3437 >= 0.0f;\n                bool _3463;\n                if (_3457)\n                {\n                    _3463 = _3437 < 1.0f;\n                }\n                else\n                {\n                    _3463 = _3457;\n                }\n                bool _3469;\n                if (_3463)\n                {\n                    _3469 = _3441 >= 0.0f;\n                }\n                else\n                {\n                    _3469 = _3463;\n                }\n                bool _3475;\n                if (_3469)\n                {\n                    _3475 = _3441 < 1.0f;\n                }\n                else\n                {\n                    _3475 = _3469;\n                }\n                if (_3475)\n                {\n                    int2 _3482 = int2(_443_fa_ct_a.zw);\n                    int2 _3493 = clamp(int2(float2(_3437, _3441) * _443_fa_ct_a.zw), int2(0, 0), _3482 - int2(1, 1));\n                    float _3497;\n                    if (_3385 < 1.5f)\n                    {\n                        _3497 = 1.0f;\n                    }\n                    else\n                    {\n                        _3497 = (_3385 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3512 = fa_screen_tex.Load(int3(_3493, 0));\n                    bool _3515 = _3512.w > 0.5f;\n                    bool _3525;\n                    if (_3515)\n                    {\n                        _3525 = abs(_3398 - _3512.x) <= _3404;\n                    }\n                    else\n                    {\n                        _3525 = _3515;\n                    }\n                    if (_3525)\n                    {\n                        best = mod(floor(_3512.z / _3497), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3493 + int2(-1, -1);\n                        int2 param_2 = _3482;\n                        float param_3 = _3398;\n                        float param_4 = _3404;\n                        float param_5 = _3497;\n                        float param_6 = best;\n                        float _3551 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3551;\n                        int2 param_7 = _3493 + int2(0, -1);\n                        int2 param_8 = _3482;\n                        float param_9 = _3398;\n                        float param_10 = _3404;\n                        float param_11 = _3497;\n                        float param_12 = _3551;\n                        float _3566 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3566;\n                        int2 param_13 = _3493 + int2(1, -1);\n                        int2 param_14 = _3482;\n                        float param_15 = _3398;\n                        float param_16 = _3404;\n                        float param_17 = _3497;\n                        float param_18 = _3566;\n                        float _3581 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3581;\n                        int2 param_19 = _3493 + int2(-1, 0);\n                        int2 param_20 = _3482;\n                        float param_21 = _3398;\n                        float param_22 = _3404;\n                        float param_23 = _3497;\n                        float param_24 = _3581;\n                        float _3596 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3596;\n                        int2 param_25 = _3493 + int2(1, 0);\n                        int2 param_26 = _3482;\n                        float param_27 = _3398;\n                        float param_28 = _3404;\n                        float param_29 = _3497;\n                        float param_30 = _3596;\n                        float _3611 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3611;\n                        int2 param_31 = _3493 + int2(-1, 1);\n                        int2 param_32 = _3482;\n                        float param_33 = _3398;\n                        float param_34 = _3404;\n                        float param_35 = _3497;\n                        float param_36 = _3611;\n                        float _3626 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3626;\n                        int2 param_37 = _3493 + int2(0, 1);\n                        int2 param_38 = _3482;\n                        float param_39 = _3398;\n                        float param_40 = _3404;\n                        float param_41 = _3497;\n                        float param_42 = _3626;\n                        float _3641 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3641;\n                        int2 param_43 = _3493 + int2(1, 1);\n                        int2 param_44 = _3482;\n                        float param_45 = _3398;\n                        float param_46 = _3404;\n                        float param_47 = _3497;\n                        float param_48 = _3641;\n                        float _3656 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3656;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3659 = !traced;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = _443_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    if (_3666)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2085;\n    if (i == 0)\n    {\n        _2085 = _2095_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2101;\n        if (i == 1)\n        {\n            _2101 = _2095_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2109;\n            if (i == 2)\n            {\n                _2109 = _2095_fa_shadow_split.z;\n            }\n            else\n            {\n                _2109 = _2095_fa_shadow_split.w;\n            }\n            _2101 = _2109;\n        }\n        _2085 = _2101;\n    }\n    return _2085;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2388 = max(_2095_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2393 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2399 = sqrt(1.0f - (_2393 * _2393));\n    float _2407 = min(_2399 / max(_2393, 0.20000000298023223876953125f), 4.0f);\n    float _2412;\n    if (_2095_fa_shadow_bias.y > 0.0f)\n    {\n        _2412 = _2095_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2412 = 1.5f * _2095_fa_shadow_info[ci].x;\n    }\n    float4 _2437 = mul(float4(world + (n * (_2412 * _2399)), 1.0f), _2095_fa_shadow_mat[ci]);\n    float _2444 = _2437.x;\n    bool _2447 = _2444 < _2095_fa_shadow_rect[ci].x;\n    bool _2456;\n    if (!_2447)\n    {\n        _2456 = _2444 > _2095_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2456 = _2447;\n    }\n    bool _2465;\n    if (!_2456)\n    {\n        _2465 = _2437.y < _2095_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2465 = _2456;\n    }\n    bool _2474;\n    if (!_2465)\n    {\n        _2474 = _2437.y > _2095_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2474 = _2465;\n    }\n    bool _2481;\n    if (!_2474)\n    {\n        _2481 = _2437.z > 1.0f;\n    }\n    else\n    {\n        _2481 = _2474;\n    }\n    if (_2481)\n    {\n        return -1.0f;\n    }\n    float _2489;\n    if (_2095_fa_shadow_bias.x > 0.0f)\n    {\n        _2489 = _2095_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2489 = 1.5f * _2095_fa_shadow_info[ci].x;\n    }\n    float2 param = _2437.xy;\n    float4 param_1 = _2095_fa_shadow_rect[ci];\n    float param_2 = _2437.z - ((_2489 * (1.0f + (0.5f * _2407))) / _2388);\n    float param_3 = _2095_fa_shadow_info[ci].x;\n    float param_4 = _2388;\n    float param_5 = _2388 * 0.25f;\n    float param_6 = ((_2095_fa_shadow_info[ci].x * min(_2407, 3.0f)) * 0.5f) / _2388;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2095_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2095_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_443_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _2867 = int(_2095_fa_shadow_cfg.x + 0.5f);\n    if (_2867 < 1)\n    {\n        return 1.0f;\n    }\n    float _2882 = dot(world - _2095_fa_shadow_eye.xyz, _2095_fa_shadow_fwd.xyz);\n    int param = _2867 - 1;\n    if (_2882 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _2894 = _2867 > 1;\n    bool _2901;\n    if (_2894)\n    {\n        _2901 = _2882 > _2095_fa_shadow_split.x;\n    }\n    else\n    {\n        _2901 = _2894;\n    }\n    if (_2901)\n    {\n        ci = 1;\n    }\n    bool _2905 = _2867 > 2;\n    bool _2912;\n    if (_2905)\n    {\n        _2912 = _2882 > _2095_fa_shadow_split.y;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        ci = 2;\n    }\n    bool _2916 = _2867 > 3;\n    bool _2923;\n    if (_2916)\n    {\n        _2923 = _2882 > _2095_fa_shadow_split.z;\n    }\n    else\n    {\n        _2923 = _2916;\n    }\n    if (_2923)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _2934 = min(_2867, 4);\n    float _2975;\n    for (int c = ci; c < _2934; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _2954 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _2954;\n            break;\n        }\n        if (_2954 < 0.0f)\n        {\n            continue;\n        }\n        s = _2954;\n        ci = c;\n        if (_2095_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _2975 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _2975 = _2095_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _2994 = _2095_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _2975, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_2882 - (fa_shadow_split_at(param_7) - _2994)) / _2994, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3026;\n        if ((ci + 1) < _2867)\n        {\n            _3026 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3026 = 1.0f;\n        }\n        s = lerp(s, _3026, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3134 = _443_fa_ct_b.y > 0.5f;\n    bool _3140;\n    if (_3134)\n    {\n        _3140 = _443_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3140 = _3134;\n    }\n    if (_3140)\n    {\n        float _3154 = dot(_443_fa_ct_fwd.xyz, fa_world_pos) + _443_fa_ct_fwd.w;\n        float4 _3162 = float4(fa_world_pos, 1.0f);\n        float _3168 = dot(_443_fa_ct_vpw, _3162);\n        if (_3168 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3187 = float2(dot(_443_fa_ct_vpx, _3162), dot(_443_fa_ct_vpy, _3162)) / _3168.xx;\n            float _3192 = (_3187.x * 0.5f) + 0.5f;\n            float _3196;\n            if (_443_fa_ct_a.y > 0.5f)\n            {\n                _3196 = (_3187.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3196 = 0.5f - (_3187.y * 0.5f);\n            }\n            bool _3212 = _3192 >= 0.0f;\n            bool _3218;\n            if (_3212)\n            {\n                _3218 = _3192 < 1.0f;\n            }\n            else\n            {\n                _3218 = _3212;\n            }\n            bool _3224;\n            if (_3218)\n            {\n                _3224 = _3196 >= 0.0f;\n            }\n            else\n            {\n                _3224 = _3218;\n            }\n            bool _3230;\n            if (_3224)\n            {\n                _3230 = _3196 < 1.0f;\n            }\n            else\n            {\n                _3230 = _3224;\n            }\n            if (_3230)\n            {\n                float4 _3255 = fa_screen_tex.Load(int3(clamp(int2(float2(_3192, _3196) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3258 = _3255.w > 0.5f;\n                bool _3274;\n                if (_3258)\n                {\n                    _3274 = abs(_3154 - _3255.x) <= (((0.00200000009499490261077880859375f * _3154) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3274 = _3258;\n                }\n                if (_3274)\n                {\n                    rt_hit = true;\n                    rt_vis = _3255.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3281 = !rt_hit;\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = _443_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    if (_3288)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3304;\n        if (_443_fa_ct_b.z > 0.5f)\n        {\n            _3304 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3304 = rt_vis;\n        }\n        return _3304;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _4034 = _443_fa_ct_a.x < 0.5f;\n    bool _4041;\n    if (!_4034)\n    {\n        _4041 = _2095_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4041 = _4034;\n    }\n    if (_4041)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2095_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4054 = fa_light_texel(param);\n    float _4055 = _4054.y;\n    float len = _4055;\n    if (_4055 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4067 = length(world - _443_fa_camera_pos.xyz);\n    float _4076 = 1.0f - smoothstep(0.5f * _443_fa_ct_b.x, _443_fa_ct_b.x, _4067);\n    if (_4076 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _4082 = len;\n    float _4085 = min(_4082, 0.89999997615814208984375f * dist);\n    len = _4085;\n    float _4091 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _4067);\n    float _4096 = _4091 + (0.5f * _4085);\n    float3 _4102 = world + (gn * _4091);\n    float _4104 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _4166;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4120 = (float(k) + _4104) * 0.083333335816860198974609375f;\n        float3 _4128 = _4102 + (l * (_4120 * len));\n        float4 _4134 = float4(_4128, 1.0f);\n        float _4139 = dot(_443_fa_ct_vpw, _4134);\n        if (_4139 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _4157 = float2(dot(_443_fa_ct_vpx, _4134), dot(_443_fa_ct_vpy, _4134)) / _4139.xx;\n        float _4161 = _4157.x * 0.5f;\n        float _4162 = _4161 + 0.5f;\n        if (_443_fa_ct_a.y > 0.5f)\n        {\n            _4166 = (_4157.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _4166 = 0.5f - (_4157.y * 0.5f);\n        }\n        bool _4182 = _4162 < 0.0f;\n        bool _4189;\n        if (!_4182)\n        {\n            _4189 = _4162 >= 1.0f;\n        }\n        else\n        {\n            _4189 = _4182;\n        }\n        bool _4196;\n        if (!_4189)\n        {\n            _4196 = _4166 < 0.0f;\n        }\n        else\n        {\n            _4196 = _4189;\n        }\n        bool _4203;\n        if (!_4196)\n        {\n            _4203 = _4166 >= 1.0f;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        if (_4203)\n        {\n            break;\n        }\n        float4 _4227 = fa_screen_tex.Load(int3(clamp(int2(float2(_4162, _4166) * _443_fa_ct_a.zw), int2(0, 0), int2(_443_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_4227.w < 0.5f)\n        {\n            continue;\n        }\n        float _4245 = (dot(_443_fa_ct_fwd.xyz, _4128) + _443_fa_ct_fwd.w) - _4227.x;\n        if ((_4245 > _4091) && (_4245 < _4096))\n        {\n            occ = max(occ, (1.0f - (_4120 * _4120)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_4162, 0.5f - _4161), min(_4166, 1.0f - _4166))));\n        }\n    }\n    return 1.0f - (occ * _4076);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _4377 = fa_baked_keep(param);\n    if (_4377 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _6492 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _6492;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _4403 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _6494 = _4403.color;\n    float _6495 = _4403.attenuation;\n    float _6496 = _4403.shadow;\n    bool _4406 = _4403.type == 0;\n    if (_4406 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _4403.direction;\n        float _4417 = fa_shadow_factor(param_5, param_6);\n        _6496 = _4417;\n        _6494 *= _4417;\n    }\n    else\n    {\n        bool _4428 = _4403.type != 0;\n        bool _4434;\n        if (_4428)\n        {\n            _4434 = _6495 > 0.0f;\n        }\n        else\n        {\n            _4434 = _4428;\n        }\n        if (_4434)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _4403.direction;\n            float _4453 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _6496 = _4453;\n            _6494 *= _4453;\n        }\n    }\n    bool _4463 = _443_fa_ct_a.x > 0.5f;\n    bool _4469;\n    if (_4463)\n    {\n        _4469 = _6495 > 0.0f;\n    }\n    else\n    {\n        _4469 = _4463;\n    }\n    if (_4469)\n    {\n        float _4476;\n        if (_4406)\n        {\n            _4476 = 1000000000.0f;\n        }\n        else\n        {\n            _4476 = _4403._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _4403.direction;\n        float param_18 = _4476;\n        float _4494 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _6496 *= _4494;\n        _6494 *= _4494;\n    }\n    float _4507 = _6495;\n    float _4508 = _4507 * _4377;\n    _6495 = _4508;\n    float3 _4512 = _6494;\n    float3 _4513 = _4512 * _4377;\n    _6494 = _4513;\n    LightSample _6511 = { _4403.direction, _4513, _4508, _6496, _4403._distance, _4403.type };\n    return _6511;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _4527;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _4527 = 1.0f;\n    }\n    else\n    {\n        _4527 = _4533_dark;\n    }\n    return (s.albedo * l.color) * _4527;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2095_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3054 = int(_2095_fa_shadow_cfg.x + 0.5f);\n    float _3064 = dot(world - _2095_fa_shadow_eye.xyz, _2095_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3069 = _3054 > 0;\n    bool _3078;\n    if (_3069)\n    {\n        int param = _3054 - 1;\n        _3078 = _3064 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3078 = _3069;\n    }\n    if (_3078)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3084 = _3054 > 1;\n        bool _3091;\n        if (_3084)\n        {\n            _3091 = _3064 > _2095_fa_shadow_split.x;\n        }\n        else\n        {\n            _3091 = _3084;\n        }\n        if (_3091)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3097 = _3054 > 2;\n        bool _3104;\n        if (_3097)\n        {\n            _3104 = _3064 > _2095_fa_shadow_split.y;\n        }\n        else\n        {\n            _3104 = _3097;\n        }\n        if (_3104)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3110 = _3054 > 3;\n        bool _3117;\n        if (_3110)\n        {\n            _3117 = _3064 > _2095_fa_shadow_split.z;\n        }\n        else\n        {\n            _3117 = _3110;\n        }\n        if (_3117)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _4614 = int2(frag) & int2(3, 3);\n    int _4617 = _4614.x;\n    int _4620 = _4614.y;\n    int _4621 = _4620 & 1;\n    int _4634 = _4620 >> 1;\n    return (float((4 * ((2 * ((_4617 & 1) ^ _4621)) + _4621)) + ((2 * ((_4617 >> 1) ^ _4634)) + _4634)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _4657 = _443_fa_retro.z > 0.5f;\n    if (_4657)\n    {\n        float3 param = c;\n        float3 _4662 = fa_linear_to_srgb(param);\n        c = _4662;\n    }\n    float _4667 = exp2(_443_fa_retro.x) - 1.0f;\n    float _4672;\n    if (_443_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _4672 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _4672 = 0.5f;\n    }\n    c = floor((c * _4667) + _4672.xxx) / _4667.xxx;\n    if (_4657)\n    {\n        float3 param_2 = c;\n        float3 _4698 = fa_srgb_to_linear(param_2);\n        c = _4698;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _6285 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _6285 = -_6285;\n    }\n    float2 param = fa_uv;\n    float2 _5824 = fa_retro_uv(param);\n    float3 _5834 = normalize(_443_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _6298 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n    SurfaceInput param_2 = _6298;\n    Surface _5842 = fa_standard_surface(param_2);\n    float3 _6316 = _5842.albedo;\n    float _6317 = _5842.alpha;\n    float3 _6318 = _5842.normal;\n    float _6319 = _5842.metallic;\n    float _6320 = _5842.roughness;\n    float _6321 = _5842.occlusion;\n    float3 _6322 = _5842.emission;\n    float _6323 = _5842.clearcoat;\n    float _6324 = _5842.clearcoat_roughness;\n    float3 _6325 = _5842.sheen_color;\n    float _6326 = _5842.sheen_roughness;\n    float _6327 = _5842.anisotropy;\n    float _6328 = _5842.anisotropy_rotation;\n    float _6329 = _5842.specular;\n    float _6330 = _5842.ior;\n    float3 _6331 = _5842.specular_color;\n    float _6332 = _5842.transmission;\n    float _6333 = _5842.thickness;\n    float3 _6334 = _5842.attenuation_color;\n    float _6335 = _5842.attenuation_distance;\n    float _6336 = _5842.hair;\n    float _6337 = _5842.hair_shift;\n    float _6338 = _5842.hair_secondary_shift;\n    float3 _6339 = _5842.hair_secondary_color;\n    float _6340 = _5842.hair_wrap;\n    float2 _6341 = _5842.hair_flow;\n    SurfaceInput _6306 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n    SurfaceInput param_3 = _6306;\n    Surface param_4 = _5842;\n    surface(param_3, param_4);\n    _6316 = param_4.albedo;\n    _6317 = param_4.alpha;\n    _6318 = param_4.normal;\n    _6319 = param_4.metallic;\n    _6320 = param_4.roughness;\n    _6321 = param_4.occlusion;\n    _6322 = param_4.emission;\n    _6323 = param_4.clearcoat;\n    _6324 = param_4.clearcoat_roughness;\n    _6325 = param_4.sheen_color;\n    _6326 = param_4.sheen_roughness;\n    _6327 = param_4.anisotropy;\n    _6328 = param_4.anisotropy_rotation;\n    _6329 = param_4.specular;\n    _6330 = param_4.ior;\n    _6331 = param_4.specular_color;\n    _6332 = param_4.transmission;\n    _6333 = param_4.thickness;\n    _6334 = param_4.attenuation_color;\n    _6335 = param_4.attenuation_distance;\n    _6336 = param_4.hair;\n    _6337 = param_4.hair_shift;\n    _6338 = param_4.hair_secondary_shift;\n    _6339 = param_4.hair_secondary_color;\n    _6340 = param_4.hair_wrap;\n    _6341 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _6285;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _6316 = param_7;\n    _6318 = param_8;\n    float3 result;\n    if (_443_fa_emissive.w > 0.5f)\n    {\n        result = _6316;\n    }\n    else\n    {\n        float3 _5881 = _6318;\n        float3 _5882 = normalize(_5881);\n        _6318 = _5882;\n        float3 param_9 = _5882;\n        float3 lit = (fa_indirect_diffuse(param_9) * _6316) * _6321;\n        int _5901 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _5901; ln++)\n        {\n            int param_10 = ln;\n            int _5914 = fa_cl_light(param_10);\n            int param_11 = _5914;\n            if (fa_baked_keep(param_11) <= 0.0f)\n            {\n                continue;\n            }\n            int param_12 = _5914;\n            float3 param_13 = fa_world_pos;\n            float3 param_14 = _6285;\n            LightSample _5930 = fa_light_shadowed(param_12, param_13, param_14);\n            SurfaceInput _6314 = { fa_world_pos, _6285, fa_world_tangent, _5824, fa_vertex_color, _5834, gl_FrontFacing };\n            SurfaceInput param_15 = _6314;\n            Surface _6447 = { _6316, _6317, _6318, _6319, _6320, _6321, _6322, _6323, _6324, _6325, _6326, _6327, _6328, _6329, _6330, _6331, _6332, _6333, _6334, _6335, _6336, _6337, _6338, _6339, _6340, _6341 };\n            Surface param_16 = _6447;\n            LightSample param_17 = _5930;\n            lit += light(param_15, param_16, param_17);\n        }\n        result = lit;\n    }\n    float3 _5945 = result;\n    float3 _5946 = _5945 + _6322;\n    result = _5946;\n    float3 param_18 = _5946;\n    float3 param_19 = fa_world_pos;\n    result = fa_shadow_debug(param_18, param_19);\n    bool _5955 = _443_fa_fog.w > 0.0f;\n    bool _5962;\n    if (!_5955)\n    {\n        _5962 = _443_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _5962 = _5955;\n    }\n    if (_5962)\n    {\n        float3 _5971 = fa_world_pos - _443_fa_camera_pos.xyz;\n        float _5977 = dot(_5971, _443_fa_fog_c.xyz);\n        bool _5981 = _443_fa_fog_c.w > 0.5f;\n        float _5982;\n        if (_5981)\n        {\n            _5982 = _5977;\n        }\n        else\n        {\n            _5982 = length(_5971);\n        }\n        float _5994 = _5982 - _443_fa_fog_b.x;\n        if (_5994 > 0.0f)\n        {\n            float _6003 = _443_fa_fog.w * _5994;\n            float tau = _6003 * _6003;\n            if (_443_fa_fog_b.y > 0.0f)\n            {\n                float _6019;\n                if (_5981)\n                {\n                    _6019 = fa_world_pos.y - (_443_fa_fog_c.y * _5977);\n                }\n                else\n                {\n                    _6019 = _443_fa_camera_pos.y;\n                }\n                float _6040 = lerp(_6019, fa_world_pos.y, clamp(_443_fa_fog_b.x / _5982, 0.0f, 1.0f));\n                float _6044 = fa_world_pos.y - _6040;\n                float _6049 = _6040 - _443_fa_fog_b.z;\n                float _6054 = fa_world_pos.y - _443_fa_fog_b.z;\n                bool _6057 = _6049 <= 0.0f;\n                bool _6058 = !_6057;\n                bool _6064;\n                if (_6058)\n                {\n                    _6064 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6064 = _6057;\n                }\n                float _6065;\n                if (_6064)\n                {\n                    _6065 = _443_fa_fog_b.y;\n                }\n                else\n                {\n                    _6065 = _443_fa_fog_b.y * exp(-min(_443_fa_fog_b.w * _6049, 80.0f));\n                }\n                bool _6092;\n                if (_6058)\n                {\n                    _6092 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6092 = _6057;\n                }\n                float _6093;\n                if (_6092)\n                {\n                    _6093 = _443_fa_fog_b.y * _6049;\n                }\n                else\n                {\n                    _6093 = (_443_fa_fog_b.y * (1.0f - exp(-min(_443_fa_fog_b.w * _6049, 80.0f)))) / _443_fa_fog_b.w;\n                }\n                bool _6118 = _6054 <= 0.0f;\n                bool _6125;\n                if (!_6118)\n                {\n                    _6125 = _443_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _6125 = _6118;\n                }\n                float _6126;\n                if (_6125)\n                {\n                    _6126 = _443_fa_fog_b.y * _6054;\n                }\n                else\n                {\n                    _6126 = (_443_fa_fog_b.y * (1.0f - exp(-min(_443_fa_fog_b.w * _6054, 80.0f)))) / _443_fa_fog_b.w;\n                }\n                float _6153;\n                if (abs(_6044) < 0.001000000047497451305389404296875f)\n                {\n                    _6153 = _6065;\n                }\n                else\n                {\n                    _6153 = (_6126 - _6093) / _6044;\n                }\n                tau += (_5994 * max(_6153, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_443_fa_retro.w > 0.5f)\n            {\n                f = clamp((_5982 - _443_fa_retro_b.x) / max(_443_fa_retro_b.y - _443_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _443_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_443_fa_retro.x > 0.0f)\n    {\n        float3 param_20 = result;\n        float3 _6223 = fa_retro_depth(param_20);\n        result = _6223;\n    }\n    fa_frag_color = float4(result, _6317);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_78",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_271",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_443",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2095",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_4533",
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
      }
    },
    "prepass": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _66_fa_view_proj : packoffset(c0);\n    row_major float4x4 _66_fa_light_vp : packoffset(c4);\n    float4 _66_fa_uv_scale : packoffset(c8);\n    float4 _66_fa_time : packoffset(c9);\n    float4 _66_fa_lm_so : packoffset(c10);\n    float4 _66_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _295_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _295_fa_vel_prev_vp : packoffset(c4);\n    float4 _295_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_time_now()\n{\n    return _66_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _527 = { mul(float4(position, 1.0f), model).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * _66_fa_uv_scale.xy, color, position };\n    return _527;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _74 = _66_fa_retro.x > 0.0f;\n    bool _82;\n    if (_74)\n    {\n        _82 = p.w > 0.0f;\n    }\n    else\n    {\n        _82 = _74;\n    }\n    if (_82)\n    {\n        float2 _96 = float2(_66_fa_retro.x * _66_fa_retro.y, _66_fa_retro.x) * 0.5f;\n        float4 _97 = p;\n        float _100 = p.w;\n        float _111 = p.w;\n        float2 _112 = (floor(((_97.xy / _100.xx) * _96) + 0.5f.xx) / _96) * _111;\n        p.x = _112.x;\n        p.y = _112.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _124;\n    if (_66_fa_retro.z > 0.5f)\n    {\n        _124 = uv * p.w;\n    }\n    else\n    {\n        _124 = uv;\n    }\n    return _124;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _299;\n    if (has_prev)\n    {\n        _299 = _295_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _299 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _314 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _534 = _314.world_pos;\n    float4 _325 = float4(_534, 1.0f);\n    fa_world_pos = _534;\n    fa_world_normal = _314.world_normal;\n    fa_world_tangent = _314.world_tangent;\n    fa_vertex_color = _314.color;\n    float4 param_6 = mul(_325, _66_fa_view_proj);\n    float4 _346 = fa_retro_snap(param_6);\n    float2 param_7 = _314.uv;\n    float4 param_8 = _346;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_325, _66_fa_light_vp).z;\n    fa_pre_r0 = float3(_66_fa_light_vp[0].x, _66_fa_light_vp[1].x, _66_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_66_fa_light_vp[0].y, _66_fa_light_vp[1].y, _66_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_66_fa_light_vp[0].z, _66_fa_light_vp[1].z, _66_fa_light_vp[2].z);\n    gl_Position = _346;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_299)\n    {\n        float4 _406 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_325, _295_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_534 + mul(_406, fa_prev_model()).xyz) - mul(_406, model).xyz, 1.0f), _295_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _194_fa_camera_pos : packoffset(c0);\n    float4 _194_fa_ambient : packoffset(c1);\n    float4 _194_fa_base_color : packoffset(c2);\n    float4 _194_fa_emissive : packoffset(c3);\n    float4 _194_fa_model_emissive : packoffset(c4);\n    float4 _194_fa_pbr : packoffset(c5);\n    float4 _194_fa_maps : packoffset(c6);\n    float4 _194_fa_fog : packoffset(c7);\n    float4 _194_fa_fog_b : packoffset(c8);\n    float4 _194_fa_fog_c : packoffset(c9);\n    float4 _194_fa_counts : packoffset(c10);\n    float4 _194_fa_env_sky : packoffset(c11);\n    float4 _194_fa_env_horizon : packoffset(c12);\n    float4 _194_fa_time : packoffset(c13);\n    float4 _194_fa_cl_vpx : packoffset(c14);\n    float4 _194_fa_cl_vpy : packoffset(c15);\n    float4 _194_fa_cl_vpw : packoffset(c16);\n    float4 _194_fa_cl_fwd : packoffset(c17);\n    float4 _194_fa_cl_grid : packoffset(c18);\n    float4 _194_fa_cl_info : packoffset(c19);\n    float4 _194_fa_layers_a : packoffset(c20);\n    float4 _194_fa_layers_b : packoffset(c21);\n    float4 _194_fa_layers_c : packoffset(c22);\n    float4 _194_fa_layers_d : packoffset(c23);\n    float4 _194_fa_ct_a : packoffset(c24);\n    float4 _194_fa_ct_b : packoffset(c25);\n    float4 _194_fa_ct_vpx : packoffset(c26);\n    float4 _194_fa_ct_vpy : packoffset(c27);\n    float4 _194_fa_ct_vpw : packoffset(c28);\n    float4 _194_fa_ct_fwd : packoffset(c29);\n    float4 _194_fa_tr_a : packoffset(c30);\n    float4 _194_fa_tr_b : packoffset(c31);\n    float4 _194_fa_probe_sh[9] : packoffset(c32);\n    float4 _194_fa_atlas : packoffset(c41);\n    float4 _194_fa_rpa_tile : packoffset(c42);\n    float4 _194_fa_rpa_pos : packoffset(c43);\n    float4 _194_fa_rpa_bx : packoffset(c44);\n    float4 _194_fa_rpa_by : packoffset(c45);\n    float4 _194_fa_rpa_bz : packoffset(c46);\n    float4 _194_fa_rpb_tile : packoffset(c47);\n    float4 _194_fa_rpb_pos : packoffset(c48);\n    float4 _194_fa_rpb_bx : packoffset(c49);\n    float4 _194_fa_rpb_by : packoffset(c50);\n    float4 _194_fa_rpb_bz : packoffset(c51);\n    float4 _194_fa_gi : packoffset(c52);\n    float4 _194_fa_gi_px : packoffset(c53);\n    float4 _194_fa_retro : packoffset(c54);\n    float4 _194_fa_retro_b : packoffset(c55);\n    float4 _194_fa_layers_e : packoffset(c56);\n    float4 _194_fa_layers_f : packoffset(c57);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _200;\n    if (_194_fa_retro_b.z > 0.5f)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param = _194_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    float4 _269 = (_988 * _194_fa_base_color) * i.vertex_color;\n    float3 _931 = i.world_normal;\n    float2 _954 = 0.0f.xx;\n    if (_194_fa_maps.z > 0.5f)\n    {\n        float param_4 = _194_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0f) - 1.0f.xxx;\n        bool _316 = _194_fa_layers_f.w > 0.5f;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194_fa_maps.x;\n            float3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_10 = _194_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    float4 _397 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_14 = _194_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = _194_fa_layers_a.x;\n    float _937 = _194_fa_layers_a.y;\n    float _940 = _194_fa_layers_a.z;\n    float _939 = _194_fa_layers_b.w;\n    float _942 = _194_fa_layers_c.x;\n    if (_194_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_194_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (_194_fa_layers_c.z > 1.5f)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    Surface _981 = { _269.xyz, _269.w, _931, clamp(_194_fa_pbr.x * _365.z, 0.0f, 1.0f), clamp(_194_fa_pbr.y * _365.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_194_fa_maps.y * (_409.x - 1.0f)), _194_fa_emissive.xyz + (_194_fa_model_emissive.xyz * _441), _936, _937, _194_fa_layers_b.xyz, _939, _940, _194_fa_layers_a.w, _942, _194_fa_layers_c.y, _194_fa_layers_d.xyz, _194_fa_tr_a.x, _194_fa_tr_a.y, _194_fa_tr_b.xyz, _194_fa_tr_a.z, _194_fa_layers_e.x, _194_fa_layers_e.y, _194_fa_layers_e.z, _194_fa_layers_f.xyz, _194_fa_layers_e.w, _954 };\n    return _981;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    float2 param = fa_uv;\n    float2 _601 = fa_retro_uv(param);\n    float3 _611 = normalize(_194_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _815 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_1 = _815;\n    SurfaceInput _823 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_2 = _823;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _626 = normalize(param_3.normal);\n    float3 _641 = normalize(float3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / ((abs(_641.x) + abs(_641.y)) + abs(_653)).xx;\n    if (_653 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_66",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_295",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _96_fa_view_proj : packoffset(c0);\n    row_major float4x4 _96_fa_light_vp : packoffset(c4);\n    float4 _96_fa_uv_scale : packoffset(c8);\n    float4 _96_fa_time : packoffset(c9);\n    float4 _96_fa_lm_so : packoffset(c10);\n    float4 _96_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _307_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _691_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _691_fa_vel_prev_vp : packoffset(c4);\n    float4 _691_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _310 = int(_307_fa_skin_info.y);\n    if (_310 < 0)\n    {\n        return;\n    }\n    int param = _310;\n    float4 _319 = fa_pal_texel(param);\n    int _325 = min(int(_319.x), 64);\n    int _329 = int(_319.y);\n    int _334 = max(int(_319.z), 1);\n    int _338 = int(_319.w);\n    int _341 = _338 & 1;\n    int _342 = 1 + _341;\n    int _346 = _342 + ((_338 >> 1) & 1);\n    if (gl_VertexIndex >= _329)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _386;\n    for (int i = 0; i < _325; i++)\n    {\n        int param_1 = (_310 + 1) + (i >> 1);\n        float4 _381 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _386 = _381.xy;\n        }\n        else\n        {\n            _386 = _381.zw;\n        }\n        int _404 = ((int(_386.x) * _329) + gl_VertexIndex) * _346;\n        int param_2 = _404;\n        int param_3 = _334;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _386.y);\n        if (shading)\n        {\n            if (_341 != 0)\n            {\n                int param_4 = _404 + 1;\n                int param_5 = _334;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _386.y);\n            }\n            if ((_338 & 2) != 0)\n            {\n                int param_6 = _404 + _342;\n                int param_7 = _334;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _386.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _463 = tangent;\n    float3 _465 = _463.xyz + dt;\n    tangent.x = _465.x;\n    tangent.y = _465.y;\n    tangent.z = _465.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _96_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _202 = cross(model[1].xyz, model[2].xyz);\n    float _206 = (dot(model[0].xyz, _202) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _939 = { mul(float4(position, 1.0f), model).xyz, (((_202 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _206, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _206), texcoord0 * _96_fa_uv_scale.xy, color, position };\n    return _939;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _103 = _96_fa_retro.x > 0.0f;\n    bool _111;\n    if (_103)\n    {\n        _111 = p.w > 0.0f;\n    }\n    else\n    {\n        _111 = _103;\n    }\n    if (_111)\n    {\n        float2 _125 = float2(_96_fa_retro.x * _96_fa_retro.y, _96_fa_retro.x) * 0.5f;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / _129.xx) * _125) + 0.5f.xx) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _153;\n    if (_96_fa_retro.z > 0.5f)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _492 = fa_pal_texel(param);\n    int _497 = min(int(_492.x), 64);\n    int _501 = int(_492.y);\n    int _506 = max(int(_492.z), 1);\n    int _510 = int(_492.w);\n    int _518 = (1 + (_510 & 1)) + ((_510 >> 1) & 1);\n    if (gl_VertexIndex >= _501)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _549;\n    for (int i = 0; i < _497; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _544 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _549 = _544.xy;\n        }\n        else\n        {\n            _549 = _544.zw;\n        }\n        int param_2 = ((int(_549.x) * _501) + gl_VertexIndex) * _518;\n        int param_3 = _506;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _549.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _585 = int(_307_fa_skin_info.z);\n    if (_585 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _585;\n    int param_1 = int(_307_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _695;\n    if (has_prev)\n    {\n        _695 = _691_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _695 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _710 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _946 = _710.world_pos;\n    float4 _721 = float4(_946, 1.0f);\n    fa_world_pos = _946;\n    fa_world_normal = _710.world_normal;\n    fa_world_tangent = _710.world_tangent;\n    fa_vertex_color = _710.color;\n    float4 param_6 = mul(_721, _96_fa_view_proj);\n    float4 _742 = fa_retro_snap(param_6);\n    float2 param_7 = _710.uv;\n    float4 param_8 = _742;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_721, _96_fa_light_vp).z;\n    fa_pre_r0 = float3(_96_fa_light_vp[0].x, _96_fa_light_vp[1].x, _96_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_96_fa_light_vp[0].y, _96_fa_light_vp[1].y, _96_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_96_fa_light_vp[0].z, _96_fa_light_vp[1].z, _96_fa_light_vp[2].z);\n    gl_Position = _742;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_695)\n    {\n        float4 _801 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_721, _691_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_946 + mul(_801, fa_prev_model()).xyz) - mul(_801, model).xyz, 1.0f), _691_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3);\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _194_fa_camera_pos : packoffset(c0);\n    float4 _194_fa_ambient : packoffset(c1);\n    float4 _194_fa_base_color : packoffset(c2);\n    float4 _194_fa_emissive : packoffset(c3);\n    float4 _194_fa_model_emissive : packoffset(c4);\n    float4 _194_fa_pbr : packoffset(c5);\n    float4 _194_fa_maps : packoffset(c6);\n    float4 _194_fa_fog : packoffset(c7);\n    float4 _194_fa_fog_b : packoffset(c8);\n    float4 _194_fa_fog_c : packoffset(c9);\n    float4 _194_fa_counts : packoffset(c10);\n    float4 _194_fa_env_sky : packoffset(c11);\n    float4 _194_fa_env_horizon : packoffset(c12);\n    float4 _194_fa_time : packoffset(c13);\n    float4 _194_fa_cl_vpx : packoffset(c14);\n    float4 _194_fa_cl_vpy : packoffset(c15);\n    float4 _194_fa_cl_vpw : packoffset(c16);\n    float4 _194_fa_cl_fwd : packoffset(c17);\n    float4 _194_fa_cl_grid : packoffset(c18);\n    float4 _194_fa_cl_info : packoffset(c19);\n    float4 _194_fa_layers_a : packoffset(c20);\n    float4 _194_fa_layers_b : packoffset(c21);\n    float4 _194_fa_layers_c : packoffset(c22);\n    float4 _194_fa_layers_d : packoffset(c23);\n    float4 _194_fa_ct_a : packoffset(c24);\n    float4 _194_fa_ct_b : packoffset(c25);\n    float4 _194_fa_ct_vpx : packoffset(c26);\n    float4 _194_fa_ct_vpy : packoffset(c27);\n    float4 _194_fa_ct_vpw : packoffset(c28);\n    float4 _194_fa_ct_fwd : packoffset(c29);\n    float4 _194_fa_tr_a : packoffset(c30);\n    float4 _194_fa_tr_b : packoffset(c31);\n    float4 _194_fa_probe_sh[9] : packoffset(c32);\n    float4 _194_fa_atlas : packoffset(c41);\n    float4 _194_fa_rpa_tile : packoffset(c42);\n    float4 _194_fa_rpa_pos : packoffset(c43);\n    float4 _194_fa_rpa_bx : packoffset(c44);\n    float4 _194_fa_rpa_by : packoffset(c45);\n    float4 _194_fa_rpa_bz : packoffset(c46);\n    float4 _194_fa_rpb_tile : packoffset(c47);\n    float4 _194_fa_rpb_pos : packoffset(c48);\n    float4 _194_fa_rpb_bx : packoffset(c49);\n    float4 _194_fa_rpb_by : packoffset(c50);\n    float4 _194_fa_rpb_bz : packoffset(c51);\n    float4 _194_fa_gi : packoffset(c52);\n    float4 _194_fa_gi_px : packoffset(c53);\n    float4 _194_fa_retro : packoffset(c54);\n    float4 _194_fa_retro_b : packoffset(c55);\n    float4 _194_fa_layers_e : packoffset(c56);\n    float4 _194_fa_layers_f : packoffset(c57);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _200;\n    if (_194_fa_retro_b.z > 0.5f)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param = _194_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    float4 _269 = (_988 * _194_fa_base_color) * i.vertex_color;\n    float3 _931 = i.world_normal;\n    float2 _954 = 0.0f.xx;\n    if (_194_fa_maps.z > 0.5f)\n    {\n        float param_4 = _194_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0f) - 1.0f.xxx;\n        bool _316 = _194_fa_layers_f.w > 0.5f;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194_fa_maps.x;\n            float3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_10 = _194_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    float4 _397 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_14 = _194_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = _194_fa_layers_a.x;\n    float _937 = _194_fa_layers_a.y;\n    float _940 = _194_fa_layers_a.z;\n    float _939 = _194_fa_layers_b.w;\n    float _942 = _194_fa_layers_c.x;\n    if (_194_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_194_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (_194_fa_layers_c.z > 1.5f)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    Surface _981 = { _269.xyz, _269.w, _931, clamp(_194_fa_pbr.x * _365.z, 0.0f, 1.0f), clamp(_194_fa_pbr.y * _365.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_194_fa_maps.y * (_409.x - 1.0f)), _194_fa_emissive.xyz + (_194_fa_model_emissive.xyz * _441), _936, _937, _194_fa_layers_b.xyz, _939, _940, _194_fa_layers_a.w, _942, _194_fa_layers_c.y, _194_fa_layers_d.xyz, _194_fa_tr_a.x, _194_fa_tr_a.y, _194_fa_tr_b.xyz, _194_fa_tr_a.z, _194_fa_layers_e.x, _194_fa_layers_e.y, _194_fa_layers_e.z, _194_fa_layers_f.xyz, _194_fa_layers_e.w, _954 };\n    return _981;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    float2 param = fa_uv;\n    float2 _601 = fa_retro_uv(param);\n    float3 _611 = normalize(_194_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _815 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_1 = _815;\n    SurfaceInput _823 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_2 = _823;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _626 = normalize(param_3.normal);\n    float3 _641 = normalize(float3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / ((abs(_641.x) + abs(_641.y)) + abs(_653)).xx;\n    if (_653 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_96",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_307",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_691",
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
      }
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _86_fa_view_proj : packoffset(c0);\n    row_major float4x4 _86_fa_light_vp : packoffset(c4);\n    float4 _86_fa_uv_scale : packoffset(c8);\n    float4 _86_fa_time : packoffset(c9);\n    float4 _86_fa_lm_so : packoffset(c10);\n    float4 _86_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _282_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _572_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _572_fa_vel_prev_vp : packoffset(c4);\n    float4 _572_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights)\n{\n    int _285 = int(_282_fa_skin_info.x);\n    if (_285 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _319 = _285 + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _319;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _319 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _319 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _86_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _192 = cross(model[1].xyz, model[2].xyz);\n    float _196 = (dot(model[0].xyz, _192) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _825 = { mul(float4(position, 1.0f), model).xyz, (((_192 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _196, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _196), texcoord0 * _86_fa_uv_scale.xy, color, position };\n    return _825;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _93 = _86_fa_retro.x > 0.0f;\n    bool _101;\n    if (_93)\n    {\n        _101 = p.w > 0.0f;\n    }\n    else\n    {\n        _101 = _93;\n    }\n    if (_101)\n    {\n        float2 _115 = float2(_86_fa_retro.x * _86_fa_retro.y, _86_fa_retro.x) * 0.5f;\n        float4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        float2 _131 = (floor(((_116.xy / _119.xx) * _115) + 0.5f.xx) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _143;\n    if (_86_fa_retro.z > 0.5f)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, int base)\n{\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _434 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _434;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _434 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _434 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(_572_fa_vel_on.w + 0.5f);\n    return mul(fa_prev_skin_matrix(param_3, param_4, param_5), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _576;\n    if (has_prev)\n    {\n        _576 = _572_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _576 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _591 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _832 = _591.world_pos;\n    float4 _602 = float4(_832, 1.0f);\n    fa_world_pos = _832;\n    fa_world_normal = _591.world_normal;\n    fa_world_tangent = _591.world_tangent;\n    fa_vertex_color = _591.color;\n    float4 param_6 = mul(_602, _86_fa_view_proj);\n    float4 _623 = fa_retro_snap(param_6);\n    float2 param_7 = _591.uv;\n    float4 param_8 = _623;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_602, _86_fa_light_vp).z;\n    fa_pre_r0 = float3(_86_fa_light_vp[0].x, _86_fa_light_vp[1].x, _86_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_86_fa_light_vp[0].y, _86_fa_light_vp[1].y, _86_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_86_fa_light_vp[0].z, _86_fa_light_vp[1].z, _86_fa_light_vp[2].z);\n    gl_Position = _623;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_576)\n    {\n        float4 _683 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_602, _572_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_832 + mul(_683, fa_prev_model()).xyz) - mul(_683, model).xyz, 1.0f), _572_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    float4x4 param_2 = mul(fa_skin_matrix(param, param_1), float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3));\n    float3 param_3 = fa_position;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    float2 param_6 = fa_texcoord0;\n    float4 param_7 = fa_color;\n    bool param_8 = _572_fa_vel_on.z > 0.5f;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _194_fa_camera_pos : packoffset(c0);\n    float4 _194_fa_ambient : packoffset(c1);\n    float4 _194_fa_base_color : packoffset(c2);\n    float4 _194_fa_emissive : packoffset(c3);\n    float4 _194_fa_model_emissive : packoffset(c4);\n    float4 _194_fa_pbr : packoffset(c5);\n    float4 _194_fa_maps : packoffset(c6);\n    float4 _194_fa_fog : packoffset(c7);\n    float4 _194_fa_fog_b : packoffset(c8);\n    float4 _194_fa_fog_c : packoffset(c9);\n    float4 _194_fa_counts : packoffset(c10);\n    float4 _194_fa_env_sky : packoffset(c11);\n    float4 _194_fa_env_horizon : packoffset(c12);\n    float4 _194_fa_time : packoffset(c13);\n    float4 _194_fa_cl_vpx : packoffset(c14);\n    float4 _194_fa_cl_vpy : packoffset(c15);\n    float4 _194_fa_cl_vpw : packoffset(c16);\n    float4 _194_fa_cl_fwd : packoffset(c17);\n    float4 _194_fa_cl_grid : packoffset(c18);\n    float4 _194_fa_cl_info : packoffset(c19);\n    float4 _194_fa_layers_a : packoffset(c20);\n    float4 _194_fa_layers_b : packoffset(c21);\n    float4 _194_fa_layers_c : packoffset(c22);\n    float4 _194_fa_layers_d : packoffset(c23);\n    float4 _194_fa_ct_a : packoffset(c24);\n    float4 _194_fa_ct_b : packoffset(c25);\n    float4 _194_fa_ct_vpx : packoffset(c26);\n    float4 _194_fa_ct_vpy : packoffset(c27);\n    float4 _194_fa_ct_vpw : packoffset(c28);\n    float4 _194_fa_ct_fwd : packoffset(c29);\n    float4 _194_fa_tr_a : packoffset(c30);\n    float4 _194_fa_tr_b : packoffset(c31);\n    float4 _194_fa_probe_sh[9] : packoffset(c32);\n    float4 _194_fa_atlas : packoffset(c41);\n    float4 _194_fa_rpa_tile : packoffset(c42);\n    float4 _194_fa_rpa_pos : packoffset(c43);\n    float4 _194_fa_rpa_bx : packoffset(c44);\n    float4 _194_fa_rpa_by : packoffset(c45);\n    float4 _194_fa_rpa_bz : packoffset(c46);\n    float4 _194_fa_rpb_tile : packoffset(c47);\n    float4 _194_fa_rpb_pos : packoffset(c48);\n    float4 _194_fa_rpb_bx : packoffset(c49);\n    float4 _194_fa_rpb_by : packoffset(c50);\n    float4 _194_fa_rpb_bz : packoffset(c51);\n    float4 _194_fa_gi : packoffset(c52);\n    float4 _194_fa_gi_px : packoffset(c53);\n    float4 _194_fa_retro : packoffset(c54);\n    float4 _194_fa_retro_b : packoffset(c55);\n    float4 _194_fa_layers_e : packoffset(c56);\n    float4 _194_fa_layers_f : packoffset(c57);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _200;\n    if (_194_fa_retro_b.z > 0.5f)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param = _194_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    float4 _269 = (_988 * _194_fa_base_color) * i.vertex_color;\n    float3 _931 = i.world_normal;\n    float2 _954 = 0.0f.xx;\n    if (_194_fa_maps.z > 0.5f)\n    {\n        float param_4 = _194_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0f) - 1.0f.xxx;\n        bool _316 = _194_fa_layers_f.w > 0.5f;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194_fa_maps.x;\n            float3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_10 = _194_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    float4 _397 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_14 = _194_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = _194_fa_layers_a.x;\n    float _937 = _194_fa_layers_a.y;\n    float _940 = _194_fa_layers_a.z;\n    float _939 = _194_fa_layers_b.w;\n    float _942 = _194_fa_layers_c.x;\n    if (_194_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_194_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (_194_fa_layers_c.z > 1.5f)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    Surface _981 = { _269.xyz, _269.w, _931, clamp(_194_fa_pbr.x * _365.z, 0.0f, 1.0f), clamp(_194_fa_pbr.y * _365.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_194_fa_maps.y * (_409.x - 1.0f)), _194_fa_emissive.xyz + (_194_fa_model_emissive.xyz * _441), _936, _937, _194_fa_layers_b.xyz, _939, _940, _194_fa_layers_a.w, _942, _194_fa_layers_c.y, _194_fa_layers_d.xyz, _194_fa_tr_a.x, _194_fa_tr_a.y, _194_fa_tr_b.xyz, _194_fa_tr_a.z, _194_fa_layers_e.x, _194_fa_layers_e.y, _194_fa_layers_e.z, _194_fa_layers_f.xyz, _194_fa_layers_e.w, _954 };\n    return _981;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    float2 param = fa_uv;\n    float2 _601 = fa_retro_uv(param);\n    float3 _611 = normalize(_194_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _815 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_1 = _815;\n    SurfaceInput _823 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_2 = _823;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _626 = normalize(param_3.normal);\n    float3 _641 = normalize(float3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / ((abs(_641.x) + abs(_641.y)) + abs(_653)).xx;\n    if (_653 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_86",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_282",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_572",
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
      }
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _110_fa_view_proj : packoffset(c0);\n    row_major float4x4 _110_fa_light_vp : packoffset(c4);\n    float4 _110_fa_uv_scale : packoffset(c8);\n    float4 _110_fa_time : packoffset(c9);\n    float4 _110_fa_lm_so : packoffset(c10);\n    float4 _110_fa_retro : packoffset(c11);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _306_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _933_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _933_fa_vel_prev_vp : packoffset(c4);\n    float4 _933_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _557 = int(_306_fa_skin_info.y);\n    if (_557 < 0)\n    {\n        return;\n    }\n    int param = _557;\n    float4 _566 = fa_pal_texel(param);\n    int _572 = min(int(_566.x), 64);\n    int _576 = int(_566.y);\n    int _581 = max(int(_566.z), 1);\n    int _585 = int(_566.w);\n    int _588 = _585 & 1;\n    int _589 = 1 + _588;\n    int _593 = _589 + ((_585 >> 1) & 1);\n    if (gl_VertexIndex >= _576)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _633;\n    for (int i = 0; i < _572; i++)\n    {\n        int param_1 = (_557 + 1) + (i >> 1);\n        float4 _628 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _633 = _628.xy;\n        }\n        else\n        {\n            _633 = _628.zw;\n        }\n        int _651 = ((int(_633.x) * _576) + gl_VertexIndex) * _593;\n        int param_2 = _651;\n        int param_3 = _581;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _633.y);\n        if (shading)\n        {\n            if (_588 != 0)\n            {\n                int param_4 = _651 + 1;\n                int param_5 = _581;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _633.y);\n            }\n            if ((_585 & 2) != 0)\n            {\n                int param_6 = _651 + _589;\n                int param_7 = _581;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _633.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _710 = tangent;\n    float3 _712 = _710.xyz + dt;\n    tangent.x = _712.x;\n    tangent.y = _712.y;\n    tangent.z = _712.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights)\n{\n    int _309 = int(_306_fa_skin_info.x);\n    if (_309 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _343 = _309 + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _343;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _343 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _343 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _110_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _220 = (dot(model[0].xyz, _216) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1203 = { mul(float4(position, 1.0f), model).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _220, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _220), texcoord0 * _110_fa_uv_scale.xy, color, position };\n    return _1203;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _117 = _110_fa_retro.x > 0.0f;\n    bool _125;\n    if (_117)\n    {\n        _125 = p.w > 0.0f;\n    }\n    else\n    {\n        _125 = _117;\n    }\n    if (_125)\n    {\n        float2 _139 = float2(_110_fa_retro.x * _110_fa_retro.y, _110_fa_retro.x) * 0.5f;\n        float4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        float2 _155 = (floor(((_140.xy / _143.xx) * _139) + 0.5f.xx) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _167;\n    if (_110_fa_retro.z > 0.5f)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, int base)\n{\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _458 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _458;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _458 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _458 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _739 = fa_pal_texel(param);\n    int _744 = min(int(_739.x), 64);\n    int _748 = int(_739.y);\n    int _753 = max(int(_739.z), 1);\n    int _757 = int(_739.w);\n    int _765 = (1 + (_757 & 1)) + ((_757 >> 1) & 1);\n    if (gl_VertexIndex >= _748)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _796;\n    for (int i = 0; i < _744; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _791 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _796 = _791.xy;\n        }\n        else\n        {\n            _796 = _791.zw;\n        }\n        int param_2 = ((int(_796.x) * _748) + gl_VertexIndex) * _765;\n        int param_3 = _753;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _796.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _832 = int(_306_fa_skin_info.z);\n    if (_832 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _832;\n    int param_1 = int(_306_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(_933_fa_vel_on.w + 0.5f);\n    return mul(fa_morph_prev_shift(), mul(fa_prev_skin_matrix(param_3, param_4, param_5), fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _937;\n    if (has_prev)\n    {\n        _937 = _933_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _937 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _952 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1210 = _952.world_pos;\n    float4 _963 = float4(_1210, 1.0f);\n    fa_world_pos = _1210;\n    fa_world_normal = _952.world_normal;\n    fa_world_tangent = _952.world_tangent;\n    fa_vertex_color = _952.color;\n    float4 param_6 = mul(_963, _110_fa_view_proj);\n    float4 _984 = fa_retro_snap(param_6);\n    float2 param_7 = _952.uv;\n    float4 param_8 = _984;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_963, _110_fa_light_vp).z;\n    fa_pre_r0 = float3(_110_fa_light_vp[0].x, _110_fa_light_vp[1].x, _110_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_110_fa_light_vp[0].y, _110_fa_light_vp[1].y, _110_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_110_fa_light_vp[0].z, _110_fa_light_vp[1].z, _110_fa_light_vp[2].z);\n    gl_Position = _984;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_937)\n    {\n        float4 _1043 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_963, _933_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1210 + mul(_1043, fa_prev_model()).xyz) - mul(_1043, model).xyz, 1.0f), _933_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    float4x4 param_5 = mul(fa_skin_matrix(param_3, param_4), float4x4(fa_inst_m0, fa_inst_m1, fa_inst_m2, fa_inst_m3));\n    float3 param_6 = p;\n    float3 param_7 = n;\n    float4 param_8 = t;\n    float2 param_9 = fa_texcoord0;\n    float4 param_10 = fa_color;\n    bool param_11 = _933_fa_vel_on.z > 0.5f;\n    fa_prepass_vertex(param_5, param_6, param_7, param_8, param_9, param_10, param_11);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _194_fa_camera_pos : packoffset(c0);\n    float4 _194_fa_ambient : packoffset(c1);\n    float4 _194_fa_base_color : packoffset(c2);\n    float4 _194_fa_emissive : packoffset(c3);\n    float4 _194_fa_model_emissive : packoffset(c4);\n    float4 _194_fa_pbr : packoffset(c5);\n    float4 _194_fa_maps : packoffset(c6);\n    float4 _194_fa_fog : packoffset(c7);\n    float4 _194_fa_fog_b : packoffset(c8);\n    float4 _194_fa_fog_c : packoffset(c9);\n    float4 _194_fa_counts : packoffset(c10);\n    float4 _194_fa_env_sky : packoffset(c11);\n    float4 _194_fa_env_horizon : packoffset(c12);\n    float4 _194_fa_time : packoffset(c13);\n    float4 _194_fa_cl_vpx : packoffset(c14);\n    float4 _194_fa_cl_vpy : packoffset(c15);\n    float4 _194_fa_cl_vpw : packoffset(c16);\n    float4 _194_fa_cl_fwd : packoffset(c17);\n    float4 _194_fa_cl_grid : packoffset(c18);\n    float4 _194_fa_cl_info : packoffset(c19);\n    float4 _194_fa_layers_a : packoffset(c20);\n    float4 _194_fa_layers_b : packoffset(c21);\n    float4 _194_fa_layers_c : packoffset(c22);\n    float4 _194_fa_layers_d : packoffset(c23);\n    float4 _194_fa_ct_a : packoffset(c24);\n    float4 _194_fa_ct_b : packoffset(c25);\n    float4 _194_fa_ct_vpx : packoffset(c26);\n    float4 _194_fa_ct_vpy : packoffset(c27);\n    float4 _194_fa_ct_vpw : packoffset(c28);\n    float4 _194_fa_ct_fwd : packoffset(c29);\n    float4 _194_fa_tr_a : packoffset(c30);\n    float4 _194_fa_tr_b : packoffset(c31);\n    float4 _194_fa_probe_sh[9] : packoffset(c32);\n    float4 _194_fa_atlas : packoffset(c41);\n    float4 _194_fa_rpa_tile : packoffset(c42);\n    float4 _194_fa_rpa_pos : packoffset(c43);\n    float4 _194_fa_rpa_bx : packoffset(c44);\n    float4 _194_fa_rpa_by : packoffset(c45);\n    float4 _194_fa_rpa_bz : packoffset(c46);\n    float4 _194_fa_rpb_tile : packoffset(c47);\n    float4 _194_fa_rpb_pos : packoffset(c48);\n    float4 _194_fa_rpb_bx : packoffset(c49);\n    float4 _194_fa_rpb_by : packoffset(c50);\n    float4 _194_fa_rpb_bz : packoffset(c51);\n    float4 _194_fa_gi : packoffset(c52);\n    float4 _194_fa_gi_px : packoffset(c53);\n    float4 _194_fa_retro : packoffset(c54);\n    float4 _194_fa_retro_b : packoffset(c55);\n    float4 _194_fa_layers_e : packoffset(c56);\n    float4 _194_fa_layers_f : packoffset(c57);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _200;\n    if (_194_fa_retro_b.z > 0.5f)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param = _194_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    float4 _269 = (_988 * _194_fa_base_color) * i.vertex_color;\n    float3 _931 = i.world_normal;\n    float2 _954 = 0.0f.xx;\n    if (_194_fa_maps.z > 0.5f)\n    {\n        float param_4 = _194_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0f) - 1.0f.xxx;\n        bool _316 = _194_fa_layers_f.w > 0.5f;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194_fa_maps.x;\n            float3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_10 = _194_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    float4 _397 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w);\n    float param_14 = _194_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _194_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = _194_fa_layers_a.x;\n    float _937 = _194_fa_layers_a.y;\n    float _940 = _194_fa_layers_a.z;\n    float _939 = _194_fa_layers_b.w;\n    float _942 = _194_fa_layers_c.x;\n    if (_194_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_194_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (_194_fa_layers_c.z > 1.5f)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    Surface _981 = { _269.xyz, _269.w, _931, clamp(_194_fa_pbr.x * _365.z, 0.0f, 1.0f), clamp(_194_fa_pbr.y * _365.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_194_fa_maps.y * (_409.x - 1.0f)), _194_fa_emissive.xyz + (_194_fa_model_emissive.xyz * _441), _936, _937, _194_fa_layers_b.xyz, _939, _940, _194_fa_layers_a.w, _942, _194_fa_layers_c.y, _194_fa_layers_d.xyz, _194_fa_tr_a.x, _194_fa_tr_a.y, _194_fa_tr_b.xyz, _194_fa_tr_a.z, _194_fa_layers_e.x, _194_fa_layers_e.y, _194_fa_layers_e.z, _194_fa_layers_f.xyz, _194_fa_layers_e.w, _954 };\n    return _981;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _802 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    float2 param = fa_uv;\n    float2 _601 = fa_retro_uv(param);\n    float3 _611 = normalize(_194_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _815 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_1 = _815;\n    SurfaceInput _823 = { fa_world_pos, _802, fa_world_tangent, _601, fa_vertex_color, _611, gl_FrontFacing };\n    SurfaceInput param_2 = _823;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _626 = normalize(param_3.normal);\n    float3 _641 = normalize(float3(dot(fa_pre_r0, _626), dot(fa_pre_r1, _626), dot(fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / ((abs(_641.x) + abs(_641.y)) + abs(_653)).xx;\n    if (_653 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _696 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _703;\n    if (_696)\n    {\n        _703 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_110",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_306",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_933",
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
      }
    }
  }
}
