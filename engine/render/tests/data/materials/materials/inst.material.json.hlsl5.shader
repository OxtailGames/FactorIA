{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "4735049bb062cda108f407d64039113bcbd435494fd20e9ba698d3ddf76d1f42",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4986[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _714_fa_camera_pos : packoffset(c0);\n    float4 _714_fa_ambient : packoffset(c1);\n    float4 _714_fa_base_color : packoffset(c2);\n    float4 _714_fa_emissive : packoffset(c3);\n    float4 _714_fa_model_emissive : packoffset(c4);\n    float4 _714_fa_pbr : packoffset(c5);\n    float4 _714_fa_maps : packoffset(c6);\n    float4 _714_fa_fog : packoffset(c7);\n    float4 _714_fa_fog_b : packoffset(c8);\n    float4 _714_fa_fog_c : packoffset(c9);\n    float4 _714_fa_counts : packoffset(c10);\n    float4 _714_fa_env_sky : packoffset(c11);\n    float4 _714_fa_env_horizon : packoffset(c12);\n    float4 _714_fa_time : packoffset(c13);\n    float4 _714_fa_cl_vpx : packoffset(c14);\n    float4 _714_fa_cl_vpy : packoffset(c15);\n    float4 _714_fa_cl_vpw : packoffset(c16);\n    float4 _714_fa_cl_fwd : packoffset(c17);\n    float4 _714_fa_cl_grid : packoffset(c18);\n    float4 _714_fa_cl_info : packoffset(c19);\n    float4 _714_fa_layers_a : packoffset(c20);\n    float4 _714_fa_layers_b : packoffset(c21);\n    float4 _714_fa_layers_c : packoffset(c22);\n    float4 _714_fa_layers_d : packoffset(c23);\n    float4 _714_fa_ct_a : packoffset(c24);\n    float4 _714_fa_ct_b : packoffset(c25);\n    float4 _714_fa_ct_vpx : packoffset(c26);\n    float4 _714_fa_ct_vpy : packoffset(c27);\n    float4 _714_fa_ct_vpw : packoffset(c28);\n    float4 _714_fa_ct_fwd : packoffset(c29);\n    float4 _714_fa_tr_a : packoffset(c30);\n    float4 _714_fa_tr_b : packoffset(c31);\n    float4 _714_fa_probe_sh[9] : packoffset(c32);\n    float4 _714_fa_atlas : packoffset(c41);\n    float4 _714_fa_rpa_tile : packoffset(c42);\n    float4 _714_fa_rpa_pos : packoffset(c43);\n    float4 _714_fa_rpa_bx : packoffset(c44);\n    float4 _714_fa_rpa_by : packoffset(c45);\n    float4 _714_fa_rpa_bz : packoffset(c46);\n    float4 _714_fa_rpb_tile : packoffset(c47);\n    float4 _714_fa_rpb_pos : packoffset(c48);\n    float4 _714_fa_rpb_bx : packoffset(c49);\n    float4 _714_fa_rpb_by : packoffset(c50);\n    float4 _714_fa_rpb_bz : packoffset(c51);\n    float4 _714_fa_gi : packoffset(c52);\n    float4 _714_fa_gi_px : packoffset(c53);\n    float4 _714_fa_retro : packoffset(c54);\n    float4 _714_fa_retro_b : packoffset(c55);\n    float4 _714_fa_layers_e : packoffset(c56);\n    float4 _714_fa_layers_f : packoffset(c57);\n    float4 _714_fa_weather : packoffset(c58);\n    float4 _714_fa_weather2 : packoffset(c59);\n    float4 _714_fa_weather3 : packoffset(c60);\n    float4 _714_fa_weather4 : packoffset(c61);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2376_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2376_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2376_fa_shadow_info[4] : packoffset(c20);\n    float4 _2376_fa_shadow_split : packoffset(c24);\n    float4 _2376_fa_shadow_cfg : packoffset(c25);\n    float4 _2376_fa_shadow_bias : packoffset(c26);\n    float4 _2376_fa_shadow_eye : packoffset(c27);\n    float4 _2376_fa_shadow_fwd : packoffset(c28);\n    float4 _2376_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8080_boost : packoffset(c0);\n    float _8080_fa_pad0 : packoffset(c0.y);\n    float _8080_fa_pad1 : packoffset(c0.z);\n    float _8080_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8148;\n    if (_714_fa_retro_b.z > 0.5f)\n    {\n        _8148 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8148 = uv;\n    }\n    return _8148;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1652 = _714_fa_cl_info.x < 0.0f;\n    bool _1659;\n    if (!_1652)\n    {\n        _1659 = _714_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    bool _1667;\n    if (!_1659)\n    {\n        _1667 = _714_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1667 = _1659;\n    }\n    bool _1674;\n    if (!_1667)\n    {\n        _1674 = _714_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1674 = _1667;\n    }\n    bool _1681;\n    if (!_1674)\n    {\n        _1681 = _714_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1681 = _1674;\n    }\n    if (_1681)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1691 = float4(world_pos, 1.0f);\n    float _1697 = dot(_714_fa_cl_vpw, _1691);\n    if (!(_1697 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1719 = float2(dot(_714_fa_cl_vpx, _1691), dot(_714_fa_cl_vpy, _1691)) / _1697.xx;\n    int _1723 = int(_714_fa_cl_grid.x);\n    int _1727 = int(_714_fa_cl_grid.y);\n    int param = (int(_714_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_714_fa_cl_fwd.xyz, world_pos) + _714_fa_cl_fwd.w, _714_fa_cl_grid.w) / _714_fa_cl_grid.w) * _714_fa_cl_grid.z)), 0, int(_714_fa_cl_info.y) - 1) * _1727) + clamp(int(floor(((_1719.y * 0.5f) + 0.5f) * _714_fa_cl_grid.y)), 0, _1727 - 1)) * _1723)) + clamp(int(floor(((_1719.x * 0.5f) + 0.5f) * _714_fa_cl_grid.x)), 0, _1723 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1803 = fa_cluster_texel(param);\n    return int2(int(_1803.x), int(_1803.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6915 = dot(_714_fa_ct_fwd.xyz, world_pos) + _714_fa_ct_fwd.w;\n    float _6918 = fwidth(_6915);\n    bool _6921 = _714_fa_ct_b.y > 0.5f;\n    bool _6928;\n    if (!_6921)\n    {\n        _6928 = _714_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6928 = _6921;\n    }\n    if (_6928)\n    {\n        fa_rt_slope = min(1.5f * _6918, 0.100000001490116119384765625f * _6915);\n    }\n    fa_cl_ndir = int(_714_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6944 = fa_cluster_lookup(param);\n    fa_cl_slot = _6944.x;\n    fa_cl_local = _6944.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8132 = fa_linear_to_srgb(param);\n        c = _8132;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8140 = fa_srgb_to_linear(param_1);\n            c = _8140;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _597;\n    if (i.front_facing)\n    {\n        _597 = i.world_normal;\n    }\n    else\n    {\n        _597 = -i.world_normal;\n    }\n    float3 _621 = normalize(i.world_tangent.xyz - (_597 * dot(_597, i.world_tangent.xyz)));\n    float3 _648 = normalize(((_621 * m.x) + ((cross(_597, _621) * i.world_tangent.w) * m.y)) + (_597 * m.z));\n    float3 _651;\n    if (i.front_facing)\n    {\n        _651 = _648;\n    }\n    else\n    {\n        _651 = -_648;\n    }\n    return _651;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _714_fa_env_horizon.w);\n    float param = _714_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8280 = fa_tex_fix(param_2, param_3);\n    float4 _11549 = base_t;\n    _11549.x = _8280.x;\n    _11549.y = _8280.y;\n    _11549.z = _8280.z;\n    base_t = _11549;\n    float4 _8294 = (_11549 * _714_fa_base_color) * i.vertex_color;\n    float3 _11276 = i.world_normal;\n    float2 _11299 = 0.0f.xx;\n    if (_714_fa_maps.z > 0.5f)\n    {\n        float param_4 = _714_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _714_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8329 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8329 * 2.0f) - 1.0f.xxx;\n        bool _8336 = _714_fa_layers_f.w > 0.5f;\n        bool _8343;\n        if (_8336)\n        {\n            _8343 = _714_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8343 = _8336;\n        }\n        if (_8343)\n        {\n            _11299 = m.xy;\n        }\n        else\n        {\n            float3 _8352 = m;\n            float2 _8354 = _8352.xy * _714_fa_maps.x;\n            float3 _11557 = _8352;\n            _11557.x = _8354.x;\n            _11557.y = _8354.y;\n            m = _11557;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11557;\n            _11276 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _714_fa_env_horizon.w);\n    float param_10 = _714_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8384 = fa_tex_fix(param_12, param_13);\n    float4 _11560 = mrt;\n    _11560.x = _8384.x;\n    _11560.y = _8384.y;\n    _11560.z = _8384.z;\n    mrt = _11560;\n    float4 _8414 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _714_fa_env_horizon.w);\n    float param_14 = _714_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8414.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8425 = fa_tex_fix(param_16, param_17);\n    float param_18 = _714_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _714_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8457 = fa_tex_fix(param_20, param_21);\n    float _11281 = _714_fa_layers_a.x;\n    float _11282 = _714_fa_layers_a.y;\n    float _11285 = _714_fa_layers_a.z;\n    float _11284 = _714_fa_layers_b.w;\n    float _11287 = _714_fa_layers_c.x;\n    if (_714_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_714_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11281 *= _8425.y;\n            _11282 *= _8425.z;\n            _11284 *= _8414.w;\n        }\n        if (_714_fa_layers_c.z > 1.5f)\n        {\n            _11285 *= mrt.x;\n            _11287 *= mrt.w;\n        }\n    }\n    Surface _11326 = { _8294.xyz, _8294.w, _11276, clamp(_714_fa_pbr.x * _8384.z, 0.0f, 1.0f), clamp(_714_fa_pbr.y * _8384.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_714_fa_maps.y * (_8425.x - 1.0f)), _714_fa_emissive.xyz + (_714_fa_model_emissive.xyz * _8457), _11281, _11282, _714_fa_layers_b.xyz, _11284, _11285, _714_fa_layers_a.w, _11287, _714_fa_layers_c.y, _714_fa_layers_d.xyz, _714_fa_tr_a.x, _714_fa_tr_a.y, _714_fa_tr_b.xyz, _714_fa_tr_a.z, _714_fa_layers_e.x, _714_fa_layers_e.y, _714_fa_layers_e.z, _714_fa_layers_f.xyz, _714_fa_layers_e.w, _11299 };\n    return _11326;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _8080_boost);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1883 = rect.zw - rect.xy;\n    float2 _1887 = _1883 * atlas;\n    float2 _1891 = ddx * _1887;\n    float2 _1895 = ddy * _1887;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1883), clamp(0.5f * log2(max(max(dot(_1891, _1891), dot(_1895, _1895)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1928 = _714_fa_counts.y < 0.5f;\n    bool _1935;\n    if (!_1928)\n    {\n        _1935 = _714_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1935 = _1928;\n    }\n    if (_1935)\n    {\n        return;\n    }\n    float3 _1941 = ddx(world_pos);\n    float3 _1944 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1948 = fa_cluster_texel(param);\n    int _1952 = int(_1948.w);\n    if (_1952 < 1)\n    {\n        return;\n    }\n    int _1962 = int(_714_fa_counts.y + 0.5f);\n    int param_1 = _1962;\n    float4 _1966 = fa_light_texel(param_1);\n    float2 _1969 = _1966.yz;\n    int _1973 = int(_1966.w);\n    int param_2 = _1962 + 1;\n    float4 _1978 = fa_light_texel(param_2);\n    float _1979 = _1978.x;\n    int _1985 = int(_714_fa_counts.w + 0.5f) - 1;\n    int _1989 = int(_1948.z);\n    float3 _2254;\n    for (int k = 0; k < _1952; k++)\n    {\n        int _2002 = _1989 + k;\n        int param_3 = _1973 + (_2002 >> 2);\n        int _2019 = (_1962 + 2) + (int(fa_light_texel(param_3)[_2002 & 3]) * 7);\n        int param_4 = _2019 + 6;\n        float4 _2024 = fa_light_texel(param_4);\n        if (((int(_2024.w + 0.5f) >> _1985) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2019;\n        float4 _2039 = fa_light_texel(param_5);\n        int param_6 = _2019 + 1;\n        float4 _2044 = fa_light_texel(param_6);\n        int param_7 = _2019 + 2;\n        float4 _2049 = fa_light_texel(param_7);\n        float3 _2052 = _2039.xyz;\n        float _2057 = dot(_2052, world_pos) + _2039.w;\n        float3 _2059 = _2044.xyz;\n        float _2064 = dot(_2059, world_pos) + _2044.w;\n        float3 _2066 = _2049.xyz;\n        float _2071 = dot(_2066, world_pos) + _2049.w;\n        bool _2076 = abs(_2057) > 0.5f;\n        bool _2084;\n        if (!_2076)\n        {\n            _2084 = abs(_2064) > 0.5f;\n        }\n        else\n        {\n            _2084 = _2076;\n        }\n        bool _2092;\n        if (!_2084)\n        {\n            _2092 = abs(_2071) > 0.5f;\n        }\n        else\n        {\n            _2092 = _2084;\n        }\n        if (_2092)\n        {\n            continue;\n        }\n        float _2107 = clamp(dot(geo_normal, normalize(_2066)) * _2024.z, 0.0f, 1.0f);\n        if (_2107 <= 0.0f)\n        {\n            continue;\n        }\n        float _2127 = (clamp((0.5f - abs(_2071)) * 10.0f, 0.0f, 1.0f) * _2107) * _2024.x;\n        float2 _2135 = float2(_2057 + 0.5f, 0.5f - _2064);\n        float2 _2145 = float2(dot(_2052, _1941), dot(_2059, _1941));\n        float2 _2155 = float2(dot(_2052, _1944), dot(_2059, _1944));\n        int param_8 = _2019 + 5;\n        float4 _2160 = fa_light_texel(param_8);\n        int param_9 = _2019 + 3;\n        float4 _2165 = fa_light_texel(param_9);\n        int param_10 = _2019 + 4;\n        float4 _2170 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2160.xyz;\n        bool _2180 = _2165.z > _2165.x;\n        if (_2180)\n        {\n            float4 param_11 = _2165;\n            float2 param_12 = _2135;\n            float2 param_13 = _1969;\n            float2 param_14 = _2145;\n            float2 param_15 = _2155;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1979 > 0.5f) && (_1979 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2206 = fa_dc_to_linear(param_16);\n                float4 _11376 = tx;\n                _11376.x = _2206.x;\n                _11376.y = _2206.y;\n                _11376.z = _2206.z;\n                tx = _11376;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2127 * tex_a) * _2160.w, 0.0f, 1.0f).xxx);\n        if (_2170.z > _2170.x)\n        {\n            float4 param_17 = _2170;\n            float2 param_18 = _2135;\n            float2 param_19 = _1969;\n            float2 param_20 = _2145;\n            float2 param_21 = _2155;\n            float4 _2250 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1979 > 1.5f)\n            {\n                float3 param_22 = _2250.xyz;\n                float3 _2260 = fa_dc_to_srgb(param_22);\n                _2254 = _2260;\n            }\n            else\n            {\n                _2254 = _2250.xyz;\n            }\n            float3 _2269 = (_2254 * 2.0f) - 1.0f.xxx;\n            float2 _2274 = _2269.xy * _2024.y;\n            float3 _2296 = (normalize(_2052) * _2274.x) + (normalize(_2059) * _2274.y);\n            float3 _2299 = normalize(normal);\n            normal = normalize(lerp(_2299, normalize((_2299 * max(_2269.z, 0.0500000007450580596923828125f)) + (_2296 - (_2299 * dot(_2299, _2296)))), clamp(_2127 * (_2180 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8786 = ix < org.x;\n    bool _8795;\n    if (!_8786)\n    {\n        _8795 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8795 = _8786;\n    }\n    bool _8803;\n    if (!_8795)\n    {\n        _8803 = iz < org.y;\n    }\n    else\n    {\n        _8803 = _8795;\n    }\n    bool _8812;\n    if (!_8803)\n    {\n        _8812 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8812 = _8803;\n    }\n    if (_8812)\n    {\n        return 0.0f;\n    }\n    int _8822 = ((ix & 31) * 32) + (iz & 31);\n    int _8827 = base + (_8822 >> 2);\n    float4 _8838 = fa_light_tex.Load(int3(int2(_8827 & 1023, _8827 >> 10), 0));\n    int _8841 = _8822 & 3;\n    float _8845;\n    if (_8841 == 0)\n    {\n        _8845 = _8838.x;\n    }\n    else\n    {\n        float _8853;\n        if (_8841 == 1)\n        {\n            _8853 = _8838.y;\n        }\n        else\n        {\n            float _8861;\n            if (_8841 == 2)\n            {\n                _8861 = _8838.z;\n            }\n            else\n            {\n                _8861 = _8838.w;\n            }\n            _8853 = _8861;\n        }\n        _8845 = _8853;\n    }\n    return float(y < (_8845 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_714_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8891 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8896 = _8891.xz - 0.5f.xx;\n    float2 _8899 = floor(_8896);\n    float2 _8903 = _8896 - _8899;\n    int _8907 = int(_8899.x);\n    int _8911 = int(_8899.y);\n    int _8915 = int(_714_fa_weather3.x);\n    int2 _8923 = int2(int(_714_fa_weather3.y), int(_714_fa_weather3.z));\n    int param = _8907;\n    int param_1 = _8911;\n    float _8931 = _8891.y;\n    float param_2 = _8931;\n    int param_3 = _8915;\n    int2 param_4 = _8923;\n    int _8939 = _8907 + 1;\n    int param_5 = _8939;\n    int param_6 = _8911;\n    float param_7 = _8931;\n    int param_8 = _8915;\n    int2 param_9 = _8923;\n    int _8953 = _8911 + 1;\n    int param_10 = _8907;\n    int param_11 = _8953;\n    float param_12 = _8931;\n    int param_13 = _8915;\n    int2 param_14 = _8923;\n    int param_15 = _8939;\n    int param_16 = _8953;\n    float param_17 = _8931;\n    int param_18 = _8915;\n    int2 param_19 = _8923;\n    float _8983 = _8903.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8983), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8983), _8903.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _714_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8573 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8583 = _8573 + dot(_8573, _8573.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8583.x + _8583.y) * _8583.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8597 = floor(p);\n    float2 _8600 = frac(p);\n    float2 _8608 = (_8600 * _8600) * (3.0f.xx - (_8600 * 2.0f));\n    float2 _8613 = mod(_8597, period.xx);\n    float2 _8620 = mod(_8597 + 1.0f.xx, period.xx);\n    float2 param = _8613;\n    float2 param_1 = float2(_8620.x, _8613.y);\n    float _8632 = _8608.x;\n    float2 param_2 = float2(_8613.x, _8620.y);\n    float2 param_3 = _8620;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8632), lerp(fa_hash21(param_2), fa_hash21(param_3), _8632), _8608.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8675 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8675 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8683 = xz * 3.0f;\n    float2 _8689 = mod(floor(_8683), 3840.0f.xx);\n    float2 param = _8689 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8707 = frac(_8683) - 0.5f.xx;\n    float2 param_1 = _8689 + 3.0f.xx;\n    float2 param_2 = _8689 + 29.0f.xx;\n    float2 _8725 = _8707 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8689 + 17.0f.xx;\n    float _8737 = frac((_714_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8740 = length(_8725);\n    float _8745 = _8740 - (_8737 * 0.3499999940395355224609375f);\n    return (_8725 / max(_8740, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8745 * 70.0f) * (((1.0f - _8737) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8745)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8707.x), abs(_8707.y))))) * _8675);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8999 = clamp(_714_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8999;\n    float _9003 = clamp(_714_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9003;\n    float _9007 = clamp(_714_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9007;\n    if (((_8999 <= 0.0f) && (_9003 <= 0.0f)) && (_9007 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9025 = 1.0f - fa_shelter(param);\n    float _9027 = wet;\n    float _9028 = _9027 * _9025;\n    wet = _9028;\n    float _9030 = snow;\n    float _9031 = _9030 * _9025;\n    snow = _9031;\n    float _9033 = pud;\n    float _9034 = _9033 * _9025;\n    pud = _9034;\n    if (((_9028 <= 0.0f) && (_9031 <= 0.0f)) && (_9034 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9049 = s.normal;\n    float _9053 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9049).y);\n    float _9056 = s.metallic;\n    float _9058 = 1.0f - clamp(_9056, 0.0f, 1.0f);\n    float _9062 = 1.0f - _9053;\n    float _9063 = wet * _9062;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9063) * _9058));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9063);\n    float _9086 = (0.300000011920928955078125f * _9063) * _9058;\n    if (_9086 > s.clearcoat)\n    {\n        s.clearcoat = _9086;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9099;\n    if (pud > 0.0f)\n    {\n        _9099 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9099 = 0.0f;\n    }\n    if (_9099 > 0.0f)\n    {\n        float2 _9117 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9117 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9117 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9150 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9099) * _9062;\n        if (_9150 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9150.xxx);\n            float _9165 = clamp(_714_fa_weather2.x, 0.0f, 1.0f);\n            if (_9165 > 0.0f)\n            {\n                float2 param_5 = _9117;\n                float param_6 = _9165;\n                float param_7 = fa_footprint;\n                float2 _9177 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9177.x, 0.0f, _9177.y) * _9150);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9150));\n            s.metallic *= (1.0f - _9150);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9150);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9150);\n            s.clearcoat = max(s.clearcoat, _9150);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_714_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9053 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9062;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9053);\n    s.clearcoat *= _9062;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4911 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4919 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4922 = int(_4911);\n    int _4925 = int(_4919);\n    float _4935 = _4919 - float(_4925);\n    int _4990 = (_4922 * 9) + _4925;\n    int _5010 = ((_4922 + 1) * 9) + _4925;\n    return lerp(lerp(_4986[_4990], _4986[_4990 + 1], _4935), lerp(_4986[_5010], _4986[_5010 + 1], _4935), _4911 - float(_4922));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11185 = false;\n    float _11186 = 1.0f;\n    float _11187 = 1.0f;\n    float _11188 = 1.0f;\n    float _11189 = 0.0f;\n    float _11190 = 0.0f;\n    float _11191 = 0.0f;\n    float _11192 = 0.0f;\n    float _11194 = 1.0f;\n    bool _11195 = false;\n    float3 _11196 = 0.0f.xxx;\n    float _11197 = 1.0f;\n    float _11198 = 1.0f;\n    float _11199 = 1.0f;\n    float _11200 = 0.0f;\n    float _11201 = 0.0f;\n    float3 _11202 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11203 = float3(0.0f, 0.0f, 1.0f);\n    float _11204 = 1.0f;\n    float _11205 = 1.0f;\n    bool _11206 = false;\n    float _11207 = 0.0f;\n    float3 _11208 = float3(1.0f, 0.0f, 0.0f);\n    float _11209 = 0.0f;\n    float _11210 = 0.0f;\n    float3 _11211 = 1.0f.xxx;\n    float _11212 = 0.0f;\n    float _5070 = clamp(s.specular, 0.0f, 1.0f);\n    float _5074 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5079 = (_5070 != 1.0f) || (_5074 != 1.5f);\n    bool _5088;\n    if (!_5079)\n    {\n        _5088 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5088 = _5079;\n    }\n    if (_5088)\n    {\n        float _5096 = (_5074 - 1.0f) / (_5074 + 1.0f);\n        f0 = lerp(min((_5096 * _5096).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5070, s.albedo, metallic.xxx);\n        _11186 = lerp(_5070, 1.0f, metallic);\n        _11185 = true;\n    }\n    float _5123 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5123 > 0.0f)\n    {\n        float _5131 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11189 = _5123;\n        _11190 = _5131;\n        float _5138 = _5131 * _5131;\n        _11191 = _5138;\n        _11192 = _5138 * _5138;\n        float _5150 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11194 = _5150;\n        _11187 = 1.0f - (_5123 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5150, 0.0f, 1.0f), 5.0f))));\n        _11185 = true;\n    }\n    float3 _5169 = max(s.sheen_color, 0.0f.xxx);\n    float _5178 = max(_5169.x, max(_5169.y, _5169.z));\n    if (_5178 > 0.0f)\n    {\n        float _5186 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11195 = true;\n        _11196 = _5169;\n        _11197 = _5186;\n        _11198 = _5186 * _5186;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5186;\n        float _5203 = fa_sheen_albedo(param, param_1);\n        _11200 = _5203;\n        _11199 = 1.0f - min(_5178 * _5203, 1.0f);\n        _11185 = true;\n    }\n    _11188 = _11187 * _11199;\n    float _5222 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5222 != 0.0f)\n    {\n        float3 _5237 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5237;\n        if (dot(_5237, _5237) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5249 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5249.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5249.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5249.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5253 = t;\n        float3 _5254 = normalize(_5253);\n        t = _5254;\n        float3 _5279 = normalize((_5254 * cos(s.anisotropy_rotation)) + ((cross(n, _5254) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11202 = _5279;\n        _11203 = cross(n, _5279);\n        float _5289 = roughness * roughness;\n        float _5295 = lerp(_5289, 1.0f, _5222 * _5222);\n        bool _5297 = _5222 > 0.0f;\n        _11204 = _5297 ? _5295 : _5289;\n        _11205 = _5297 ? _5289 : _5295;\n        _11201 = _5222;\n        _11185 = true;\n    }\n    float _5314 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5314 > 0.0f)\n    {\n        float3 _5329 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5329;\n        if (dot(_5329, _5329) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5340 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5340.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5340.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5340.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5344 = t_1;\n        float3 _5345 = normalize(_5344);\n        t_1 = _5345;\n        float3 _5354 = cross(n, _5345) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11208 = normalize((t_1 * s.hair_flow.x) + (_5354 * s.hair_flow.y));\n        }\n        else\n        {\n            _11208 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5354 * sin(s.anisotropy_rotation)));\n        }\n        _11206 = true;\n        _11207 = _5314;\n        _11209 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11210 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11211 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11212 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5314;\n        _11185 = true;\n    }\n    FaLayers _11241 = { _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, i.world_normal, _11194, _11195, _11196, _11197, _11198, _11199, _11200, _11201, _11202, _11203, _11204, _11205, _11206, _11207, _11208, _11209, _11210, _11211, _11212 };\n    return _11241;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4125_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4125_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_714_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4066 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4066;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_714_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4722 = (1.0f - _714_fa_rpa_tile.w) - _714_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4727 = _714_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4722 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4727)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _714_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4722;\n            }\n        }\n        else\n        {\n            amb = _714_fa_ambient.xyz * _4722;\n        }\n    }\n    bool _4778 = _714_fa_rpa_tile.w > 0.0f;\n    if (_4778)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _714_fa_rpa_tile.xy;\n            float param_4 = _714_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _714_fa_rpa_tile.w);\n        }\n    }\n    bool _4809 = _714_fa_rpb_tile.w > 0.0f;\n    if (_4809)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _714_fa_rpb_tile.xy;\n            float param_7 = _714_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _714_fa_rpb_tile.w);\n        }\n    }\n    if ((_4727 || _4778) || _4809)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4086 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4089 = _4086.x;\n    float _4091 = _4086.z;\n    float2 e = float2(_4089, _4091);\n    if (_4086.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4091)) * ((_4089 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4089)) * ((_4091 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9266 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9271 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9276 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9281 = fa_light_texel(param_3);\n    bool _9284 = _9281.z < 0.5f;\n    bool _9292;\n    if (!_9284)\n    {\n        _9292 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9292 = _9284;\n    }\n    if (_9292)\n    {\n        return 0.0f.xxx;\n    }\n    float _9299 = max(_9266.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9302 = _9271.xyz;\n    float3 _9306 = _9266.xyz;\n    float3 _9310 = (fa_world_pos - _9306) / _9299.xxx;\n    float3 _9319 = min(_9310 + 0.5f.xxx, (_9302 - 0.5f.xxx) - _9310);\n    float _9328 = min(_9319.x, min(_9319.y, _9319.z));\n    if (!(_9328 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9343 = _9302 - 1.0f.xxx;\n    float3 _9344 = clamp(_9310, 0.0f.xxx, _9343);\n    float3 _9352 = min(floor(_9344), max(_9302 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9356 = _9344 - _9352;\n    float3 _9367 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9299));\n    int _9372 = int(_9276.y + 0.5f);\n    float _9377 = 0.3257350027561187744140625f * n.y;\n    float _9381 = 0.3257350027561187744140625f * n.z;\n    float _9385 = 0.3257350027561187744140625f * n.x;\n    float _9392 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9399 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9408 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9415 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9428 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9435 = 8 + int(_9281.w);\n    float _9462;\n    float _9475;\n    float _9489;\n    for (int k = 0; k < _9435; k++)\n    {\n        float _9448 = float(k & 1);\n        float _9452 = float((k >> 1) & 1);\n        float _9456 = float((k >> 2) & 1);\n        if (_9448 > 0.5f)\n        {\n            _9462 = _9356.x;\n        }\n        else\n        {\n            _9462 = 1.0f - _9356.x;\n        }\n        if (_9452 > 0.5f)\n        {\n            _9475 = _9356.y;\n        }\n        else\n        {\n            _9475 = 1.0f - _9356.y;\n        }\n        if (_9456 > 0.5f)\n        {\n            _9489 = _9356.z;\n        }\n        else\n        {\n            _9489 = 1.0f - _9356.z;\n        }\n        float _9499 = (_9462 * _9475) * _9489;\n        if (!(_9499 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9512 = min(_9352 + float3(_9448, _9452, _9456), _9343);\n        int _9532 = int(((_9276.x + _9512.x) + (_9271.x * (_9512.y + (_9271.y * _9512.z)))) + 0.5f);\n        float2 _9547 = float2(float(_9532 % _9372) * 10.0f, 1024.0f + (float(_9532 / _9372) * 11.0f));\n        float2 param_4 = _9547 + float2(9.5f, 10.5f);\n        float4 _9555 = fa_gi_fetch(param_4);\n        bool _9558 = _9555.y < 0.5f;\n        bool _9567;\n        if (!_9558)\n        {\n            _9567 = _9555.x > _9281.y;\n        }\n        else\n        {\n            _9567 = _9558;\n        }\n        if (_9567)\n        {\n            continue;\n        }\n        float3 _9579 = _9367 - (_9306 + (_9512 * _9299));\n        float _9582 = length(_9579);\n        float3 _9588 = _9579 / max(_9582, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9598 = max(9.9999997473787516355514526367188e-05f, (dot(-_9588, n) + 1.0f) * 0.5f);\n        float w = _9499 * (_9598 * _9598);\n        float3 param_5 = _9588;\n        float2 param_6 = (_9547 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9617 = fa_gi_fetch(param_6);\n        float _9624 = _9582 / max(_9276.z, 9.9999997473787516355514526367188e-05f);\n        float _9627 = _9617.x;\n        if (_9624 > _9627)\n        {\n            float _9640 = max(_9617.y - (_9627 * _9627), 0.0f);\n            float _9645 = _9624 - _9627;\n            float _9654 = _9640 / max(_9640 + (_9645 * _9645), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9654 * _9654) * _9654);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9547 + float2(0.5f, 10.5f);\n        float2 param_8 = _9547 + float2(1.5f, 10.5f);\n        float2 param_9 = _9547 + float2(2.5f, 10.5f);\n        float2 param_10 = _9547 + float2(3.5f, 10.5f);\n        float2 param_11 = _9547 + float2(4.5f, 10.5f);\n        float2 param_12 = _9547 + float2(5.5f, 10.5f);\n        float2 param_13 = _9547 + float2(6.5f, 10.5f);\n        float2 param_14 = _9547 + float2(7.5f, 10.5f);\n        float2 param_15 = _9547 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9377)) + (fa_gi_fetch(param_9).xyz * _9381)) + (fa_gi_fetch(param_10).xyz * _9385)) + (fa_gi_fetch(param_11).xyz * _9392)) + (fa_gi_fetch(param_12).xyz * _9399)) + (fa_gi_fetch(param_13).xyz * _9408)) + (fa_gi_fetch(param_14).xyz * _9415)) + (fa_gi_fetch(param_15).xyz * _9428)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9328 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9778;\n    if (_714_fa_gi.z > 0.5f)\n    {\n        _9778 = _9281.x;\n    }\n    else\n    {\n        _9778 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9276.w * _9778);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9802 = normalize(_714_fa_camera_pos.xyz - fa_world_pos);\n    int _9807 = int(_714_fa_gi.x + 0.5f);\n    int _9812 = int(_714_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9812) && (k < 8); k++)\n    {\n        int param = _9807 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9802;\n        float3 _9837 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9842 = param_3 * left;\n        acc += (_9837 * _9842);\n        left -= _9842;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_714_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9871 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9871;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_714_fa_gi_px.x > 0.5f)\n    {\n        float4 _9913 = float4(fa_world_pos, 1.0f);\n        float2 _9932 = float2(dot(_714_fa_ct_vpx, _9913), dot(_714_fa_ct_vpy, _9913)) / max(dot(_714_fa_ct_vpw, _9913), 9.9999997473787516355514526367188e-05f).xx;\n        float _9941;\n        if (_714_fa_ct_a.y > 0.5f)\n        {\n            _9941 = (_9932.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9941 = 0.5f - (_9932.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9932.x * 0.5f) + 0.5f, _9941) * _714_fa_ct_a.zw), int2(0, 0), int2(_714_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_714_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _714_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_714_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_714_fa_cl_info.x) + int(_714_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_714_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6885;\n    if (fa_lm.z > 0.5f)\n    {\n        _6885 = 0.0f;\n    }\n    else\n    {\n        _6885 = 1.0f - clamp(_714_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6896 = _6885 < 1.0f;\n    bool _6902;\n    if (_6896)\n    {\n        int param = li;\n        _6902 = fa_light_baked(param);\n    }\n    else\n    {\n        _6902 = _6896;\n    }\n    return _6902 ? _6885 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _782_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _782_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _901 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _914 = (c - (ru * hx)) - p;\n        float3 _920 = ru * (2.0f * hx);\n        float _926 = max(dot(_920, _920), 9.9999999392252902907785028219223e-09f);\n        float _930 = dot(_914, _920);\n        float t = clamp((-_930) / _926, 0.0f, 1.0f);\n        if (_901)\n        {\n            float _945 = dot(r, _920);\n            float _951 = _926 - (_945 * _945);\n            if (abs(_951) > (9.9999997473787516355514526367188e-06f * _926))\n            {\n                t = clamp(((dot(r, _914) * _945) - _930) / _951, 0.0f, 1.0f);\n            }\n        }\n        return (p + _914) + (_920 * t);\n    }\n    float3 q = p;\n    float _983 = dot(r, axis);\n    bool _991;\n    if (_901)\n    {\n        _991 = abs(_983) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _991 = _901;\n    }\n    if (_991)\n    {\n        float _1001 = dot(c - p, axis) / _983;\n        if (_1001 > 0.0f)\n        {\n            q = p + (r * _1001);\n        }\n    }\n    float3 _1014 = q - c;\n    float2 xy = float2(dot(_1014, ru), dot(_1014, uu));\n    if (shape > 0.5f)\n    {\n        float _1029 = length(xy);\n        if (_1029 > hx)\n        {\n            xy *= (hx / _1029);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _663 = abs(d);\n    float _665 = _663.x;\n    float _667 = _663.y;\n    bool _668 = _665 >= _667;\n    bool _676;\n    if (_668)\n    {\n        _676 = _665 >= _663.z;\n    }\n    else\n    {\n        _676 = _668;\n    }\n    int _677;\n    if (_676)\n    {\n        _677 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _691;\n        if (_667 >= _663.z)\n        {\n            _691 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _691 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _677 = _691;\n    }\n    return _677;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _821 = dot(d, right);\n    float _825 = dot(d, up);\n    float _836;\n    if (((_821 * _821) + (_825 * _825)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _836 = atan2(_825, _821) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _836 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_836 - floor(_836)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1067 = fa_light_base(param);\n    bool _1071 = _714_fa_ambient.w > 4.5f;\n    int param_1 = _1067;\n    float4 _1075 = fa_light_texel(param_1);\n    int param_2 = _1067 + 1;\n    float4 _1080 = fa_light_texel(param_2);\n    float _1083 = _1080.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1095 = _1071 && (_1083 > 2.5f);\n    fa_light_is_area = _1095;\n    bool _1097 = _1083 < 0.5f;\n    float3 l;\n    if (_1097)\n    {\n        l = normalize(_1075.xyz);\n        if (_1071)\n        {\n            int param_3 = _1067 + 6;\n            float4 _1111 = fa_light_texel(param_3);\n            if (_1111.z > 0.5f)\n            {\n                int param_4 = _1067 + 4;\n                float4 _1121 = fa_light_texel(param_4);\n                int param_5 = _1067 + 5;\n                float4 _1126 = fa_light_texel(param_5);\n                float2 param_6 = _1111.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1121.xyz) * _1121.w, (-dot(world_pos, _1126.xyz)) * _1126.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1156 = _1075.xyz;\n        float3 _1158 = _1156 - world_pos;\n        float3 to_light = _1158;\n        float _1161 = length(_1158);\n        float reach = _1161;\n        bool front = true;\n        if (_1095)\n        {\n            int param_8 = _1067 + 7;\n            reach = max(_1161 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1067 + 4;\n            float4 _1185 = fa_light_texel(param_9);\n            int param_10 = _1067 + 5;\n            float4 _1190 = fa_light_texel(param_10);\n            int param_11 = _1067 + 6;\n            float4 _1195 = fa_light_texel(param_11);\n            float _1196 = _1195.w;\n            int param_12 = _1067 + 2;\n            float3 _1203 = normalize(fa_light_texel(param_12).xyz);\n            bool _1205 = _1196 > 1.5f;\n            bool _1213;\n            if (!_1205)\n            {\n                _1213 = dot(_1203, to_light) < 0.0f;\n            }\n            else\n            {\n                _1213 = _1205;\n            }\n            front = _1213;\n            float3 r = 0.0f.xxx;\n            float3 _1222 = _714_fa_camera_pos.xyz - world_pos;\n            bool _1226 = dot(n, n) > 0.5f;\n            bool _1234;\n            if (_1226)\n            {\n                _1234 = dot(_1222, _1222) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1234 = _1226;\n            }\n            if (_1234)\n            {\n                r = reflect(-normalize(_1222), normalize(n));\n            }\n            float3 param_13 = _1156;\n            float3 param_14 = _1203;\n            float3 param_15 = _1185.xyz;\n            float3 param_16 = _1190.xyz;\n            float param_17 = _1185.w;\n            float param_18 = _1190.w;\n            float param_19 = _1196;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1270 = length(to_light);\n        dist = _1270;\n        l = to_light / max(_1270, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1284 = reach / max(_1075.w, 0.001000000047497451305389404296875f);\n        float _1290 = clamp(1.0f - (_1284 * _1284), 0.0f, 1.0f);\n        float _1292;\n        if (front)\n        {\n            _1292 = _1290 * _1290;\n        }\n        else\n        {\n            _1292 = 0.0f;\n        }\n        atten = _1292;\n        bool _1303 = _1083 < 2.5f;\n        if ((_1083 > 1.5f) && _1303)\n        {\n            int param_22 = _1067 + 2;\n            float4 _1311 = fa_light_texel(param_22);\n            float _1321 = _1311.w;\n            int param_23 = _1067 + 3;\n            float4 _1326 = fa_light_texel(param_23);\n            float _1327 = _1326.x;\n            float cos_inner = _1327;\n            if (_1327 > 1.5f)\n            {\n                cos_inner = lerp(_1321, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1321, cos_inner, dot(-l, normalize(_1311.xyz)));\n        }\n        if (_1071 && (_1083 < 1.5f))\n        {\n            int param_24 = _1067 + 6;\n            float4 _1351 = fa_light_texel(param_24);\n            if (_1351.z > 0.5f)\n            {\n                float3 _1359 = -to_light;\n                int param_25 = _1067 + 4;\n                int param_26 = _1067 + 5;\n                float3 _1373 = fa_light_texel(param_25).xyz;\n                float3 _1377 = fa_light_texel(param_26).xyz;\n                float3 _1386 = float3(dot(_1359, _1373), dot(_1359, _1377), dot(_1359, cross(_1373, _1377)));\n                float3 param_27 = _1386;\n                int _1390 = fa_cube_face(param_27);\n                int param_28 = _1390;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1417 = float2(dot(_1386, cross(param_29, param_30)), dot(_1386, param_30)) / max(dot(_1386, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1421 = _1390 / 3;\n                float2 param_31 = _1351.xy + (float2(float(_1390 - (_1421 * 3)), float(_1421)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1417.x), 0.5f - (0.5f * _1417.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1067 + 7;\n            float4 _1451 = fa_light_texel(param_33);\n            if (_1451.z > 0.5f)\n            {\n                int param_34 = _1067 + 2;\n                int param_35 = _1067 + 4;\n                int param_36 = _1067 + 5;\n                float2 param_37 = _1451.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1071 && _1303)\n            {\n                int param_42 = _1067 + 6;\n                float4 _1498 = fa_light_texel(param_42);\n                int param_43 = _1067 + 7;\n                float4 _1503 = fa_light_texel(param_43);\n                bool _1506 = _1498.z > 0.5f;\n                bool _1513;\n                if (!_1506)\n                {\n                    _1513 = _1503.z > 0.5f;\n                }\n                else\n                {\n                    _1513 = _1506;\n                }\n                if (_1513)\n                {\n                    int param_44 = _1067 + 2;\n                    float4 _1520 = fa_light_texel(param_44);\n                    float3 _1524 = normalize(_1520.xyz);\n                    int param_45 = _1067 + 4;\n                    float4 _1529 = fa_light_texel(param_45);\n                    int param_46 = _1067 + 5;\n                    float4 _1534 = fa_light_texel(param_46);\n                    if (_1506)\n                    {\n                        float3 _1542 = -to_light;\n                        float _1549 = _1520.w;\n                        float _1565 = 0.5f / max(dot(_1542, _1524) * (sqrt(max(1.0f - (_1549 * _1549), 0.0f)) / max(_1549, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1498.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1542, _1529.xyz) * _1565), 0.5f - (dot(_1542, _1534.xyz) * _1565));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1503.z > 0.5f)\n                    {\n                        float2 param_49 = _1503.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1524;\n                        float3 param_52 = _1529.xyz;\n                        float3 param_53 = _1534.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11173 = _1080.xyz * atten;\n    if (_1071)\n    {\n        _11173 *= fa_light_tint;\n    }\n    int _1634;\n    if (_1097)\n    {\n        _1634 = 0;\n    }\n    else\n    {\n        _1634 = ((_1083 > 1.5f) && (_1083 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11184 = { l, _11173, atten, 1.0f, dist, _1634 };\n    return _11184;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2366;\n    if (i == 0)\n    {\n        _2366 = _2376_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2382;\n        if (i == 1)\n        {\n            _2382 = _2376_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2390;\n            if (i == 2)\n            {\n                _2390 = _2376_fa_shadow_split.z;\n            }\n            else\n            {\n                _2390 = _2376_fa_shadow_split.w;\n            }\n            _2382 = _2390;\n        }\n        _2366 = _2382;\n    }\n    return _2366;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2423 = fa_shadow_depth(param, param_1);\n    float _2427;\n    if (conv.x < 0.5f)\n    {\n        _2427 = _2423;\n    }\n    else\n    {\n        _2427 = (conv.y * conv.z) / (conv.z - (_2423 * (conv.z - conv.y)));\n    }\n    return _2427;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2473 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2479 = float2(cos(_2473), sin(_2473));\n    float2 dir = _2479;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2488;\n        if (k < 0.0f)\n        {\n            _2488 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2488 = k;\n        }\n        float _2507 = clamp((_2488 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2526 = sqrt((float(i) + 0.5f) * 0.0625f) * _2507;\n            float2 param_3 = uv + (dir * (_2376_fa_shadow_bias.zw * _2526));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2540 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2540 < (zr - (_2526 * plane)))\n            {\n                sum += _2540;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2568 = sum / cnt;\n        float _2578;\n        if (k < 0.0f)\n        {\n            _2578 = (-k) / max(_2568, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2578 = k;\n        }\n        radius = clamp(((max(zr - _2568, 0.0f) * unit) * _2578) / texel_m, 1.5f, 16.0f);\n        dir = _2479;\n    }\n    float lit = 0.0f;\n    int _2604 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2604; i_1++)\n    {\n        float _2623 = sqrt((float(i_1) + 0.5f) / float(_2604)) * radius;\n        float2 param_7 = uv + (dir * (_2376_fa_shadow_bias.zw * _2623));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2623 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2604);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2669 = max(_2376_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2674 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2680 = sqrt(1.0f - (_2674 * _2674));\n    float _2688 = min(_2680 / max(_2674, 0.20000000298023223876953125f), 4.0f);\n    float _2693;\n    if (_2376_fa_shadow_bias.y > 0.0f)\n    {\n        _2693 = _2376_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2693 = 1.5f * _2376_fa_shadow_info[ci].x;\n    }\n    float4 _2718 = mul(float4(world + (n * (_2693 * _2680)), 1.0f), _2376_fa_shadow_mat[ci]);\n    float _2725 = _2718.x;\n    bool _2728 = _2725 < _2376_fa_shadow_rect[ci].x;\n    bool _2737;\n    if (!_2728)\n    {\n        _2737 = _2725 > _2376_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2737 = _2728;\n    }\n    bool _2746;\n    if (!_2737)\n    {\n        _2746 = _2718.y < _2376_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2746 = _2737;\n    }\n    bool _2755;\n    if (!_2746)\n    {\n        _2755 = _2718.y > _2376_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2755 = _2746;\n    }\n    bool _2762;\n    if (!_2755)\n    {\n        _2762 = _2718.z > 1.0f;\n    }\n    else\n    {\n        _2762 = _2755;\n    }\n    if (_2762)\n    {\n        return -1.0f;\n    }\n    float _2770;\n    if (_2376_fa_shadow_bias.x > 0.0f)\n    {\n        _2770 = _2376_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2770 = 1.5f * _2376_fa_shadow_info[ci].x;\n    }\n    float2 param = _2718.xy;\n    float4 param_1 = _2376_fa_shadow_rect[ci];\n    float param_2 = _2718.z - ((_2770 * (1.0f + (0.5f * _2688))) / _2669);\n    float param_3 = _2376_fa_shadow_info[ci].x;\n    float param_4 = _2669;\n    float param_5 = _2669 * 0.25f;\n    float param_6 = ((_2376_fa_shadow_info[ci].x * min(_2688, 3.0f)) * 0.5f) / _2669;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2376_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2376_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_714_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3148 = int(_2376_fa_shadow_cfg.x + 0.5f);\n    if (_3148 < 1)\n    {\n        return 1.0f;\n    }\n    float _3163 = dot(world - _2376_fa_shadow_eye.xyz, _2376_fa_shadow_fwd.xyz);\n    int param = _3148 - 1;\n    if (_3163 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3175 = _3148 > 1;\n    bool _3182;\n    if (_3175)\n    {\n        _3182 = _3163 > _2376_fa_shadow_split.x;\n    }\n    else\n    {\n        _3182 = _3175;\n    }\n    if (_3182)\n    {\n        ci = 1;\n    }\n    bool _3186 = _3148 > 2;\n    bool _3193;\n    if (_3186)\n    {\n        _3193 = _3163 > _2376_fa_shadow_split.y;\n    }\n    else\n    {\n        _3193 = _3186;\n    }\n    if (_3193)\n    {\n        ci = 2;\n    }\n    bool _3197 = _3148 > 3;\n    bool _3204;\n    if (_3197)\n    {\n        _3204 = _3163 > _2376_fa_shadow_split.z;\n    }\n    else\n    {\n        _3204 = _3197;\n    }\n    if (_3204)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3215 = min(_3148, 4);\n    float _3256;\n    for (int c = ci; c < _3215; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3235 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3235;\n            break;\n        }\n        if (_3235 < 0.0f)\n        {\n            continue;\n        }\n        s = _3235;\n        ci = c;\n        if (_2376_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3256 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3256 = _2376_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3275 = _2376_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3256, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3163 - (fa_shadow_split_at(param_7) - _3275)) / _3275, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3307;\n        if ((ci + 1) < _3148)\n        {\n            _3307 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3307 = 1.0f;\n        }\n        s = lerp(s, _3307, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3415 = _714_fa_ct_b.y > 0.5f;\n    bool _3421;\n    if (_3415)\n    {\n        _3421 = _714_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3421 = _3415;\n    }\n    if (_3421)\n    {\n        float _3435 = dot(_714_fa_ct_fwd.xyz, fa_world_pos) + _714_fa_ct_fwd.w;\n        float4 _3443 = float4(fa_world_pos, 1.0f);\n        float _3449 = dot(_714_fa_ct_vpw, _3443);\n        if (_3449 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3468 = float2(dot(_714_fa_ct_vpx, _3443), dot(_714_fa_ct_vpy, _3443)) / _3449.xx;\n            float _3473 = (_3468.x * 0.5f) + 0.5f;\n            float _3477;\n            if (_714_fa_ct_a.y > 0.5f)\n            {\n                _3477 = (_3468.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3477 = 0.5f - (_3468.y * 0.5f);\n            }\n            bool _3493 = _3473 >= 0.0f;\n            bool _3499;\n            if (_3493)\n            {\n                _3499 = _3473 < 1.0f;\n            }\n            else\n            {\n                _3499 = _3493;\n            }\n            bool _3505;\n            if (_3499)\n            {\n                _3505 = _3477 >= 0.0f;\n            }\n            else\n            {\n                _3505 = _3499;\n            }\n            bool _3511;\n            if (_3505)\n            {\n                _3511 = _3477 < 1.0f;\n            }\n            else\n            {\n                _3511 = _3505;\n            }\n            if (_3511)\n            {\n                float4 _3536 = fa_screen_tex.Load(int3(clamp(int2(float2(_3473, _3477) * _714_fa_ct_a.zw), int2(0, 0), int2(_714_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3539 = _3536.w > 0.5f;\n                bool _3555;\n                if (_3539)\n                {\n                    _3555 = abs(_3435 - _3536.x) <= (((0.00200000009499490261077880859375f * _3435) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3555 = _3539;\n                }\n                if (_3555)\n                {\n                    rt_hit = true;\n                    rt_vis = _3536.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3562 = !rt_hit;\n    bool _3569;\n    if (!_3562)\n    {\n        _3569 = _714_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3569 = _3562;\n    }\n    if (_3569)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3585;\n        if (_714_fa_ct_b.z > 0.5f)\n        {\n            _3585 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3585 = rt_vis;\n        }\n        return _3585;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3608 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3611 = _3608.w > 0.5f;\n    bool _3621;\n    if (_3611)\n    {\n        _3621 = abs(d - _3608.x) <= tol;\n    }\n    else\n    {\n        _3621 = _3611;\n    }\n    if (_3621)\n    {\n        best = min(best, mod(floor(_3608.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2828 = _714_fa_pbr.z < 0.5f;\n    bool _2835;\n    if (!_2828)\n    {\n        _2835 = _2376_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2835 = _2828;\n    }\n    if (_2835)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2376_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2848 = fa_light_texel(param);\n    float _2849 = _2848.x;\n    if (_2849 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2858 = int(_2849 + 0.5f);\n    int param_1 = _2858;\n    float4 _2862 = fa_light_texel(param_1);\n    int param_2 = _2858 + 1;\n    float4 _2867 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2870 = _2862.y;\n    if (_2870 > 0.0f)\n    {\n        float _2887 = 1.0f - smoothstep(0.75f * _2870, _2870, length(world - _2376_fa_shadow_eye.xyz));\n        fade = _2887;\n        if (_2887 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2862.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2911 = (_2858 + 2) + (face * 6);\n    int param_4 = _2911;\n    int param_5 = _2911 + 1;\n    int param_6 = _2911 + 3;\n    float4 _2925 = fa_light_texel(param_6);\n    int param_7 = _2911 + 4;\n    float4 _2930 = fa_light_texel(param_7);\n    int param_8 = _2911 + 5;\n    float4 _2935 = fa_light_texel(param_8);\n    float _2947 = _2935.x * max(dot(_2925, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2952 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2975 = clamp(dot(n, _2925.xyz), -1.0f, 1.0f);\n    float _2994 = min(sqrt(1.0f - (_2975 * _2975)) / max(abs(dot(n, world - lpos)) / max(dot(_2925, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2997 = _2867.y;\n    float _2999;\n    if (_2997 > 0.0f)\n    {\n        _2999 = _2997;\n    }\n    else\n    {\n        _2999 = 1.5f * _2947;\n    }\n    float4 _3019 = float4(world + (n * (_2999 * sqrt(1.0f - (_2952 * _2952)))), 1.0f);\n    float _3023 = dot(_2925, _3019);\n    float _3026 = _2935.y;\n    if (_3023 < _3026)\n    {\n        return 1.0f;\n    }\n    float2 _3041 = float2(dot(fa_light_texel(param_4), _3019), dot(fa_light_texel(param_5), _3019)) / _3023.xx;\n    float _3043 = _3041.x;\n    bool _3046 = _3043 < _2930.x;\n    bool _3055;\n    if (!_3046)\n    {\n        _3055 = _3043 > _2930.z;\n    }\n    else\n    {\n        _3055 = _3046;\n    }\n    bool _3064;\n    if (!_3055)\n    {\n        _3064 = _3041.y < _2930.y;\n    }\n    else\n    {\n        _3064 = _3055;\n    }\n    bool _3073;\n    if (!_3064)\n    {\n        _3073 = _3041.y > _2930.w;\n    }\n    else\n    {\n        _3073 = _3064;\n    }\n    if (_3073)\n    {\n        return 1.0f;\n    }\n    float _3079 = _2867.x;\n    float _3081;\n    if (_3079 > 0.0f)\n    {\n        _3081 = _3079;\n    }\n    else\n    {\n        _3081 = 1.5f * _2947;\n    }\n    float2 param_9 = _3041;\n    float4 param_10 = _2930;\n    float param_11 = _3023 - (_3081 * (1.0f + (0.5f * _2994)));\n    float param_12 = _2947;\n    float param_13 = 1.0f;\n    float param_14 = _2935.z * 0.25f;\n    float param_15 = (_2947 * min(_2994, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3026, _2935.z);\n    int param_17 = int(_2862.z + 0.5f);\n    float param_18 = _2862.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3641 = _714_fa_ct_b.w > 0.5f;\n    bool _3647;\n    if (_3641)\n    {\n        _3647 = _714_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3647 = _3641;\n    }\n    bool _3653;\n    if (_3647)\n    {\n        _3653 = _2376_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3653 = _3647;\n    }\n    if (_3653)\n    {\n        int param = (int(_2376_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3665 = fa_light_texel(param);\n        float _3666 = _3665.z;\n        if (_3666 > 0.5f)\n        {\n            traced = true;\n            float _3679 = dot(_714_fa_ct_fwd.xyz, world) + _714_fa_ct_fwd.w;\n            float _3685 = ((0.00200000009499490261077880859375f * _3679) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3691 = float4(world, 1.0f);\n            float _3696 = dot(_714_fa_ct_vpw, _3691);\n            if (_3696 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3713 = float2(dot(_714_fa_ct_vpx, _3691), dot(_714_fa_ct_vpy, _3691)) / _3696.xx;\n                float _3718 = (_3713.x * 0.5f) + 0.5f;\n                float _3722;\n                if (_714_fa_ct_a.y > 0.5f)\n                {\n                    _3722 = (_3713.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3722 = 0.5f - (_3713.y * 0.5f);\n                }\n                bool _3738 = _3718 >= 0.0f;\n                bool _3744;\n                if (_3738)\n                {\n                    _3744 = _3718 < 1.0f;\n                }\n                else\n                {\n                    _3744 = _3738;\n                }\n                bool _3750;\n                if (_3744)\n                {\n                    _3750 = _3722 >= 0.0f;\n                }\n                else\n                {\n                    _3750 = _3744;\n                }\n                bool _3756;\n                if (_3750)\n                {\n                    _3756 = _3722 < 1.0f;\n                }\n                else\n                {\n                    _3756 = _3750;\n                }\n                if (_3756)\n                {\n                    int2 _3763 = int2(_714_fa_ct_a.zw);\n                    int2 _3774 = clamp(int2(float2(_3718, _3722) * _714_fa_ct_a.zw), int2(0, 0), _3763 - int2(1, 1));\n                    float _3778;\n                    if (_3666 < 1.5f)\n                    {\n                        _3778 = 1.0f;\n                    }\n                    else\n                    {\n                        _3778 = (_3666 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3793 = fa_screen_tex.Load(int3(_3774, 0));\n                    bool _3796 = _3793.w > 0.5f;\n                    bool _3806;\n                    if (_3796)\n                    {\n                        _3806 = abs(_3679 - _3793.x) <= _3685;\n                    }\n                    else\n                    {\n                        _3806 = _3796;\n                    }\n                    if (_3806)\n                    {\n                        best = mod(floor(_3793.z / _3778), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3774 + int2(-1, -1);\n                        int2 param_2 = _3763;\n                        float param_3 = _3679;\n                        float param_4 = _3685;\n                        float param_5 = _3778;\n                        float param_6 = best;\n                        float _3832 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3832;\n                        int2 param_7 = _3774 + int2(0, -1);\n                        int2 param_8 = _3763;\n                        float param_9 = _3679;\n                        float param_10 = _3685;\n                        float param_11 = _3778;\n                        float param_12 = _3832;\n                        float _3847 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3847;\n                        int2 param_13 = _3774 + int2(1, -1);\n                        int2 param_14 = _3763;\n                        float param_15 = _3679;\n                        float param_16 = _3685;\n                        float param_17 = _3778;\n                        float param_18 = _3847;\n                        float _3862 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3862;\n                        int2 param_19 = _3774 + int2(-1, 0);\n                        int2 param_20 = _3763;\n                        float param_21 = _3679;\n                        float param_22 = _3685;\n                        float param_23 = _3778;\n                        float param_24 = _3862;\n                        float _3877 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3877;\n                        int2 param_25 = _3774 + int2(1, 0);\n                        int2 param_26 = _3763;\n                        float param_27 = _3679;\n                        float param_28 = _3685;\n                        float param_29 = _3778;\n                        float param_30 = _3877;\n                        float _3892 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3892;\n                        int2 param_31 = _3774 + int2(-1, 1);\n                        int2 param_32 = _3763;\n                        float param_33 = _3679;\n                        float param_34 = _3685;\n                        float param_35 = _3778;\n                        float param_36 = _3892;\n                        float _3907 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3907;\n                        int2 param_37 = _3774 + int2(0, 1);\n                        int2 param_38 = _3763;\n                        float param_39 = _3679;\n                        float param_40 = _3685;\n                        float param_41 = _3778;\n                        float param_42 = _3907;\n                        float _3922 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3922;\n                        int2 param_43 = _3774 + int2(1, 1);\n                        int2 param_44 = _3763;\n                        float param_45 = _3679;\n                        float param_46 = _3685;\n                        float param_47 = _3778;\n                        float param_48 = _3922;\n                        float _3937 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3937;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3940 = !traced;\n    bool _3947;\n    if (!_3940)\n    {\n        _3947 = _714_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3947 = _3940;\n    }\n    if (_3947)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6099 = _714_fa_ct_a.x < 0.5f;\n    bool _6106;\n    if (!_6099)\n    {\n        _6106 = _2376_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6106 = _6099;\n    }\n    if (_6106)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2376_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6119 = fa_light_texel(param);\n    float _6120 = _6119.y;\n    float len = _6120;\n    if (_6120 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6132 = length(world - _714_fa_camera_pos.xyz);\n    float _6141 = 1.0f - smoothstep(0.5f * _714_fa_ct_b.x, _714_fa_ct_b.x, _6132);\n    if (_6141 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6147 = len;\n    float _6150 = min(_6147, 0.89999997615814208984375f * dist);\n    len = _6150;\n    float _6155 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6132);\n    float _6160 = _6155 + (0.5f * _6150);\n    float3 _6166 = world + (gn * _6155);\n    float _6168 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6229;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6183 = (float(k) + _6168) * 0.083333335816860198974609375f;\n        float3 _6191 = _6166 + (l * (_6183 * len));\n        float4 _6197 = float4(_6191, 1.0f);\n        float _6202 = dot(_714_fa_ct_vpw, _6197);\n        if (_6202 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6220 = float2(dot(_714_fa_ct_vpx, _6197), dot(_714_fa_ct_vpy, _6197)) / _6202.xx;\n        float _6224 = _6220.x * 0.5f;\n        float _6225 = _6224 + 0.5f;\n        if (_714_fa_ct_a.y > 0.5f)\n        {\n            _6229 = (_6220.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6229 = 0.5f - (_6220.y * 0.5f);\n        }\n        bool _6245 = _6225 < 0.0f;\n        bool _6252;\n        if (!_6245)\n        {\n            _6252 = _6225 >= 1.0f;\n        }\n        else\n        {\n            _6252 = _6245;\n        }\n        bool _6259;\n        if (!_6252)\n        {\n            _6259 = _6229 < 0.0f;\n        }\n        else\n        {\n            _6259 = _6252;\n        }\n        bool _6266;\n        if (!_6259)\n        {\n            _6266 = _6229 >= 1.0f;\n        }\n        else\n        {\n            _6266 = _6259;\n        }\n        if (_6266)\n        {\n            break;\n        }\n        float4 _6290 = fa_screen_tex.Load(int3(clamp(int2(float2(_6225, _6229) * _714_fa_ct_a.zw), int2(0, 0), int2(_714_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6290.w < 0.5f)\n        {\n            continue;\n        }\n        float _6308 = (dot(_714_fa_ct_fwd.xyz, _6191) + _714_fa_ct_fwd.w) - _6290.x;\n        if ((_6308 > _6155) && (_6308 < _6160))\n        {\n            occ = max(occ, (1.0f - (_6183 * _6183)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6225, 0.5f - _6224), min(_6229, 1.0f - _6229))));\n        }\n    }\n    return 1.0f - (occ * _6141);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6970 = fa_baked_keep(param);\n    if (_6970 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11254 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11254;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6996 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11256 = _6996.color;\n    float _11257 = _6996.attenuation;\n    float _11258 = _6996.shadow;\n    bool _6999 = _6996.type == 0;\n    if (_6999 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6996.direction;\n        float _7010 = fa_shadow_factor(param_5, param_6);\n        _11258 = _7010;\n        _11256 *= _7010;\n    }\n    else\n    {\n        bool _7021 = _6996.type != 0;\n        bool _7027;\n        if (_7021)\n        {\n            _7027 = _11257 > 0.0f;\n        }\n        else\n        {\n            _7027 = _7021;\n        }\n        if (_7027)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6996.direction;\n            float _7046 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11258 = _7046;\n            _11256 *= _7046;\n        }\n    }\n    bool _7056 = _714_fa_ct_a.x > 0.5f;\n    bool _7062;\n    if (_7056)\n    {\n        _7062 = _11257 > 0.0f;\n    }\n    else\n    {\n        _7062 = _7056;\n    }\n    if (_7062)\n    {\n        float _7069;\n        if (_6999)\n        {\n            _7069 = 1000000000.0f;\n        }\n        else\n        {\n            _7069 = _6996._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6996.direction;\n        float param_18 = _7069;\n        float _7087 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11258 *= _7087;\n        _11256 *= _7087;\n    }\n    float _7100 = _11257;\n    float _7101 = _7100 * _6970;\n    _11257 = _7101;\n    float3 _7105 = _11256;\n    float3 _7106 = _7105 * _6970;\n    _11256 = _7106;\n    LightSample _11273 = { _6996.direction, _7106, _7101, _11258, _6996._distance, _6996.type };\n    return _11273;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7140 = v - (n * dot(v, n));\n    float3 t = _7140;\n    float _7144 = dot(_7140, _7140);\n    float l2 = _7144;\n    if (_7144 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7154;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7154 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7154 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7154;\n        l2 = dot(_7154, _7154);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7541;\n    if ((j == 0) || (j == 7))\n    {\n        _7541 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7551;\n        if ((j == 3) || (j == 4))\n        {\n            _7551 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7551 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7541 = _7551;\n    }\n    float _7572;\n    if ((j == 1) || (j == 2))\n    {\n        _7572 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7581;\n        if ((j == 5) || (j == 6))\n        {\n            _7581 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7581 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7572 = _7581;\n    }\n    return (pc + (ex * _7541)) + (ey * _7572);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7189 = dot(a, a);\n    float _7193 = dot(b, b);\n    if ((_7189 < 1.0000000195414813782625560981111e-24f) || (_7193 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7207 = a * rsqrt(_7189);\n    float3 _7212 = b * rsqrt(_7193);\n    float _7216 = dot(_7207, _7212);\n    float _7219 = abs(_7216);\n    float g = (((((((((((0.0416471660137176513671875f * _7219) - 0.1924748718738555908203125f) * _7219) + 0.4179156124591827392578125f) * _7219) - 0.616057217121124267578125f) * _7219) + 0.777722418308258056640625f) * _7219) - 0.999542415142059326171875f) * _7219) + 1.570791721343994140625f;\n    if (_7216 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7216 * _7216), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7207, _7212) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7276 = a.z > 0.0f;\n    bool _7280 = b.z > 0.0f;\n    if (_7276 && _7280)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7276 != _7280)\n        {\n            float3 _7315 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7315.z = 0.0f;\n            if (_7276)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7315;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7315;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7315;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7315;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7364 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7390 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7416 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7442 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7364;\n    float3 param_1 = _7390;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7390;\n    float3 param_7 = _7416;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7416;\n    float3 param_13 = _7442;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7442;\n    float3 param_19 = _7364;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7610 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7628;\n    for (int k = 0; k < (2 * _7610); k++)\n    {\n        bool _7625 = k >= _7610;\n        if (_7625)\n        {\n            _7628 = k - _7610;\n        }\n        else\n        {\n            _7628 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7610 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7674 = 2 * _7628;\n            int param_4 = _7674 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7674 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7674 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7711 = _7625.xxxx;\n        float4 param_16 = float4(_7711.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7711.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7711.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7711.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7722 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7625)\n        {\n            float2 _11526 = sum;\n            _11526.y = _11526.y + _7722;\n            sum = _11526;\n        }\n        else\n        {\n            float2 _11529 = sum;\n            _11529.x = _11529.x + _7722;\n            sum = _11529;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7746 = fa_light_base(param);\n    int param_1 = _7746;\n    int param_2 = _7746 + 1;\n    int param_3 = _7746 + 2;\n    int param_4 = _7746 + 4;\n    float4 _7768 = fa_light_texel(param_4);\n    int param_5 = _7746 + 5;\n    float4 _7773 = fa_light_texel(param_5);\n    int param_6 = _7746 + 6;\n    float4 _7778 = fa_light_texel(param_6);\n    float _7779 = _7778.w;\n    float3 _7784 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7786 = _7779 < 1.5f;\n    bool _7793;\n    if (_7786)\n    {\n        _7793 = dot(normalize(fa_light_texel(param_3).xyz), _7784) >= 0.0f;\n    }\n    else\n    {\n        _7793 = _7786;\n    }\n    if (_7793)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7802 = (_7779 > 0.5f) && _7786;\n    float _7806 = _7802 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7809 = _7768.xyz;\n    float _7811 = _7768.w;\n    float3 _7817 = _7773.xyz;\n    float _7819 = _7773.w;\n    float3 up = _7817 * (_7819 * _7806);\n    float _7825;\n    if (_7802)\n    {\n        _7825 = (3.1415927410125732421875f * _7811) * _7811;\n    }\n    else\n    {\n        _7825 = (4.0f * _7811) * _7819;\n    }\n    if (_7779 > 1.5f)\n    {\n        float3 _7851 = cross(_7809, -_7784);\n        float3 perp = _7851;\n        float _7855 = dot(_7851, _7851);\n        float3 _7858;\n        if (_7855 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7858 = perp * rsqrt(_7855);\n        }\n        else\n        {\n            _7858 = _7817;\n        }\n        perp = _7858;\n        up = _7858 * _7819;\n    }\n    float _7879 = max(_7825, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7889 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7889;\n    float3 param_10 = n;\n    float3 param_11 = _7784;\n    float3 param_12 = _7889;\n    float3 param_13 = n;\n    float3 param_14 = _7809 * (_7811 * _7806);\n    float3 param_15 = _7889;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7920 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7920;\n    float2 param_21 = _7920 + float2(64.0f, 0.0f);\n    float4 _7930 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7779;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7942 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7942.x) + (((f0 * _7930.x) + ((f90.xxx - f0) * _7930.y)) * _7942.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7784, _7784)) + _7879) / _7879) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5710 = 1.0f / alpha;\n    return ((2.0f + _5710) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5710)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5745 = max(dot(L.nc, l), 0.0f);\n    float _5751 = max(dot(L.nc, h), 0.0f);\n    float _5760 = ((_5751 * _5751) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5760) * _5760)) * (0.5f / max(lerp((2.0f * _5745) * L.coat_ndv, _5745 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5745)) * _5745;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7979;\n    if (L.sheen_on)\n    {\n        _7979 = L.sheen_scale;\n    }\n    else\n    {\n        _7979 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7979);\n    float3 _7992 = normalize(l + v);\n    int param = li;\n    float3 _8003 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8012 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7992), 0.0f);\n        float param_3 = _8012;\n        float param_4 = ndv;\n        result += ((L.sheen * _8003) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8012)) * _8012) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7992;\n        float param_8 = max(dot(v, _7992), 0.0f);\n        result += (_8003 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5613 = tdh / at;\n    float _5617 = bdh / ab;\n    float _5629 = ((_5613 * _5613) + (_5617 * _5617)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5629) * _5629);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5813 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5817 = max(_5813 * 0.25f, 1.0f);\n    float _5839 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5843 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5839) * pow(sqrt(max(1.0f - (_5839 * _5839), 0.0f)), _5813)) * (_5813 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5843) * pow(sqrt(max(1.0f - (_5843 * _5843), 0.0f)), _5817)) * (_5817 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5890 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5903 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5969 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5969) * _5969);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5903 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5890);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5903;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5903 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5890, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5890));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4875 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4878 = _4875.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4878 * _4878, exp2((-9.27999973297119140625f) * ndv)) * _4878) + _4875.y)) + _4875.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4306 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4313 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4320 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4326 = dot(bx.xyz, d);\n    float _4330 = dot(by.xyz, d);\n    float _4334 = dot(bz.xyz, d);\n    float _4340;\n    if (_4326 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4340 = (1.0f - _4306) / _4326;\n    }\n    else\n    {\n        float _4354;\n        if (_4326 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4354 = ((-1.0f) - _4306) / _4326;\n        }\n        else\n        {\n            _4354 = 1000000015047466219876688855040.0f;\n        }\n        _4340 = _4354;\n    }\n    float tx = _4340;\n    float _4371;\n    if (_4330 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4371 = (1.0f - _4313) / _4330;\n    }\n    else\n    {\n        float _4384;\n        if (_4330 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4384 = ((-1.0f) - _4313) / _4330;\n        }\n        else\n        {\n            _4384 = 1000000015047466219876688855040.0f;\n        }\n        _4371 = _4384;\n    }\n    float ty = _4371;\n    float _4400;\n    if (_4334 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4400 = (1.0f - _4320) / _4334;\n    }\n    else\n    {\n        float _4413;\n        if (_4334 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4413 = ((-1.0f) - _4320) / _4334;\n        }\n        else\n        {\n            _4413 = 1000000015047466219876688855040.0f;\n        }\n        _4400 = _4413;\n    }\n    float _4425 = tx;\n    float _4428 = (_4425 > 0.0f) ? _4425 : 1000000015047466219876688855040.0f;\n    tx = _4428;\n    float _4429 = ty;\n    float _4432 = (_4429 > 0.0f) ? _4429 : 1000000015047466219876688855040.0f;\n    ty = _4432;\n    float _4442 = min(_4428, min(_4432, (_4400 > 0.0f) ? _4400 : 1000000015047466219876688855040.0f));\n    if (_4442 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4458 = (fa_world_pos + (d * _4442)) - posw.xyz;\n    float3 _4463;\n    if (dot(_4458, _4458) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4463 = normalize(_4458);\n    }\n    else\n    {\n        _4463 = d;\n    }\n    return _4463;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4138;\n    if (lv == 0)\n    {\n        _4138 = 0.0f;\n    }\n    else\n    {\n        _4138 = res + 2.0f;\n    }\n    float _4148;\n    if (lv == 0)\n    {\n        _4148 = 0.0f;\n    }\n    else\n    {\n        _4148 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4138, _4148)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4194;\n    if (res > 64.5f)\n    {\n        _4194 = 5.0f;\n    }\n    else\n    {\n        _4194 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4209 = clamp(rough, 0.0f, 1.0f) * (_4194 - 1.0f);\n    int _4216 = int(min(floor(_4209), _4194 - 2.0f));\n    float _4221 = _4209 - float(_4216);\n    float3 param = d;\n    float2 _4225 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4216;\n    float2 param_4 = _4225;\n    float3 _4235 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4221 < 0.00200000009499490261077880859375f)\n    {\n        return _4235;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4216 + 1;\n    float2 param_8 = _4225;\n    return lerp(_4235, fa_probe_level(param_5, param_6, param_7, param_8), _4221.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4489 = (1.0f - _714_fa_rpa_tile.w) - _714_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4493 = _4489 > 0.0005000000237487256526947021484375f;\n    bool _4500;\n    if (_4493)\n    {\n        _4500 = _714_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4500 = _4493;\n    }\n    if (_4500)\n    {\n        float _4506 = rough * rough;\n        float _4537 = 0.60000002384185791015625f * _4506;\n        outc = lerp(lerp(_714_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_714_fa_env_horizon.xyz, _714_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4506)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4537, 0.0500000007450580596923828125f + _4537, d.y).xxx), ((_714_fa_env_sky.xyz + _714_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4506 * 0.60000002384185791015625f).xxx) * _4489;\n    }\n    float4 _4601;\n    float4 _4622;\n    float4 _4636;\n    float4 _4650;\n    float4 _4664;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _714_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4489;\n        bool _4591;\n        if (_4493)\n        {\n            _4591 = _714_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4591 = _4493;\n        }\n        bool run = _4591;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4601 = _714_fa_rpa_tile;\n            }\n            else\n            {\n                _4601 = _714_fa_rpb_tile;\n            }\n            origin = _4601.xy;\n            res = _4601.z;\n            wgt = _4601.w;\n            run = _4601.w > 0.0f;\n            if (t == 1)\n            {\n                _4622 = _714_fa_rpa_pos;\n            }\n            else\n            {\n                _4622 = _714_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4636 = _714_fa_rpa_bx;\n            }\n            else\n            {\n                _4636 = _714_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4650 = _714_fa_rpa_by;\n            }\n            else\n            {\n                _4650 = _714_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4664 = _714_fa_rpa_bz;\n            }\n            else\n            {\n                _4664 = _714_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4622;\n                float4 param_2 = _4636;\n                float4 param_3 = _4650;\n                float4 param_4 = _4664;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5433 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5433, _5433) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5433), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5461;\n            if (L.aniso >= 0.0f)\n            {\n                _5461 = L.b;\n            }\n            else\n            {\n                _5461 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5461, v), _5461), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5492 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5492.x) + (L.f90.xxx * _5492.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5562 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5562.x) + _5562.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_714_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_714_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6412 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6416 = fa_xm_origin(param_1);\n    float2 _6422 = (uv * _6412) - 0.5f.xx;\n    float2 _6425 = frac(_6422);\n    float2 _6428 = floor(_6422);\n    float2 param_2 = _6412;\n    float2 param_3 = _6416;\n    float2 param_4 = _6428;\n    float2 param_5 = _6412;\n    float2 param_6 = _6416;\n    float2 param_7 = _6428 + float2(1.0f, 0.0f);\n    float2 param_8 = _6412;\n    float2 param_9 = _6416;\n    float2 param_10 = _6428 + float2(0.0f, 1.0f);\n    float2 param_11 = _6412;\n    float2 param_12 = _6416;\n    float2 param_13 = _6428 + 1.0f.xx;\n    float3 _6470 = _6425.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6470), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6470), _6425.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6489 = max(_714_fa_tr_b.w - 1.0f, 0.0f);\n    float _6493 = clamp(lod, 0.0f, _6489);\n    int _6497 = int(floor(_6493));\n    int param = _6497;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6507 = float(_6497);\n    float _6508 = _6493 - _6507;\n    bool _6510 = _6508 > 0.001000000047497451305389404296875f;\n    bool _6517;\n    if (_6510)\n    {\n        _6517 = _6507 < _6489;\n    }\n    else\n    {\n        _6517 = _6510;\n    }\n    if (_6517)\n    {\n        int param_2 = _6497 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6508.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6543 = fa_env_brdf(param, param_1);\n    float3 _6567 = ((1.0f.xxx - clamp((f0 * _6543.x) + (f90.xxx * _6543.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6567;\n    float _6573 = max(s.thickness, 0.0f);\n    bool _6578 = _6573 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6578)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6573);\n    }\n    bool _6603 = _714_fa_tr_a.w > 1.5f;\n    bool _6609;\n    if (_6603)\n    {\n        _6609 = _714_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6609 = _6603;\n    }\n    bool _6616;\n    if (!_6609)\n    {\n        _6616 = _714_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6616 = _6609;\n    }\n    if (_6616)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6631 = float4(fa_world_pos, 1.0f);\n    float _6636 = dot(_714_fa_ct_vpw, _6631);\n    float2 uv0 = 0.5f.xx;\n    if (_6636 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6654 = float2(dot(_714_fa_ct_vpx, _6631), dot(_714_fa_ct_vpy, _6631)) / _6636.xx;\n        float _6662;\n        if (_714_fa_ct_a.y > 0.5f)\n        {\n            _6662 = (_6654.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6662 = 0.5f - (_6654.y * 0.5f);\n        }\n        uv0 = float2((_6654.x * 0.5f) + 0.5f, _6662);\n    }\n    if (_714_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6683 = fa_xm_size(param_2);\n        float2 _6691 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6683);\n        if (fa_screen_tex.Load(int3(int2(_6691), 0)).w > 0.5f)\n        {\n            int _6711 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6734 = abs(dx) > _6711;\n                    bool _6742;\n                    if (!_6734)\n                    {\n                        _6742 = abs(dy) > _6711;\n                    }\n                    else\n                    {\n                        _6742 = _6734;\n                    }\n                    if (_6742)\n                    {\n                        continue;\n                    }\n                    float4 _6763 = fa_screen_tex.Load(int3(int2(clamp(_6691 + float2(float(dx), float(dy)), 0.0f.xx, _6683 - 1.0f.xx)), 0));\n                    if (_6763.w > 0.5f)\n                    {\n                        acc += _6763.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6567 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6578)\n    {\n        float4 _6811 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6573), 1.0f);\n        float _6816 = dot(_714_fa_ct_vpw, _6811);\n        uv = 0.5f.xx;\n        if (_6816 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6833 = float2(dot(_714_fa_ct_vpx, _6811), dot(_714_fa_ct_vpy, _6811)) / _6816.xx;\n            float _6841;\n            if (_714_fa_ct_a.y > 0.5f)\n            {\n                _6841 = (_6833.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6841 = 0.5f - (_6833.y * 0.5f);\n            }\n            uv = float2((_6833.x * 0.5f) + 0.5f, _6841);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_714_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2376_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3335 = int(_2376_fa_shadow_cfg.x + 0.5f);\n    float _3345 = dot(world - _2376_fa_shadow_eye.xyz, _2376_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _3350 = _3335 > 0;\n    bool _3359;\n    if (_3350)\n    {\n        int param = _3335 - 1;\n        _3359 = _3345 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3359 = _3350;\n    }\n    if (_3359)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3365 = _3335 > 1;\n        bool _3372;\n        if (_3365)\n        {\n            _3372 = _3345 > _2376_fa_shadow_split.x;\n        }\n        else\n        {\n            _3372 = _3365;\n        }\n        if (_3372)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3378 = _3335 > 2;\n        bool _3385;\n        if (_3378)\n        {\n            _3385 = _3345 > _2376_fa_shadow_split.y;\n        }\n        else\n        {\n            _3385 = _3378;\n        }\n        if (_3385)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3391 = _3335 > 3;\n        bool _3398;\n        if (_3391)\n        {\n            _3398 = _3345 > _2376_fa_shadow_split.z;\n        }\n        else\n        {\n            _3398 = _3391;\n        }\n        if (_3398)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8164 = int2(frag) & int2(3, 3);\n    int _8167 = _8164.x;\n    int _8170 = _8164.y;\n    int _8171 = _8170 & 1;\n    int _8184 = _8170 >> 1;\n    return (float((4 * ((2 * ((_8167 & 1) ^ _8171)) + _8171)) + ((2 * ((_8167 >> 1) ^ _8184)) + _8184)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8207 = _714_fa_retro.z > 0.5f;\n    if (_8207)\n    {\n        float3 param = c;\n        float3 _8212 = fa_linear_to_srgb(param);\n        c = _8212;\n    }\n    float _8217 = exp2(_714_fa_retro.x) - 1.0f;\n    float _8222;\n    if (_714_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8222 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8222 = 0.5f;\n    }\n    c = floor((c * _8217) + _8222.xxx) / _8217.xxx;\n    if (_8207)\n    {\n        float3 param_2 = c;\n        float3 _8248 = fa_srgb_to_linear(param_2);\n        c = _8248;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10777 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10777 = -_10777;\n    }\n    float2 param = fa_uv;\n    float2 _10047 = fa_retro_uv(param);\n    float3 _10057 = normalize(_714_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10790 = { fa_world_pos, _10777, fa_world_tangent, _10047, fa_vertex_color, _10057, gl_FrontFacing };\n    SurfaceInput param_2 = _10790;\n    Surface _10065 = fa_standard_surface(param_2);\n    float3 _10808 = _10065.albedo;\n    float _10809 = _10065.alpha;\n    float3 _10810 = _10065.normal;\n    float _10811 = _10065.metallic;\n    float _10812 = _10065.roughness;\n    float _10813 = _10065.occlusion;\n    float3 _10814 = _10065.emission;\n    float _10815 = _10065.clearcoat;\n    float _10816 = _10065.clearcoat_roughness;\n    float3 _10817 = _10065.sheen_color;\n    float _10818 = _10065.sheen_roughness;\n    float _10819 = _10065.anisotropy;\n    float _10820 = _10065.anisotropy_rotation;\n    float _10821 = _10065.specular;\n    float _10822 = _10065.ior;\n    float3 _10823 = _10065.specular_color;\n    float _10824 = _10065.transmission;\n    float _10825 = _10065.thickness;\n    float3 _10826 = _10065.attenuation_color;\n    float _10827 = _10065.attenuation_distance;\n    float _10828 = _10065.hair;\n    float _10829 = _10065.hair_shift;\n    float _10830 = _10065.hair_secondary_shift;\n    float3 _10831 = _10065.hair_secondary_color;\n    float _10832 = _10065.hair_wrap;\n    float2 _10833 = _10065.hair_flow;\n    SurfaceInput _10798 = { fa_world_pos, _10777, fa_world_tangent, _10047, fa_vertex_color, _10057, gl_FrontFacing };\n    SurfaceInput param_3 = _10798;\n    Surface param_4 = _10065;\n    surface(param_3, param_4);\n    _10808 = param_4.albedo;\n    _10809 = param_4.alpha;\n    _10810 = param_4.normal;\n    _10811 = param_4.metallic;\n    _10812 = param_4.roughness;\n    _10813 = param_4.occlusion;\n    _10814 = param_4.emission;\n    _10815 = param_4.clearcoat;\n    _10816 = param_4.clearcoat_roughness;\n    _10817 = param_4.sheen_color;\n    _10818 = param_4.sheen_roughness;\n    _10819 = param_4.anisotropy;\n    _10820 = param_4.anisotropy_rotation;\n    _10821 = param_4.specular;\n    _10822 = param_4.ior;\n    _10823 = param_4.specular_color;\n    _10824 = param_4.transmission;\n    _10825 = param_4.thickness;\n    _10826 = param_4.attenuation_color;\n    _10827 = param_4.attenuation_distance;\n    _10828 = param_4.hair;\n    _10829 = param_4.hair_shift;\n    _10830 = param_4.hair_secondary_shift;\n    _10831 = param_4.hair_secondary_color;\n    _10832 = param_4.hair_wrap;\n    _10833 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10777;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10808 = param_7;\n    _10810 = param_8;\n    if (_714_fa_emissive.w < 0.5f)\n    {\n        Surface _10939 = { _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815, _10816, _10817, _10818, _10819, _10820, _10821, _10822, _10823, _10824, _10825, _10826, _10827, _10828, _10829, _10830, _10831, _10832, _10833 };\n        Surface param_9 = _10939;\n        float3 param_10 = _10777;\n        fa_apply_weather(param_9, param_10);\n        _10808 = param_9.albedo;\n        _10809 = param_9.alpha;\n        _10810 = param_9.normal;\n        _10811 = param_9.metallic;\n        _10812 = param_9.roughness;\n        _10813 = param_9.occlusion;\n        _10814 = param_9.emission;\n        _10815 = param_9.clearcoat;\n        _10816 = param_9.clearcoat_roughness;\n        _10817 = param_9.sheen_color;\n        _10818 = param_9.sheen_roughness;\n        _10819 = param_9.anisotropy;\n        _10820 = param_9.anisotropy_rotation;\n        _10821 = param_9.specular;\n        _10822 = param_9.ior;\n        _10823 = param_9.specular_color;\n        _10824 = param_9.transmission;\n        _10825 = param_9.thickness;\n        _10826 = param_9.attenuation_color;\n        _10827 = param_9.attenuation_distance;\n        _10828 = param_9.hair;\n        _10829 = param_9.hair_shift;\n        _10830 = param_9.hair_secondary_shift;\n        _10831 = param_9.hair_secondary_color;\n        _10832 = param_9.hair_wrap;\n        _10833 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_714_fa_emissive.w > 0.5f)\n    {\n        result = _10808;\n    }\n    else\n    {\n        float3 _10117 = normalize(_10810);\n        float _10124 = clamp(_10811, 0.0f, 1.0f);\n        float _10128 = clamp(_10812, 0.0500000007450580596923828125f, 1.0f);\n        float _10132 = _10128 * _10128;\n        float _10136 = _10132 * _10132;\n        float _10141 = max(dot(_10117, _10057), 9.9999997473787516355514526367188e-05f);\n        float _10147 = 1.0f - _10124;\n        float _10148 = clamp(_10824, 0.0f, 1.0f) * _10147;\n        float3 _10157 = (_10808 * _10147) * (1.0f - _10148);\n        float3 _10164 = lerp(0.039999999105930328369140625f.xxx, _10808, _10124.xxx);\n        float3 f0 = _10164;\n        SurfaceInput _10806 = { fa_world_pos, _10777, fa_world_tangent, _10047, fa_vertex_color, _10057, gl_FrontFacing };\n        SurfaceInput param_11 = _10806;\n        Surface _10992 = { _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815, _10816, _10817, _10818, _10819, _10820, _10821, _10822, _10823, _10824, _10825, _10826, _10827, _10828, _10829, _10830, _10831, _10832, _10833 };\n        Surface param_12 = _10992;\n        float3 param_13 = _10117;\n        float3 param_14 = _10057;\n        float param_15 = _10124;\n        float param_16 = _10128;\n        float3 param_17 = _10164;\n        FaLayers _10180 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10117;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10157) * _10813;\n        if (_10180.on)\n        {\n            lit *= _10180.base_scale;\n        }\n        int _10202 = fa_cl_ndir + fa_cl_local;\n        float _10267;\n        for (int ln = 0; ln < _10202; ln++)\n        {\n            int param_19 = ln;\n            int _10215 = fa_cl_light(param_19);\n            int param_20 = _10215;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _10215;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _10777;\n            LightSample _10231 = fa_light_shadowed(param_21, param_22, param_23);\n            float _10239 = max(dot(_10117, _10231.direction), 0.0f);\n            float _10245 = _10231.attenuation * _10231.shadow;\n            float3 _10250 = normalize(_10231.direction + _10057);\n            float _10255 = max(dot(_10117, _10250), 0.0f);\n            float _10260 = max(dot(_10057, _10250), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10180.on)\n                {\n                    _10267 = _10180.f90;\n                }\n                else\n                {\n                    _10267 = 1.0f;\n                }\n                int param_24 = _10215;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _10117;\n                float3 param_27 = _10057;\n                float3 param_28 = _10157;\n                float3 param_29 = f0;\n                float param_30 = _10267;\n                float param_31 = _10128;\n                float param_32 = _10141;\n                float param_33 = _10245;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_10180.on)\n                {\n                    FaLayers param_34 = _10180;\n                    float3 param_35 = area;\n                    int param_36 = _10215;\n                    float3 param_37 = _10117;\n                    float3 param_38 = _10057;\n                    float3 param_39 = _10231.direction;\n                    float param_40 = _10141;\n                    float param_41 = _10245;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10180.on)\n                {\n                    FaLayers param_42 = _10180;\n                    float3 param_43 = _10157;\n                    float3 param_44 = f0;\n                    float3 param_45 = _10117;\n                    float3 param_46 = _10057;\n                    float3 param_47 = _10231.direction;\n                    float3 param_48 = _10250;\n                    float param_49 = _10239;\n                    float param_50 = _10141;\n                    float param_51 = _10255;\n                    float param_52 = _10260;\n                    float param_53 = _10132;\n                    float param_54 = _10136;\n                    int param_55 = _10215;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _10245));\n                }\n                else\n                {\n                    float _10369 = ((_10255 * _10255) * (_10136 - 1.0f)) + 1.0f;\n                    int param_56 = _10215;\n                    lit += (((_10157 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10260, 5.0f))) * (((_10136 / ((3.1415927410125732421875f * _10369) * _10369)) * (0.5f / max(lerp((2.0f * _10239) * _10141, _10239 + _10141, _10132), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10239))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_10239 * _10245));\n                }\n            }\n        }\n        FaLayers param_57 = _10180;\n        float3 param_58 = _10117;\n        float3 param_59 = _10057;\n        float3 param_60 = f0;\n        float param_61 = _10128;\n        float param_62 = _10813;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_10148 > 0.0f)\n        {\n            float _10448;\n            if (_10180.on)\n            {\n                _10448 = _10180.f90;\n            }\n            else\n            {\n                _10448 = 1.0f;\n            }\n            float _10456;\n            if (_10180.on)\n            {\n                _10456 = _10180.base_scale;\n            }\n            else\n            {\n                _10456 = 1.0f;\n            }\n            Surface _11019 = { _10808, _10809, _10810, _10811, _10812, _10813, _10814, _10815, _10816, _10817, _10818, _10819, _10820, _10821, _10822, _10823, _10824, _10825, _10826, _10827, _10828, _10829, _10830, _10831, _10832, _10833 };\n            Surface param_63 = _11019;\n            float3 param_64 = _10117;\n            float3 param_65 = _10057;\n            float param_66 = _10128;\n            float3 param_67 = f0;\n            float param_68 = _10448;\n            float param_69 = _10456;\n            float param_70 = _10148;\n            float param_71 = fa_tr_blend;\n            float3 _10480 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10480;\n        }\n        result = lit;\n    }\n    float3 _10487 = result;\n    float3 _10488 = _10487 + _10814;\n    result = _10488;\n    float3 param_72 = _10488;\n    float3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10497 = _714_fa_fog.w > 0.0f;\n    bool _10504;\n    if (!_10497)\n    {\n        _10504 = _714_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10504 = _10497;\n    }\n    if (_10504)\n    {\n        float3 _10513 = fa_world_pos - _714_fa_camera_pos.xyz;\n        float _10519 = dot(_10513, _714_fa_fog_c.xyz);\n        bool _10523 = _714_fa_fog_c.w > 0.5f;\n        float _10524;\n        if (_10523)\n        {\n            _10524 = _10519;\n        }\n        else\n        {\n            _10524 = length(_10513);\n        }\n        float _10536 = _10524 - _714_fa_fog_b.x;\n        if (_10536 > 0.0f)\n        {\n            float _10545 = _714_fa_fog.w * _10536;\n            float tau = _10545 * _10545;\n            if (_714_fa_fog_b.y > 0.0f)\n            {\n                float _10561;\n                if (_10523)\n                {\n                    _10561 = fa_world_pos.y - (_714_fa_fog_c.y * _10519);\n                }\n                else\n                {\n                    _10561 = _714_fa_camera_pos.y;\n                }\n                float _10582 = lerp(_10561, fa_world_pos.y, clamp(_714_fa_fog_b.x / _10524, 0.0f, 1.0f));\n                float _10586 = fa_world_pos.y - _10582;\n                float _10591 = _10582 - _714_fa_fog_b.z;\n                float _10596 = fa_world_pos.y - _714_fa_fog_b.z;\n                bool _10599 = _10591 <= 0.0f;\n                bool _10600 = !_10599;\n                bool _10606;\n                if (_10600)\n                {\n                    _10606 = _714_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10606 = _10599;\n                }\n                float _10607;\n                if (_10606)\n                {\n                    _10607 = _714_fa_fog_b.y;\n                }\n                else\n                {\n                    _10607 = _714_fa_fog_b.y * exp(-min(_714_fa_fog_b.w * _10591, 80.0f));\n                }\n                bool _10634;\n                if (_10600)\n                {\n                    _10634 = _714_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10634 = _10599;\n                }\n                float _10635;\n                if (_10634)\n                {\n                    _10635 = _714_fa_fog_b.y * _10591;\n                }\n                else\n                {\n                    _10635 = (_714_fa_fog_b.y * (1.0f - exp(-min(_714_fa_fog_b.w * _10591, 80.0f)))) / _714_fa_fog_b.w;\n                }\n                bool _10660 = _10596 <= 0.0f;\n                bool _10667;\n                if (!_10660)\n                {\n                    _10667 = _714_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10667 = _10660;\n                }\n                float _10668;\n                if (_10667)\n                {\n                    _10668 = _714_fa_fog_b.y * _10596;\n                }\n                else\n                {\n                    _10668 = (_714_fa_fog_b.y * (1.0f - exp(-min(_714_fa_fog_b.w * _10596, 80.0f)))) / _714_fa_fog_b.w;\n                }\n                float _10695;\n                if (abs(_10586) < 0.001000000047497451305389404296875f)\n                {\n                    _10695 = _10607;\n                }\n                else\n                {\n                    _10695 = (_10668 - _10635) / _10586;\n                }\n                tau += (_10536 * max(_10695, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_714_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10524 - _714_fa_retro_b.x) / max(_714_fa_retro_b.y - _714_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _714_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10748 = 1.0f - fa_tr_blend;\n        result /= _10748.xxx;\n        _10809 *= _10748;\n    }\n    if (_714_fa_retro.x > 0.0f)\n    {\n        float3 param_74 = result;\n        float3 _10765 = fa_retro_depth(param_74);\n        result = _10765;\n    }\n    fa_frag_color = float4(result, _10809);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2376",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8080",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2376",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8080",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2376",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8080",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2376",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8080",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _152_boost : packoffset(c0);\n    float _152_fa_pad0 : packoffset(c0.y);\n    float _152_fa_pad1 : packoffset(c0.z);\n    float _152_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _238_fa_camera_pos : packoffset(c0);\n    float4 _238_fa_ambient : packoffset(c1);\n    float4 _238_fa_base_color : packoffset(c2);\n    float4 _238_fa_emissive : packoffset(c3);\n    float4 _238_fa_model_emissive : packoffset(c4);\n    float4 _238_fa_pbr : packoffset(c5);\n    float4 _238_fa_maps : packoffset(c6);\n    float4 _238_fa_fog : packoffset(c7);\n    float4 _238_fa_fog_b : packoffset(c8);\n    float4 _238_fa_fog_c : packoffset(c9);\n    float4 _238_fa_counts : packoffset(c10);\n    float4 _238_fa_env_sky : packoffset(c11);\n    float4 _238_fa_env_horizon : packoffset(c12);\n    float4 _238_fa_time : packoffset(c13);\n    float4 _238_fa_cl_vpx : packoffset(c14);\n    float4 _238_fa_cl_vpy : packoffset(c15);\n    float4 _238_fa_cl_vpw : packoffset(c16);\n    float4 _238_fa_cl_fwd : packoffset(c17);\n    float4 _238_fa_cl_grid : packoffset(c18);\n    float4 _238_fa_cl_info : packoffset(c19);\n    float4 _238_fa_layers_a : packoffset(c20);\n    float4 _238_fa_layers_b : packoffset(c21);\n    float4 _238_fa_layers_c : packoffset(c22);\n    float4 _238_fa_layers_d : packoffset(c23);\n    float4 _238_fa_ct_a : packoffset(c24);\n    float4 _238_fa_ct_b : packoffset(c25);\n    float4 _238_fa_ct_vpx : packoffset(c26);\n    float4 _238_fa_ct_vpy : packoffset(c27);\n    float4 _238_fa_ct_vpw : packoffset(c28);\n    float4 _238_fa_ct_fwd : packoffset(c29);\n    float4 _238_fa_tr_a : packoffset(c30);\n    float4 _238_fa_tr_b : packoffset(c31);\n    float4 _238_fa_probe_sh[9] : packoffset(c32);\n    float4 _238_fa_atlas : packoffset(c41);\n    float4 _238_fa_rpa_tile : packoffset(c42);\n    float4 _238_fa_rpa_pos : packoffset(c43);\n    float4 _238_fa_rpa_bx : packoffset(c44);\n    float4 _238_fa_rpa_by : packoffset(c45);\n    float4 _238_fa_rpa_bz : packoffset(c46);\n    float4 _238_fa_rpb_tile : packoffset(c47);\n    float4 _238_fa_rpb_pos : packoffset(c48);\n    float4 _238_fa_rpb_bx : packoffset(c49);\n    float4 _238_fa_rpb_by : packoffset(c50);\n    float4 _238_fa_rpb_bz : packoffset(c51);\n    float4 _238_fa_gi : packoffset(c52);\n    float4 _238_fa_gi_px : packoffset(c53);\n    float4 _238_fa_retro : packoffset(c54);\n    float4 _238_fa_retro_b : packoffset(c55);\n    float4 _238_fa_layers_e : packoffset(c56);\n    float4 _238_fa_layers_f : packoffset(c57);\n    float4 _238_fa_weather : packoffset(c58);\n    float4 _238_fa_weather2 : packoffset(c59);\n    float4 _238_fa_weather3 : packoffset(c60);\n    float4 _238_fa_weather4 : packoffset(c61);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _243;\n    if (_238_fa_retro_b.z > 0.5f)\n    {\n        _243 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _243 = uv;\n    }\n    return _243;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _221 = fa_linear_to_srgb(param);\n        c = _221;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _230 = fa_srgb_to_linear(param_1);\n            c = _230;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _74;\n    if (i.front_facing)\n    {\n        _74 = i.world_normal;\n    }\n    else\n    {\n        _74 = -i.world_normal;\n    }\n    float3 _98 = normalize(i.world_tangent.xyz - (_74 * dot(_74, i.world_tangent.xyz)));\n    float3 _126 = normalize(((_98 * m.x) + ((cross(_74, _98) * i.world_tangent.w) * m.y)) + (_74 * m.z));\n    float3 _129;\n    if (i.front_facing)\n    {\n        _129 = _126;\n    }\n    else\n    {\n        _129 = -_126;\n    }\n    return _129;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w);\n    float param = _238_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _295 = fa_tex_fix(param_2, param_3);\n    float4 _986 = base_t;\n    _986.x = _295.x;\n    _986.y = _295.y;\n    _986.z = _295.z;\n    base_t = _986;\n    float4 _311 = (_986 * _238_fa_base_color) * i.vertex_color;\n    float3 _929 = i.world_normal;\n    float2 _952 = 0.0f.xx;\n    if (_238_fa_maps.z > 0.5f)\n    {\n        float param_4 = _238_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _349 = fa_tex_fix(param_6, param_7);\n        float3 m = (_349 * 2.0f) - 1.0f.xxx;\n        bool _357 = _238_fa_layers_f.w > 0.5f;\n        bool _364;\n        if (_357)\n        {\n            _364 = _238_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _364 = _357;\n        }\n        if (_364)\n        {\n            _952 = m.xy;\n        }\n        else\n        {\n            float3 _373 = m;\n            float2 _375 = _373.xy * _238_fa_maps.x;\n            float3 _994 = _373;\n            _994.x = _375.x;\n            _994.y = _375.y;\n            m = _994;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _994;\n            _929 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w);\n    float param_10 = _238_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _406 = fa_tex_fix(param_12, param_13);\n    float4 _997 = mrt;\n    _997.x = _406.x;\n    _997.y = _406.y;\n    _997.z = _406.z;\n    mrt = _997;\n    float4 _438 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w);\n    float param_14 = _238_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _438.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _450 = fa_tex_fix(param_16, param_17);\n    float param_18 = _238_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _238_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _482 = fa_tex_fix(param_20, param_21);\n    float _934 = _238_fa_layers_a.x;\n    float _935 = _238_fa_layers_a.y;\n    float _938 = _238_fa_layers_a.z;\n    float _937 = _238_fa_layers_b.w;\n    float _940 = _238_fa_layers_c.x;\n    if (_238_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_238_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _934 *= _450.y;\n            _935 *= _450.z;\n            _937 *= _438.w;\n        }\n        if (_238_fa_layers_c.z > 1.5f)\n        {\n            _938 *= mrt.x;\n            _940 *= mrt.w;\n        }\n    }\n    Surface _979 = { _311.xyz, _311.w, _929, clamp(_238_fa_pbr.x * _406.z, 0.0f, 1.0f), clamp(_238_fa_pbr.y * _406.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_238_fa_maps.y * (_450.x - 1.0f)), _238_fa_emissive.xyz + (_238_fa_model_emissive.xyz * _482), _934, _935, _238_fa_layers_b.xyz, _937, _938, _238_fa_layers_a.w, _940, _238_fa_layers_c.y, _238_fa_layers_d.xyz, _238_fa_tr_a.x, _238_fa_tr_a.y, _238_fa_tr_b.xyz, _238_fa_tr_a.z, _238_fa_layers_e.x, _238_fa_layers_e.y, _238_fa_layers_e.z, _238_fa_layers_f.xyz, _238_fa_layers_e.w, _952 };\n    return _979;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _152_boost);\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _800 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _800 = -_800;\n    }\n    float2 param = fa_uv;\n    float2 _652 = fa_retro_uv(param);\n    float3 _662 = normalize(_238_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _813 = { fa_world_pos, _800, fa_world_tangent, _652, fa_vertex_color, _662, gl_FrontFacing };\n    SurfaceInput param_1 = _813;\n    SurfaceInput _821 = { fa_world_pos, _800, fa_world_tangent, _652, fa_vertex_color, _662, gl_FrontFacing };\n    SurfaceInput param_2 = _821;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _677 = normalize(param_3.normal);\n    float3 _692 = normalize(float3(dot(fa_pre_r0, _677), dot(fa_pre_r1, _677), dot(fa_pre_r2, _677)));\n    float _704 = _692.z;\n    float2 e = _692.xy / ((abs(_692.x) + abs(_692.y)) + abs(_704)).xx;\n    if (_704 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _747 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _754;\n    if (_747)\n    {\n        _754 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _754 = _747;\n    }\n    if (_754)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_152",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
            "inst_name": "_152",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
            "inst_name": "_152",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
            "inst_name": "_152",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_238",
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
