{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "14911ea5853d7589e5a4aa9c397a8a56377cc5d02d84e86220e3280e5445d13c",
  "slang": "hlsl5",
  "params": [
    "boost"
  ],
  "textures": [],
  "instanced": [
    {
      "name": "raise",
      "vec4": 0,
      "offset": 0,
      "components": 1
    },
    {
      "name": "tint",
      "vec4": 1,
      "offset": 0,
      "components": 4
    }
  ],
  "instanceVec4": 2,
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _68_fa_view_proj : packoffset(c0);\n    row_major float4x4 _68_fa_light_vp : packoffset(c4);\n    float4 _68_fa_uv_scale : packoffset(c8);\n    float4 _68_fa_time : packoffset(c9);\n    float4 _68_fa_lm_so : packoffset(c10);\n    float4 _68_fa_retro : packoffset(c11);\n    float4 _68_fa_weather : packoffset(c12);\n    float4 _68_fa_weather2 : packoffset(c13);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _150 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_150 >> 16) & 255), float((_150 >> 8) & 255), float(_150 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _211 = cross(model[1].xyz, model[2].xyz);\n    float _215 = (dot(model[0].xyz, _211) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _453 = { mul(float4(position, 1.0f), model).xyz, (((_211 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _215, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _215), texcoord0 * _68_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _453;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _77 = _68_fa_retro.x > 0.0f;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0f;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_68_fa_retro.x * _68_fa_retro.y, _68_fa_retro.x) * 0.5f;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / _102.xx) * _98) + 0.5f.xx) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _126;\n    if (_68_fa_retro.z > 0.5f)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _300 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _457 = _300.uv;\n    VertexData param_6 = _300;\n    vertex(param_6);\n    _457 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _68_fa_view_proj);\n    float4 _333 = fa_retro_snap(param_7);\n    float2 param_8 = _457;\n    float4 param_9 = _333;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _333;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4978[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _706_fa_camera_pos : packoffset(c0);\n    float4 _706_fa_ambient : packoffset(c1);\n    float4 _706_fa_base_color : packoffset(c2);\n    float4 _706_fa_emissive : packoffset(c3);\n    float4 _706_fa_model_emissive : packoffset(c4);\n    float4 _706_fa_pbr : packoffset(c5);\n    float4 _706_fa_maps : packoffset(c6);\n    float4 _706_fa_fog : packoffset(c7);\n    float4 _706_fa_fog_b : packoffset(c8);\n    float4 _706_fa_fog_c : packoffset(c9);\n    float4 _706_fa_counts : packoffset(c10);\n    float4 _706_fa_env_sky : packoffset(c11);\n    float4 _706_fa_env_horizon : packoffset(c12);\n    float4 _706_fa_time : packoffset(c13);\n    float4 _706_fa_cl_vpx : packoffset(c14);\n    float4 _706_fa_cl_vpy : packoffset(c15);\n    float4 _706_fa_cl_vpw : packoffset(c16);\n    float4 _706_fa_cl_fwd : packoffset(c17);\n    float4 _706_fa_cl_grid : packoffset(c18);\n    float4 _706_fa_cl_info : packoffset(c19);\n    float4 _706_fa_layers_a : packoffset(c20);\n    float4 _706_fa_layers_b : packoffset(c21);\n    float4 _706_fa_layers_c : packoffset(c22);\n    float4 _706_fa_layers_d : packoffset(c23);\n    float4 _706_fa_ct_a : packoffset(c24);\n    float4 _706_fa_ct_b : packoffset(c25);\n    float4 _706_fa_ct_vpx : packoffset(c26);\n    float4 _706_fa_ct_vpy : packoffset(c27);\n    float4 _706_fa_ct_vpw : packoffset(c28);\n    float4 _706_fa_ct_fwd : packoffset(c29);\n    float4 _706_fa_tr_a : packoffset(c30);\n    float4 _706_fa_tr_b : packoffset(c31);\n    float4 _706_fa_probe_sh[9] : packoffset(c32);\n    float4 _706_fa_atlas : packoffset(c41);\n    float4 _706_fa_rpa_tile : packoffset(c42);\n    float4 _706_fa_rpa_pos : packoffset(c43);\n    float4 _706_fa_rpa_bx : packoffset(c44);\n    float4 _706_fa_rpa_by : packoffset(c45);\n    float4 _706_fa_rpa_bz : packoffset(c46);\n    float4 _706_fa_rpb_tile : packoffset(c47);\n    float4 _706_fa_rpb_pos : packoffset(c48);\n    float4 _706_fa_rpb_bx : packoffset(c49);\n    float4 _706_fa_rpb_by : packoffset(c50);\n    float4 _706_fa_rpb_bz : packoffset(c51);\n    float4 _706_fa_gi : packoffset(c52);\n    float4 _706_fa_gi_px : packoffset(c53);\n    float4 _706_fa_retro : packoffset(c54);\n    float4 _706_fa_retro_b : packoffset(c55);\n    float4 _706_fa_layers_e : packoffset(c56);\n    float4 _706_fa_layers_f : packoffset(c57);\n    float4 _706_fa_weather : packoffset(c58);\n    float4 _706_fa_weather2 : packoffset(c59);\n    float4 _706_fa_weather3 : packoffset(c60);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2368_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2368_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2368_fa_shadow_info[4] : packoffset(c20);\n    float4 _2368_fa_shadow_split : packoffset(c24);\n    float4 _2368_fa_shadow_cfg : packoffset(c25);\n    float4 _2368_fa_shadow_bias : packoffset(c26);\n    float4 _2368_fa_shadow_eye : packoffset(c27);\n    float4 _2368_fa_shadow_fwd : packoffset(c28);\n    float4 _2368_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8072_boost : packoffset(c0);\n    float _8072_fa_pad0 : packoffset(c0.y);\n    float _8072_fa_pad1 : packoffset(c0.z);\n    float _8072_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8140;\n    if (_706_fa_retro_b.z > 0.5f)\n    {\n        _8140 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8140 = uv;\n    }\n    return _8140;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1644 = _706_fa_cl_info.x < 0.0f;\n    bool _1651;\n    if (!_1644)\n    {\n        _1651 = _706_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1651 = _1644;\n    }\n    bool _1659;\n    if (!_1651)\n    {\n        _1659 = _706_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1659 = _1651;\n    }\n    bool _1666;\n    if (!_1659)\n    {\n        _1666 = _706_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1666 = _1659;\n    }\n    bool _1673;\n    if (!_1666)\n    {\n        _1673 = _706_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1673 = _1666;\n    }\n    if (_1673)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1683 = float4(world_pos, 1.0f);\n    float _1689 = dot(_706_fa_cl_vpw, _1683);\n    if (!(_1689 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1711 = float2(dot(_706_fa_cl_vpx, _1683), dot(_706_fa_cl_vpy, _1683)) / _1689.xx;\n    int _1715 = int(_706_fa_cl_grid.x);\n    int _1719 = int(_706_fa_cl_grid.y);\n    int param = (int(_706_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_706_fa_cl_fwd.xyz, world_pos) + _706_fa_cl_fwd.w, _706_fa_cl_grid.w) / _706_fa_cl_grid.w) * _706_fa_cl_grid.z)), 0, int(_706_fa_cl_info.y) - 1) * _1719) + clamp(int(floor(((_1711.y * 0.5f) + 0.5f) * _706_fa_cl_grid.y)), 0, _1719 - 1)) * _1715)) + clamp(int(floor(((_1711.x * 0.5f) + 0.5f) * _706_fa_cl_grid.x)), 0, _1715 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1795 = fa_cluster_texel(param);\n    return int2(int(_1795.x), int(_1795.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6907 = dot(_706_fa_ct_fwd.xyz, world_pos) + _706_fa_ct_fwd.w;\n    float _6910 = fwidth(_6907);\n    bool _6913 = _706_fa_ct_b.y > 0.5f;\n    bool _6920;\n    if (!_6913)\n    {\n        _6920 = _706_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6920 = _6913;\n    }\n    if (_6920)\n    {\n        fa_rt_slope = min(1.5f * _6910, 0.100000001490116119384765625f * _6907);\n    }\n    fa_cl_ndir = int(_706_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6936 = fa_cluster_lookup(param);\n    fa_cl_slot = _6936.x;\n    fa_cl_local = _6936.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8124 = fa_linear_to_srgb(param);\n        c = _8124;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8132 = fa_srgb_to_linear(param_1);\n            c = _8132;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _589;\n    if (i.front_facing)\n    {\n        _589 = i.world_normal;\n    }\n    else\n    {\n        _589 = -i.world_normal;\n    }\n    float3 _613 = normalize(i.world_tangent.xyz - (_589 * dot(_589, i.world_tangent.xyz)));\n    float3 _640 = normalize(((_613 * m.x) + ((cross(_589, _613) * i.world_tangent.w) * m.y)) + (_589 * m.z));\n    float3 _643;\n    if (i.front_facing)\n    {\n        _643 = _640;\n    }\n    else\n    {\n        _643 = -_640;\n    }\n    return _643;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w);\n    float param = _706_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8272 = fa_tex_fix(param_2, param_3);\n    float4 _11480 = base_t;\n    _11480.x = _8272.x;\n    _11480.y = _8272.y;\n    _11480.z = _8272.z;\n    base_t = _11480;\n    float4 _8286 = (_11480 * _706_fa_base_color) * i.vertex_color;\n    float3 _11207 = i.world_normal;\n    float2 _11230 = 0.0f.xx;\n    if (_706_fa_maps.z > 0.5f)\n    {\n        float param_4 = _706_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8321 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8321 * 2.0f) - 1.0f.xxx;\n        bool _8328 = _706_fa_layers_f.w > 0.5f;\n        bool _8335;\n        if (_8328)\n        {\n            _8335 = _706_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8335 = _8328;\n        }\n        if (_8335)\n        {\n            _11230 = m.xy;\n        }\n        else\n        {\n            float3 _8344 = m;\n            float2 _8346 = _8344.xy * _706_fa_maps.x;\n            float3 _11488 = _8344;\n            _11488.x = _8346.x;\n            _11488.y = _8346.y;\n            m = _11488;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11488;\n            _11207 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w);\n    float param_10 = _706_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8376 = fa_tex_fix(param_12, param_13);\n    float4 _11491 = mrt;\n    _11491.x = _8376.x;\n    _11491.y = _8376.y;\n    _11491.z = _8376.z;\n    mrt = _11491;\n    float4 _8406 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w);\n    float param_14 = _706_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8417 = fa_tex_fix(param_16, param_17);\n    float param_18 = _706_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8449 = fa_tex_fix(param_20, param_21);\n    float _11212 = _706_fa_layers_a.x;\n    float _11213 = _706_fa_layers_a.y;\n    float _11216 = _706_fa_layers_a.z;\n    float _11215 = _706_fa_layers_b.w;\n    float _11218 = _706_fa_layers_c.x;\n    if (_706_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_706_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11212 *= _8417.y;\n            _11213 *= _8417.z;\n            _11215 *= _8406.w;\n        }\n        if (_706_fa_layers_c.z > 1.5f)\n        {\n            _11216 *= mrt.x;\n            _11218 *= mrt.w;\n        }\n    }\n    Surface _11257 = { _8286.xyz, _8286.w, _11207, clamp(_706_fa_pbr.x * _8376.z, 0.0f, 1.0f), clamp(_706_fa_pbr.y * _8376.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_706_fa_maps.y * (_8417.x - 1.0f)), _706_fa_emissive.xyz + (_706_fa_model_emissive.xyz * _8449), _11212, _11213, _706_fa_layers_b.xyz, _11215, _11216, _706_fa_layers_a.w, _11218, _706_fa_layers_c.y, _706_fa_layers_d.xyz, _706_fa_tr_a.x, _706_fa_tr_a.y, _706_fa_tr_b.xyz, _706_fa_tr_a.z, _706_fa_layers_e.x, _706_fa_layers_e.y, _706_fa_layers_e.z, _706_fa_layers_f.xyz, _706_fa_layers_e.w, _11230 };\n    return _11257;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _8072_boost);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1875 = rect.zw - rect.xy;\n    float2 _1879 = _1875 * atlas;\n    float2 _1883 = ddx * _1879;\n    float2 _1887 = ddy * _1879;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1875), clamp(0.5f * log2(max(max(dot(_1883, _1883), dot(_1887, _1887)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1920 = _706_fa_counts.y < 0.5f;\n    bool _1927;\n    if (!_1920)\n    {\n        _1927 = _706_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1927 = _1920;\n    }\n    if (_1927)\n    {\n        return;\n    }\n    float3 _1933 = ddx(world_pos);\n    float3 _1936 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1940 = fa_cluster_texel(param);\n    int _1944 = int(_1940.w);\n    if (_1944 < 1)\n    {\n        return;\n    }\n    int _1954 = int(_706_fa_counts.y + 0.5f);\n    int param_1 = _1954;\n    float4 _1958 = fa_light_texel(param_1);\n    float2 _1961 = _1958.yz;\n    int _1965 = int(_1958.w);\n    int param_2 = _1954 + 1;\n    float4 _1970 = fa_light_texel(param_2);\n    float _1971 = _1970.x;\n    int _1977 = int(_706_fa_counts.w + 0.5f) - 1;\n    int _1981 = int(_1940.z);\n    float3 _2246;\n    for (int k = 0; k < _1944; k++)\n    {\n        int _1994 = _1981 + k;\n        int param_3 = _1965 + (_1994 >> 2);\n        int _2011 = (_1954 + 2) + (int(fa_light_texel(param_3)[_1994 & 3]) * 7);\n        int param_4 = _2011 + 6;\n        float4 _2016 = fa_light_texel(param_4);\n        if (((int(_2016.w + 0.5f) >> _1977) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2011;\n        float4 _2031 = fa_light_texel(param_5);\n        int param_6 = _2011 + 1;\n        float4 _2036 = fa_light_texel(param_6);\n        int param_7 = _2011 + 2;\n        float4 _2041 = fa_light_texel(param_7);\n        float3 _2044 = _2031.xyz;\n        float _2049 = dot(_2044, world_pos) + _2031.w;\n        float3 _2051 = _2036.xyz;\n        float _2056 = dot(_2051, world_pos) + _2036.w;\n        float3 _2058 = _2041.xyz;\n        float _2063 = dot(_2058, world_pos) + _2041.w;\n        bool _2068 = abs(_2049) > 0.5f;\n        bool _2076;\n        if (!_2068)\n        {\n            _2076 = abs(_2056) > 0.5f;\n        }\n        else\n        {\n            _2076 = _2068;\n        }\n        bool _2084;\n        if (!_2076)\n        {\n            _2084 = abs(_2063) > 0.5f;\n        }\n        else\n        {\n            _2084 = _2076;\n        }\n        if (_2084)\n        {\n            continue;\n        }\n        float _2099 = clamp(dot(geo_normal, normalize(_2058)) * _2016.z, 0.0f, 1.0f);\n        if (_2099 <= 0.0f)\n        {\n            continue;\n        }\n        float _2119 = (clamp((0.5f - abs(_2063)) * 10.0f, 0.0f, 1.0f) * _2099) * _2016.x;\n        float2 _2127 = float2(_2049 + 0.5f, 0.5f - _2056);\n        float2 _2137 = float2(dot(_2044, _1933), dot(_2051, _1933));\n        float2 _2147 = float2(dot(_2044, _1936), dot(_2051, _1936));\n        int param_8 = _2011 + 5;\n        float4 _2152 = fa_light_texel(param_8);\n        int param_9 = _2011 + 3;\n        float4 _2157 = fa_light_texel(param_9);\n        int param_10 = _2011 + 4;\n        float4 _2162 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2152.xyz;\n        bool _2172 = _2157.z > _2157.x;\n        if (_2172)\n        {\n            float4 param_11 = _2157;\n            float2 param_12 = _2127;\n            float2 param_13 = _1961;\n            float2 param_14 = _2137;\n            float2 param_15 = _2147;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1971 > 0.5f) && (_1971 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2198 = fa_dc_to_linear(param_16);\n                float4 _11307 = tx;\n                _11307.x = _2198.x;\n                _11307.y = _2198.y;\n                _11307.z = _2198.z;\n                tx = _11307;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2119 * tex_a) * _2152.w, 0.0f, 1.0f).xxx);\n        if (_2162.z > _2162.x)\n        {\n            float4 param_17 = _2162;\n            float2 param_18 = _2127;\n            float2 param_19 = _1961;\n            float2 param_20 = _2137;\n            float2 param_21 = _2147;\n            float4 _2242 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1971 > 1.5f)\n            {\n                float3 param_22 = _2242.xyz;\n                float3 _2252 = fa_dc_to_srgb(param_22);\n                _2246 = _2252;\n            }\n            else\n            {\n                _2246 = _2242.xyz;\n            }\n            float3 _2261 = (_2246 * 2.0f) - 1.0f.xxx;\n            float2 _2266 = _2261.xy * _2016.y;\n            float3 _2288 = (normalize(_2044) * _2266.x) + (normalize(_2051) * _2266.y);\n            float3 _2291 = normalize(normal);\n            normal = normalize(lerp(_2291, normalize((_2291 * max(_2261.z, 0.0500000007450580596923828125f)) + (_2288 - (_2291 * dot(_2291, _2288)))), clamp(_2119 * (_2172 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8727 = ix < org.x;\n    bool _8736;\n    if (!_8727)\n    {\n        _8736 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8736 = _8727;\n    }\n    bool _8744;\n    if (!_8736)\n    {\n        _8744 = iz < org.y;\n    }\n    else\n    {\n        _8744 = _8736;\n    }\n    bool _8753;\n    if (!_8744)\n    {\n        _8753 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8753 = _8744;\n    }\n    if (_8753)\n    {\n        return 0.0f;\n    }\n    int _8763 = ((ix & 31) * 32) + (iz & 31);\n    int _8768 = base + (_8763 >> 2);\n    float4 _8779 = fa_light_tex.Load(int3(int2(_8768 & 1023, _8768 >> 10), 0));\n    int _8782 = _8763 & 3;\n    float _8786;\n    if (_8782 == 0)\n    {\n        _8786 = _8779.x;\n    }\n    else\n    {\n        float _8794;\n        if (_8782 == 1)\n        {\n            _8794 = _8779.y;\n        }\n        else\n        {\n            float _8802;\n            if (_8782 == 2)\n            {\n                _8802 = _8779.z;\n            }\n            else\n            {\n                _8802 = _8779.w;\n            }\n            _8794 = _8802;\n        }\n        _8786 = _8794;\n    }\n    return float(y < (_8786 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_706_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8832 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8837 = _8832.xz - 0.5f.xx;\n    float2 _8840 = floor(_8837);\n    float2 _8844 = _8837 - _8840;\n    int _8848 = int(_8840.x);\n    int _8852 = int(_8840.y);\n    int _8856 = int(_706_fa_weather3.x);\n    int2 _8864 = int2(int(_706_fa_weather3.y), int(_706_fa_weather3.z));\n    int param = _8848;\n    int param_1 = _8852;\n    float _8872 = _8832.y;\n    float param_2 = _8872;\n    int param_3 = _8856;\n    int2 param_4 = _8864;\n    int _8880 = _8848 + 1;\n    int param_5 = _8880;\n    int param_6 = _8852;\n    float param_7 = _8872;\n    int param_8 = _8856;\n    int2 param_9 = _8864;\n    int _8894 = _8852 + 1;\n    int param_10 = _8848;\n    int param_11 = _8894;\n    float param_12 = _8872;\n    int param_13 = _8856;\n    int2 param_14 = _8864;\n    int param_15 = _8880;\n    int param_16 = _8894;\n    float param_17 = _8872;\n    int param_18 = _8856;\n    int2 param_19 = _8864;\n    float _8924 = _8844.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8924), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8924), _8844.y));\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8565 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8575 = _8565 + dot(_8565, _8565.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8575.x + _8575.y) * _8575.z);\n}\n\nfloat fa_vnoise(float2 p)\n{\n    float2 _8589 = floor(p);\n    float2 _8592 = frac(p);\n    float2 _8600 = (_8592 * _8592) * (3.0f.xx - (_8592 * 2.0f));\n    float2 param = _8589;\n    float2 param_1 = _8589 + float2(1.0f, 0.0f);\n    float _8609 = _8600.x;\n    float2 param_2 = _8589 + float2(0.0f, 1.0f);\n    float2 param_3 = _8589 + 1.0f.xx;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8609), lerp(fa_hash21(param_2), fa_hash21(param_3), _8609), _8600.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain)\n{\n    float2 _8629 = xz * 3.0f;\n    float2 _8632 = floor(_8629);\n    float2 param = _8632 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8650 = frac(_8629) - 0.5f.xx;\n    float2 param_1 = _8632 + 3.0f.xx;\n    float2 param_2 = _8632 + 29.0f.xx;\n    float2 _8668 = _8650 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8632 + 17.0f.xx;\n    float _8680 = frac((_706_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8683 = length(_8668);\n    float _8688 = _8683 - (_8680 * 0.3499999940395355224609375f);\n    return (_8668 / max(_8683, 9.9999997473787516355514526367188e-05f).xx) * (sin(_8688 * 70.0f) * (((1.0f - _8680) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8688)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8650.x), abs(_8650.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8940 = clamp(_706_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8940;\n    float _8944 = clamp(_706_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8944;\n    float _8948 = clamp(_706_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8948;\n    if (((_8940 <= 0.0f) && (_8944 <= 0.0f)) && (_8948 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8964 = 1.0f - fa_shelter(param);\n    float _8966 = wet;\n    float _8967 = _8966 * _8964;\n    wet = _8967;\n    float _8969 = snow;\n    float _8970 = _8969 * _8964;\n    snow = _8970;\n    float _8972 = pud;\n    float _8973 = _8972 * _8964;\n    pud = _8973;\n    if (((_8967 <= 0.0f) && (_8970 <= 0.0f)) && (_8973 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8988 = s.normal;\n    float _8992 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8988).y);\n    float _8995 = s.metallic;\n    float _8997 = 1.0f - clamp(_8995, 0.0f, 1.0f);\n    float _9001 = 1.0f - _8992;\n    float _9002 = wet * _9001;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9002) * _8997));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9002);\n    float _9025 = (0.300000011920928955078125f * _9002) * _8997;\n    if (_9025 > s.clearcoat)\n    {\n        s.clearcoat = _9025;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9038;\n    if (pud > 0.0f)\n    {\n        _9038 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9038 = 0.0f;\n    }\n    if (_9038 > 0.0f)\n    {\n        float2 param_1 = fa_world_pos.xz * 0.4000000059604644775390625f;\n        float2 param_2 = (fa_world_pos.xz * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float _9084 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1) * 0.64999997615814208984375f) + (fa_vnoise(param_2) * 0.3499999940395355224609375f))) * _9038) * _9001;\n        if (_9084 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9084.xxx);\n            float _9099 = clamp(_706_fa_weather2.x, 0.0f, 1.0f);\n            if (_9099 > 0.0f)\n            {\n                float2 param_3 = fa_world_pos.xz;\n                float param_4 = _9099;\n                float2 _9109 = fa_ripples(param_3, param_4);\n                n += (float3(_9109.x, 0.0f, _9109.y) * _9084);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9084));\n            s.metallic *= (1.0f - _9084);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9084);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9084);\n            s.clearcoat = max(s.clearcoat, _9084);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_706_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8992 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9001;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8992);\n    s.clearcoat *= _9001;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4903 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4911 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4914 = int(_4903);\n    int _4917 = int(_4911);\n    float _4927 = _4911 - float(_4917);\n    int _4982 = (_4914 * 9) + _4917;\n    int _5002 = ((_4914 + 1) * 9) + _4917;\n    return lerp(lerp(_4978[_4982], _4978[_4982 + 1], _4927), lerp(_4978[_5002], _4978[_5002 + 1], _4927), _4903 - float(_4914));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11116 = false;\n    float _11117 = 1.0f;\n    float _11118 = 1.0f;\n    float _11119 = 1.0f;\n    float _11120 = 0.0f;\n    float _11121 = 0.0f;\n    float _11122 = 0.0f;\n    float _11123 = 0.0f;\n    float _11125 = 1.0f;\n    bool _11126 = false;\n    float3 _11127 = 0.0f.xxx;\n    float _11128 = 1.0f;\n    float _11129 = 1.0f;\n    float _11130 = 1.0f;\n    float _11131 = 0.0f;\n    float _11132 = 0.0f;\n    float3 _11133 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11134 = float3(0.0f, 0.0f, 1.0f);\n    float _11135 = 1.0f;\n    float _11136 = 1.0f;\n    bool _11137 = false;\n    float _11138 = 0.0f;\n    float3 _11139 = float3(1.0f, 0.0f, 0.0f);\n    float _11140 = 0.0f;\n    float _11141 = 0.0f;\n    float3 _11142 = 1.0f.xxx;\n    float _11143 = 0.0f;\n    float _5062 = clamp(s.specular, 0.0f, 1.0f);\n    float _5066 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5071 = (_5062 != 1.0f) || (_5066 != 1.5f);\n    bool _5080;\n    if (!_5071)\n    {\n        _5080 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5080 = _5071;\n    }\n    if (_5080)\n    {\n        float _5088 = (_5066 - 1.0f) / (_5066 + 1.0f);\n        f0 = lerp(min((_5088 * _5088).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5062, s.albedo, metallic.xxx);\n        _11117 = lerp(_5062, 1.0f, metallic);\n        _11116 = true;\n    }\n    float _5115 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5115 > 0.0f)\n    {\n        float _5123 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11120 = _5115;\n        _11121 = _5123;\n        float _5130 = _5123 * _5123;\n        _11122 = _5130;\n        _11123 = _5130 * _5130;\n        float _5142 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11125 = _5142;\n        _11118 = 1.0f - (_5115 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5142, 0.0f, 1.0f), 5.0f))));\n        _11116 = true;\n    }\n    float3 _5161 = max(s.sheen_color, 0.0f.xxx);\n    float _5170 = max(_5161.x, max(_5161.y, _5161.z));\n    if (_5170 > 0.0f)\n    {\n        float _5178 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11126 = true;\n        _11127 = _5161;\n        _11128 = _5178;\n        _11129 = _5178 * _5178;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5178;\n        float _5195 = fa_sheen_albedo(param, param_1);\n        _11131 = _5195;\n        _11130 = 1.0f - min(_5170 * _5195, 1.0f);\n        _11116 = true;\n    }\n    _11119 = _11118 * _11130;\n    float _5214 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5214 != 0.0f)\n    {\n        float3 _5229 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5229;\n        if (dot(_5229, _5229) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5241 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5241.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5241.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5241.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5245 = t;\n        float3 _5246 = normalize(_5245);\n        t = _5246;\n        float3 _5271 = normalize((_5246 * cos(s.anisotropy_rotation)) + ((cross(n, _5246) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11133 = _5271;\n        _11134 = cross(n, _5271);\n        float _5281 = roughness * roughness;\n        float _5287 = lerp(_5281, 1.0f, _5214 * _5214);\n        bool _5289 = _5214 > 0.0f;\n        _11135 = _5289 ? _5287 : _5281;\n        _11136 = _5289 ? _5281 : _5287;\n        _11132 = _5214;\n        _11116 = true;\n    }\n    float _5306 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5306 > 0.0f)\n    {\n        float3 _5321 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5321;\n        if (dot(_5321, _5321) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5332 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5332.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5332.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5332.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5336 = t_1;\n        float3 _5337 = normalize(_5336);\n        t_1 = _5337;\n        float3 _5346 = cross(n, _5337) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11139 = normalize((t_1 * s.hair_flow.x) + (_5346 * s.hair_flow.y));\n        }\n        else\n        {\n            _11139 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5346 * sin(s.anisotropy_rotation)));\n        }\n        _11137 = true;\n        _11138 = _5306;\n        _11140 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11141 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11142 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11143 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5306;\n        _11116 = true;\n    }\n    FaLayers _11172 = { _11116, _11117, _11118, _11119, _11120, _11121, _11122, _11123, i.world_normal, _11125, _11126, _11127, _11128, _11129, _11130, _11131, _11132, _11133, _11134, _11135, _11136, _11137, _11138, _11139, _11140, _11141, _11142, _11143 };\n    return _11172;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4117_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4117_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_706_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4058 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4058;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_706_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4714 = (1.0f - _706_fa_rpa_tile.w) - _706_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4719 = _706_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4714 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4719)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _706_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4714;\n            }\n        }\n        else\n        {\n            amb = _706_fa_ambient.xyz * _4714;\n        }\n    }\n    bool _4770 = _706_fa_rpa_tile.w > 0.0f;\n    if (_4770)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _706_fa_rpa_tile.xy;\n            float param_4 = _706_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _706_fa_rpa_tile.w);\n        }\n    }\n    bool _4801 = _706_fa_rpb_tile.w > 0.0f;\n    if (_4801)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _706_fa_rpb_tile.xy;\n            float param_7 = _706_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _706_fa_rpb_tile.w);\n        }\n    }\n    if ((_4719 || _4770) || _4801)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4078 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4081 = _4078.x;\n    float _4083 = _4078.z;\n    float2 e = float2(_4081, _4083);\n    if (_4078.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4083)) * ((_4081 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4081)) * ((_4083 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9198 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9203 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9208 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9213 = fa_light_texel(param_3);\n    bool _9216 = _9213.z < 0.5f;\n    bool _9224;\n    if (!_9216)\n    {\n        _9224 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9224 = _9216;\n    }\n    if (_9224)\n    {\n        return 0.0f.xxx;\n    }\n    float _9231 = max(_9198.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9234 = _9203.xyz;\n    float3 _9238 = _9198.xyz;\n    float3 _9242 = (fa_world_pos - _9238) / _9231.xxx;\n    float3 _9251 = min(_9242 + 0.5f.xxx, (_9234 - 0.5f.xxx) - _9242);\n    float _9260 = min(_9251.x, min(_9251.y, _9251.z));\n    if (!(_9260 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9275 = _9234 - 1.0f.xxx;\n    float3 _9276 = clamp(_9242, 0.0f.xxx, _9275);\n    float3 _9284 = min(floor(_9276), max(_9234 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9288 = _9276 - _9284;\n    float3 _9299 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9231));\n    int _9304 = int(_9208.y + 0.5f);\n    float _9309 = 0.3257350027561187744140625f * n.y;\n    float _9313 = 0.3257350027561187744140625f * n.z;\n    float _9317 = 0.3257350027561187744140625f * n.x;\n    float _9324 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9331 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9340 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9347 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9360 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9367 = 8 + int(_9213.w);\n    float _9394;\n    float _9407;\n    float _9421;\n    for (int k = 0; k < _9367; k++)\n    {\n        float _9380 = float(k & 1);\n        float _9384 = float((k >> 1) & 1);\n        float _9388 = float((k >> 2) & 1);\n        if (_9380 > 0.5f)\n        {\n            _9394 = _9288.x;\n        }\n        else\n        {\n            _9394 = 1.0f - _9288.x;\n        }\n        if (_9384 > 0.5f)\n        {\n            _9407 = _9288.y;\n        }\n        else\n        {\n            _9407 = 1.0f - _9288.y;\n        }\n        if (_9388 > 0.5f)\n        {\n            _9421 = _9288.z;\n        }\n        else\n        {\n            _9421 = 1.0f - _9288.z;\n        }\n        float _9431 = (_9394 * _9407) * _9421;\n        if (!(_9431 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9444 = min(_9284 + float3(_9380, _9384, _9388), _9275);\n        int _9464 = int(((_9208.x + _9444.x) + (_9203.x * (_9444.y + (_9203.y * _9444.z)))) + 0.5f);\n        float2 _9479 = float2(float(_9464 % _9304) * 10.0f, 1024.0f + (float(_9464 / _9304) * 11.0f));\n        float2 param_4 = _9479 + float2(9.5f, 10.5f);\n        float4 _9487 = fa_gi_fetch(param_4);\n        bool _9490 = _9487.y < 0.5f;\n        bool _9499;\n        if (!_9490)\n        {\n            _9499 = _9487.x > _9213.y;\n        }\n        else\n        {\n            _9499 = _9490;\n        }\n        if (_9499)\n        {\n            continue;\n        }\n        float3 _9511 = _9299 - (_9238 + (_9444 * _9231));\n        float _9514 = length(_9511);\n        float3 _9520 = _9511 / max(_9514, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9530 = max(9.9999997473787516355514526367188e-05f, (dot(-_9520, n) + 1.0f) * 0.5f);\n        float w = _9431 * (_9530 * _9530);\n        float3 param_5 = _9520;\n        float2 param_6 = (_9479 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9549 = fa_gi_fetch(param_6);\n        float _9556 = _9514 / max(_9208.z, 9.9999997473787516355514526367188e-05f);\n        float _9559 = _9549.x;\n        if (_9556 > _9559)\n        {\n            float _9572 = max(_9549.y - (_9559 * _9559), 0.0f);\n            float _9577 = _9556 - _9559;\n            float _9586 = _9572 / max(_9572 + (_9577 * _9577), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9586 * _9586) * _9586);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9479 + float2(0.5f, 10.5f);\n        float2 param_8 = _9479 + float2(1.5f, 10.5f);\n        float2 param_9 = _9479 + float2(2.5f, 10.5f);\n        float2 param_10 = _9479 + float2(3.5f, 10.5f);\n        float2 param_11 = _9479 + float2(4.5f, 10.5f);\n        float2 param_12 = _9479 + float2(5.5f, 10.5f);\n        float2 param_13 = _9479 + float2(6.5f, 10.5f);\n        float2 param_14 = _9479 + float2(7.5f, 10.5f);\n        float2 param_15 = _9479 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9309)) + (fa_gi_fetch(param_9).xyz * _9313)) + (fa_gi_fetch(param_10).xyz * _9317)) + (fa_gi_fetch(param_11).xyz * _9324)) + (fa_gi_fetch(param_12).xyz * _9331)) + (fa_gi_fetch(param_13).xyz * _9340)) + (fa_gi_fetch(param_14).xyz * _9347)) + (fa_gi_fetch(param_15).xyz * _9360)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9260 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9710;\n    if (_706_fa_gi.z > 0.5f)\n    {\n        _9710 = _9213.x;\n    }\n    else\n    {\n        _9710 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9208.w * _9710);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9734 = normalize(_706_fa_camera_pos.xyz - fa_world_pos);\n    int _9739 = int(_706_fa_gi.x + 0.5f);\n    int _9744 = int(_706_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9744) && (k < 8); k++)\n    {\n        int param = _9739 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9734;\n        float3 _9769 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9774 = param_3 * left;\n        acc += (_9769 * _9774);\n        left -= _9774;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_706_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9803 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9803;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_706_fa_gi_px.x > 0.5f)\n    {\n        float4 _9845 = float4(fa_world_pos, 1.0f);\n        float2 _9864 = float2(dot(_706_fa_ct_vpx, _9845), dot(_706_fa_ct_vpy, _9845)) / max(dot(_706_fa_ct_vpw, _9845), 9.9999997473787516355514526367188e-05f).xx;\n        float _9873;\n        if (_706_fa_ct_a.y > 0.5f)\n        {\n            _9873 = (_9864.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9873 = 0.5f - (_9864.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9864.x * 0.5f) + 0.5f, _9873) * _706_fa_ct_a.zw), int2(0, 0), int2(_706_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_706_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _706_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_706_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_706_fa_cl_info.x) + int(_706_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_706_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6877;\n    if (fa_lm.z > 0.5f)\n    {\n        _6877 = 0.0f;\n    }\n    else\n    {\n        _6877 = 1.0f - clamp(_706_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6888 = _6877 < 1.0f;\n    bool _6894;\n    if (_6888)\n    {\n        int param = li;\n        _6894 = fa_light_baked(param);\n    }\n    else\n    {\n        _6894 = _6888;\n    }\n    return _6894 ? _6877 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _774_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _774_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _893 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _906 = (c - (ru * hx)) - p;\n        float3 _912 = ru * (2.0f * hx);\n        float _918 = max(dot(_912, _912), 9.9999999392252902907785028219223e-09f);\n        float _922 = dot(_906, _912);\n        float t = clamp((-_922) / _918, 0.0f, 1.0f);\n        if (_893)\n        {\n            float _937 = dot(r, _912);\n            float _943 = _918 - (_937 * _937);\n            if (abs(_943) > (9.9999997473787516355514526367188e-06f * _918))\n            {\n                t = clamp(((dot(r, _906) * _937) - _922) / _943, 0.0f, 1.0f);\n            }\n        }\n        return (p + _906) + (_912 * t);\n    }\n    float3 q = p;\n    float _975 = dot(r, axis);\n    bool _983;\n    if (_893)\n    {\n        _983 = abs(_975) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _983 = _893;\n    }\n    if (_983)\n    {\n        float _993 = dot(c - p, axis) / _975;\n        if (_993 > 0.0f)\n        {\n            q = p + (r * _993);\n        }\n    }\n    float3 _1006 = q - c;\n    float2 xy = float2(dot(_1006, ru), dot(_1006, uu));\n    if (shape > 0.5f)\n    {\n        float _1021 = length(xy);\n        if (_1021 > hx)\n        {\n            xy *= (hx / _1021);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _655 = abs(d);\n    float _657 = _655.x;\n    float _659 = _655.y;\n    bool _660 = _657 >= _659;\n    bool _668;\n    if (_660)\n    {\n        _668 = _657 >= _655.z;\n    }\n    else\n    {\n        _668 = _660;\n    }\n    int _669;\n    if (_668)\n    {\n        _669 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _683;\n        if (_659 >= _655.z)\n        {\n            _683 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _683 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _669 = _683;\n    }\n    return _669;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _813 = dot(d, right);\n    float _817 = dot(d, up);\n    float _828;\n    if (((_813 * _813) + (_817 * _817)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _828 = atan2(_817, _813) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _828 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_828 - floor(_828)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1059 = fa_light_base(param);\n    bool _1063 = _706_fa_ambient.w > 4.5f;\n    int param_1 = _1059;\n    float4 _1067 = fa_light_texel(param_1);\n    int param_2 = _1059 + 1;\n    float4 _1072 = fa_light_texel(param_2);\n    float _1075 = _1072.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1087 = _1063 && (_1075 > 2.5f);\n    fa_light_is_area = _1087;\n    bool _1089 = _1075 < 0.5f;\n    float3 l;\n    if (_1089)\n    {\n        l = normalize(_1067.xyz);\n        if (_1063)\n        {\n            int param_3 = _1059 + 6;\n            float4 _1103 = fa_light_texel(param_3);\n            if (_1103.z > 0.5f)\n            {\n                int param_4 = _1059 + 4;\n                float4 _1113 = fa_light_texel(param_4);\n                int param_5 = _1059 + 5;\n                float4 _1118 = fa_light_texel(param_5);\n                float2 param_6 = _1103.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1113.xyz) * _1113.w, (-dot(world_pos, _1118.xyz)) * _1118.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1148 = _1067.xyz;\n        float3 _1150 = _1148 - world_pos;\n        float3 to_light = _1150;\n        float _1153 = length(_1150);\n        float reach = _1153;\n        bool front = true;\n        if (_1087)\n        {\n            int param_8 = _1059 + 7;\n            reach = max(_1153 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1059 + 4;\n            float4 _1177 = fa_light_texel(param_9);\n            int param_10 = _1059 + 5;\n            float4 _1182 = fa_light_texel(param_10);\n            int param_11 = _1059 + 6;\n            float4 _1187 = fa_light_texel(param_11);\n            float _1188 = _1187.w;\n            int param_12 = _1059 + 2;\n            float3 _1195 = normalize(fa_light_texel(param_12).xyz);\n            bool _1197 = _1188 > 1.5f;\n            bool _1205;\n            if (!_1197)\n            {\n                _1205 = dot(_1195, to_light) < 0.0f;\n            }\n            else\n            {\n                _1205 = _1197;\n            }\n            front = _1205;\n            float3 r = 0.0f.xxx;\n            float3 _1214 = _706_fa_camera_pos.xyz - world_pos;\n            bool _1218 = dot(n, n) > 0.5f;\n            bool _1226;\n            if (_1218)\n            {\n                _1226 = dot(_1214, _1214) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1226 = _1218;\n            }\n            if (_1226)\n            {\n                r = reflect(-normalize(_1214), normalize(n));\n            }\n            float3 param_13 = _1148;\n            float3 param_14 = _1195;\n            float3 param_15 = _1177.xyz;\n            float3 param_16 = _1182.xyz;\n            float param_17 = _1177.w;\n            float param_18 = _1182.w;\n            float param_19 = _1188;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1262 = length(to_light);\n        dist = _1262;\n        l = to_light / max(_1262, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1276 = reach / max(_1067.w, 0.001000000047497451305389404296875f);\n        float _1282 = clamp(1.0f - (_1276 * _1276), 0.0f, 1.0f);\n        float _1284;\n        if (front)\n        {\n            _1284 = _1282 * _1282;\n        }\n        else\n        {\n            _1284 = 0.0f;\n        }\n        atten = _1284;\n        bool _1295 = _1075 < 2.5f;\n        if ((_1075 > 1.5f) && _1295)\n        {\n            int param_22 = _1059 + 2;\n            float4 _1303 = fa_light_texel(param_22);\n            float _1313 = _1303.w;\n            int param_23 = _1059 + 3;\n            float4 _1318 = fa_light_texel(param_23);\n            float _1319 = _1318.x;\n            float cos_inner = _1319;\n            if (_1319 > 1.5f)\n            {\n                cos_inner = lerp(_1313, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1313, cos_inner, dot(-l, normalize(_1303.xyz)));\n        }\n        if (_1063 && (_1075 < 1.5f))\n        {\n            int param_24 = _1059 + 6;\n            float4 _1343 = fa_light_texel(param_24);\n            if (_1343.z > 0.5f)\n            {\n                float3 _1351 = -to_light;\n                int param_25 = _1059 + 4;\n                int param_26 = _1059 + 5;\n                float3 _1365 = fa_light_texel(param_25).xyz;\n                float3 _1369 = fa_light_texel(param_26).xyz;\n                float3 _1378 = float3(dot(_1351, _1365), dot(_1351, _1369), dot(_1351, cross(_1365, _1369)));\n                float3 param_27 = _1378;\n                int _1382 = fa_cube_face(param_27);\n                int param_28 = _1382;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1409 = float2(dot(_1378, cross(param_29, param_30)), dot(_1378, param_30)) / max(dot(_1378, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1413 = _1382 / 3;\n                float2 param_31 = _1343.xy + (float2(float(_1382 - (_1413 * 3)), float(_1413)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1409.x), 0.5f - (0.5f * _1409.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1059 + 7;\n            float4 _1443 = fa_light_texel(param_33);\n            if (_1443.z > 0.5f)\n            {\n                int param_34 = _1059 + 2;\n                int param_35 = _1059 + 4;\n                int param_36 = _1059 + 5;\n                float2 param_37 = _1443.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1063 && _1295)\n            {\n                int param_42 = _1059 + 6;\n                float4 _1490 = fa_light_texel(param_42);\n                int param_43 = _1059 + 7;\n                float4 _1495 = fa_light_texel(param_43);\n                bool _1498 = _1490.z > 0.5f;\n                bool _1505;\n                if (!_1498)\n                {\n                    _1505 = _1495.z > 0.5f;\n                }\n                else\n                {\n                    _1505 = _1498;\n                }\n                if (_1505)\n                {\n                    int param_44 = _1059 + 2;\n                    float4 _1512 = fa_light_texel(param_44);\n                    float3 _1516 = normalize(_1512.xyz);\n                    int param_45 = _1059 + 4;\n                    float4 _1521 = fa_light_texel(param_45);\n                    int param_46 = _1059 + 5;\n                    float4 _1526 = fa_light_texel(param_46);\n                    if (_1498)\n                    {\n                        float3 _1534 = -to_light;\n                        float _1541 = _1512.w;\n                        float _1557 = 0.5f / max(dot(_1534, _1516) * (sqrt(max(1.0f - (_1541 * _1541), 0.0f)) / max(_1541, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1490.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1534, _1521.xyz) * _1557), 0.5f - (dot(_1534, _1526.xyz) * _1557));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1495.z > 0.5f)\n                    {\n                        float2 param_49 = _1495.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1516;\n                        float3 param_52 = _1521.xyz;\n                        float3 param_53 = _1526.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11104 = _1072.xyz * atten;\n    if (_1063)\n    {\n        _11104 *= fa_light_tint;\n    }\n    int _1626;\n    if (_1089)\n    {\n        _1626 = 0;\n    }\n    else\n    {\n        _1626 = ((_1075 > 1.5f) && (_1075 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11115 = { l, _11104, atten, 1.0f, dist, _1626 };\n    return _11115;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2358;\n    if (i == 0)\n    {\n        _2358 = _2368_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2374;\n        if (i == 1)\n        {\n            _2374 = _2368_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2382;\n            if (i == 2)\n            {\n                _2382 = _2368_fa_shadow_split.z;\n            }\n            else\n            {\n                _2382 = _2368_fa_shadow_split.w;\n            }\n            _2374 = _2382;\n        }\n        _2358 = _2374;\n    }\n    return _2358;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2415 = fa_shadow_depth(param, param_1);\n    float _2419;\n    if (conv.x < 0.5f)\n    {\n        _2419 = _2415;\n    }\n    else\n    {\n        _2419 = (conv.y * conv.z) / (conv.z - (_2415 * (conv.z - conv.y)));\n    }\n    return _2419;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2465 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2471 = float2(cos(_2465), sin(_2465));\n    float2 dir = _2471;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2480;\n        if (k < 0.0f)\n        {\n            _2480 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2480 = k;\n        }\n        float _2499 = clamp((_2480 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2518 = sqrt((float(i) + 0.5f) * 0.0625f) * _2499;\n            float2 param_3 = uv + (dir * (_2368_fa_shadow_bias.zw * _2518));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2532 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2532 < (zr - (_2518 * plane)))\n            {\n                sum += _2532;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2560 = sum / cnt;\n        float _2570;\n        if (k < 0.0f)\n        {\n            _2570 = (-k) / max(_2560, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2570 = k;\n        }\n        radius = clamp(((max(zr - _2560, 0.0f) * unit) * _2570) / texel_m, 1.5f, 16.0f);\n        dir = _2471;\n    }\n    float lit = 0.0f;\n    int _2596 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2596; i_1++)\n    {\n        float _2615 = sqrt((float(i_1) + 0.5f) / float(_2596)) * radius;\n        float2 param_7 = uv + (dir * (_2368_fa_shadow_bias.zw * _2615));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2615 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2596);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2661 = max(_2368_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2666 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2672 = sqrt(1.0f - (_2666 * _2666));\n    float _2680 = min(_2672 / max(_2666, 0.20000000298023223876953125f), 4.0f);\n    float _2685;\n    if (_2368_fa_shadow_bias.y > 0.0f)\n    {\n        _2685 = _2368_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2685 = 1.5f * _2368_fa_shadow_info[ci].x;\n    }\n    float4 _2710 = mul(float4(world + (n * (_2685 * _2672)), 1.0f), _2368_fa_shadow_mat[ci]);\n    float _2717 = _2710.x;\n    bool _2720 = _2717 < _2368_fa_shadow_rect[ci].x;\n    bool _2729;\n    if (!_2720)\n    {\n        _2729 = _2717 > _2368_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2729 = _2720;\n    }\n    bool _2738;\n    if (!_2729)\n    {\n        _2738 = _2710.y < _2368_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2738 = _2729;\n    }\n    bool _2747;\n    if (!_2738)\n    {\n        _2747 = _2710.y > _2368_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2747 = _2738;\n    }\n    bool _2754;\n    if (!_2747)\n    {\n        _2754 = _2710.z > 1.0f;\n    }\n    else\n    {\n        _2754 = _2747;\n    }\n    if (_2754)\n    {\n        return -1.0f;\n    }\n    float _2762;\n    if (_2368_fa_shadow_bias.x > 0.0f)\n    {\n        _2762 = _2368_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2762 = 1.5f * _2368_fa_shadow_info[ci].x;\n    }\n    float2 param = _2710.xy;\n    float4 param_1 = _2368_fa_shadow_rect[ci];\n    float param_2 = _2710.z - ((_2762 * (1.0f + (0.5f * _2680))) / _2661);\n    float param_3 = _2368_fa_shadow_info[ci].x;\n    float param_4 = _2661;\n    float param_5 = _2661 * 0.25f;\n    float param_6 = ((_2368_fa_shadow_info[ci].x * min(_2680, 3.0f)) * 0.5f) / _2661;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2368_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2368_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_706_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3140 = int(_2368_fa_shadow_cfg.x + 0.5f);\n    if (_3140 < 1)\n    {\n        return 1.0f;\n    }\n    float _3155 = dot(world - _2368_fa_shadow_eye.xyz, _2368_fa_shadow_fwd.xyz);\n    int param = _3140 - 1;\n    if (_3155 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3167 = _3140 > 1;\n    bool _3174;\n    if (_3167)\n    {\n        _3174 = _3155 > _2368_fa_shadow_split.x;\n    }\n    else\n    {\n        _3174 = _3167;\n    }\n    if (_3174)\n    {\n        ci = 1;\n    }\n    bool _3178 = _3140 > 2;\n    bool _3185;\n    if (_3178)\n    {\n        _3185 = _3155 > _2368_fa_shadow_split.y;\n    }\n    else\n    {\n        _3185 = _3178;\n    }\n    if (_3185)\n    {\n        ci = 2;\n    }\n    bool _3189 = _3140 > 3;\n    bool _3196;\n    if (_3189)\n    {\n        _3196 = _3155 > _2368_fa_shadow_split.z;\n    }\n    else\n    {\n        _3196 = _3189;\n    }\n    if (_3196)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3207 = min(_3140, 4);\n    float _3248;\n    for (int c = ci; c < _3207; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3227 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3227;\n            break;\n        }\n        if (_3227 < 0.0f)\n        {\n            continue;\n        }\n        s = _3227;\n        ci = c;\n        if (_2368_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3248 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3248 = _2368_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3267 = _2368_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3248, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3155 - (fa_shadow_split_at(param_7) - _3267)) / _3267, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3299;\n        if ((ci + 1) < _3140)\n        {\n            _3299 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3299 = 1.0f;\n        }\n        s = lerp(s, _3299, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3407 = _706_fa_ct_b.y > 0.5f;\n    bool _3413;\n    if (_3407)\n    {\n        _3413 = _706_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3413 = _3407;\n    }\n    if (_3413)\n    {\n        float _3427 = dot(_706_fa_ct_fwd.xyz, fa_world_pos) + _706_fa_ct_fwd.w;\n        float4 _3435 = float4(fa_world_pos, 1.0f);\n        float _3441 = dot(_706_fa_ct_vpw, _3435);\n        if (_3441 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3460 = float2(dot(_706_fa_ct_vpx, _3435), dot(_706_fa_ct_vpy, _3435)) / _3441.xx;\n            float _3465 = (_3460.x * 0.5f) + 0.5f;\n            float _3469;\n            if (_706_fa_ct_a.y > 0.5f)\n            {\n                _3469 = (_3460.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3469 = 0.5f - (_3460.y * 0.5f);\n            }\n            bool _3485 = _3465 >= 0.0f;\n            bool _3491;\n            if (_3485)\n            {\n                _3491 = _3465 < 1.0f;\n            }\n            else\n            {\n                _3491 = _3485;\n            }\n            bool _3497;\n            if (_3491)\n            {\n                _3497 = _3469 >= 0.0f;\n            }\n            else\n            {\n                _3497 = _3491;\n            }\n            bool _3503;\n            if (_3497)\n            {\n                _3503 = _3469 < 1.0f;\n            }\n            else\n            {\n                _3503 = _3497;\n            }\n            if (_3503)\n            {\n                float4 _3528 = fa_screen_tex.Load(int3(clamp(int2(float2(_3465, _3469) * _706_fa_ct_a.zw), int2(0, 0), int2(_706_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3531 = _3528.w > 0.5f;\n                bool _3547;\n                if (_3531)\n                {\n                    _3547 = abs(_3427 - _3528.x) <= (((0.00200000009499490261077880859375f * _3427) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3547 = _3531;\n                }\n                if (_3547)\n                {\n                    rt_hit = true;\n                    rt_vis = _3528.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3554 = !rt_hit;\n    bool _3561;\n    if (!_3554)\n    {\n        _3561 = _706_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3561 = _3554;\n    }\n    if (_3561)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3577;\n        if (_706_fa_ct_b.z > 0.5f)\n        {\n            _3577 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3577 = rt_vis;\n        }\n        return _3577;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3600 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3603 = _3600.w > 0.5f;\n    bool _3613;\n    if (_3603)\n    {\n        _3613 = abs(d - _3600.x) <= tol;\n    }\n    else\n    {\n        _3613 = _3603;\n    }\n    if (_3613)\n    {\n        best = min(best, mod(floor(_3600.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2820 = _706_fa_pbr.z < 0.5f;\n    bool _2827;\n    if (!_2820)\n    {\n        _2827 = _2368_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2827 = _2820;\n    }\n    if (_2827)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2368_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2840 = fa_light_texel(param);\n    float _2841 = _2840.x;\n    if (_2841 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2850 = int(_2841 + 0.5f);\n    int param_1 = _2850;\n    float4 _2854 = fa_light_texel(param_1);\n    int param_2 = _2850 + 1;\n    float4 _2859 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2862 = _2854.y;\n    if (_2862 > 0.0f)\n    {\n        float _2879 = 1.0f - smoothstep(0.75f * _2862, _2862, length(world - _2368_fa_shadow_eye.xyz));\n        fade = _2879;\n        if (_2879 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2854.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2903 = (_2850 + 2) + (face * 6);\n    int param_4 = _2903;\n    int param_5 = _2903 + 1;\n    int param_6 = _2903 + 3;\n    float4 _2917 = fa_light_texel(param_6);\n    int param_7 = _2903 + 4;\n    float4 _2922 = fa_light_texel(param_7);\n    int param_8 = _2903 + 5;\n    float4 _2927 = fa_light_texel(param_8);\n    float _2939 = _2927.x * max(dot(_2917, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2944 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2967 = clamp(dot(n, _2917.xyz), -1.0f, 1.0f);\n    float _2986 = min(sqrt(1.0f - (_2967 * _2967)) / max(abs(dot(n, world - lpos)) / max(dot(_2917, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2989 = _2859.y;\n    float _2991;\n    if (_2989 > 0.0f)\n    {\n        _2991 = _2989;\n    }\n    else\n    {\n        _2991 = 1.5f * _2939;\n    }\n    float4 _3011 = float4(world + (n * (_2991 * sqrt(1.0f - (_2944 * _2944)))), 1.0f);\n    float _3015 = dot(_2917, _3011);\n    float _3018 = _2927.y;\n    if (_3015 < _3018)\n    {\n        return 1.0f;\n    }\n    float2 _3033 = float2(dot(fa_light_texel(param_4), _3011), dot(fa_light_texel(param_5), _3011)) / _3015.xx;\n    float _3035 = _3033.x;\n    bool _3038 = _3035 < _2922.x;\n    bool _3047;\n    if (!_3038)\n    {\n        _3047 = _3035 > _2922.z;\n    }\n    else\n    {\n        _3047 = _3038;\n    }\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3033.y < _2922.y;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3065;\n    if (!_3056)\n    {\n        _3065 = _3033.y > _2922.w;\n    }\n    else\n    {\n        _3065 = _3056;\n    }\n    if (_3065)\n    {\n        return 1.0f;\n    }\n    float _3071 = _2859.x;\n    float _3073;\n    if (_3071 > 0.0f)\n    {\n        _3073 = _3071;\n    }\n    else\n    {\n        _3073 = 1.5f * _2939;\n    }\n    float2 param_9 = _3033;\n    float4 param_10 = _2922;\n    float param_11 = _3015 - (_3073 * (1.0f + (0.5f * _2986)));\n    float param_12 = _2939;\n    float param_13 = 1.0f;\n    float param_14 = _2927.z * 0.25f;\n    float param_15 = (_2939 * min(_2986, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3018, _2927.z);\n    int param_17 = int(_2854.z + 0.5f);\n    float param_18 = _2854.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3633 = _706_fa_ct_b.w > 0.5f;\n    bool _3639;\n    if (_3633)\n    {\n        _3639 = _706_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3639 = _3633;\n    }\n    bool _3645;\n    if (_3639)\n    {\n        _3645 = _2368_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3645 = _3639;\n    }\n    if (_3645)\n    {\n        int param = (int(_2368_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3657 = fa_light_texel(param);\n        float _3658 = _3657.z;\n        if (_3658 > 0.5f)\n        {\n            traced = true;\n            float _3671 = dot(_706_fa_ct_fwd.xyz, world) + _706_fa_ct_fwd.w;\n            float _3677 = ((0.00200000009499490261077880859375f * _3671) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3683 = float4(world, 1.0f);\n            float _3688 = dot(_706_fa_ct_vpw, _3683);\n            if (_3688 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3705 = float2(dot(_706_fa_ct_vpx, _3683), dot(_706_fa_ct_vpy, _3683)) / _3688.xx;\n                float _3710 = (_3705.x * 0.5f) + 0.5f;\n                float _3714;\n                if (_706_fa_ct_a.y > 0.5f)\n                {\n                    _3714 = (_3705.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3714 = 0.5f - (_3705.y * 0.5f);\n                }\n                bool _3730 = _3710 >= 0.0f;\n                bool _3736;\n                if (_3730)\n                {\n                    _3736 = _3710 < 1.0f;\n                }\n                else\n                {\n                    _3736 = _3730;\n                }\n                bool _3742;\n                if (_3736)\n                {\n                    _3742 = _3714 >= 0.0f;\n                }\n                else\n                {\n                    _3742 = _3736;\n                }\n                bool _3748;\n                if (_3742)\n                {\n                    _3748 = _3714 < 1.0f;\n                }\n                else\n                {\n                    _3748 = _3742;\n                }\n                if (_3748)\n                {\n                    int2 _3755 = int2(_706_fa_ct_a.zw);\n                    int2 _3766 = clamp(int2(float2(_3710, _3714) * _706_fa_ct_a.zw), int2(0, 0), _3755 - int2(1, 1));\n                    float _3770;\n                    if (_3658 < 1.5f)\n                    {\n                        _3770 = 1.0f;\n                    }\n                    else\n                    {\n                        _3770 = (_3658 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3785 = fa_screen_tex.Load(int3(_3766, 0));\n                    bool _3788 = _3785.w > 0.5f;\n                    bool _3798;\n                    if (_3788)\n                    {\n                        _3798 = abs(_3671 - _3785.x) <= _3677;\n                    }\n                    else\n                    {\n                        _3798 = _3788;\n                    }\n                    if (_3798)\n                    {\n                        best = mod(floor(_3785.z / _3770), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3766 + int2(-1, -1);\n                        int2 param_2 = _3755;\n                        float param_3 = _3671;\n                        float param_4 = _3677;\n                        float param_5 = _3770;\n                        float param_6 = best;\n                        float _3824 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3824;\n                        int2 param_7 = _3766 + int2(0, -1);\n                        int2 param_8 = _3755;\n                        float param_9 = _3671;\n                        float param_10 = _3677;\n                        float param_11 = _3770;\n                        float param_12 = _3824;\n                        float _3839 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3839;\n                        int2 param_13 = _3766 + int2(1, -1);\n                        int2 param_14 = _3755;\n                        float param_15 = _3671;\n                        float param_16 = _3677;\n                        float param_17 = _3770;\n                        float param_18 = _3839;\n                        float _3854 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3854;\n                        int2 param_19 = _3766 + int2(-1, 0);\n                        int2 param_20 = _3755;\n                        float param_21 = _3671;\n                        float param_22 = _3677;\n                        float param_23 = _3770;\n                        float param_24 = _3854;\n                        float _3869 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3869;\n                        int2 param_25 = _3766 + int2(1, 0);\n                        int2 param_26 = _3755;\n                        float param_27 = _3671;\n                        float param_28 = _3677;\n                        float param_29 = _3770;\n                        float param_30 = _3869;\n                        float _3884 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3884;\n                        int2 param_31 = _3766 + int2(-1, 1);\n                        int2 param_32 = _3755;\n                        float param_33 = _3671;\n                        float param_34 = _3677;\n                        float param_35 = _3770;\n                        float param_36 = _3884;\n                        float _3899 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3899;\n                        int2 param_37 = _3766 + int2(0, 1);\n                        int2 param_38 = _3755;\n                        float param_39 = _3671;\n                        float param_40 = _3677;\n                        float param_41 = _3770;\n                        float param_42 = _3899;\n                        float _3914 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3914;\n                        int2 param_43 = _3766 + int2(1, 1);\n                        int2 param_44 = _3755;\n                        float param_45 = _3671;\n                        float param_46 = _3677;\n                        float param_47 = _3770;\n                        float param_48 = _3914;\n                        float _3929 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3929;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3932 = !traced;\n    bool _3939;\n    if (!_3932)\n    {\n        _3939 = _706_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3939 = _3932;\n    }\n    if (_3939)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6091 = _706_fa_ct_a.x < 0.5f;\n    bool _6098;\n    if (!_6091)\n    {\n        _6098 = _2368_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6098 = _6091;\n    }\n    if (_6098)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2368_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6111 = fa_light_texel(param);\n    float _6112 = _6111.y;\n    float len = _6112;\n    if (_6112 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6124 = length(world - _706_fa_camera_pos.xyz);\n    float _6133 = 1.0f - smoothstep(0.5f * _706_fa_ct_b.x, _706_fa_ct_b.x, _6124);\n    if (_6133 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6139 = len;\n    float _6142 = min(_6139, 0.89999997615814208984375f * dist);\n    len = _6142;\n    float _6147 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6124);\n    float _6152 = _6147 + (0.5f * _6142);\n    float3 _6158 = world + (gn * _6147);\n    float _6160 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6221;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6175 = (float(k) + _6160) * 0.083333335816860198974609375f;\n        float3 _6183 = _6158 + (l * (_6175 * len));\n        float4 _6189 = float4(_6183, 1.0f);\n        float _6194 = dot(_706_fa_ct_vpw, _6189);\n        if (_6194 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6212 = float2(dot(_706_fa_ct_vpx, _6189), dot(_706_fa_ct_vpy, _6189)) / _6194.xx;\n        float _6216 = _6212.x * 0.5f;\n        float _6217 = _6216 + 0.5f;\n        if (_706_fa_ct_a.y > 0.5f)\n        {\n            _6221 = (_6212.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6221 = 0.5f - (_6212.y * 0.5f);\n        }\n        bool _6237 = _6217 < 0.0f;\n        bool _6244;\n        if (!_6237)\n        {\n            _6244 = _6217 >= 1.0f;\n        }\n        else\n        {\n            _6244 = _6237;\n        }\n        bool _6251;\n        if (!_6244)\n        {\n            _6251 = _6221 < 0.0f;\n        }\n        else\n        {\n            _6251 = _6244;\n        }\n        bool _6258;\n        if (!_6251)\n        {\n            _6258 = _6221 >= 1.0f;\n        }\n        else\n        {\n            _6258 = _6251;\n        }\n        if (_6258)\n        {\n            break;\n        }\n        float4 _6282 = fa_screen_tex.Load(int3(clamp(int2(float2(_6217, _6221) * _706_fa_ct_a.zw), int2(0, 0), int2(_706_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6282.w < 0.5f)\n        {\n            continue;\n        }\n        float _6300 = (dot(_706_fa_ct_fwd.xyz, _6183) + _706_fa_ct_fwd.w) - _6282.x;\n        if ((_6300 > _6147) && (_6300 < _6152))\n        {\n            occ = max(occ, (1.0f - (_6175 * _6175)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6217, 0.5f - _6216), min(_6221, 1.0f - _6221))));\n        }\n    }\n    return 1.0f - (occ * _6133);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6962 = fa_baked_keep(param);\n    if (_6962 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11185 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11185;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6988 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11187 = _6988.color;\n    float _11188 = _6988.attenuation;\n    float _11189 = _6988.shadow;\n    bool _6991 = _6988.type == 0;\n    if (_6991 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6988.direction;\n        float _7002 = fa_shadow_factor(param_5, param_6);\n        _11189 = _7002;\n        _11187 *= _7002;\n    }\n    else\n    {\n        bool _7013 = _6988.type != 0;\n        bool _7019;\n        if (_7013)\n        {\n            _7019 = _11188 > 0.0f;\n        }\n        else\n        {\n            _7019 = _7013;\n        }\n        if (_7019)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6988.direction;\n            float _7038 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11189 = _7038;\n            _11187 *= _7038;\n        }\n    }\n    bool _7048 = _706_fa_ct_a.x > 0.5f;\n    bool _7054;\n    if (_7048)\n    {\n        _7054 = _11188 > 0.0f;\n    }\n    else\n    {\n        _7054 = _7048;\n    }\n    if (_7054)\n    {\n        float _7061;\n        if (_6991)\n        {\n            _7061 = 1000000000.0f;\n        }\n        else\n        {\n            _7061 = _6988._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6988.direction;\n        float param_18 = _7061;\n        float _7079 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11189 *= _7079;\n        _11187 *= _7079;\n    }\n    float _7092 = _11188;\n    float _7093 = _7092 * _6962;\n    _11188 = _7093;\n    float3 _7097 = _11187;\n    float3 _7098 = _7097 * _6962;\n    _11187 = _7098;\n    LightSample _11204 = { _6988.direction, _7098, _7093, _11189, _6988._distance, _6988.type };\n    return _11204;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7132 = v - (n * dot(v, n));\n    float3 t = _7132;\n    float _7136 = dot(_7132, _7132);\n    float l2 = _7136;\n    if (_7136 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7146;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7146 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7146 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7146;\n        l2 = dot(_7146, _7146);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7533;\n    if ((j == 0) || (j == 7))\n    {\n        _7533 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7543;\n        if ((j == 3) || (j == 4))\n        {\n            _7543 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7543 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7533 = _7543;\n    }\n    float _7564;\n    if ((j == 1) || (j == 2))\n    {\n        _7564 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7573;\n        if ((j == 5) || (j == 6))\n        {\n            _7573 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7573 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7564 = _7573;\n    }\n    return (pc + (ex * _7533)) + (ey * _7564);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7181 = dot(a, a);\n    float _7185 = dot(b, b);\n    if ((_7181 < 1.0000000195414813782625560981111e-24f) || (_7185 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7199 = a * rsqrt(_7181);\n    float3 _7204 = b * rsqrt(_7185);\n    float _7208 = dot(_7199, _7204);\n    float _7211 = abs(_7208);\n    float g = (((((((((((0.0416471660137176513671875f * _7211) - 0.1924748718738555908203125f) * _7211) + 0.4179156124591827392578125f) * _7211) - 0.616057217121124267578125f) * _7211) + 0.777722418308258056640625f) * _7211) - 0.999542415142059326171875f) * _7211) + 1.570791721343994140625f;\n    if (_7208 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7208 * _7208), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7199, _7204) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7268 = a.z > 0.0f;\n    bool _7272 = b.z > 0.0f;\n    if (_7268 && _7272)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7268 != _7272)\n        {\n            float3 _7307 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7307.z = 0.0f;\n            if (_7268)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7307;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7307;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7307;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7307;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7356 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7382 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7408 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7434 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7356;\n    float3 param_1 = _7382;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7382;\n    float3 param_7 = _7408;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7408;\n    float3 param_13 = _7434;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7434;\n    float3 param_19 = _7356;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7602 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7620;\n    for (int k = 0; k < (2 * _7602); k++)\n    {\n        bool _7617 = k >= _7602;\n        if (_7617)\n        {\n            _7620 = k - _7602;\n        }\n        else\n        {\n            _7620 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7602 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7666 = 2 * _7620;\n            int param_4 = _7666 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7666 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7666 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7703 = _7617.xxxx;\n        float4 param_16 = float4(_7703.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7703.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7703.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7703.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7714 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7617)\n        {\n            float2 _11457 = sum;\n            _11457.y = _11457.y + _7714;\n            sum = _11457;\n        }\n        else\n        {\n            float2 _11460 = sum;\n            _11460.x = _11460.x + _7714;\n            sum = _11460;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7738 = fa_light_base(param);\n    int param_1 = _7738;\n    int param_2 = _7738 + 1;\n    int param_3 = _7738 + 2;\n    int param_4 = _7738 + 4;\n    float4 _7760 = fa_light_texel(param_4);\n    int param_5 = _7738 + 5;\n    float4 _7765 = fa_light_texel(param_5);\n    int param_6 = _7738 + 6;\n    float4 _7770 = fa_light_texel(param_6);\n    float _7771 = _7770.w;\n    float3 _7776 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7778 = _7771 < 1.5f;\n    bool _7785;\n    if (_7778)\n    {\n        _7785 = dot(normalize(fa_light_texel(param_3).xyz), _7776) >= 0.0f;\n    }\n    else\n    {\n        _7785 = _7778;\n    }\n    if (_7785)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7794 = (_7771 > 0.5f) && _7778;\n    float _7798 = _7794 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7801 = _7760.xyz;\n    float _7803 = _7760.w;\n    float3 _7809 = _7765.xyz;\n    float _7811 = _7765.w;\n    float3 up = _7809 * (_7811 * _7798);\n    float _7817;\n    if (_7794)\n    {\n        _7817 = (3.1415927410125732421875f * _7803) * _7803;\n    }\n    else\n    {\n        _7817 = (4.0f * _7803) * _7811;\n    }\n    if (_7771 > 1.5f)\n    {\n        float3 _7843 = cross(_7801, -_7776);\n        float3 perp = _7843;\n        float _7847 = dot(_7843, _7843);\n        float3 _7850;\n        if (_7847 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7850 = perp * rsqrt(_7847);\n        }\n        else\n        {\n            _7850 = _7809;\n        }\n        perp = _7850;\n        up = _7850 * _7811;\n    }\n    float _7871 = max(_7817, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7881 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7881;\n    float3 param_10 = n;\n    float3 param_11 = _7776;\n    float3 param_12 = _7881;\n    float3 param_13 = n;\n    float3 param_14 = _7801 * (_7803 * _7798);\n    float3 param_15 = _7881;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7912 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7912;\n    float2 param_21 = _7912 + float2(64.0f, 0.0f);\n    float4 _7922 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7771;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7934 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7934.x) + (((f0 * _7922.x) + ((f90.xxx - f0) * _7922.y)) * _7934.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7776, _7776)) + _7871) / _7871) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5702 = 1.0f / alpha;\n    return ((2.0f + _5702) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5702)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5737 = max(dot(L.nc, l), 0.0f);\n    float _5743 = max(dot(L.nc, h), 0.0f);\n    float _5752 = ((_5743 * _5743) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5752) * _5752)) * (0.5f / max(lerp((2.0f * _5737) * L.coat_ndv, _5737 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5737)) * _5737;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7971;\n    if (L.sheen_on)\n    {\n        _7971 = L.sheen_scale;\n    }\n    else\n    {\n        _7971 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7971);\n    float3 _7984 = normalize(l + v);\n    int param = li;\n    float3 _7995 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8004 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7984), 0.0f);\n        float param_3 = _8004;\n        float param_4 = ndv;\n        result += ((L.sheen * _7995) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8004)) * _8004) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7984;\n        float param_8 = max(dot(v, _7984), 0.0f);\n        result += (_7995 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5605 = tdh / at;\n    float _5609 = bdh / ab;\n    float _5621 = ((_5605 * _5605) + (_5609 * _5609)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5621) * _5621);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5805 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5809 = max(_5805 * 0.25f, 1.0f);\n    float _5831 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5835 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5831) * pow(sqrt(max(1.0f - (_5831 * _5831), 0.0f)), _5805)) * (_5805 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5835) * pow(sqrt(max(1.0f - (_5835 * _5835), 0.0f)), _5809)) * (_5809 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5882 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5895 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5961 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5961) * _5961);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5895 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5882);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5895;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5895 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5882, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5882));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4867 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4870 = _4867.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4870 * _4870, exp2((-9.27999973297119140625f) * ndv)) * _4870) + _4867.y)) + _4867.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4298 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4305 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4312 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4318 = dot(bx.xyz, d);\n    float _4322 = dot(by.xyz, d);\n    float _4326 = dot(bz.xyz, d);\n    float _4332;\n    if (_4318 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4332 = (1.0f - _4298) / _4318;\n    }\n    else\n    {\n        float _4346;\n        if (_4318 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4346 = ((-1.0f) - _4298) / _4318;\n        }\n        else\n        {\n            _4346 = 1000000015047466219876688855040.0f;\n        }\n        _4332 = _4346;\n    }\n    float tx = _4332;\n    float _4363;\n    if (_4322 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4363 = (1.0f - _4305) / _4322;\n    }\n    else\n    {\n        float _4376;\n        if (_4322 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4376 = ((-1.0f) - _4305) / _4322;\n        }\n        else\n        {\n            _4376 = 1000000015047466219876688855040.0f;\n        }\n        _4363 = _4376;\n    }\n    float ty = _4363;\n    float _4392;\n    if (_4326 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4392 = (1.0f - _4312) / _4326;\n    }\n    else\n    {\n        float _4405;\n        if (_4326 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4405 = ((-1.0f) - _4312) / _4326;\n        }\n        else\n        {\n            _4405 = 1000000015047466219876688855040.0f;\n        }\n        _4392 = _4405;\n    }\n    float _4417 = tx;\n    float _4420 = (_4417 > 0.0f) ? _4417 : 1000000015047466219876688855040.0f;\n    tx = _4420;\n    float _4421 = ty;\n    float _4424 = (_4421 > 0.0f) ? _4421 : 1000000015047466219876688855040.0f;\n    ty = _4424;\n    float _4434 = min(_4420, min(_4424, (_4392 > 0.0f) ? _4392 : 1000000015047466219876688855040.0f));\n    if (_4434 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4450 = (fa_world_pos + (d * _4434)) - posw.xyz;\n    float3 _4455;\n    if (dot(_4450, _4450) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4455 = normalize(_4450);\n    }\n    else\n    {\n        _4455 = d;\n    }\n    return _4455;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4130;\n    if (lv == 0)\n    {\n        _4130 = 0.0f;\n    }\n    else\n    {\n        _4130 = res + 2.0f;\n    }\n    float _4140;\n    if (lv == 0)\n    {\n        _4140 = 0.0f;\n    }\n    else\n    {\n        _4140 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4130, _4140)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4186;\n    if (res > 64.5f)\n    {\n        _4186 = 5.0f;\n    }\n    else\n    {\n        _4186 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4201 = clamp(rough, 0.0f, 1.0f) * (_4186 - 1.0f);\n    int _4208 = int(min(floor(_4201), _4186 - 2.0f));\n    float _4213 = _4201 - float(_4208);\n    float3 param = d;\n    float2 _4217 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4208;\n    float2 param_4 = _4217;\n    float3 _4227 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4213 < 0.00200000009499490261077880859375f)\n    {\n        return _4227;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4208 + 1;\n    float2 param_8 = _4217;\n    return lerp(_4227, fa_probe_level(param_5, param_6, param_7, param_8), _4213.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4481 = (1.0f - _706_fa_rpa_tile.w) - _706_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4485 = _4481 > 0.0005000000237487256526947021484375f;\n    bool _4492;\n    if (_4485)\n    {\n        _4492 = _706_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4492 = _4485;\n    }\n    if (_4492)\n    {\n        float _4498 = rough * rough;\n        float _4529 = 0.60000002384185791015625f * _4498;\n        outc = lerp(lerp(_706_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_706_fa_env_horizon.xyz, _706_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4498)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4529, 0.0500000007450580596923828125f + _4529, d.y).xxx), ((_706_fa_env_sky.xyz + _706_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4498 * 0.60000002384185791015625f).xxx) * _4481;\n    }\n    float4 _4593;\n    float4 _4614;\n    float4 _4628;\n    float4 _4642;\n    float4 _4656;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _706_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4481;\n        bool _4583;\n        if (_4485)\n        {\n            _4583 = _706_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4583 = _4485;\n        }\n        bool run = _4583;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4593 = _706_fa_rpa_tile;\n            }\n            else\n            {\n                _4593 = _706_fa_rpb_tile;\n            }\n            origin = _4593.xy;\n            res = _4593.z;\n            wgt = _4593.w;\n            run = _4593.w > 0.0f;\n            if (t == 1)\n            {\n                _4614 = _706_fa_rpa_pos;\n            }\n            else\n            {\n                _4614 = _706_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4628 = _706_fa_rpa_bx;\n            }\n            else\n            {\n                _4628 = _706_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4642 = _706_fa_rpa_by;\n            }\n            else\n            {\n                _4642 = _706_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4656 = _706_fa_rpa_bz;\n            }\n            else\n            {\n                _4656 = _706_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4614;\n                float4 param_2 = _4628;\n                float4 param_3 = _4642;\n                float4 param_4 = _4656;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5425 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5425, _5425) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5425), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5453;\n            if (L.aniso >= 0.0f)\n            {\n                _5453 = L.b;\n            }\n            else\n            {\n                _5453 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5453, v), _5453), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5484 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5484.x) + (L.f90.xxx * _5484.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5554 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5554.x) + _5554.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_706_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_706_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6404 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6408 = fa_xm_origin(param_1);\n    float2 _6414 = (uv * _6404) - 0.5f.xx;\n    float2 _6417 = frac(_6414);\n    float2 _6420 = floor(_6414);\n    float2 param_2 = _6404;\n    float2 param_3 = _6408;\n    float2 param_4 = _6420;\n    float2 param_5 = _6404;\n    float2 param_6 = _6408;\n    float2 param_7 = _6420 + float2(1.0f, 0.0f);\n    float2 param_8 = _6404;\n    float2 param_9 = _6408;\n    float2 param_10 = _6420 + float2(0.0f, 1.0f);\n    float2 param_11 = _6404;\n    float2 param_12 = _6408;\n    float2 param_13 = _6420 + 1.0f.xx;\n    float3 _6462 = _6417.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6462), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6462), _6417.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6481 = max(_706_fa_tr_b.w - 1.0f, 0.0f);\n    float _6485 = clamp(lod, 0.0f, _6481);\n    int _6489 = int(floor(_6485));\n    int param = _6489;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6499 = float(_6489);\n    float _6500 = _6485 - _6499;\n    bool _6502 = _6500 > 0.001000000047497451305389404296875f;\n    bool _6509;\n    if (_6502)\n    {\n        _6509 = _6499 < _6481;\n    }\n    else\n    {\n        _6509 = _6502;\n    }\n    if (_6509)\n    {\n        int param_2 = _6489 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6500.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6535 = fa_env_brdf(param, param_1);\n    float3 _6559 = ((1.0f.xxx - clamp((f0 * _6535.x) + (f90.xxx * _6535.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6559;\n    float _6565 = max(s.thickness, 0.0f);\n    bool _6570 = _6565 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6570)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6565);\n    }\n    bool _6595 = _706_fa_tr_a.w > 1.5f;\n    bool _6601;\n    if (_6595)\n    {\n        _6601 = _706_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6601 = _6595;\n    }\n    bool _6608;\n    if (!_6601)\n    {\n        _6608 = _706_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6608 = _6601;\n    }\n    if (_6608)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6623 = float4(fa_world_pos, 1.0f);\n    float _6628 = dot(_706_fa_ct_vpw, _6623);\n    float2 uv0 = 0.5f.xx;\n    if (_6628 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6646 = float2(dot(_706_fa_ct_vpx, _6623), dot(_706_fa_ct_vpy, _6623)) / _6628.xx;\n        float _6654;\n        if (_706_fa_ct_a.y > 0.5f)\n        {\n            _6654 = (_6646.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6654 = 0.5f - (_6646.y * 0.5f);\n        }\n        uv0 = float2((_6646.x * 0.5f) + 0.5f, _6654);\n    }\n    if (_706_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6675 = fa_xm_size(param_2);\n        float2 _6683 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6675);\n        if (fa_screen_tex.Load(int3(int2(_6683), 0)).w > 0.5f)\n        {\n            int _6703 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6726 = abs(dx) > _6703;\n                    bool _6734;\n                    if (!_6726)\n                    {\n                        _6734 = abs(dy) > _6703;\n                    }\n                    else\n                    {\n                        _6734 = _6726;\n                    }\n                    if (_6734)\n                    {\n                        continue;\n                    }\n                    float4 _6755 = fa_screen_tex.Load(int3(int2(clamp(_6683 + float2(float(dx), float(dy)), 0.0f.xx, _6675 - 1.0f.xx)), 0));\n                    if (_6755.w > 0.5f)\n                    {\n                        acc += _6755.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6559 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6570)\n    {\n        float4 _6803 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6565), 1.0f);\n        float _6808 = dot(_706_fa_ct_vpw, _6803);\n        uv = 0.5f.xx;\n        if (_6808 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6825 = float2(dot(_706_fa_ct_vpx, _6803), dot(_706_fa_ct_vpy, _6803)) / _6808.xx;\n            float _6833;\n            if (_706_fa_ct_a.y > 0.5f)\n            {\n                _6833 = (_6825.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6833 = 0.5f - (_6825.y * 0.5f);\n            }\n            uv = float2((_6825.x * 0.5f) + 0.5f, _6833);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_706_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2368_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3327 = int(_2368_fa_shadow_cfg.x + 0.5f);\n    float _3337 = dot(world - _2368_fa_shadow_eye.xyz, _2368_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _3342 = _3327 > 0;\n    bool _3351;\n    if (_3342)\n    {\n        int param = _3327 - 1;\n        _3351 = _3337 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3351 = _3342;\n    }\n    if (_3351)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3357 = _3327 > 1;\n        bool _3364;\n        if (_3357)\n        {\n            _3364 = _3337 > _2368_fa_shadow_split.x;\n        }\n        else\n        {\n            _3364 = _3357;\n        }\n        if (_3364)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3370 = _3327 > 2;\n        bool _3377;\n        if (_3370)\n        {\n            _3377 = _3337 > _2368_fa_shadow_split.y;\n        }\n        else\n        {\n            _3377 = _3370;\n        }\n        if (_3377)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3383 = _3327 > 3;\n        bool _3390;\n        if (_3383)\n        {\n            _3390 = _3337 > _2368_fa_shadow_split.z;\n        }\n        else\n        {\n            _3390 = _3383;\n        }\n        if (_3390)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8156 = int2(frag) & int2(3, 3);\n    int _8159 = _8156.x;\n    int _8162 = _8156.y;\n    int _8163 = _8162 & 1;\n    int _8176 = _8162 >> 1;\n    return (float((4 * ((2 * ((_8159 & 1) ^ _8163)) + _8163)) + ((2 * ((_8159 >> 1) ^ _8176)) + _8176)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8199 = _706_fa_retro.z > 0.5f;\n    if (_8199)\n    {\n        float3 param = c;\n        float3 _8204 = fa_linear_to_srgb(param);\n        c = _8204;\n    }\n    float _8209 = exp2(_706_fa_retro.x) - 1.0f;\n    float _8214;\n    if (_706_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8214 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8214 = 0.5f;\n    }\n    c = floor((c * _8209) + _8214.xxx) / _8209.xxx;\n    if (_8199)\n    {\n        float3 param_2 = c;\n        float3 _8240 = fa_srgb_to_linear(param_2);\n        c = _8240;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _10708 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10708 = -_10708;\n    }\n    float2 param = fa_uv;\n    float2 _9978 = fa_retro_uv(param);\n    float3 _9988 = normalize(_706_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10721 = { fa_world_pos, _10708, fa_world_tangent, _9978, fa_vertex_color, _9988, gl_FrontFacing };\n    SurfaceInput param_2 = _10721;\n    Surface _9996 = fa_standard_surface(param_2);\n    float3 _10739 = _9996.albedo;\n    float _10740 = _9996.alpha;\n    float3 _10741 = _9996.normal;\n    float _10742 = _9996.metallic;\n    float _10743 = _9996.roughness;\n    float _10744 = _9996.occlusion;\n    float3 _10745 = _9996.emission;\n    float _10746 = _9996.clearcoat;\n    float _10747 = _9996.clearcoat_roughness;\n    float3 _10748 = _9996.sheen_color;\n    float _10749 = _9996.sheen_roughness;\n    float _10750 = _9996.anisotropy;\n    float _10751 = _9996.anisotropy_rotation;\n    float _10752 = _9996.specular;\n    float _10753 = _9996.ior;\n    float3 _10754 = _9996.specular_color;\n    float _10755 = _9996.transmission;\n    float _10756 = _9996.thickness;\n    float3 _10757 = _9996.attenuation_color;\n    float _10758 = _9996.attenuation_distance;\n    float _10759 = _9996.hair;\n    float _10760 = _9996.hair_shift;\n    float _10761 = _9996.hair_secondary_shift;\n    float3 _10762 = _9996.hair_secondary_color;\n    float _10763 = _9996.hair_wrap;\n    float2 _10764 = _9996.hair_flow;\n    SurfaceInput _10729 = { fa_world_pos, _10708, fa_world_tangent, _9978, fa_vertex_color, _9988, gl_FrontFacing };\n    SurfaceInput param_3 = _10729;\n    Surface param_4 = _9996;\n    surface(param_3, param_4);\n    _10739 = param_4.albedo;\n    _10740 = param_4.alpha;\n    _10741 = param_4.normal;\n    _10742 = param_4.metallic;\n    _10743 = param_4.roughness;\n    _10744 = param_4.occlusion;\n    _10745 = param_4.emission;\n    _10746 = param_4.clearcoat;\n    _10747 = param_4.clearcoat_roughness;\n    _10748 = param_4.sheen_color;\n    _10749 = param_4.sheen_roughness;\n    _10750 = param_4.anisotropy;\n    _10751 = param_4.anisotropy_rotation;\n    _10752 = param_4.specular;\n    _10753 = param_4.ior;\n    _10754 = param_4.specular_color;\n    _10755 = param_4.transmission;\n    _10756 = param_4.thickness;\n    _10757 = param_4.attenuation_color;\n    _10758 = param_4.attenuation_distance;\n    _10759 = param_4.hair;\n    _10760 = param_4.hair_shift;\n    _10761 = param_4.hair_secondary_shift;\n    _10762 = param_4.hair_secondary_color;\n    _10763 = param_4.hair_wrap;\n    _10764 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10708;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10739 = param_7;\n    _10741 = param_8;\n    if (_706_fa_emissive.w < 0.5f)\n    {\n        Surface _10870 = { _10739, _10740, _10741, _10742, _10743, _10744, _10745, _10746, _10747, _10748, _10749, _10750, _10751, _10752, _10753, _10754, _10755, _10756, _10757, _10758, _10759, _10760, _10761, _10762, _10763, _10764 };\n        Surface param_9 = _10870;\n        float3 param_10 = _10708;\n        fa_apply_weather(param_9, param_10);\n        _10739 = param_9.albedo;\n        _10740 = param_9.alpha;\n        _10741 = param_9.normal;\n        _10742 = param_9.metallic;\n        _10743 = param_9.roughness;\n        _10744 = param_9.occlusion;\n        _10745 = param_9.emission;\n        _10746 = param_9.clearcoat;\n        _10747 = param_9.clearcoat_roughness;\n        _10748 = param_9.sheen_color;\n        _10749 = param_9.sheen_roughness;\n        _10750 = param_9.anisotropy;\n        _10751 = param_9.anisotropy_rotation;\n        _10752 = param_9.specular;\n        _10753 = param_9.ior;\n        _10754 = param_9.specular_color;\n        _10755 = param_9.transmission;\n        _10756 = param_9.thickness;\n        _10757 = param_9.attenuation_color;\n        _10758 = param_9.attenuation_distance;\n        _10759 = param_9.hair;\n        _10760 = param_9.hair_shift;\n        _10761 = param_9.hair_secondary_shift;\n        _10762 = param_9.hair_secondary_color;\n        _10763 = param_9.hair_wrap;\n        _10764 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_706_fa_emissive.w > 0.5f)\n    {\n        result = _10739;\n    }\n    else\n    {\n        float3 _10048 = normalize(_10741);\n        float _10055 = clamp(_10742, 0.0f, 1.0f);\n        float _10059 = clamp(_10743, 0.0500000007450580596923828125f, 1.0f);\n        float _10063 = _10059 * _10059;\n        float _10067 = _10063 * _10063;\n        float _10072 = max(dot(_10048, _9988), 9.9999997473787516355514526367188e-05f);\n        float _10078 = 1.0f - _10055;\n        float _10079 = clamp(_10755, 0.0f, 1.0f) * _10078;\n        float3 _10088 = (_10739 * _10078) * (1.0f - _10079);\n        float3 _10095 = lerp(0.039999999105930328369140625f.xxx, _10739, _10055.xxx);\n        float3 f0 = _10095;\n        SurfaceInput _10737 = { fa_world_pos, _10708, fa_world_tangent, _9978, fa_vertex_color, _9988, gl_FrontFacing };\n        SurfaceInput param_11 = _10737;\n        Surface _10923 = { _10739, _10740, _10741, _10742, _10743, _10744, _10745, _10746, _10747, _10748, _10749, _10750, _10751, _10752, _10753, _10754, _10755, _10756, _10757, _10758, _10759, _10760, _10761, _10762, _10763, _10764 };\n        Surface param_12 = _10923;\n        float3 param_13 = _10048;\n        float3 param_14 = _9988;\n        float param_15 = _10055;\n        float param_16 = _10059;\n        float3 param_17 = _10095;\n        FaLayers _10111 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10048;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10088) * _10744;\n        if (_10111.on)\n        {\n            lit *= _10111.base_scale;\n        }\n        int _10133 = fa_cl_ndir + fa_cl_local;\n        float _10198;\n        for (int ln = 0; ln < _10133; ln++)\n        {\n            int param_19 = ln;\n            int _10146 = fa_cl_light(param_19);\n            int param_20 = _10146;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _10146;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _10708;\n            LightSample _10162 = fa_light_shadowed(param_21, param_22, param_23);\n            float _10170 = max(dot(_10048, _10162.direction), 0.0f);\n            float _10176 = _10162.attenuation * _10162.shadow;\n            float3 _10181 = normalize(_10162.direction + _9988);\n            float _10186 = max(dot(_10048, _10181), 0.0f);\n            float _10191 = max(dot(_9988, _10181), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10111.on)\n                {\n                    _10198 = _10111.f90;\n                }\n                else\n                {\n                    _10198 = 1.0f;\n                }\n                int param_24 = _10146;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _10048;\n                float3 param_27 = _9988;\n                float3 param_28 = _10088;\n                float3 param_29 = f0;\n                float param_30 = _10198;\n                float param_31 = _10059;\n                float param_32 = _10072;\n                float param_33 = _10176;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_10111.on)\n                {\n                    FaLayers param_34 = _10111;\n                    float3 param_35 = area;\n                    int param_36 = _10146;\n                    float3 param_37 = _10048;\n                    float3 param_38 = _9988;\n                    float3 param_39 = _10162.direction;\n                    float param_40 = _10072;\n                    float param_41 = _10176;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10111.on)\n                {\n                    FaLayers param_42 = _10111;\n                    float3 param_43 = _10088;\n                    float3 param_44 = f0;\n                    float3 param_45 = _10048;\n                    float3 param_46 = _9988;\n                    float3 param_47 = _10162.direction;\n                    float3 param_48 = _10181;\n                    float param_49 = _10170;\n                    float param_50 = _10072;\n                    float param_51 = _10186;\n                    float param_52 = _10191;\n                    float param_53 = _10063;\n                    float param_54 = _10067;\n                    int param_55 = _10146;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _10176));\n                }\n                else\n                {\n                    float _10300 = ((_10186 * _10186) * (_10067 - 1.0f)) + 1.0f;\n                    int param_56 = _10146;\n                    lit += (((_10088 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10191, 5.0f))) * (((_10067 / ((3.1415927410125732421875f * _10300) * _10300)) * (0.5f / max(lerp((2.0f * _10170) * _10072, _10170 + _10072, _10063), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10170))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_10170 * _10176));\n                }\n            }\n        }\n        FaLayers param_57 = _10111;\n        float3 param_58 = _10048;\n        float3 param_59 = _9988;\n        float3 param_60 = f0;\n        float param_61 = _10059;\n        float param_62 = _10744;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_10079 > 0.0f)\n        {\n            float _10379;\n            if (_10111.on)\n            {\n                _10379 = _10111.f90;\n            }\n            else\n            {\n                _10379 = 1.0f;\n            }\n            float _10387;\n            if (_10111.on)\n            {\n                _10387 = _10111.base_scale;\n            }\n            else\n            {\n                _10387 = 1.0f;\n            }\n            Surface _10950 = { _10739, _10740, _10741, _10742, _10743, _10744, _10745, _10746, _10747, _10748, _10749, _10750, _10751, _10752, _10753, _10754, _10755, _10756, _10757, _10758, _10759, _10760, _10761, _10762, _10763, _10764 };\n            Surface param_63 = _10950;\n            float3 param_64 = _10048;\n            float3 param_65 = _9988;\n            float param_66 = _10059;\n            float3 param_67 = f0;\n            float param_68 = _10379;\n            float param_69 = _10387;\n            float param_70 = _10079;\n            float param_71 = fa_tr_blend;\n            float3 _10411 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10411;\n        }\n        result = lit;\n    }\n    float3 _10418 = result;\n    float3 _10419 = _10418 + _10745;\n    result = _10419;\n    float3 param_72 = _10419;\n    float3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10428 = _706_fa_fog.w > 0.0f;\n    bool _10435;\n    if (!_10428)\n    {\n        _10435 = _706_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10435 = _10428;\n    }\n    if (_10435)\n    {\n        float3 _10444 = fa_world_pos - _706_fa_camera_pos.xyz;\n        float _10450 = dot(_10444, _706_fa_fog_c.xyz);\n        bool _10454 = _706_fa_fog_c.w > 0.5f;\n        float _10455;\n        if (_10454)\n        {\n            _10455 = _10450;\n        }\n        else\n        {\n            _10455 = length(_10444);\n        }\n        float _10467 = _10455 - _706_fa_fog_b.x;\n        if (_10467 > 0.0f)\n        {\n            float _10476 = _706_fa_fog.w * _10467;\n            float tau = _10476 * _10476;\n            if (_706_fa_fog_b.y > 0.0f)\n            {\n                float _10492;\n                if (_10454)\n                {\n                    _10492 = fa_world_pos.y - (_706_fa_fog_c.y * _10450);\n                }\n                else\n                {\n                    _10492 = _706_fa_camera_pos.y;\n                }\n                float _10513 = lerp(_10492, fa_world_pos.y, clamp(_706_fa_fog_b.x / _10455, 0.0f, 1.0f));\n                float _10517 = fa_world_pos.y - _10513;\n                float _10522 = _10513 - _706_fa_fog_b.z;\n                float _10527 = fa_world_pos.y - _706_fa_fog_b.z;\n                bool _10530 = _10522 <= 0.0f;\n                bool _10531 = !_10530;\n                bool _10537;\n                if (_10531)\n                {\n                    _10537 = _706_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10537 = _10530;\n                }\n                float _10538;\n                if (_10537)\n                {\n                    _10538 = _706_fa_fog_b.y;\n                }\n                else\n                {\n                    _10538 = _706_fa_fog_b.y * exp(-min(_706_fa_fog_b.w * _10522, 80.0f));\n                }\n                bool _10565;\n                if (_10531)\n                {\n                    _10565 = _706_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10565 = _10530;\n                }\n                float _10566;\n                if (_10565)\n                {\n                    _10566 = _706_fa_fog_b.y * _10522;\n                }\n                else\n                {\n                    _10566 = (_706_fa_fog_b.y * (1.0f - exp(-min(_706_fa_fog_b.w * _10522, 80.0f)))) / _706_fa_fog_b.w;\n                }\n                bool _10591 = _10527 <= 0.0f;\n                bool _10598;\n                if (!_10591)\n                {\n                    _10598 = _706_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10598 = _10591;\n                }\n                float _10599;\n                if (_10598)\n                {\n                    _10599 = _706_fa_fog_b.y * _10527;\n                }\n                else\n                {\n                    _10599 = (_706_fa_fog_b.y * (1.0f - exp(-min(_706_fa_fog_b.w * _10527, 80.0f)))) / _706_fa_fog_b.w;\n                }\n                float _10626;\n                if (abs(_10517) < 0.001000000047497451305389404296875f)\n                {\n                    _10626 = _10538;\n                }\n                else\n                {\n                    _10626 = (_10599 - _10566) / _10517;\n                }\n                tau += (_10467 * max(_10626, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_706_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10455 - _706_fa_retro_b.x) / max(_706_fa_retro_b.y - _706_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _706_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10679 = 1.0f - fa_tr_blend;\n        result /= _10679.xxx;\n        _10740 *= _10679;\n    }\n    if (_706_fa_retro.x > 0.0f)\n    {\n        float3 param_74 = result;\n        float3 _10696 = fa_retro_depth(param_74);\n        result = _10696;\n    }\n    fa_frag_color = float4(result, _10740);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_68",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_706",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2368",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8072",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _350_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _353 = int(_350_fa_skin_info.y);\n    if (_353 < 0)\n    {\n        return;\n    }\n    int param = _353;\n    float4 _362 = fa_pal_texel(param);\n    int _368 = min(int(_362.x), 64);\n    int _372 = int(_362.y);\n    int _377 = max(int(_362.z), 1);\n    int _381 = int(_362.w);\n    int _384 = _381 & 1;\n    int _385 = 1 + _384;\n    int _389 = _385 + ((_381 >> 1) & 1);\n    if (gl_VertexIndex >= _372)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _429;\n    for (int i = 0; i < _368; i++)\n    {\n        int param_1 = (_353 + 1) + (i >> 1);\n        float4 _424 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _429 = _424.xy;\n        }\n        else\n        {\n            _429 = _424.zw;\n        }\n        int _447 = ((int(_429.x) * _372) + gl_VertexIndex) * _389;\n        int param_2 = _447;\n        int param_3 = _377;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _429.y);\n        if (shading)\n        {\n            if (_384 != 0)\n            {\n                int param_4 = _447 + 1;\n                int param_5 = _377;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _429.y);\n            }\n            if ((_381 & 2) != 0)\n            {\n                int param_6 = _447 + _385;\n                int param_7 = _377;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _429.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _506 = tangent;\n    float3 _508 = _506.xyz + dt;\n    tangent.x = _508.x;\n    tangent.y = _508.y;\n    tangent.z = _508.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _708 = { mul(float4(position, 1.0f), model).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _708;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _101 = _93_fa_retro.x > 0.0f;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0f;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / _126.xx) * _122) + 0.5f.xx) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _150;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _540 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _712 = _540.uv;\n    VertexData param_6 = _540;\n    vertex(param_6);\n    _712 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _93_fa_view_proj);\n    float4 _573 = fa_retro_snap(param_7);\n    float2 param_8 = _712;\n    float4 param_9 = _573;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _573;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_350",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_706",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2368",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8072",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _80_fa_view_proj : packoffset(c0);\n    row_major float4x4 _80_fa_light_vp : packoffset(c4);\n    float4 _80_fa_uv_scale : packoffset(c8);\n    float4 _80_fa_time : packoffset(c9);\n    float4 _80_fa_lm_so : packoffset(c10);\n    float4 _80_fa_retro : packoffset(c11);\n    float4 _80_fa_weather : packoffset(c12);\n    float4 _80_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _331_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _160 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_160 >> 16) & 255), float((_160 >> 8) & 255), float(_160 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_331_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _360 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _360;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _360 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _360 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _618 = { mul(float4(position, 1.0f), model).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * _80_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _618;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _88 = _80_fa_retro.x > 0.0f;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0f;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        float2 _109 = float2(_80_fa_retro.x * _80_fa_retro.y, _80_fa_retro.x) * 0.5f;\n        float4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        float2 _125 = (floor(((_110.xy / _113.xx) * _109) + 0.5f.xx) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _137;\n    if (_80_fa_retro.z > 0.5f)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _454 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _622 = _454.uv;\n    VertexData param_6 = _454;\n    vertex(param_6);\n    _622 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _80_fa_view_proj);\n    float4 _487 = fa_retro_snap(param_7);\n    float2 param_8 = _622;\n    float4 param_9 = _487;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _487;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _580 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_580, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_331",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_706",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2368",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8072",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _99_fa_view_proj : packoffset(c0);\n    row_major float4x4 _99_fa_light_vp : packoffset(c4);\n    float4 _99_fa_uv_scale : packoffset(c8);\n    float4 _99_fa_time : packoffset(c9);\n    float4 _99_fa_lm_so : packoffset(c10);\n    float4 _99_fa_retro : packoffset(c11);\n    float4 _99_fa_weather : packoffset(c12);\n    float4 _99_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _350_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _478 = int(_350_fa_skin_info.y);\n    if (_478 < 0)\n    {\n        return;\n    }\n    int param = _478;\n    float4 _487 = fa_pal_texel(param);\n    int _493 = min(int(_487.x), 64);\n    int _497 = int(_487.y);\n    int _502 = max(int(_487.z), 1);\n    int _506 = int(_487.w);\n    int _509 = _506 & 1;\n    int _510 = 1 + _509;\n    int _514 = _510 + ((_506 >> 1) & 1);\n    if (gl_VertexIndex >= _497)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _554;\n    for (int i = 0; i < _493; i++)\n    {\n        int param_1 = (_478 + 1) + (i >> 1);\n        float4 _549 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _554 = _549.xy;\n        }\n        else\n        {\n            _554 = _549.zw;\n        }\n        int _572 = ((int(_554.x) * _497) + gl_VertexIndex) * _514;\n        int param_2 = _572;\n        int param_3 = _502;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _554.y);\n        if (shading)\n        {\n            if (_509 != 0)\n            {\n                int param_4 = _572 + 1;\n                int param_5 = _502;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _554.y);\n            }\n            if ((_506 & 2) != 0)\n            {\n                int param_6 = _572 + _510;\n                int param_7 = _502;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _554.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _631 = tangent;\n    float3 _633 = _631.xyz + dt;\n    tangent.x = _633.x;\n    tangent.y = _633.y;\n    tangent.z = _633.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_350_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _379 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _379;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _379 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _379 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _844 = { mul(float4(position, 1.0f), model).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _99_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _844;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _107 = _99_fa_retro.x > 0.0f;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0f;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_99_fa_retro.x * _99_fa_retro.y, _99_fa_retro.x) * 0.5f;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / _132.xx) * _128) + 0.5f.xx) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _156;\n    if (_99_fa_retro.z > 0.5f)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _665 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _848 = _665.uv;\n    VertexData param_6 = _665;\n    vertex(param_6);\n    _848 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(float4(param_6.world_pos, 1.0f), _99_fa_view_proj);\n    float4 _698 = fa_retro_snap(param_7);\n    float2 param_8 = _848;\n    float4 param_9 = _698;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _698;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _811 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_811, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_99",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_350",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_706",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2368",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8072",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _86_fa_view_proj : packoffset(c0);\n    row_major float4x4 _86_fa_light_vp : packoffset(c4);\n    float4 _86_fa_uv_scale : packoffset(c8);\n    float4 _86_fa_time : packoffset(c9);\n    float4 _86_fa_lm_so : packoffset(c10);\n    float4 _86_fa_retro : packoffset(c11);\n    float4 _86_fa_weather : packoffset(c12);\n    float4 _86_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _364_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _364_fa_vel_prev_vp : packoffset(c4);\n    float4 _364_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_time_now()\n{\n    return _86_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _642 = { mul(float4(position, 1.0f), model).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * _86_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _642;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _94 = _86_fa_retro.x > 0.0f;\n    bool _101;\n    if (_94)\n    {\n        _101 = p.w > 0.0f;\n    }\n    else\n    {\n        _101 = _94;\n    }\n    if (_101)\n    {\n        float2 _115 = float2(_86_fa_retro.x * _86_fa_retro.y, _86_fa_retro.x) * 0.5f;\n        float4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        float2 _131 = (floor(((_116.xy / _119.xx) * _115) + 0.5f.xx) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _143;\n    if (_86_fa_retro.z > 0.5f)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _368;\n    if (has_prev)\n    {\n        _368 = _364_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _368 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _383 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _646 = _383.uv;\n    VertexData param_6 = _383;\n    vertex(param_6);\n    _646 = param_6.uv;\n    float4 _398 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_398, _86_fa_view_proj);\n    float4 _419 = fa_retro_snap(param_7);\n    float2 param_8 = _646;\n    float4 param_9 = _419;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_398, _86_fa_light_vp).z;\n    fa_pre_r0 = float3(_86_fa_light_vp[0].x, _86_fa_light_vp[1].x, _86_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_86_fa_light_vp[0].y, _86_fa_light_vp[1].y, _86_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_86_fa_light_vp[0].z, _86_fa_light_vp[1].z, _86_fa_light_vp[2].z);\n    gl_Position = _419;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_368)\n    {\n        fa_vtime.x = _364_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_398, _364_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _364_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _147_boost : packoffset(c0);\n    float _147_fa_pad0 : packoffset(c0.y);\n    float _147_fa_pad1 : packoffset(c0.z);\n    float _147_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _234_fa_camera_pos : packoffset(c0);\n    float4 _234_fa_ambient : packoffset(c1);\n    float4 _234_fa_base_color : packoffset(c2);\n    float4 _234_fa_emissive : packoffset(c3);\n    float4 _234_fa_model_emissive : packoffset(c4);\n    float4 _234_fa_pbr : packoffset(c5);\n    float4 _234_fa_maps : packoffset(c6);\n    float4 _234_fa_fog : packoffset(c7);\n    float4 _234_fa_fog_b : packoffset(c8);\n    float4 _234_fa_fog_c : packoffset(c9);\n    float4 _234_fa_counts : packoffset(c10);\n    float4 _234_fa_env_sky : packoffset(c11);\n    float4 _234_fa_env_horizon : packoffset(c12);\n    float4 _234_fa_time : packoffset(c13);\n    float4 _234_fa_cl_vpx : packoffset(c14);\n    float4 _234_fa_cl_vpy : packoffset(c15);\n    float4 _234_fa_cl_vpw : packoffset(c16);\n    float4 _234_fa_cl_fwd : packoffset(c17);\n    float4 _234_fa_cl_grid : packoffset(c18);\n    float4 _234_fa_cl_info : packoffset(c19);\n    float4 _234_fa_layers_a : packoffset(c20);\n    float4 _234_fa_layers_b : packoffset(c21);\n    float4 _234_fa_layers_c : packoffset(c22);\n    float4 _234_fa_layers_d : packoffset(c23);\n    float4 _234_fa_ct_a : packoffset(c24);\n    float4 _234_fa_ct_b : packoffset(c25);\n    float4 _234_fa_ct_vpx : packoffset(c26);\n    float4 _234_fa_ct_vpy : packoffset(c27);\n    float4 _234_fa_ct_vpw : packoffset(c28);\n    float4 _234_fa_ct_fwd : packoffset(c29);\n    float4 _234_fa_tr_a : packoffset(c30);\n    float4 _234_fa_tr_b : packoffset(c31);\n    float4 _234_fa_probe_sh[9] : packoffset(c32);\n    float4 _234_fa_atlas : packoffset(c41);\n    float4 _234_fa_rpa_tile : packoffset(c42);\n    float4 _234_fa_rpa_pos : packoffset(c43);\n    float4 _234_fa_rpa_bx : packoffset(c44);\n    float4 _234_fa_rpa_by : packoffset(c45);\n    float4 _234_fa_rpa_bz : packoffset(c46);\n    float4 _234_fa_rpb_tile : packoffset(c47);\n    float4 _234_fa_rpb_pos : packoffset(c48);\n    float4 _234_fa_rpb_bx : packoffset(c49);\n    float4 _234_fa_rpb_by : packoffset(c50);\n    float4 _234_fa_rpb_bz : packoffset(c51);\n    float4 _234_fa_gi : packoffset(c52);\n    float4 _234_fa_gi_px : packoffset(c53);\n    float4 _234_fa_retro : packoffset(c54);\n    float4 _234_fa_retro_b : packoffset(c55);\n    float4 _234_fa_layers_e : packoffset(c56);\n    float4 _234_fa_layers_f : packoffset(c57);\n    float4 _234_fa_weather : packoffset(c58);\n    float4 _234_fa_weather2 : packoffset(c59);\n    float4 _234_fa_weather3 : packoffset(c60);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _239;\n    if (_234_fa_retro_b.z > 0.5f)\n    {\n        _239 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _239 = uv;\n    }\n    return _239;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _217 = fa_linear_to_srgb(param);\n        c = _217;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _226 = fa_srgb_to_linear(param_1);\n            c = _226;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_68, _92) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    float param = _234_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _291 = fa_tex_fix(param_2, param_3);\n    float4 _972 = base_t;\n    _972.x = _291.x;\n    _972.y = _291.y;\n    _972.z = _291.z;\n    base_t = _972;\n    float4 _307 = (_972 * _234_fa_base_color) * i.vertex_color;\n    float3 _915 = i.world_normal;\n    float2 _938 = 0.0f.xx;\n    if (_234_fa_maps.z > 0.5f)\n    {\n        float param_4 = _234_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _345 = fa_tex_fix(param_6, param_7);\n        float3 m = (_345 * 2.0f) - 1.0f.xxx;\n        bool _353 = _234_fa_layers_f.w > 0.5f;\n        bool _360;\n        if (_353)\n        {\n            _360 = _234_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _360 = _353;\n        }\n        if (_360)\n        {\n            _938 = m.xy;\n        }\n        else\n        {\n            float3 _369 = m;\n            float2 _371 = _369.xy * _234_fa_maps.x;\n            float3 _980 = _369;\n            _980.x = _371.x;\n            _980.y = _371.y;\n            m = _980;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _980;\n            _915 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    float param_10 = _234_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _402 = fa_tex_fix(param_12, param_13);\n    float4 _983 = mrt;\n    _983.x = _402.x;\n    _983.y = _402.y;\n    _983.z = _402.z;\n    mrt = _983;\n    float4 _434 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    float param_14 = _234_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _434.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _446 = fa_tex_fix(param_16, param_17);\n    float param_18 = _234_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _478 = fa_tex_fix(param_20, param_21);\n    float _920 = _234_fa_layers_a.x;\n    float _921 = _234_fa_layers_a.y;\n    float _924 = _234_fa_layers_a.z;\n    float _923 = _234_fa_layers_b.w;\n    float _926 = _234_fa_layers_c.x;\n    if (_234_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_234_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _920 *= _446.y;\n            _921 *= _446.z;\n            _923 *= _434.w;\n        }\n        if (_234_fa_layers_c.z > 1.5f)\n        {\n            _924 *= mrt.x;\n            _926 *= mrt.w;\n        }\n    }\n    Surface _965 = { _307.xyz, _307.w, _915, clamp(_234_fa_pbr.x * _402.z, 0.0f, 1.0f), clamp(_234_fa_pbr.y * _402.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_234_fa_maps.y * (_446.x - 1.0f)), _234_fa_emissive.xyz + (_234_fa_model_emissive.xyz * _478), _920, _921, _234_fa_layers_b.xyz, _923, _924, _234_fa_layers_a.w, _926, _234_fa_layers_c.y, _234_fa_layers_d.xyz, _234_fa_tr_a.x, _234_fa_tr_a.y, _234_fa_tr_b.xyz, _234_fa_tr_a.z, _234_fa_layers_e.x, _234_fa_layers_e.y, _234_fa_layers_e.z, _234_fa_layers_f.xyz, _234_fa_layers_e.w, _938 };\n    return _965;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _147_boost);\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _786 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _786 = -_786;\n    }\n    float2 param = fa_uv;\n    float2 _638 = fa_retro_uv(param);\n    float3 _648 = normalize(_234_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _799 = { fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing };\n    SurfaceInput param_1 = _799;\n    SurfaceInput _807 = { fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing };\n    SurfaceInput param_2 = _807;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _663 = normalize(param_3.normal);\n    float3 _678 = normalize(float3(dot(fa_pre_r0, _663), dot(fa_pre_r1, _663), dot(fa_pre_r2, _663)));\n    float _690 = _678.z;\n    float2 e = _678.xy / ((abs(_678.x) + abs(_678.y)) + abs(_690)).xx;\n    if (_690 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _733 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _740;\n    if (_733)\n    {\n        _740 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _740 = _733;\n    }\n    if (_740)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_86",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_364",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_147",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _116_fa_view_proj : packoffset(c0);\n    row_major float4x4 _116_fa_light_vp : packoffset(c4);\n    float4 _116_fa_uv_scale : packoffset(c8);\n    float4 _116_fa_time : packoffset(c9);\n    float4 _116_fa_lm_so : packoffset(c10);\n    float4 _116_fa_retro : packoffset(c11);\n    float4 _116_fa_weather : packoffset(c12);\n    float4 _116_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _375_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _759_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _759_fa_vel_prev_vp : packoffset(c4);\n    float4 _759_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _378 = int(_375_fa_skin_info.y);\n    if (_378 < 0)\n    {\n        return;\n    }\n    int param = _378;\n    float4 _387 = fa_pal_texel(param);\n    int _393 = min(int(_387.x), 64);\n    int _397 = int(_387.y);\n    int _402 = max(int(_387.z), 1);\n    int _406 = int(_387.w);\n    int _409 = _406 & 1;\n    int _410 = 1 + _409;\n    int _414 = _410 + ((_406 >> 1) & 1);\n    if (gl_VertexIndex >= _397)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _454;\n    for (int i = 0; i < _393; i++)\n    {\n        int param_1 = (_378 + 1) + (i >> 1);\n        float4 _449 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _454 = _449.xy;\n        }\n        else\n        {\n            _454 = _449.zw;\n        }\n        int _472 = ((int(_454.x) * _397) + gl_VertexIndex) * _414;\n        int param_2 = _472;\n        int param_3 = _402;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _454.y);\n        if (shading)\n        {\n            if (_409 != 0)\n            {\n                int param_4 = _472 + 1;\n                int param_5 = _402;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _454.y);\n            }\n            if ((_406 & 2) != 0)\n            {\n                int param_6 = _472 + _410;\n                int param_7 = _402;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _454.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _531 = tangent;\n    float3 _533 = _531.xyz + dt;\n    tangent.x = _533.x;\n    tangent.y = _533.y;\n    tangent.z = _533.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _116_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1053 = { mul(float4(position, 1.0f), model).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * _116_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1053;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _123 = _116_fa_retro.x > 0.0f;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0f;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        float2 _144 = float2(_116_fa_retro.x * _116_fa_retro.y, _116_fa_retro.x) * 0.5f;\n        float4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        float2 _160 = (floor(((_145.xy / _148.xx) * _144) + 0.5f.xx) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _172;\n    if (_116_fa_retro.z > 0.5f)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _560 = fa_pal_texel(param);\n    int _565 = min(int(_560.x), 64);\n    int _569 = int(_560.y);\n    int _574 = max(int(_560.z), 1);\n    int _578 = int(_560.w);\n    int _586 = (1 + (_578 & 1)) + ((_578 >> 1) & 1);\n    if (gl_VertexIndex >= _569)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _617;\n    for (int i = 0; i < _565; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _612 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _617 = _612.xy;\n        }\n        else\n        {\n            _617 = _612.zw;\n        }\n        int param_2 = ((int(_617.x) * _569) + gl_VertexIndex) * _586;\n        int param_3 = _574;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _617.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _653 = int(_375_fa_skin_info.z);\n    if (_653 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _653;\n    int param_1 = int(_375_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _763;\n    if (has_prev)\n    {\n        _763 = _759_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _763 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _778 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1057 = _778.uv;\n    VertexData param_6 = _778;\n    vertex(param_6);\n    _1057 = param_6.uv;\n    float4 _793 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_793, _116_fa_view_proj);\n    float4 _814 = fa_retro_snap(param_7);\n    float2 param_8 = _1057;\n    float4 param_9 = _814;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_793, _116_fa_light_vp).z;\n    fa_pre_r0 = float3(_116_fa_light_vp[0].x, _116_fa_light_vp[1].x, _116_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_116_fa_light_vp[0].y, _116_fa_light_vp[1].y, _116_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_116_fa_light_vp[0].z, _116_fa_light_vp[1].z, _116_fa_light_vp[2].z);\n    gl_Position = _814;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_763)\n    {\n        fa_vtime.x = _759_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_793, _759_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _759_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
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
            "inst_name": "_116",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_375",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_759",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_147",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _106_fa_view_proj : packoffset(c0);\n    row_major float4x4 _106_fa_light_vp : packoffset(c4);\n    float4 _106_fa_uv_scale : packoffset(c8);\n    float4 _106_fa_time : packoffset(c9);\n    float4 _106_fa_lm_so : packoffset(c10);\n    float4 _106_fa_retro : packoffset(c11);\n    float4 _106_fa_weather : packoffset(c12);\n    float4 _106_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _359_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _645_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _645_fa_vel_prev_vp : packoffset(c4);\n    float4 _645_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    float4 fa_prev_r0 : TEXCOORD13;\n    float4 fa_prev_r1 : TEXCOORD14;\n    float4 fa_prev_r2 : TEXCOORD15;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _185 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_185 >> 16) & 255), float((_185 >> 8) & 255), float(_185 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_359_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _387 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _387;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _387 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _387 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _106_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _948 = { mul(float4(position, 1.0f), model).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * _106_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _948;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _113 = _106_fa_retro.x > 0.0f;\n    bool _120;\n    if (_113)\n    {\n        _120 = p.w > 0.0f;\n    }\n    else\n    {\n        _120 = _113;\n    }\n    if (_120)\n    {\n        float2 _134 = float2(_106_fa_retro.x * _106_fa_retro.y, _106_fa_retro.x) * 0.5f;\n        float4 _135 = p;\n        float _138 = p.w;\n        float _149 = p.w;\n        float2 _150 = (floor(((_135.xy / _138.xx) * _134) + 0.5f.xx) / _134) * _149;\n        p.x = _150.x;\n        p.y = _150.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _162;\n    if (_106_fa_retro.z > 0.5f)\n    {\n        _162 = uv * p.w;\n    }\n    else\n    {\n        _162 = uv;\n    }\n    return _162;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_359_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _507 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _507;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _507 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _507 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _847 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_847, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _649;\n    if (has_prev)\n    {\n        _649 = _645_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _649 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _664 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _952 = _664.uv;\n    VertexData param_6 = _664;\n    vertex(param_6);\n    _952 = param_6.uv;\n    float4 _679 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_679, _106_fa_view_proj);\n    float4 _700 = fa_retro_snap(param_7);\n    float2 param_8 = _952;\n    float4 param_9 = _700;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_679, _106_fa_light_vp).z;\n    fa_pre_r0 = float3(_106_fa_light_vp[0].x, _106_fa_light_vp[1].x, _106_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_106_fa_light_vp[0].y, _106_fa_light_vp[1].y, _106_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_106_fa_light_vp[0].z, _106_fa_light_vp[1].z, _106_fa_light_vp[2].z);\n    gl_Position = _700;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_649)\n    {\n        fa_vtime.x = _645_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_679, _645_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _645_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _907 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_907, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 14
          },
          {
            "slot": 15,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 15
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_106",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_359",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_645",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_147",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _130_fa_view_proj : packoffset(c0);\n    row_major float4x4 _130_fa_light_vp : packoffset(c4);\n    float4 _130_fa_uv_scale : packoffset(c8);\n    float4 _130_fa_time : packoffset(c9);\n    float4 _130_fa_lm_so : packoffset(c10);\n    float4 _130_fa_retro : packoffset(c11);\n    float4 _130_fa_weather : packoffset(c12);\n    float4 _130_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _383_fa_skin_info : packoffset(c0);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1006_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1006_fa_vel_prev_vp : packoffset(c4);\n    float4 _1006_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_joints : TEXCOORD9;\n    float4 fa_weights : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    float4 fa_prev_r0 : TEXCOORD13;\n    float4 fa_prev_r1 : TEXCOORD14;\n    float4 fa_prev_r2 : TEXCOORD15;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _209 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_209 >> 16) & 255), float((_209 >> 8) & 255), float(_209 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _630 = int(_383_fa_skin_info.y);\n    if (_630 < 0)\n    {\n        return;\n    }\n    int param = _630;\n    float4 _639 = fa_pal_texel(param);\n    int _645 = min(int(_639.x), 64);\n    int _649 = int(_639.y);\n    int _654 = max(int(_639.z), 1);\n    int _658 = int(_639.w);\n    int _661 = _658 & 1;\n    int _662 = 1 + _661;\n    int _666 = _662 + ((_658 >> 1) & 1);\n    if (gl_VertexIndex >= _649)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _706;\n    for (int i = 0; i < _645; i++)\n    {\n        int param_1 = (_630 + 1) + (i >> 1);\n        float4 _701 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int _724 = ((int(_706.x) * _649) + gl_VertexIndex) * _666;\n        int param_2 = _724;\n        int param_3 = _654;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _706.y);\n        if (shading)\n        {\n            if (_661 != 0)\n            {\n                int param_4 = _724 + 1;\n                int param_5 = _654;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _706.y);\n            }\n            if ((_658 & 2) != 0)\n            {\n                int param_6 = _724 + _662;\n                int param_7 = _654;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _706.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _783 = tangent;\n    float3 _785 = _783.xyz + dt;\n    tangent.x = _785.x;\n    tangent.y = _785.y;\n    tangent.z = _785.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_383_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _411 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _411;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _411 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _411 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _130_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _275 = cross(model[1].xyz, model[2].xyz);\n    float _279 = (dot(model[0].xyz, _275) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1326 = { mul(float4(position, 1.0f), model).xyz, (((_275 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _279, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _279), texcoord0 * _130_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1326;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _137 = _130_fa_retro.x > 0.0f;\n    bool _144;\n    if (_137)\n    {\n        _144 = p.w > 0.0f;\n    }\n    else\n    {\n        _144 = _137;\n    }\n    if (_144)\n    {\n        float2 _158 = float2(_130_fa_retro.x * _130_fa_retro.y, _130_fa_retro.x) * 0.5f;\n        float4 _159 = p;\n        float _162 = p.w;\n        float _173 = p.w;\n        float2 _174 = (floor(((_159.xy / _162.xx) * _158) + 0.5f.xx) / _158) * _173;\n        p.x = _174.x;\n        p.y = _174.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _186;\n    if (_130_fa_retro.z > 0.5f)\n    {\n        _186 = uv * p.w;\n    }\n    else\n    {\n        _186 = uv;\n    }\n    return _186;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    base += int(_383_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _531 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _531;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _531 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _531 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _812 = fa_pal_texel(param);\n    int _817 = min(int(_812.x), 64);\n    int _821 = int(_812.y);\n    int _826 = max(int(_812.z), 1);\n    int _830 = int(_812.w);\n    int _838 = (1 + (_830 & 1)) + ((_830 >> 1) & 1);\n    if (gl_VertexIndex >= _821)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _869;\n    for (int i = 0; i < _817; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _864 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _869 = _864.xy;\n        }\n        else\n        {\n            _869 = _864.zw;\n        }\n        int param_2 = ((int(_869.x) * _821) + gl_VertexIndex) * _838;\n        int param_3 = _826;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _869.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _905 = int(_383_fa_skin_info.z);\n    if (_905 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = _905;\n    int param_1 = int(_383_fa_skin_info.y);\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1207 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1207, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1010;\n    if (has_prev)\n    {\n        _1010 = _1006_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1010 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1025 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1330 = _1025.uv;\n    VertexData param_6 = _1025;\n    vertex(param_6);\n    _1330 = param_6.uv;\n    float4 _1040 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = mul(_1040, _130_fa_view_proj);\n    float4 _1061 = fa_retro_snap(param_7);\n    float2 param_8 = _1330;\n    float4 param_9 = _1061;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(_1040, _130_fa_light_vp).z;\n    fa_pre_r0 = float3(_130_fa_light_vp[0].x, _130_fa_light_vp[1].x, _130_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_130_fa_light_vp[0].y, _130_fa_light_vp[1].y, _130_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_130_fa_light_vp[0].z, _130_fa_light_vp[1].z, _130_fa_light_vp[2].z);\n    gl_Position = _1061;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1010)\n    {\n        fa_vtime.x = _1006_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1040, _1006_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1006_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1289 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1289, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    stage_output.fa_inst_v0 = fa_inst_v0;\n    stage_output.fa_inst_v1 = fa_inst_v1;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 14
          },
          {
            "slot": 15,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 15
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_130",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_383",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1006",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_147",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _184_fa_view_proj : packoffset(c0);\n    row_major float4x4 _184_fa_light_vp : packoffset(c4);\n    float4 _184_fa_uv_scale : packoffset(c8);\n    float4 _184_fa_time : packoffset(c9);\n    float4 _184_fa_lm_so : packoffset(c10);\n    float4 _184_fa_retro : packoffset(c11);\n    float4 _184_fa_weather : packoffset(c12);\n    float4 _184_fa_weather2 : packoffset(c13);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _62 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_62 >> 16) & 255), float((_62 >> 8) & 255), float(_62 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _126 = cross(model[1].xyz, model[2].xyz);\n    float _131 = (dot(model[0].xyz, _126) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _356 = { mul(float4(position, 1.0f), model).xyz, (((_126 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _131, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _131), texcoord0 * _184_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _356;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _184_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_184",
            "hlsl_register_b_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _207_fa_view_proj : packoffset(c0);\n    row_major float4x4 _207_fa_light_vp : packoffset(c4);\n    float4 _207_fa_uv_scale : packoffset(c8);\n    float4 _207_fa_time : packoffset(c9);\n    float4 _207_fa_lm_so : packoffset(c10);\n    float4 _207_fa_retro : packoffset(c11);\n    float4 _207_fa_weather : packoffset(c12);\n    float4 _207_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _272_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    float4 fa_inst_d0 : TEXCOORD9;\n    float4 fa_inst_d1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _276 = int(_272_fa_skin_info.y);\n    if (_276 < 0)\n    {\n        return;\n    }\n    int param = _276;\n    float4 _285 = fa_pal_texel(param);\n    int _291 = min(int(_285.x), 64);\n    int _295 = int(_285.y);\n    int _300 = max(int(_285.z), 1);\n    int _304 = int(_285.w);\n    int _307 = _304 & 1;\n    int _308 = 1 + _307;\n    int _312 = _308 + ((_304 >> 1) & 1);\n    if (gl_VertexIndex >= _295)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _352;\n    for (int i = 0; i < _291; i++)\n    {\n        int param_1 = (_276 + 1) + (i >> 1);\n        float4 _347 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _352 = _347.xy;\n        }\n        else\n        {\n            _352 = _347.zw;\n        }\n        int _370 = ((int(_352.x) * _295) + gl_VertexIndex) * _312;\n        int param_2 = _370;\n        int param_3 = _300;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _352.y);\n        if (shading)\n        {\n            if (_307 != 0)\n            {\n                int param_4 = _370 + 1;\n                int param_5 = _300;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _352.y);\n            }\n            if ((_304 & 2) != 0)\n            {\n                int param_6 = _370 + _308;\n                int param_7 = _300;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _352.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _429 = tangent;\n    float3 _431 = _429.xyz + dt;\n    tangent.x = _431.x;\n    tangent.y = _431.y;\n    tangent.z = _431.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _149 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _149) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _613 = { mul(float4(position, 1.0f), model).xyz, (((_149 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * _207_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _613;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _207_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_207",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_272",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _194_fa_view_proj : packoffset(c0);\n    row_major float4x4 _194_fa_light_vp : packoffset(c4);\n    float4 _194_fa_uv_scale : packoffset(c8);\n    float4 _194_fa_time : packoffset(c9);\n    float4 _194_fa_lm_so : packoffset(c10);\n    float4 _194_fa_retro : packoffset(c11);\n    float4 _194_fa_weather : packoffset(c12);\n    float4 _194_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _253_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_253_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _283 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _283;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _283 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _283 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _72 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_72 >> 16) & 255), float((_72 >> 8) & 255), float(_72 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _136 = cross(model[1].xyz, model[2].xyz);\n    float _141 = (dot(model[0].xyz, _136) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _522 = { mul(float4(position, 1.0f), model).xyz, (((_136 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _141, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _141), texcoord0 * _194_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _522;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _438 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_438, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _194_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_194",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_253",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _213_fa_view_proj : packoffset(c0);\n    row_major float4x4 _213_fa_light_vp : packoffset(c4);\n    float4 _213_fa_uv_scale : packoffset(c8);\n    float4 _213_fa_time : packoffset(c9);\n    float4 _213_fa_lm_so : packoffset(c10);\n    float4 _213_fa_retro : packoffset(c11);\n    float4 _213_fa_weather : packoffset(c12);\n    float4 _213_fa_weather2 : packoffset(c13);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _272_fa_skin_info : packoffset(c0);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_d0;\nstatic float4 fa_inst_d1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float4 fa_joints;\nstatic float4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float4 fa_joints : TEXCOORD5;\n    float4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    float4 fa_inst_d0 : TEXCOORD11;\n    float4 fa_inst_d1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float raise;\nstatic float4 tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_skin_matrix(float4 joints, float4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_272_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    for (int i = 0; i < 4; i++)\n    {\n        int _302 = base + (min(int((joints[i] * 255.0f) + 0.5f), 127) * 3);\n        int param = _302;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _302 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _302 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _91 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_91 >> 16) & 255), float((_91 >> 8) & 255), float(_91 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = 0.0f.xxxx;\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _401 = int(_272_fa_skin_info.y);\n    if (_401 < 0)\n    {\n        return;\n    }\n    int param = _401;\n    float4 _410 = fa_pal_texel(param);\n    int _416 = min(int(_410.x), 64);\n    int _420 = int(_410.y);\n    int _425 = max(int(_410.z), 1);\n    int _429 = int(_410.w);\n    int _432 = _429 & 1;\n    int _433 = 1 + _432;\n    int _437 = _433 + ((_429 >> 1) & 1);\n    if (gl_VertexIndex >= _420)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _416; i++)\n    {\n        int param_1 = (_401 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _420) + gl_VertexIndex) * _437;\n        int param_2 = _495;\n        int param_3 = _425;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_432 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _425;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_429 & 2) != 0)\n            {\n                int param_6 = _495 + _433;\n                int param_7 = _425;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _155 = cross(model[1].xyz, model[2].xyz);\n    float _160 = (dot(model[0].xyz, _155) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _749 = { mul(float4(position, 1.0f), model).xyz, (((_155 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _160, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _160), texcoord0 * _213_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _749;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    float4 param = fa_joints;\n    float4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _649 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_649, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _213_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_d0 = stage_input.fa_inst_d0;\n    fa_inst_d1 = stage_input.fa_inst_d1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_213",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_272",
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
