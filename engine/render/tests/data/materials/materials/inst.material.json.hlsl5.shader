{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "1dbad4e820db6524126c578bd9cbe142b867dd5035582af2455d70aa941db19e",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _4966[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _694_fa_camera_pos : packoffset(c0);\n    float4 _694_fa_ambient : packoffset(c1);\n    float4 _694_fa_base_color : packoffset(c2);\n    float4 _694_fa_emissive : packoffset(c3);\n    float4 _694_fa_model_emissive : packoffset(c4);\n    float4 _694_fa_pbr : packoffset(c5);\n    float4 _694_fa_maps : packoffset(c6);\n    float4 _694_fa_fog : packoffset(c7);\n    float4 _694_fa_fog_b : packoffset(c8);\n    float4 _694_fa_fog_c : packoffset(c9);\n    float4 _694_fa_counts : packoffset(c10);\n    float4 _694_fa_env_sky : packoffset(c11);\n    float4 _694_fa_env_horizon : packoffset(c12);\n    float4 _694_fa_time : packoffset(c13);\n    float4 _694_fa_cl_vpx : packoffset(c14);\n    float4 _694_fa_cl_vpy : packoffset(c15);\n    float4 _694_fa_cl_vpw : packoffset(c16);\n    float4 _694_fa_cl_fwd : packoffset(c17);\n    float4 _694_fa_cl_grid : packoffset(c18);\n    float4 _694_fa_cl_info : packoffset(c19);\n    float4 _694_fa_layers_a : packoffset(c20);\n    float4 _694_fa_layers_b : packoffset(c21);\n    float4 _694_fa_layers_c : packoffset(c22);\n    float4 _694_fa_layers_d : packoffset(c23);\n    float4 _694_fa_ct_a : packoffset(c24);\n    float4 _694_fa_ct_b : packoffset(c25);\n    float4 _694_fa_ct_vpx : packoffset(c26);\n    float4 _694_fa_ct_vpy : packoffset(c27);\n    float4 _694_fa_ct_vpw : packoffset(c28);\n    float4 _694_fa_ct_fwd : packoffset(c29);\n    float4 _694_fa_tr_a : packoffset(c30);\n    float4 _694_fa_tr_b : packoffset(c31);\n    float4 _694_fa_probe_sh[9] : packoffset(c32);\n    float4 _694_fa_atlas : packoffset(c41);\n    float4 _694_fa_rpa_tile : packoffset(c42);\n    float4 _694_fa_rpa_pos : packoffset(c43);\n    float4 _694_fa_rpa_bx : packoffset(c44);\n    float4 _694_fa_rpa_by : packoffset(c45);\n    float4 _694_fa_rpa_bz : packoffset(c46);\n    float4 _694_fa_rpb_tile : packoffset(c47);\n    float4 _694_fa_rpb_pos : packoffset(c48);\n    float4 _694_fa_rpb_bx : packoffset(c49);\n    float4 _694_fa_rpb_by : packoffset(c50);\n    float4 _694_fa_rpb_bz : packoffset(c51);\n    float4 _694_fa_gi : packoffset(c52);\n    float4 _694_fa_gi_px : packoffset(c53);\n    float4 _694_fa_retro : packoffset(c54);\n    float4 _694_fa_retro_b : packoffset(c55);\n    float4 _694_fa_layers_e : packoffset(c56);\n    float4 _694_fa_layers_f : packoffset(c57);\n    float4 _694_fa_weather : packoffset(c58);\n    float4 _694_fa_weather2 : packoffset(c59);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2356_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2356_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2356_fa_shadow_info[4] : packoffset(c20);\n    float4 _2356_fa_shadow_split : packoffset(c24);\n    float4 _2356_fa_shadow_cfg : packoffset(c25);\n    float4 _2356_fa_shadow_bias : packoffset(c26);\n    float4 _2356_fa_shadow_eye : packoffset(c27);\n    float4 _2356_fa_shadow_fwd : packoffset(c28);\n    float4 _2356_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8060_boost : packoffset(c0);\n    float _8060_fa_pad0 : packoffset(c0.y);\n    float _8060_fa_pad1 : packoffset(c0.z);\n    float _8060_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float3 fa_lm : TEXCOORD7;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8128;\n    if (_694_fa_retro_b.z > 0.5f)\n    {\n        _8128 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8128 = uv;\n    }\n    return _8128;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1632 = _694_fa_cl_info.x < 0.0f;\n    bool _1639;\n    if (!_1632)\n    {\n        _1639 = _694_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1639 = _1632;\n    }\n    bool _1647;\n    if (!_1639)\n    {\n        _1647 = _694_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1647 = _1639;\n    }\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = _694_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    bool _1661;\n    if (!_1654)\n    {\n        _1661 = _694_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1661 = _1654;\n    }\n    if (_1661)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1671 = float4(world_pos, 1.0f);\n    float _1677 = dot(_694_fa_cl_vpw, _1671);\n    if (!(_1677 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1699 = float2(dot(_694_fa_cl_vpx, _1671), dot(_694_fa_cl_vpy, _1671)) / _1677.xx;\n    int _1703 = int(_694_fa_cl_grid.x);\n    int _1707 = int(_694_fa_cl_grid.y);\n    int param = (int(_694_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_694_fa_cl_fwd.xyz, world_pos) + _694_fa_cl_fwd.w, _694_fa_cl_grid.w) / _694_fa_cl_grid.w) * _694_fa_cl_grid.z)), 0, int(_694_fa_cl_info.y) - 1) * _1707) + clamp(int(floor(((_1699.y * 0.5f) + 0.5f) * _694_fa_cl_grid.y)), 0, _1707 - 1)) * _1703)) + clamp(int(floor(((_1699.x * 0.5f) + 0.5f) * _694_fa_cl_grid.x)), 0, _1703 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1783 = fa_cluster_texel(param);\n    return int2(int(_1783.x), int(_1783.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6895 = dot(_694_fa_ct_fwd.xyz, world_pos) + _694_fa_ct_fwd.w;\n    float _6898 = fwidth(_6895);\n    bool _6901 = _694_fa_ct_b.y > 0.5f;\n    bool _6908;\n    if (!_6901)\n    {\n        _6908 = _694_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6908 = _6901;\n    }\n    if (_6908)\n    {\n        fa_rt_slope = min(1.5f * _6898, 0.100000001490116119384765625f * _6895);\n    }\n    fa_cl_ndir = int(_694_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6924 = fa_cluster_lookup(param);\n    fa_cl_slot = _6924.x;\n    fa_cl_local = _6924.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8112 = fa_linear_to_srgb(param);\n        c = _8112;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8120 = fa_srgb_to_linear(param_1);\n            c = _8120;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _577;\n    if (i.front_facing)\n    {\n        _577 = i.world_normal;\n    }\n    else\n    {\n        _577 = -i.world_normal;\n    }\n    float3 _601 = normalize(i.world_tangent.xyz - (_577 * dot(_577, i.world_tangent.xyz)));\n    float3 _628 = normalize(((_601 * m.x) + ((cross(_577, _601) * i.world_tangent.w) * m.y)) + (_577 * m.z));\n    float3 _631;\n    if (i.front_facing)\n    {\n        _631 = _628;\n    }\n    else\n    {\n        _631 = -_628;\n    }\n    return _631;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _694_fa_env_horizon.w);\n    float param = _694_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8260 = fa_tex_fix(param_2, param_3);\n    float4 _11230 = base_t;\n    _11230.x = _8260.x;\n    _11230.y = _8260.y;\n    _11230.z = _8260.z;\n    base_t = _11230;\n    float4 _8274 = (_11230 * _694_fa_base_color) * i.vertex_color;\n    float3 _10957 = i.world_normal;\n    float2 _10980 = 0.0f.xx;\n    if (_694_fa_maps.z > 0.5f)\n    {\n        float param_4 = _694_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _694_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8309 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8309 * 2.0f) - 1.0f.xxx;\n        bool _8316 = _694_fa_layers_f.w > 0.5f;\n        bool _8323;\n        if (_8316)\n        {\n            _8323 = _694_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8323 = _8316;\n        }\n        if (_8323)\n        {\n            _10980 = m.xy;\n        }\n        else\n        {\n            float3 _8332 = m;\n            float2 _8334 = _8332.xy * _694_fa_maps.x;\n            float3 _11238 = _8332;\n            _11238.x = _8334.x;\n            _11238.y = _8334.y;\n            m = _11238;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11238;\n            _10957 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _694_fa_env_horizon.w);\n    float param_10 = _694_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8364 = fa_tex_fix(param_12, param_13);\n    float4 _11241 = mrt;\n    _11241.x = _8364.x;\n    _11241.y = _8364.y;\n    _11241.z = _8364.z;\n    mrt = _11241;\n    float4 _8394 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _694_fa_env_horizon.w);\n    float param_14 = _694_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8394.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8405 = fa_tex_fix(param_16, param_17);\n    float param_18 = _694_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _694_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8437 = fa_tex_fix(param_20, param_21);\n    float _10962 = _694_fa_layers_a.x;\n    float _10963 = _694_fa_layers_a.y;\n    float _10966 = _694_fa_layers_a.z;\n    float _10965 = _694_fa_layers_b.w;\n    float _10968 = _694_fa_layers_c.x;\n    if (_694_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_694_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10962 *= _8405.y;\n            _10963 *= _8405.z;\n            _10965 *= _8394.w;\n        }\n        if (_694_fa_layers_c.z > 1.5f)\n        {\n            _10966 *= mrt.x;\n            _10968 *= mrt.w;\n        }\n    }\n    Surface _11007 = { _8274.xyz, _8274.w, _10957, clamp(_694_fa_pbr.x * _8364.z, 0.0f, 1.0f), clamp(_694_fa_pbr.y * _8364.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_694_fa_maps.y * (_8405.x - 1.0f)), _694_fa_emissive.xyz + (_694_fa_model_emissive.xyz * _8437), _10962, _10963, _694_fa_layers_b.xyz, _10965, _10966, _694_fa_layers_a.w, _10968, _694_fa_layers_c.y, _694_fa_layers_d.xyz, _694_fa_tr_a.x, _694_fa_tr_a.y, _694_fa_tr_b.xyz, _694_fa_tr_a.z, _694_fa_layers_e.x, _694_fa_layers_e.y, _694_fa_layers_e.z, _694_fa_layers_f.xyz, _694_fa_layers_e.w, _10980 };\n    return _11007;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _8060_boost);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1863 = rect.zw - rect.xy;\n    float2 _1867 = _1863 * atlas;\n    float2 _1871 = ddx * _1867;\n    float2 _1875 = ddy * _1867;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1863), clamp(0.5f * log2(max(max(dot(_1871, _1871), dot(_1875, _1875)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1908 = _694_fa_counts.y < 0.5f;\n    bool _1915;\n    if (!_1908)\n    {\n        _1915 = _694_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1915 = _1908;\n    }\n    if (_1915)\n    {\n        return;\n    }\n    float3 _1921 = ddx(world_pos);\n    float3 _1924 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1928 = fa_cluster_texel(param);\n    int _1932 = int(_1928.w);\n    if (_1932 < 1)\n    {\n        return;\n    }\n    int _1942 = int(_694_fa_counts.y + 0.5f);\n    int param_1 = _1942;\n    float4 _1946 = fa_light_texel(param_1);\n    float2 _1949 = _1946.yz;\n    int _1953 = int(_1946.w);\n    int param_2 = _1942 + 1;\n    float4 _1958 = fa_light_texel(param_2);\n    float _1959 = _1958.x;\n    int _1965 = int(_694_fa_counts.w + 0.5f) - 1;\n    int _1969 = int(_1928.z);\n    float3 _2234;\n    for (int k = 0; k < _1932; k++)\n    {\n        int _1982 = _1969 + k;\n        int param_3 = _1953 + (_1982 >> 2);\n        int _1999 = (_1942 + 2) + (int(fa_light_texel(param_3)[_1982 & 3]) * 7);\n        int param_4 = _1999 + 6;\n        float4 _2004 = fa_light_texel(param_4);\n        if (((int(_2004.w + 0.5f) >> _1965) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1999;\n        float4 _2019 = fa_light_texel(param_5);\n        int param_6 = _1999 + 1;\n        float4 _2024 = fa_light_texel(param_6);\n        int param_7 = _1999 + 2;\n        float4 _2029 = fa_light_texel(param_7);\n        float3 _2032 = _2019.xyz;\n        float _2037 = dot(_2032, world_pos) + _2019.w;\n        float3 _2039 = _2024.xyz;\n        float _2044 = dot(_2039, world_pos) + _2024.w;\n        float3 _2046 = _2029.xyz;\n        float _2051 = dot(_2046, world_pos) + _2029.w;\n        bool _2056 = abs(_2037) > 0.5f;\n        bool _2064;\n        if (!_2056)\n        {\n            _2064 = abs(_2044) > 0.5f;\n        }\n        else\n        {\n            _2064 = _2056;\n        }\n        bool _2072;\n        if (!_2064)\n        {\n            _2072 = abs(_2051) > 0.5f;\n        }\n        else\n        {\n            _2072 = _2064;\n        }\n        if (_2072)\n        {\n            continue;\n        }\n        float _2087 = clamp(dot(geo_normal, normalize(_2046)) * _2004.z, 0.0f, 1.0f);\n        if (_2087 <= 0.0f)\n        {\n            continue;\n        }\n        float _2107 = (clamp((0.5f - abs(_2051)) * 10.0f, 0.0f, 1.0f) * _2087) * _2004.x;\n        float2 _2115 = float2(_2037 + 0.5f, 0.5f - _2044);\n        float2 _2125 = float2(dot(_2032, _1921), dot(_2039, _1921));\n        float2 _2135 = float2(dot(_2032, _1924), dot(_2039, _1924));\n        int param_8 = _1999 + 5;\n        float4 _2140 = fa_light_texel(param_8);\n        int param_9 = _1999 + 3;\n        float4 _2145 = fa_light_texel(param_9);\n        int param_10 = _1999 + 4;\n        float4 _2150 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2140.xyz;\n        bool _2160 = _2145.z > _2145.x;\n        if (_2160)\n        {\n            float4 param_11 = _2145;\n            float2 param_12 = _2115;\n            float2 param_13 = _1949;\n            float2 param_14 = _2125;\n            float2 param_15 = _2135;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1959 > 0.5f) && (_1959 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2186 = fa_dc_to_linear(param_16);\n                float4 _11057 = tx;\n                _11057.x = _2186.x;\n                _11057.y = _2186.y;\n                _11057.z = _2186.z;\n                tx = _11057;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2107 * tex_a) * _2140.w, 0.0f, 1.0f).xxx);\n        if (_2150.z > _2150.x)\n        {\n            float4 param_17 = _2150;\n            float2 param_18 = _2115;\n            float2 param_19 = _1949;\n            float2 param_20 = _2125;\n            float2 param_21 = _2135;\n            float4 _2230 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1959 > 1.5f)\n            {\n                float3 param_22 = _2230.xyz;\n                float3 _2240 = fa_dc_to_srgb(param_22);\n                _2234 = _2240;\n            }\n            else\n            {\n                _2234 = _2230.xyz;\n            }\n            float3 _2249 = (_2234 * 2.0f) - 1.0f.xxx;\n            float2 _2254 = _2249.xy * _2004.y;\n            float3 _2276 = (normalize(_2032) * _2254.x) + (normalize(_2039) * _2254.y);\n            float3 _2279 = normalize(normal);\n            normal = normalize(lerp(_2279, normalize((_2279 * max(_2249.z, 0.0500000007450580596923828125f)) + (_2276 - (_2279 * dot(_2279, _2276)))), clamp(_2107 * (_2160 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8553 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8563 = _8553 + dot(_8553, _8553.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8563.x + _8563.y) * _8563.z);\n}\n\nfloat fa_vnoise(float2 p)\n{\n    float2 _8577 = floor(p);\n    float2 _8580 = frac(p);\n    float2 _8588 = (_8580 * _8580) * (3.0f.xx - (_8580 * 2.0f));\n    float2 param = _8577;\n    float2 param_1 = _8577 + float2(1.0f, 0.0f);\n    float _8597 = _8588.x;\n    float2 param_2 = _8577 + float2(0.0f, 1.0f);\n    float2 param_3 = _8577 + 1.0f.xx;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8597), lerp(fa_hash21(param_2), fa_hash21(param_3), _8597), _8588.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain)\n{\n    float2 _8617 = xz * 3.0f;\n    float2 _8620 = floor(_8617);\n    float2 param = _8620 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8638 = frac(_8617) - 0.5f.xx;\n    float2 param_1 = _8620 + 3.0f.xx;\n    float2 param_2 = _8620 + 29.0f.xx;\n    float2 _8656 = _8638 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8620 + 17.0f.xx;\n    float _8668 = frac((_694_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8671 = length(_8656);\n    float _8676 = _8671 - (_8668 * 0.3499999940395355224609375f);\n    return (_8656 / max(_8671, 9.9999997473787516355514526367188e-05f).xx) * (sin(_8676 * 70.0f) * (((1.0f - _8668) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8676)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8638.x), abs(_8638.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8715 = clamp(_694_fa_weather.x, 0.0f, 1.0f);\n    float _8719 = clamp(_694_fa_weather.y, 0.0f, 1.0f);\n    float _8723 = clamp(_694_fa_weather.w, 0.0f, 1.0f);\n    if (((_8715 <= 0.0f) && (_8719 <= 0.0f)) && (_8723 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8738 = s.normal;\n    float _8742 = _8719 * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8738).y);\n    float _8745 = s.metallic;\n    float _8747 = 1.0f - clamp(_8745, 0.0f, 1.0f);\n    float _8751 = 1.0f - _8742;\n    float _8752 = _8715 * _8751;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8752) * _8747));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8752);\n    float _8775 = (0.300000011920928955078125f * _8752) * _8747;\n    if (_8775 > s.clearcoat)\n    {\n        s.clearcoat = _8775;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8788;\n    if (_8723 > 0.0f)\n    {\n        _8788 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8788 = 0.0f;\n    }\n    if (_8788 > 0.0f)\n    {\n        float2 param = fa_world_pos.xz * 0.4000000059604644775390625f;\n        float2 param_1 = (fa_world_pos.xz * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float _8834 = (smoothstep(0.0f, 0.07999999821186065673828125f, (_8723 * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param) * 0.64999997615814208984375f) + (fa_vnoise(param_1) * 0.3499999940395355224609375f))) * _8788) * _8751;\n        if (_8834 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8834.xxx);\n            float _8849 = clamp(_694_fa_weather2.x, 0.0f, 1.0f);\n            if (_8849 > 0.0f)\n            {\n                float2 param_2 = fa_world_pos.xz;\n                float param_3 = _8849;\n                float2 _8859 = fa_ripples(param_2, param_3);\n                n += (float3(_8859.x, 0.0f, _8859.y) * _8834);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8834));\n            s.metallic *= (1.0f - _8834);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8834);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8834);\n            s.clearcoat = max(s.clearcoat, _8834);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_694_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8742 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8751;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8742);\n    s.clearcoat *= _8751;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4891 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _4899 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _4902 = int(_4891);\n    int _4905 = int(_4899);\n    float _4915 = _4899 - float(_4905);\n    int _4970 = (_4902 * 9) + _4905;\n    int _4990 = ((_4902 + 1) * 9) + _4905;\n    return lerp(lerp(_4966[_4970], _4966[_4970 + 1], _4915), lerp(_4966[_4990], _4966[_4990 + 1], _4915), _4891 - float(_4902));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _10866 = false;\n    float _10867 = 1.0f;\n    float _10868 = 1.0f;\n    float _10869 = 1.0f;\n    float _10870 = 0.0f;\n    float _10871 = 0.0f;\n    float _10872 = 0.0f;\n    float _10873 = 0.0f;\n    float _10875 = 1.0f;\n    bool _10876 = false;\n    float3 _10877 = 0.0f.xxx;\n    float _10878 = 1.0f;\n    float _10879 = 1.0f;\n    float _10880 = 1.0f;\n    float _10881 = 0.0f;\n    float _10882 = 0.0f;\n    float3 _10883 = float3(1.0f, 0.0f, 0.0f);\n    float3 _10884 = float3(0.0f, 0.0f, 1.0f);\n    float _10885 = 1.0f;\n    float _10886 = 1.0f;\n    bool _10887 = false;\n    float _10888 = 0.0f;\n    float3 _10889 = float3(1.0f, 0.0f, 0.0f);\n    float _10890 = 0.0f;\n    float _10891 = 0.0f;\n    float3 _10892 = 1.0f.xxx;\n    float _10893 = 0.0f;\n    float _5050 = clamp(s.specular, 0.0f, 1.0f);\n    float _5054 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5059 = (_5050 != 1.0f) || (_5054 != 1.5f);\n    bool _5068;\n    if (!_5059)\n    {\n        _5068 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5068 = _5059;\n    }\n    if (_5068)\n    {\n        float _5076 = (_5054 - 1.0f) / (_5054 + 1.0f);\n        f0 = lerp(min((_5076 * _5076).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5050, s.albedo, metallic.xxx);\n        _10867 = lerp(_5050, 1.0f, metallic);\n        _10866 = true;\n    }\n    float _5103 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5103 > 0.0f)\n    {\n        float _5111 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _10870 = _5103;\n        _10871 = _5111;\n        float _5118 = _5111 * _5111;\n        _10872 = _5118;\n        _10873 = _5118 * _5118;\n        float _5130 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _10875 = _5130;\n        _10868 = 1.0f - (_5103 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5130, 0.0f, 1.0f), 5.0f))));\n        _10866 = true;\n    }\n    float3 _5149 = max(s.sheen_color, 0.0f.xxx);\n    float _5158 = max(_5149.x, max(_5149.y, _5149.z));\n    if (_5158 > 0.0f)\n    {\n        float _5166 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _10876 = true;\n        _10877 = _5149;\n        _10878 = _5166;\n        _10879 = _5166 * _5166;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5166;\n        float _5183 = fa_sheen_albedo(param, param_1);\n        _10881 = _5183;\n        _10880 = 1.0f - min(_5158 * _5183, 1.0f);\n        _10866 = true;\n    }\n    _10869 = _10868 * _10880;\n    float _5202 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5202 != 0.0f)\n    {\n        float3 _5217 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5217;\n        if (dot(_5217, _5217) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5229 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5229.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5229.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5229.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5233 = t;\n        float3 _5234 = normalize(_5233);\n        t = _5234;\n        float3 _5259 = normalize((_5234 * cos(s.anisotropy_rotation)) + ((cross(n, _5234) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _10883 = _5259;\n        _10884 = cross(n, _5259);\n        float _5269 = roughness * roughness;\n        float _5275 = lerp(_5269, 1.0f, _5202 * _5202);\n        bool _5277 = _5202 > 0.0f;\n        _10885 = _5277 ? _5275 : _5269;\n        _10886 = _5277 ? _5269 : _5275;\n        _10882 = _5202;\n        _10866 = true;\n    }\n    float _5294 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5294 > 0.0f)\n    {\n        float3 _5309 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5309;\n        if (dot(_5309, _5309) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5320 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5320.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5320.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5320.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5324 = t_1;\n        float3 _5325 = normalize(_5324);\n        t_1 = _5325;\n        float3 _5334 = cross(n, _5325) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _10889 = normalize((t_1 * s.hair_flow.x) + (_5334 * s.hair_flow.y));\n        }\n        else\n        {\n            _10889 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5334 * sin(s.anisotropy_rotation)));\n        }\n        _10887 = true;\n        _10888 = _5294;\n        _10890 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _10891 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _10892 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _10893 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5294;\n        _10866 = true;\n    }\n    FaLayers _10922 = { _10866, _10867, _10868, _10869, _10870, _10871, _10872, _10873, i.world_normal, _10875, _10876, _10877, _10878, _10879, _10880, _10881, _10882, _10883, _10884, _10885, _10886, _10887, _10888, _10889, _10890, _10891, _10892, _10893 };\n    return _10922;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4105_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4105_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_694_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4046 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4046;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_694_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4702 = (1.0f - _694_fa_rpa_tile.w) - _694_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4707 = _694_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4702 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4707)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _694_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4702;\n            }\n        }\n        else\n        {\n            amb = _694_fa_ambient.xyz * _4702;\n        }\n    }\n    bool _4758 = _694_fa_rpa_tile.w > 0.0f;\n    if (_4758)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _694_fa_rpa_tile.xy;\n            float param_4 = _694_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _694_fa_rpa_tile.w);\n        }\n    }\n    bool _4789 = _694_fa_rpb_tile.w > 0.0f;\n    if (_4789)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _694_fa_rpb_tile.xy;\n            float param_7 = _694_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _694_fa_rpb_tile.w);\n        }\n    }\n    if ((_4707 || _4758) || _4789)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4066 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4069 = _4066.x;\n    float _4071 = _4066.z;\n    float2 e = float2(_4069, _4071);\n    if (_4066.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4071)) * ((_4069 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4069)) * ((_4071 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8948 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8953 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8958 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8963 = fa_light_texel(param_3);\n    bool _8966 = _8963.z < 0.5f;\n    bool _8974;\n    if (!_8966)\n    {\n        _8974 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8974 = _8966;\n    }\n    if (_8974)\n    {\n        return 0.0f.xxx;\n    }\n    float _8981 = max(_8948.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8984 = _8953.xyz;\n    float3 _8988 = _8948.xyz;\n    float3 _8992 = (fa_world_pos - _8988) / _8981.xxx;\n    float3 _9001 = min(_8992 + 0.5f.xxx, (_8984 - 0.5f.xxx) - _8992);\n    float _9010 = min(_9001.x, min(_9001.y, _9001.z));\n    if (!(_9010 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9025 = _8984 - 1.0f.xxx;\n    float3 _9026 = clamp(_8992, 0.0f.xxx, _9025);\n    float3 _9034 = min(floor(_9026), max(_8984 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9038 = _9026 - _9034;\n    float3 _9049 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8981));\n    int _9054 = int(_8958.y + 0.5f);\n    float _9059 = 0.3257350027561187744140625f * n.y;\n    float _9063 = 0.3257350027561187744140625f * n.z;\n    float _9067 = 0.3257350027561187744140625f * n.x;\n    float _9074 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9081 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9090 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9097 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9110 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9117 = 8 + int(_8963.w);\n    float _9144;\n    float _9157;\n    float _9171;\n    for (int k = 0; k < _9117; k++)\n    {\n        float _9130 = float(k & 1);\n        float _9134 = float((k >> 1) & 1);\n        float _9138 = float((k >> 2) & 1);\n        if (_9130 > 0.5f)\n        {\n            _9144 = _9038.x;\n        }\n        else\n        {\n            _9144 = 1.0f - _9038.x;\n        }\n        if (_9134 > 0.5f)\n        {\n            _9157 = _9038.y;\n        }\n        else\n        {\n            _9157 = 1.0f - _9038.y;\n        }\n        if (_9138 > 0.5f)\n        {\n            _9171 = _9038.z;\n        }\n        else\n        {\n            _9171 = 1.0f - _9038.z;\n        }\n        float _9181 = (_9144 * _9157) * _9171;\n        if (!(_9181 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9194 = min(_9034 + float3(_9130, _9134, _9138), _9025);\n        int _9214 = int(((_8958.x + _9194.x) + (_8953.x * (_9194.y + (_8953.y * _9194.z)))) + 0.5f);\n        float2 _9229 = float2(float(_9214 % _9054) * 10.0f, 1024.0f + (float(_9214 / _9054) * 11.0f));\n        float2 param_4 = _9229 + float2(9.5f, 10.5f);\n        float4 _9237 = fa_gi_fetch(param_4);\n        bool _9240 = _9237.y < 0.5f;\n        bool _9249;\n        if (!_9240)\n        {\n            _9249 = _9237.x > _8963.y;\n        }\n        else\n        {\n            _9249 = _9240;\n        }\n        if (_9249)\n        {\n            continue;\n        }\n        float3 _9261 = _9049 - (_8988 + (_9194 * _8981));\n        float _9264 = length(_9261);\n        float3 _9270 = _9261 / max(_9264, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9280 = max(9.9999997473787516355514526367188e-05f, (dot(-_9270, n) + 1.0f) * 0.5f);\n        float w = _9181 * (_9280 * _9280);\n        float3 param_5 = _9270;\n        float2 param_6 = (_9229 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9299 = fa_gi_fetch(param_6);\n        float _9306 = _9264 / max(_8958.z, 9.9999997473787516355514526367188e-05f);\n        float _9309 = _9299.x;\n        if (_9306 > _9309)\n        {\n            float _9322 = max(_9299.y - (_9309 * _9309), 0.0f);\n            float _9327 = _9306 - _9309;\n            float _9336 = _9322 / max(_9322 + (_9327 * _9327), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9336 * _9336) * _9336);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9229 + float2(0.5f, 10.5f);\n        float2 param_8 = _9229 + float2(1.5f, 10.5f);\n        float2 param_9 = _9229 + float2(2.5f, 10.5f);\n        float2 param_10 = _9229 + float2(3.5f, 10.5f);\n        float2 param_11 = _9229 + float2(4.5f, 10.5f);\n        float2 param_12 = _9229 + float2(5.5f, 10.5f);\n        float2 param_13 = _9229 + float2(6.5f, 10.5f);\n        float2 param_14 = _9229 + float2(7.5f, 10.5f);\n        float2 param_15 = _9229 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9059)) + (fa_gi_fetch(param_9).xyz * _9063)) + (fa_gi_fetch(param_10).xyz * _9067)) + (fa_gi_fetch(param_11).xyz * _9074)) + (fa_gi_fetch(param_12).xyz * _9081)) + (fa_gi_fetch(param_13).xyz * _9090)) + (fa_gi_fetch(param_14).xyz * _9097)) + (fa_gi_fetch(param_15).xyz * _9110)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9010 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9460;\n    if (_694_fa_gi.z > 0.5f)\n    {\n        _9460 = _8963.x;\n    }\n    else\n    {\n        _9460 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8958.w * _9460);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    float3 _9484 = normalize(_694_fa_camera_pos.xyz - fa_world_pos);\n    int _9489 = int(_694_fa_gi.x + 0.5f);\n    int _9494 = int(_694_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9494) && (k < 8); k++)\n    {\n        int param = _9489 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9484;\n        float3 _9519 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9524 = param_3 * left;\n        acc += (_9519 * _9524);\n        left -= _9524;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_694_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9553 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9553;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_694_fa_gi_px.x > 0.5f)\n    {\n        float4 _9595 = float4(fa_world_pos, 1.0f);\n        float2 _9614 = float2(dot(_694_fa_ct_vpx, _9595), dot(_694_fa_ct_vpy, _9595)) / max(dot(_694_fa_ct_vpw, _9595), 9.9999997473787516355514526367188e-05f).xx;\n        float _9623;\n        if (_694_fa_ct_a.y > 0.5f)\n        {\n            _9623 = (_9614.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9623 = 0.5f - (_9614.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9614.x * 0.5f) + 0.5f, _9623) * _694_fa_ct_a.zw), int2(0, 0), int2(_694_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_694_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _694_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_694_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_694_fa_cl_info.x) + int(_694_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_694_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6865;\n    if (fa_lm.z > 0.5f)\n    {\n        _6865 = 0.0f;\n    }\n    else\n    {\n        _6865 = 1.0f - clamp(_694_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _6876 = _6865 < 1.0f;\n    bool _6882;\n    if (_6876)\n    {\n        int param = li;\n        _6882 = fa_light_baked(param);\n    }\n    else\n    {\n        _6882 = _6876;\n    }\n    return _6882 ? _6865 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _762_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _762_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _881 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _894 = (c - (ru * hx)) - p;\n        float3 _900 = ru * (2.0f * hx);\n        float _906 = max(dot(_900, _900), 9.9999999392252902907785028219223e-09f);\n        float _910 = dot(_894, _900);\n        float t = clamp((-_910) / _906, 0.0f, 1.0f);\n        if (_881)\n        {\n            float _925 = dot(r, _900);\n            float _931 = _906 - (_925 * _925);\n            if (abs(_931) > (9.9999997473787516355514526367188e-06f * _906))\n            {\n                t = clamp(((dot(r, _894) * _925) - _910) / _931, 0.0f, 1.0f);\n            }\n        }\n        return (p + _894) + (_900 * t);\n    }\n    float3 q = p;\n    float _963 = dot(r, axis);\n    bool _971;\n    if (_881)\n    {\n        _971 = abs(_963) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _971 = _881;\n    }\n    if (_971)\n    {\n        float _981 = dot(c - p, axis) / _963;\n        if (_981 > 0.0f)\n        {\n            q = p + (r * _981);\n        }\n    }\n    float3 _994 = q - c;\n    float2 xy = float2(dot(_994, ru), dot(_994, uu));\n    if (shape > 0.5f)\n    {\n        float _1009 = length(xy);\n        if (_1009 > hx)\n        {\n            xy *= (hx / _1009);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _643 = abs(d);\n    float _645 = _643.x;\n    float _647 = _643.y;\n    bool _648 = _645 >= _647;\n    bool _656;\n    if (_648)\n    {\n        _656 = _645 >= _643.z;\n    }\n    else\n    {\n        _656 = _648;\n    }\n    int _657;\n    if (_656)\n    {\n        _657 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _671;\n        if (_647 >= _643.z)\n        {\n            _671 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _671 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _657 = _671;\n    }\n    return _657;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _801 = dot(d, right);\n    float _805 = dot(d, up);\n    float _816;\n    if (((_801 * _801) + (_805 * _805)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _816 = atan2(_805, _801) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _816 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_816 - floor(_816)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1047 = fa_light_base(param);\n    bool _1051 = _694_fa_ambient.w > 4.5f;\n    int param_1 = _1047;\n    float4 _1055 = fa_light_texel(param_1);\n    int param_2 = _1047 + 1;\n    float4 _1060 = fa_light_texel(param_2);\n    float _1063 = _1060.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1075 = _1051 && (_1063 > 2.5f);\n    fa_light_is_area = _1075;\n    bool _1077 = _1063 < 0.5f;\n    float3 l;\n    if (_1077)\n    {\n        l = normalize(_1055.xyz);\n        if (_1051)\n        {\n            int param_3 = _1047 + 6;\n            float4 _1091 = fa_light_texel(param_3);\n            if (_1091.z > 0.5f)\n            {\n                int param_4 = _1047 + 4;\n                float4 _1101 = fa_light_texel(param_4);\n                int param_5 = _1047 + 5;\n                float4 _1106 = fa_light_texel(param_5);\n                float2 param_6 = _1091.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1101.xyz) * _1101.w, (-dot(world_pos, _1106.xyz)) * _1106.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1136 = _1055.xyz;\n        float3 _1138 = _1136 - world_pos;\n        float3 to_light = _1138;\n        float _1141 = length(_1138);\n        float reach = _1141;\n        bool front = true;\n        if (_1075)\n        {\n            int param_8 = _1047 + 7;\n            reach = max(_1141 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1047 + 4;\n            float4 _1165 = fa_light_texel(param_9);\n            int param_10 = _1047 + 5;\n            float4 _1170 = fa_light_texel(param_10);\n            int param_11 = _1047 + 6;\n            float4 _1175 = fa_light_texel(param_11);\n            float _1176 = _1175.w;\n            int param_12 = _1047 + 2;\n            float3 _1183 = normalize(fa_light_texel(param_12).xyz);\n            bool _1185 = _1176 > 1.5f;\n            bool _1193;\n            if (!_1185)\n            {\n                _1193 = dot(_1183, to_light) < 0.0f;\n            }\n            else\n            {\n                _1193 = _1185;\n            }\n            front = _1193;\n            float3 r = 0.0f.xxx;\n            float3 _1202 = _694_fa_camera_pos.xyz - world_pos;\n            bool _1206 = dot(n, n) > 0.5f;\n            bool _1214;\n            if (_1206)\n            {\n                _1214 = dot(_1202, _1202) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1214 = _1206;\n            }\n            if (_1214)\n            {\n                r = reflect(-normalize(_1202), normalize(n));\n            }\n            float3 param_13 = _1136;\n            float3 param_14 = _1183;\n            float3 param_15 = _1165.xyz;\n            float3 param_16 = _1170.xyz;\n            float param_17 = _1165.w;\n            float param_18 = _1170.w;\n            float param_19 = _1176;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1250 = length(to_light);\n        dist = _1250;\n        l = to_light / max(_1250, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1264 = reach / max(_1055.w, 0.001000000047497451305389404296875f);\n        float _1270 = clamp(1.0f - (_1264 * _1264), 0.0f, 1.0f);\n        float _1272;\n        if (front)\n        {\n            _1272 = _1270 * _1270;\n        }\n        else\n        {\n            _1272 = 0.0f;\n        }\n        atten = _1272;\n        bool _1283 = _1063 < 2.5f;\n        if ((_1063 > 1.5f) && _1283)\n        {\n            int param_22 = _1047 + 2;\n            float4 _1291 = fa_light_texel(param_22);\n            float _1301 = _1291.w;\n            int param_23 = _1047 + 3;\n            float4 _1306 = fa_light_texel(param_23);\n            float _1307 = _1306.x;\n            float cos_inner = _1307;\n            if (_1307 > 1.5f)\n            {\n                cos_inner = lerp(_1301, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1301, cos_inner, dot(-l, normalize(_1291.xyz)));\n        }\n        if (_1051 && (_1063 < 1.5f))\n        {\n            int param_24 = _1047 + 6;\n            float4 _1331 = fa_light_texel(param_24);\n            if (_1331.z > 0.5f)\n            {\n                float3 _1339 = -to_light;\n                int param_25 = _1047 + 4;\n                int param_26 = _1047 + 5;\n                float3 _1353 = fa_light_texel(param_25).xyz;\n                float3 _1357 = fa_light_texel(param_26).xyz;\n                float3 _1366 = float3(dot(_1339, _1353), dot(_1339, _1357), dot(_1339, cross(_1353, _1357)));\n                float3 param_27 = _1366;\n                int _1370 = fa_cube_face(param_27);\n                int param_28 = _1370;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1397 = float2(dot(_1366, cross(param_29, param_30)), dot(_1366, param_30)) / max(dot(_1366, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1401 = _1370 / 3;\n                float2 param_31 = _1331.xy + (float2(float(_1370 - (_1401 * 3)), float(_1401)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1397.x), 0.5f - (0.5f * _1397.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1047 + 7;\n            float4 _1431 = fa_light_texel(param_33);\n            if (_1431.z > 0.5f)\n            {\n                int param_34 = _1047 + 2;\n                int param_35 = _1047 + 4;\n                int param_36 = _1047 + 5;\n                float2 param_37 = _1431.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1051 && _1283)\n            {\n                int param_42 = _1047 + 6;\n                float4 _1478 = fa_light_texel(param_42);\n                int param_43 = _1047 + 7;\n                float4 _1483 = fa_light_texel(param_43);\n                bool _1486 = _1478.z > 0.5f;\n                bool _1493;\n                if (!_1486)\n                {\n                    _1493 = _1483.z > 0.5f;\n                }\n                else\n                {\n                    _1493 = _1486;\n                }\n                if (_1493)\n                {\n                    int param_44 = _1047 + 2;\n                    float4 _1500 = fa_light_texel(param_44);\n                    float3 _1504 = normalize(_1500.xyz);\n                    int param_45 = _1047 + 4;\n                    float4 _1509 = fa_light_texel(param_45);\n                    int param_46 = _1047 + 5;\n                    float4 _1514 = fa_light_texel(param_46);\n                    if (_1486)\n                    {\n                        float3 _1522 = -to_light;\n                        float _1529 = _1500.w;\n                        float _1545 = 0.5f / max(dot(_1522, _1504) * (sqrt(max(1.0f - (_1529 * _1529), 0.0f)) / max(_1529, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1478.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1522, _1509.xyz) * _1545), 0.5f - (dot(_1522, _1514.xyz) * _1545));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1483.z > 0.5f)\n                    {\n                        float2 param_49 = _1483.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1504;\n                        float3 param_52 = _1509.xyz;\n                        float3 param_53 = _1514.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10854 = _1060.xyz * atten;\n    if (_1051)\n    {\n        _10854 *= fa_light_tint;\n    }\n    int _1614;\n    if (_1077)\n    {\n        _1614 = 0;\n    }\n    else\n    {\n        _1614 = ((_1063 > 1.5f) && (_1063 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10865 = { l, _10854, atten, 1.0f, dist, _1614 };\n    return _10865;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2346;\n    if (i == 0)\n    {\n        _2346 = _2356_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2362;\n        if (i == 1)\n        {\n            _2362 = _2356_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2370;\n            if (i == 2)\n            {\n                _2370 = _2356_fa_shadow_split.z;\n            }\n            else\n            {\n                _2370 = _2356_fa_shadow_split.w;\n            }\n            _2362 = _2370;\n        }\n        _2346 = _2362;\n    }\n    return _2346;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2403 = fa_shadow_depth(param, param_1);\n    float _2407;\n    if (conv.x < 0.5f)\n    {\n        _2407 = _2403;\n    }\n    else\n    {\n        _2407 = (conv.y * conv.z) / (conv.z - (_2403 * (conv.z - conv.y)));\n    }\n    return _2407;\n}\n\nfloat fa_shadow_noise()\n{\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2453 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2459 = float2(cos(_2453), sin(_2453));\n    float2 dir = _2459;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2468;\n        if (k < 0.0f)\n        {\n            _2468 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2468 = k;\n        }\n        float _2487 = clamp((_2468 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2506 = sqrt((float(i) + 0.5f) * 0.0625f) * _2487;\n            float2 param_3 = uv + (dir * (_2356_fa_shadow_bias.zw * _2506));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2520 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2520 < (zr - (_2506 * plane)))\n            {\n                sum += _2520;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2548 = sum / cnt;\n        float _2558;\n        if (k < 0.0f)\n        {\n            _2558 = (-k) / max(_2548, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2558 = k;\n        }\n        radius = clamp(((max(zr - _2548, 0.0f) * unit) * _2558) / texel_m, 1.5f, 16.0f);\n        dir = _2459;\n    }\n    float lit = 0.0f;\n    int _2584 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2584; i_1++)\n    {\n        float _2603 = sqrt((float(i_1) + 0.5f) / float(_2584)) * radius;\n        float2 param_7 = uv + (dir * (_2356_fa_shadow_bias.zw * _2603));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2603 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2584);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2649 = max(_2356_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2654 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2660 = sqrt(1.0f - (_2654 * _2654));\n    float _2668 = min(_2660 / max(_2654, 0.20000000298023223876953125f), 4.0f);\n    float _2673;\n    if (_2356_fa_shadow_bias.y > 0.0f)\n    {\n        _2673 = _2356_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2673 = 1.5f * _2356_fa_shadow_info[ci].x;\n    }\n    float4 _2698 = mul(float4(world + (n * (_2673 * _2660)), 1.0f), _2356_fa_shadow_mat[ci]);\n    float _2705 = _2698.x;\n    bool _2708 = _2705 < _2356_fa_shadow_rect[ci].x;\n    bool _2717;\n    if (!_2708)\n    {\n        _2717 = _2705 > _2356_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2717 = _2708;\n    }\n    bool _2726;\n    if (!_2717)\n    {\n        _2726 = _2698.y < _2356_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2726 = _2717;\n    }\n    bool _2735;\n    if (!_2726)\n    {\n        _2735 = _2698.y > _2356_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2735 = _2726;\n    }\n    bool _2742;\n    if (!_2735)\n    {\n        _2742 = _2698.z > 1.0f;\n    }\n    else\n    {\n        _2742 = _2735;\n    }\n    if (_2742)\n    {\n        return -1.0f;\n    }\n    float _2750;\n    if (_2356_fa_shadow_bias.x > 0.0f)\n    {\n        _2750 = _2356_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2750 = 1.5f * _2356_fa_shadow_info[ci].x;\n    }\n    float2 param = _2698.xy;\n    float4 param_1 = _2356_fa_shadow_rect[ci];\n    float param_2 = _2698.z - ((_2750 * (1.0f + (0.5f * _2668))) / _2649);\n    float param_3 = _2356_fa_shadow_info[ci].x;\n    float param_4 = _2649;\n    float param_5 = _2649 * 0.25f;\n    float param_6 = ((_2356_fa_shadow_info[ci].x * min(_2668, 3.0f)) * 0.5f) / _2649;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2356_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2356_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_694_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3128 = int(_2356_fa_shadow_cfg.x + 0.5f);\n    if (_3128 < 1)\n    {\n        return 1.0f;\n    }\n    float _3143 = dot(world - _2356_fa_shadow_eye.xyz, _2356_fa_shadow_fwd.xyz);\n    int param = _3128 - 1;\n    if (_3143 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3155 = _3128 > 1;\n    bool _3162;\n    if (_3155)\n    {\n        _3162 = _3143 > _2356_fa_shadow_split.x;\n    }\n    else\n    {\n        _3162 = _3155;\n    }\n    if (_3162)\n    {\n        ci = 1;\n    }\n    bool _3166 = _3128 > 2;\n    bool _3173;\n    if (_3166)\n    {\n        _3173 = _3143 > _2356_fa_shadow_split.y;\n    }\n    else\n    {\n        _3173 = _3166;\n    }\n    if (_3173)\n    {\n        ci = 2;\n    }\n    bool _3177 = _3128 > 3;\n    bool _3184;\n    if (_3177)\n    {\n        _3184 = _3143 > _2356_fa_shadow_split.z;\n    }\n    else\n    {\n        _3184 = _3177;\n    }\n    if (_3184)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3195 = min(_3128, 4);\n    float _3236;\n    for (int c = ci; c < _3195; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3215 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3215;\n            break;\n        }\n        if (_3215 < 0.0f)\n        {\n            continue;\n        }\n        s = _3215;\n        ci = c;\n        if (_2356_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3236 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3236 = _2356_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3255 = _2356_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3236, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3143 - (fa_shadow_split_at(param_7) - _3255)) / _3255, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3287;\n        if ((ci + 1) < _3128)\n        {\n            _3287 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3287 = 1.0f;\n        }\n        s = lerp(s, _3287, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3395 = _694_fa_ct_b.y > 0.5f;\n    bool _3401;\n    if (_3395)\n    {\n        _3401 = _694_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3401 = _3395;\n    }\n    if (_3401)\n    {\n        float _3415 = dot(_694_fa_ct_fwd.xyz, fa_world_pos) + _694_fa_ct_fwd.w;\n        float4 _3423 = float4(fa_world_pos, 1.0f);\n        float _3429 = dot(_694_fa_ct_vpw, _3423);\n        if (_3429 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3448 = float2(dot(_694_fa_ct_vpx, _3423), dot(_694_fa_ct_vpy, _3423)) / _3429.xx;\n            float _3453 = (_3448.x * 0.5f) + 0.5f;\n            float _3457;\n            if (_694_fa_ct_a.y > 0.5f)\n            {\n                _3457 = (_3448.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3457 = 0.5f - (_3448.y * 0.5f);\n            }\n            bool _3473 = _3453 >= 0.0f;\n            bool _3479;\n            if (_3473)\n            {\n                _3479 = _3453 < 1.0f;\n            }\n            else\n            {\n                _3479 = _3473;\n            }\n            bool _3485;\n            if (_3479)\n            {\n                _3485 = _3457 >= 0.0f;\n            }\n            else\n            {\n                _3485 = _3479;\n            }\n            bool _3491;\n            if (_3485)\n            {\n                _3491 = _3457 < 1.0f;\n            }\n            else\n            {\n                _3491 = _3485;\n            }\n            if (_3491)\n            {\n                float4 _3516 = fa_screen_tex.Load(int3(clamp(int2(float2(_3453, _3457) * _694_fa_ct_a.zw), int2(0, 0), int2(_694_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3519 = _3516.w > 0.5f;\n                bool _3535;\n                if (_3519)\n                {\n                    _3535 = abs(_3415 - _3516.x) <= (((0.00200000009499490261077880859375f * _3415) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3535 = _3519;\n                }\n                if (_3535)\n                {\n                    rt_hit = true;\n                    rt_vis = _3516.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3542 = !rt_hit;\n    bool _3549;\n    if (!_3542)\n    {\n        _3549 = _694_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3549 = _3542;\n    }\n    if (_3549)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3565;\n        if (_694_fa_ct_b.z > 0.5f)\n        {\n            _3565 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3565 = rt_vis;\n        }\n        return _3565;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3588 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3591 = _3588.w > 0.5f;\n    bool _3601;\n    if (_3591)\n    {\n        _3601 = abs(d - _3588.x) <= tol;\n    }\n    else\n    {\n        _3601 = _3591;\n    }\n    if (_3601)\n    {\n        best = min(best, mod(floor(_3588.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2808 = _694_fa_pbr.z < 0.5f;\n    bool _2815;\n    if (!_2808)\n    {\n        _2815 = _2356_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2815 = _2808;\n    }\n    if (_2815)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2356_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2828 = fa_light_texel(param);\n    float _2829 = _2828.x;\n    if (_2829 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2838 = int(_2829 + 0.5f);\n    int param_1 = _2838;\n    float4 _2842 = fa_light_texel(param_1);\n    int param_2 = _2838 + 1;\n    float4 _2847 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2850 = _2842.y;\n    if (_2850 > 0.0f)\n    {\n        float _2867 = 1.0f - smoothstep(0.75f * _2850, _2850, length(world - _2356_fa_shadow_eye.xyz));\n        fade = _2867;\n        if (_2867 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2842.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2891 = (_2838 + 2) + (face * 6);\n    int param_4 = _2891;\n    int param_5 = _2891 + 1;\n    int param_6 = _2891 + 3;\n    float4 _2905 = fa_light_texel(param_6);\n    int param_7 = _2891 + 4;\n    float4 _2910 = fa_light_texel(param_7);\n    int param_8 = _2891 + 5;\n    float4 _2915 = fa_light_texel(param_8);\n    float _2927 = _2915.x * max(dot(_2905, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2932 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2955 = clamp(dot(n, _2905.xyz), -1.0f, 1.0f);\n    float _2974 = min(sqrt(1.0f - (_2955 * _2955)) / max(abs(dot(n, world - lpos)) / max(dot(_2905, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _2977 = _2847.y;\n    float _2979;\n    if (_2977 > 0.0f)\n    {\n        _2979 = _2977;\n    }\n    else\n    {\n        _2979 = 1.5f * _2927;\n    }\n    float4 _2999 = float4(world + (n * (_2979 * sqrt(1.0f - (_2932 * _2932)))), 1.0f);\n    float _3003 = dot(_2905, _2999);\n    float _3006 = _2915.y;\n    if (_3003 < _3006)\n    {\n        return 1.0f;\n    }\n    float2 _3021 = float2(dot(fa_light_texel(param_4), _2999), dot(fa_light_texel(param_5), _2999)) / _3003.xx;\n    float _3023 = _3021.x;\n    bool _3026 = _3023 < _2910.x;\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3023 > _2910.z;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    bool _3044;\n    if (!_3035)\n    {\n        _3044 = _3021.y < _2910.y;\n    }\n    else\n    {\n        _3044 = _3035;\n    }\n    bool _3053;\n    if (!_3044)\n    {\n        _3053 = _3021.y > _2910.w;\n    }\n    else\n    {\n        _3053 = _3044;\n    }\n    if (_3053)\n    {\n        return 1.0f;\n    }\n    float _3059 = _2847.x;\n    float _3061;\n    if (_3059 > 0.0f)\n    {\n        _3061 = _3059;\n    }\n    else\n    {\n        _3061 = 1.5f * _2927;\n    }\n    float2 param_9 = _3021;\n    float4 param_10 = _2910;\n    float param_11 = _3003 - (_3061 * (1.0f + (0.5f * _2974)));\n    float param_12 = _2927;\n    float param_13 = 1.0f;\n    float param_14 = _2915.z * 0.25f;\n    float param_15 = (_2927 * min(_2974, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3006, _2915.z);\n    int param_17 = int(_2842.z + 0.5f);\n    float param_18 = _2842.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3621 = _694_fa_ct_b.w > 0.5f;\n    bool _3627;\n    if (_3621)\n    {\n        _3627 = _694_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3627 = _3621;\n    }\n    bool _3633;\n    if (_3627)\n    {\n        _3633 = _2356_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3633 = _3627;\n    }\n    if (_3633)\n    {\n        int param = (int(_2356_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3645 = fa_light_texel(param);\n        float _3646 = _3645.z;\n        if (_3646 > 0.5f)\n        {\n            traced = true;\n            float _3659 = dot(_694_fa_ct_fwd.xyz, world) + _694_fa_ct_fwd.w;\n            float _3665 = ((0.00200000009499490261077880859375f * _3659) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3671 = float4(world, 1.0f);\n            float _3676 = dot(_694_fa_ct_vpw, _3671);\n            if (_3676 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3693 = float2(dot(_694_fa_ct_vpx, _3671), dot(_694_fa_ct_vpy, _3671)) / _3676.xx;\n                float _3698 = (_3693.x * 0.5f) + 0.5f;\n                float _3702;\n                if (_694_fa_ct_a.y > 0.5f)\n                {\n                    _3702 = (_3693.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3702 = 0.5f - (_3693.y * 0.5f);\n                }\n                bool _3718 = _3698 >= 0.0f;\n                bool _3724;\n                if (_3718)\n                {\n                    _3724 = _3698 < 1.0f;\n                }\n                else\n                {\n                    _3724 = _3718;\n                }\n                bool _3730;\n                if (_3724)\n                {\n                    _3730 = _3702 >= 0.0f;\n                }\n                else\n                {\n                    _3730 = _3724;\n                }\n                bool _3736;\n                if (_3730)\n                {\n                    _3736 = _3702 < 1.0f;\n                }\n                else\n                {\n                    _3736 = _3730;\n                }\n                if (_3736)\n                {\n                    int2 _3743 = int2(_694_fa_ct_a.zw);\n                    int2 _3754 = clamp(int2(float2(_3698, _3702) * _694_fa_ct_a.zw), int2(0, 0), _3743 - int2(1, 1));\n                    float _3758;\n                    if (_3646 < 1.5f)\n                    {\n                        _3758 = 1.0f;\n                    }\n                    else\n                    {\n                        _3758 = (_3646 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3773 = fa_screen_tex.Load(int3(_3754, 0));\n                    bool _3776 = _3773.w > 0.5f;\n                    bool _3786;\n                    if (_3776)\n                    {\n                        _3786 = abs(_3659 - _3773.x) <= _3665;\n                    }\n                    else\n                    {\n                        _3786 = _3776;\n                    }\n                    if (_3786)\n                    {\n                        best = mod(floor(_3773.z / _3758), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3754 + int2(-1, -1);\n                        int2 param_2 = _3743;\n                        float param_3 = _3659;\n                        float param_4 = _3665;\n                        float param_5 = _3758;\n                        float param_6 = best;\n                        float _3812 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3812;\n                        int2 param_7 = _3754 + int2(0, -1);\n                        int2 param_8 = _3743;\n                        float param_9 = _3659;\n                        float param_10 = _3665;\n                        float param_11 = _3758;\n                        float param_12 = _3812;\n                        float _3827 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3827;\n                        int2 param_13 = _3754 + int2(1, -1);\n                        int2 param_14 = _3743;\n                        float param_15 = _3659;\n                        float param_16 = _3665;\n                        float param_17 = _3758;\n                        float param_18 = _3827;\n                        float _3842 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3842;\n                        int2 param_19 = _3754 + int2(-1, 0);\n                        int2 param_20 = _3743;\n                        float param_21 = _3659;\n                        float param_22 = _3665;\n                        float param_23 = _3758;\n                        float param_24 = _3842;\n                        float _3857 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3857;\n                        int2 param_25 = _3754 + int2(1, 0);\n                        int2 param_26 = _3743;\n                        float param_27 = _3659;\n                        float param_28 = _3665;\n                        float param_29 = _3758;\n                        float param_30 = _3857;\n                        float _3872 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3872;\n                        int2 param_31 = _3754 + int2(-1, 1);\n                        int2 param_32 = _3743;\n                        float param_33 = _3659;\n                        float param_34 = _3665;\n                        float param_35 = _3758;\n                        float param_36 = _3872;\n                        float _3887 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3887;\n                        int2 param_37 = _3754 + int2(0, 1);\n                        int2 param_38 = _3743;\n                        float param_39 = _3659;\n                        float param_40 = _3665;\n                        float param_41 = _3758;\n                        float param_42 = _3887;\n                        float _3902 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3902;\n                        int2 param_43 = _3754 + int2(1, 1);\n                        int2 param_44 = _3743;\n                        float param_45 = _3659;\n                        float param_46 = _3665;\n                        float param_47 = _3758;\n                        float param_48 = _3902;\n                        float _3917 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3917;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _3920 = !traced;\n    bool _3927;\n    if (!_3920)\n    {\n        _3927 = _694_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3927 = _3920;\n    }\n    if (_3927)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6079 = _694_fa_ct_a.x < 0.5f;\n    bool _6086;\n    if (!_6079)\n    {\n        _6086 = _2356_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6086 = _6079;\n    }\n    if (_6086)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2356_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6099 = fa_light_texel(param);\n    float _6100 = _6099.y;\n    float len = _6100;\n    if (_6100 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6112 = length(world - _694_fa_camera_pos.xyz);\n    float _6121 = 1.0f - smoothstep(0.5f * _694_fa_ct_b.x, _694_fa_ct_b.x, _6112);\n    if (_6121 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6127 = len;\n    float _6130 = min(_6127, 0.89999997615814208984375f * dist);\n    len = _6130;\n    float _6135 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6112);\n    float _6140 = _6135 + (0.5f * _6130);\n    float3 _6146 = world + (gn * _6135);\n    float _6148 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6209;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6163 = (float(k) + _6148) * 0.083333335816860198974609375f;\n        float3 _6171 = _6146 + (l * (_6163 * len));\n        float4 _6177 = float4(_6171, 1.0f);\n        float _6182 = dot(_694_fa_ct_vpw, _6177);\n        if (_6182 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6200 = float2(dot(_694_fa_ct_vpx, _6177), dot(_694_fa_ct_vpy, _6177)) / _6182.xx;\n        float _6204 = _6200.x * 0.5f;\n        float _6205 = _6204 + 0.5f;\n        if (_694_fa_ct_a.y > 0.5f)\n        {\n            _6209 = (_6200.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6209 = 0.5f - (_6200.y * 0.5f);\n        }\n        bool _6225 = _6205 < 0.0f;\n        bool _6232;\n        if (!_6225)\n        {\n            _6232 = _6205 >= 1.0f;\n        }\n        else\n        {\n            _6232 = _6225;\n        }\n        bool _6239;\n        if (!_6232)\n        {\n            _6239 = _6209 < 0.0f;\n        }\n        else\n        {\n            _6239 = _6232;\n        }\n        bool _6246;\n        if (!_6239)\n        {\n            _6246 = _6209 >= 1.0f;\n        }\n        else\n        {\n            _6246 = _6239;\n        }\n        if (_6246)\n        {\n            break;\n        }\n        float4 _6270 = fa_screen_tex.Load(int3(clamp(int2(float2(_6205, _6209) * _694_fa_ct_a.zw), int2(0, 0), int2(_694_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6270.w < 0.5f)\n        {\n            continue;\n        }\n        float _6288 = (dot(_694_fa_ct_fwd.xyz, _6171) + _694_fa_ct_fwd.w) - _6270.x;\n        if ((_6288 > _6135) && (_6288 < _6140))\n        {\n            occ = max(occ, (1.0f - (_6163 * _6163)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6205, 0.5f - _6204), min(_6209, 1.0f - _6209))));\n        }\n    }\n    return 1.0f - (occ * _6121);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _6950 = fa_baked_keep(param);\n    if (_6950 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10935 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10935;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6976 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10937 = _6976.color;\n    float _10938 = _6976.attenuation;\n    float _10939 = _6976.shadow;\n    bool _6979 = _6976.type == 0;\n    if (_6979 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6976.direction;\n        float _6990 = fa_shadow_factor(param_5, param_6);\n        _10939 = _6990;\n        _10937 *= _6990;\n    }\n    else\n    {\n        bool _7001 = _6976.type != 0;\n        bool _7007;\n        if (_7001)\n        {\n            _7007 = _10938 > 0.0f;\n        }\n        else\n        {\n            _7007 = _7001;\n        }\n        if (_7007)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6976.direction;\n            float _7026 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10939 = _7026;\n            _10937 *= _7026;\n        }\n    }\n    bool _7036 = _694_fa_ct_a.x > 0.5f;\n    bool _7042;\n    if (_7036)\n    {\n        _7042 = _10938 > 0.0f;\n    }\n    else\n    {\n        _7042 = _7036;\n    }\n    if (_7042)\n    {\n        float _7049;\n        if (_6979)\n        {\n            _7049 = 1000000000.0f;\n        }\n        else\n        {\n            _7049 = _6976._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6976.direction;\n        float param_18 = _7049;\n        float _7067 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10939 *= _7067;\n        _10937 *= _7067;\n    }\n    float _7080 = _10938;\n    float _7081 = _7080 * _6950;\n    _10938 = _7081;\n    float3 _7085 = _10937;\n    float3 _7086 = _7085 * _6950;\n    _10937 = _7086;\n    LightSample _10954 = { _6976.direction, _7086, _7081, _10939, _6976._distance, _6976.type };\n    return _10954;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7120 = v - (n * dot(v, n));\n    float3 t = _7120;\n    float _7124 = dot(_7120, _7120);\n    float l2 = _7124;\n    if (_7124 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7134;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7134 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7134 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7134;\n        l2 = dot(_7134, _7134);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7521;\n    if ((j == 0) || (j == 7))\n    {\n        _7521 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7531;\n        if ((j == 3) || (j == 4))\n        {\n            _7531 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7531 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7521 = _7531;\n    }\n    float _7552;\n    if ((j == 1) || (j == 2))\n    {\n        _7552 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7561;\n        if ((j == 5) || (j == 6))\n        {\n            _7561 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7561 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7552 = _7561;\n    }\n    return (pc + (ex * _7521)) + (ey * _7552);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7169 = dot(a, a);\n    float _7173 = dot(b, b);\n    if ((_7169 < 1.0000000195414813782625560981111e-24f) || (_7173 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7187 = a * rsqrt(_7169);\n    float3 _7192 = b * rsqrt(_7173);\n    float _7196 = dot(_7187, _7192);\n    float _7199 = abs(_7196);\n    float g = (((((((((((0.0416471660137176513671875f * _7199) - 0.1924748718738555908203125f) * _7199) + 0.4179156124591827392578125f) * _7199) - 0.616057217121124267578125f) * _7199) + 0.777722418308258056640625f) * _7199) - 0.999542415142059326171875f) * _7199) + 1.570791721343994140625f;\n    if (_7196 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7196 * _7196), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7187, _7192) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7256 = a.z > 0.0f;\n    bool _7260 = b.z > 0.0f;\n    if (_7256 && _7260)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7256 != _7260)\n        {\n            float3 _7295 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7295.z = 0.0f;\n            if (_7256)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7295;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7295;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7295;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7295;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7344 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7370 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7396 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7422 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7344;\n    float3 param_1 = _7370;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7370;\n    float3 param_7 = _7396;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7396;\n    float3 param_13 = _7422;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7422;\n    float3 param_19 = _7344;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7590 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7608;\n    for (int k = 0; k < (2 * _7590); k++)\n    {\n        bool _7605 = k >= _7590;\n        if (_7605)\n        {\n            _7608 = k - _7590;\n        }\n        else\n        {\n            _7608 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7590 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7654 = 2 * _7608;\n            int param_4 = _7654 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7654 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7654 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7691 = _7605.xxxx;\n        float4 param_16 = float4(_7691.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7691.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7691.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7691.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7702 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7605)\n        {\n            float2 _11207 = sum;\n            _11207.y = _11207.y + _7702;\n            sum = _11207;\n        }\n        else\n        {\n            float2 _11210 = sum;\n            _11210.x = _11210.x + _7702;\n            sum = _11210;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7726 = fa_light_base(param);\n    int param_1 = _7726;\n    int param_2 = _7726 + 1;\n    int param_3 = _7726 + 2;\n    int param_4 = _7726 + 4;\n    float4 _7748 = fa_light_texel(param_4);\n    int param_5 = _7726 + 5;\n    float4 _7753 = fa_light_texel(param_5);\n    int param_6 = _7726 + 6;\n    float4 _7758 = fa_light_texel(param_6);\n    float _7759 = _7758.w;\n    float3 _7764 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7766 = _7759 < 1.5f;\n    bool _7773;\n    if (_7766)\n    {\n        _7773 = dot(normalize(fa_light_texel(param_3).xyz), _7764) >= 0.0f;\n    }\n    else\n    {\n        _7773 = _7766;\n    }\n    if (_7773)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7782 = (_7759 > 0.5f) && _7766;\n    float _7786 = _7782 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7789 = _7748.xyz;\n    float _7791 = _7748.w;\n    float3 _7797 = _7753.xyz;\n    float _7799 = _7753.w;\n    float3 up = _7797 * (_7799 * _7786);\n    float _7805;\n    if (_7782)\n    {\n        _7805 = (3.1415927410125732421875f * _7791) * _7791;\n    }\n    else\n    {\n        _7805 = (4.0f * _7791) * _7799;\n    }\n    if (_7759 > 1.5f)\n    {\n        float3 _7831 = cross(_7789, -_7764);\n        float3 perp = _7831;\n        float _7835 = dot(_7831, _7831);\n        float3 _7838;\n        if (_7835 > 1.0000000133514319600180897396058e-10f)\n        {\n            _7838 = perp * rsqrt(_7835);\n        }\n        else\n        {\n            _7838 = _7797;\n        }\n        perp = _7838;\n        up = _7838 * _7799;\n    }\n    float _7859 = max(_7805, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7869 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7869;\n    float3 param_10 = n;\n    float3 param_11 = _7764;\n    float3 param_12 = _7869;\n    float3 param_13 = n;\n    float3 param_14 = _7789 * (_7791 * _7786);\n    float3 param_15 = _7869;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7900 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _7900;\n    float2 param_21 = _7900 + float2(64.0f, 0.0f);\n    float4 _7910 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7759;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7922 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7922.x) + (((f0 * _7910.x) + ((f90.xxx - f0) * _7910.y)) * _7922.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7764, _7764)) + _7859) / _7859) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5690 = 1.0f / alpha;\n    return ((2.0f + _5690) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5690)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5725 = max(dot(L.nc, l), 0.0f);\n    float _5731 = max(dot(L.nc, h), 0.0f);\n    float _5740 = ((_5731 * _5731) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5740) * _5740)) * (0.5f / max(lerp((2.0f * _5725) * L.coat_ndv, _5725 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5725)) * _5725;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _7959;\n    if (L.sheen_on)\n    {\n        _7959 = L.sheen_scale;\n    }\n    else\n    {\n        _7959 = 1.0f;\n    }\n    float3 result = base * (L.keep * _7959);\n    float3 _7972 = normalize(l + v);\n    int param = li;\n    float3 _7983 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7992 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7972), 0.0f);\n        float param_3 = _7992;\n        float param_4 = ndv;\n        result += ((L.sheen * _7983) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _7992)) * _7992) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7972;\n        float param_8 = max(dot(v, _7972), 0.0f);\n        result += (_7983 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5593 = tdh / at;\n    float _5597 = bdh / ab;\n    float _5609 = ((_5593 * _5593) + (_5597 * _5597)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5609) * _5609);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5793 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5797 = max(_5793 * 0.25f, 1.0f);\n    float _5819 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5823 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5819) * pow(sqrt(max(1.0f - (_5819 * _5819), 0.0f)), _5793)) * (_5793 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5823) * pow(sqrt(max(1.0f - (_5823 * _5823), 0.0f)), _5797)) * (_5797 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5870 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5883 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5949 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _5949) * _5949);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5883 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5870);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5883;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5883 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5870, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5870));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4855 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4858 = _4855.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4858 * _4858, exp2((-9.27999973297119140625f) * ndv)) * _4858) + _4855.y)) + _4855.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4286 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4293 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4300 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4306 = dot(bx.xyz, d);\n    float _4310 = dot(by.xyz, d);\n    float _4314 = dot(bz.xyz, d);\n    float _4320;\n    if (_4306 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4320 = (1.0f - _4286) / _4306;\n    }\n    else\n    {\n        float _4334;\n        if (_4306 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4334 = ((-1.0f) - _4286) / _4306;\n        }\n        else\n        {\n            _4334 = 1000000015047466219876688855040.0f;\n        }\n        _4320 = _4334;\n    }\n    float tx = _4320;\n    float _4351;\n    if (_4310 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4351 = (1.0f - _4293) / _4310;\n    }\n    else\n    {\n        float _4364;\n        if (_4310 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4364 = ((-1.0f) - _4293) / _4310;\n        }\n        else\n        {\n            _4364 = 1000000015047466219876688855040.0f;\n        }\n        _4351 = _4364;\n    }\n    float ty = _4351;\n    float _4380;\n    if (_4314 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4380 = (1.0f - _4300) / _4314;\n    }\n    else\n    {\n        float _4393;\n        if (_4314 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4393 = ((-1.0f) - _4300) / _4314;\n        }\n        else\n        {\n            _4393 = 1000000015047466219876688855040.0f;\n        }\n        _4380 = _4393;\n    }\n    float _4405 = tx;\n    float _4408 = (_4405 > 0.0f) ? _4405 : 1000000015047466219876688855040.0f;\n    tx = _4408;\n    float _4409 = ty;\n    float _4412 = (_4409 > 0.0f) ? _4409 : 1000000015047466219876688855040.0f;\n    ty = _4412;\n    float _4422 = min(_4408, min(_4412, (_4380 > 0.0f) ? _4380 : 1000000015047466219876688855040.0f));\n    if (_4422 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4438 = (fa_world_pos + (d * _4422)) - posw.xyz;\n    float3 _4443;\n    if (dot(_4438, _4438) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4443 = normalize(_4438);\n    }\n    else\n    {\n        _4443 = d;\n    }\n    return _4443;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4118;\n    if (lv == 0)\n    {\n        _4118 = 0.0f;\n    }\n    else\n    {\n        _4118 = res + 2.0f;\n    }\n    float _4128;\n    if (lv == 0)\n    {\n        _4128 = 0.0f;\n    }\n    else\n    {\n        _4128 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4118, _4128)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4174;\n    if (res > 64.5f)\n    {\n        _4174 = 5.0f;\n    }\n    else\n    {\n        _4174 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4189 = clamp(rough, 0.0f, 1.0f) * (_4174 - 1.0f);\n    int _4196 = int(min(floor(_4189), _4174 - 2.0f));\n    float _4201 = _4189 - float(_4196);\n    float3 param = d;\n    float2 _4205 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4196;\n    float2 param_4 = _4205;\n    float3 _4215 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4201 < 0.00200000009499490261077880859375f)\n    {\n        return _4215;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4196 + 1;\n    float2 param_8 = _4205;\n    return lerp(_4215, fa_probe_level(param_5, param_6, param_7, param_8), _4201.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4469 = (1.0f - _694_fa_rpa_tile.w) - _694_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4473 = _4469 > 0.0005000000237487256526947021484375f;\n    bool _4480;\n    if (_4473)\n    {\n        _4480 = _694_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4480 = _4473;\n    }\n    if (_4480)\n    {\n        float _4486 = rough * rough;\n        float _4517 = 0.60000002384185791015625f * _4486;\n        outc = lerp(lerp(_694_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_694_fa_env_horizon.xyz, _694_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4486)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4517, 0.0500000007450580596923828125f + _4517, d.y).xxx), ((_694_fa_env_sky.xyz + _694_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4486 * 0.60000002384185791015625f).xxx) * _4469;\n    }\n    float4 _4581;\n    float4 _4602;\n    float4 _4616;\n    float4 _4630;\n    float4 _4644;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _694_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4469;\n        bool _4571;\n        if (_4473)\n        {\n            _4571 = _694_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4571 = _4473;\n        }\n        bool run = _4571;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4581 = _694_fa_rpa_tile;\n            }\n            else\n            {\n                _4581 = _694_fa_rpb_tile;\n            }\n            origin = _4581.xy;\n            res = _4581.z;\n            wgt = _4581.w;\n            run = _4581.w > 0.0f;\n            if (t == 1)\n            {\n                _4602 = _694_fa_rpa_pos;\n            }\n            else\n            {\n                _4602 = _694_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4616 = _694_fa_rpa_bx;\n            }\n            else\n            {\n                _4616 = _694_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4630 = _694_fa_rpa_by;\n            }\n            else\n            {\n                _4630 = _694_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4644 = _694_fa_rpa_bz;\n            }\n            else\n            {\n                _4644 = _694_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4602;\n                float4 param_2 = _4616;\n                float4 param_3 = _4630;\n                float4 param_4 = _4644;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5413 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5413, _5413) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5413), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5441;\n            if (L.aniso >= 0.0f)\n            {\n                _5441 = L.b;\n            }\n            else\n            {\n                _5441 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5441, v), _5441), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5472 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5472.x) + (L.f90.xxx * _5472.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5542 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5542.x) + _5542.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_694_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_694_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6392 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6396 = fa_xm_origin(param_1);\n    float2 _6402 = (uv * _6392) - 0.5f.xx;\n    float2 _6405 = frac(_6402);\n    float2 _6408 = floor(_6402);\n    float2 param_2 = _6392;\n    float2 param_3 = _6396;\n    float2 param_4 = _6408;\n    float2 param_5 = _6392;\n    float2 param_6 = _6396;\n    float2 param_7 = _6408 + float2(1.0f, 0.0f);\n    float2 param_8 = _6392;\n    float2 param_9 = _6396;\n    float2 param_10 = _6408 + float2(0.0f, 1.0f);\n    float2 param_11 = _6392;\n    float2 param_12 = _6396;\n    float2 param_13 = _6408 + 1.0f.xx;\n    float3 _6450 = _6405.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6450), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6450), _6405.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6469 = max(_694_fa_tr_b.w - 1.0f, 0.0f);\n    float _6473 = clamp(lod, 0.0f, _6469);\n    int _6477 = int(floor(_6473));\n    int param = _6477;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6487 = float(_6477);\n    float _6488 = _6473 - _6487;\n    bool _6490 = _6488 > 0.001000000047497451305389404296875f;\n    bool _6497;\n    if (_6490)\n    {\n        _6497 = _6487 < _6469;\n    }\n    else\n    {\n        _6497 = _6490;\n    }\n    if (_6497)\n    {\n        int param_2 = _6477 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6488.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6523 = fa_env_brdf(param, param_1);\n    float3 _6547 = ((1.0f.xxx - clamp((f0 * _6523.x) + (f90.xxx * _6523.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6547;\n    float _6553 = max(s.thickness, 0.0f);\n    bool _6558 = _6553 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6558)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6553);\n    }\n    bool _6583 = _694_fa_tr_a.w > 1.5f;\n    bool _6589;\n    if (_6583)\n    {\n        _6589 = _694_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6589 = _6583;\n    }\n    bool _6596;\n    if (!_6589)\n    {\n        _6596 = _694_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6596 = _6589;\n    }\n    if (_6596)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6611 = float4(fa_world_pos, 1.0f);\n    float _6616 = dot(_694_fa_ct_vpw, _6611);\n    float2 uv0 = 0.5f.xx;\n    if (_6616 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6634 = float2(dot(_694_fa_ct_vpx, _6611), dot(_694_fa_ct_vpy, _6611)) / _6616.xx;\n        float _6642;\n        if (_694_fa_ct_a.y > 0.5f)\n        {\n            _6642 = (_6634.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6642 = 0.5f - (_6634.y * 0.5f);\n        }\n        uv0 = float2((_6634.x * 0.5f) + 0.5f, _6642);\n    }\n    if (_694_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6663 = fa_xm_size(param_2);\n        float2 _6671 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6663);\n        if (fa_screen_tex.Load(int3(int2(_6671), 0)).w > 0.5f)\n        {\n            int _6691 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6714 = abs(dx) > _6691;\n                    bool _6722;\n                    if (!_6714)\n                    {\n                        _6722 = abs(dy) > _6691;\n                    }\n                    else\n                    {\n                        _6722 = _6714;\n                    }\n                    if (_6722)\n                    {\n                        continue;\n                    }\n                    float4 _6743 = fa_screen_tex.Load(int3(int2(clamp(_6671 + float2(float(dx), float(dy)), 0.0f.xx, _6663 - 1.0f.xx)), 0));\n                    if (_6743.w > 0.5f)\n                    {\n                        acc += _6743.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6547 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6558)\n    {\n        float4 _6791 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6553), 1.0f);\n        float _6796 = dot(_694_fa_ct_vpw, _6791);\n        uv = 0.5f.xx;\n        if (_6796 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6813 = float2(dot(_694_fa_ct_vpx, _6791), dot(_694_fa_ct_vpy, _6791)) / _6796.xx;\n            float _6821;\n            if (_694_fa_ct_a.y > 0.5f)\n            {\n                _6821 = (_6813.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6821 = 0.5f - (_6813.y * 0.5f);\n            }\n            uv = float2((_6813.x * 0.5f) + 0.5f, _6821);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_694_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2356_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3315 = int(_2356_fa_shadow_cfg.x + 0.5f);\n    float _3325 = dot(world - _2356_fa_shadow_eye.xyz, _2356_fa_shadow_fwd.xyz);\n    float3 tint_1 = 0.3499999940395355224609375f.xxx;\n    bool _3330 = _3315 > 0;\n    bool _3339;\n    if (_3330)\n    {\n        int param = _3315 - 1;\n        _3339 = _3325 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3339 = _3330;\n    }\n    if (_3339)\n    {\n        tint_1 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3345 = _3315 > 1;\n        bool _3352;\n        if (_3345)\n        {\n            _3352 = _3325 > _2356_fa_shadow_split.x;\n        }\n        else\n        {\n            _3352 = _3345;\n        }\n        if (_3352)\n        {\n            tint_1 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3358 = _3315 > 2;\n        bool _3365;\n        if (_3358)\n        {\n            _3365 = _3325 > _2356_fa_shadow_split.y;\n        }\n        else\n        {\n            _3365 = _3358;\n        }\n        if (_3365)\n        {\n            tint_1 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3371 = _3315 > 3;\n        bool _3378;\n        if (_3371)\n        {\n            _3378 = _3325 > _2356_fa_shadow_split.z;\n        }\n        else\n        {\n            _3378 = _3371;\n        }\n        if (_3378)\n        {\n            tint_1 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint_1, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8144 = int2(frag) & int2(3, 3);\n    int _8147 = _8144.x;\n    int _8150 = _8144.y;\n    int _8151 = _8150 & 1;\n    int _8164 = _8150 >> 1;\n    return (float((4 * ((2 * ((_8147 & 1) ^ _8151)) + _8151)) + ((2 * ((_8147 >> 1) ^ _8164)) + _8164)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8187 = _694_fa_retro.z > 0.5f;\n    if (_8187)\n    {\n        float3 param = c;\n        float3 _8192 = fa_linear_to_srgb(param);\n        c = _8192;\n    }\n    float _8197 = exp2(_694_fa_retro.x) - 1.0f;\n    float _8202;\n    if (_694_fa_retro.y > 0.5f)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8202 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8202 = 0.5f;\n    }\n    c = floor((c * _8197) + _8202.xxx) / _8197.xxx;\n    if (_8187)\n    {\n        float3 param_2 = c;\n        float3 _8228 = fa_srgb_to_linear(param_2);\n        c = _8228;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_inst_load();\n    float3 _10458 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10458 = -_10458;\n    }\n    float2 param = fa_uv;\n    float2 _9728 = fa_retro_uv(param);\n    float3 _9738 = normalize(_694_fa_camera_pos.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10471 = { fa_world_pos, _10458, fa_world_tangent, _9728, fa_vertex_color, _9738, gl_FrontFacing };\n    SurfaceInput param_2 = _10471;\n    Surface _9746 = fa_standard_surface(param_2);\n    float3 _10489 = _9746.albedo;\n    float _10490 = _9746.alpha;\n    float3 _10491 = _9746.normal;\n    float _10492 = _9746.metallic;\n    float _10493 = _9746.roughness;\n    float _10494 = _9746.occlusion;\n    float3 _10495 = _9746.emission;\n    float _10496 = _9746.clearcoat;\n    float _10497 = _9746.clearcoat_roughness;\n    float3 _10498 = _9746.sheen_color;\n    float _10499 = _9746.sheen_roughness;\n    float _10500 = _9746.anisotropy;\n    float _10501 = _9746.anisotropy_rotation;\n    float _10502 = _9746.specular;\n    float _10503 = _9746.ior;\n    float3 _10504 = _9746.specular_color;\n    float _10505 = _9746.transmission;\n    float _10506 = _9746.thickness;\n    float3 _10507 = _9746.attenuation_color;\n    float _10508 = _9746.attenuation_distance;\n    float _10509 = _9746.hair;\n    float _10510 = _9746.hair_shift;\n    float _10511 = _9746.hair_secondary_shift;\n    float3 _10512 = _9746.hair_secondary_color;\n    float _10513 = _9746.hair_wrap;\n    float2 _10514 = _9746.hair_flow;\n    SurfaceInput _10479 = { fa_world_pos, _10458, fa_world_tangent, _9728, fa_vertex_color, _9738, gl_FrontFacing };\n    SurfaceInput param_3 = _10479;\n    Surface param_4 = _9746;\n    surface(param_3, param_4);\n    _10489 = param_4.albedo;\n    _10490 = param_4.alpha;\n    _10491 = param_4.normal;\n    _10492 = param_4.metallic;\n    _10493 = param_4.roughness;\n    _10494 = param_4.occlusion;\n    _10495 = param_4.emission;\n    _10496 = param_4.clearcoat;\n    _10497 = param_4.clearcoat_roughness;\n    _10498 = param_4.sheen_color;\n    _10499 = param_4.sheen_roughness;\n    _10500 = param_4.anisotropy;\n    _10501 = param_4.anisotropy_rotation;\n    _10502 = param_4.specular;\n    _10503 = param_4.ior;\n    _10504 = param_4.specular_color;\n    _10505 = param_4.transmission;\n    _10506 = param_4.thickness;\n    _10507 = param_4.attenuation_color;\n    _10508 = param_4.attenuation_distance;\n    _10509 = param_4.hair;\n    _10510 = param_4.hair_shift;\n    _10511 = param_4.hair_secondary_shift;\n    _10512 = param_4.hair_secondary_color;\n    _10513 = param_4.hair_wrap;\n    _10514 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10458;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10489 = param_7;\n    _10491 = param_8;\n    if (_694_fa_emissive.w < 0.5f)\n    {\n        Surface _10620 = { _10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499, _10500, _10501, _10502, _10503, _10504, _10505, _10506, _10507, _10508, _10509, _10510, _10511, _10512, _10513, _10514 };\n        Surface param_9 = _10620;\n        float3 param_10 = _10458;\n        fa_apply_weather(param_9, param_10);\n        _10489 = param_9.albedo;\n        _10490 = param_9.alpha;\n        _10491 = param_9.normal;\n        _10492 = param_9.metallic;\n        _10493 = param_9.roughness;\n        _10494 = param_9.occlusion;\n        _10495 = param_9.emission;\n        _10496 = param_9.clearcoat;\n        _10497 = param_9.clearcoat_roughness;\n        _10498 = param_9.sheen_color;\n        _10499 = param_9.sheen_roughness;\n        _10500 = param_9.anisotropy;\n        _10501 = param_9.anisotropy_rotation;\n        _10502 = param_9.specular;\n        _10503 = param_9.ior;\n        _10504 = param_9.specular_color;\n        _10505 = param_9.transmission;\n        _10506 = param_9.thickness;\n        _10507 = param_9.attenuation_color;\n        _10508 = param_9.attenuation_distance;\n        _10509 = param_9.hair;\n        _10510 = param_9.hair_shift;\n        _10511 = param_9.hair_secondary_shift;\n        _10512 = param_9.hair_secondary_color;\n        _10513 = param_9.hair_wrap;\n        _10514 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_694_fa_emissive.w > 0.5f)\n    {\n        result = _10489;\n    }\n    else\n    {\n        float3 _9798 = normalize(_10491);\n        float _9805 = clamp(_10492, 0.0f, 1.0f);\n        float _9809 = clamp(_10493, 0.0500000007450580596923828125f, 1.0f);\n        float _9813 = _9809 * _9809;\n        float _9817 = _9813 * _9813;\n        float _9822 = max(dot(_9798, _9738), 9.9999997473787516355514526367188e-05f);\n        float _9828 = 1.0f - _9805;\n        float _9829 = clamp(_10505, 0.0f, 1.0f) * _9828;\n        float3 _9838 = (_10489 * _9828) * (1.0f - _9829);\n        float3 _9845 = lerp(0.039999999105930328369140625f.xxx, _10489, _9805.xxx);\n        float3 f0 = _9845;\n        SurfaceInput _10487 = { fa_world_pos, _10458, fa_world_tangent, _9728, fa_vertex_color, _9738, gl_FrontFacing };\n        SurfaceInput param_11 = _10487;\n        Surface _10673 = { _10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499, _10500, _10501, _10502, _10503, _10504, _10505, _10506, _10507, _10508, _10509, _10510, _10511, _10512, _10513, _10514 };\n        Surface param_12 = _10673;\n        float3 param_13 = _9798;\n        float3 param_14 = _9738;\n        float param_15 = _9805;\n        float param_16 = _9809;\n        float3 param_17 = _9845;\n        FaLayers _9861 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _9798;\n        float3 lit = (fa_indirect_diffuse(param_18) * _9838) * _10494;\n        if (_9861.on)\n        {\n            lit *= _9861.base_scale;\n        }\n        int _9883 = fa_cl_ndir + fa_cl_local;\n        float _9948;\n        for (int ln = 0; ln < _9883; ln++)\n        {\n            int param_19 = ln;\n            int _9896 = fa_cl_light(param_19);\n            int param_20 = _9896;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _9896;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _10458;\n            LightSample _9912 = fa_light_shadowed(param_21, param_22, param_23);\n            float _9920 = max(dot(_9798, _9912.direction), 0.0f);\n            float _9926 = _9912.attenuation * _9912.shadow;\n            float3 _9931 = normalize(_9912.direction + _9738);\n            float _9936 = max(dot(_9798, _9931), 0.0f);\n            float _9941 = max(dot(_9738, _9931), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_9861.on)\n                {\n                    _9948 = _9861.f90;\n                }\n                else\n                {\n                    _9948 = 1.0f;\n                }\n                int param_24 = _9896;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _9798;\n                float3 param_27 = _9738;\n                float3 param_28 = _9838;\n                float3 param_29 = f0;\n                float param_30 = _9948;\n                float param_31 = _9809;\n                float param_32 = _9822;\n                float param_33 = _9926;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_9861.on)\n                {\n                    FaLayers param_34 = _9861;\n                    float3 param_35 = area;\n                    int param_36 = _9896;\n                    float3 param_37 = _9798;\n                    float3 param_38 = _9738;\n                    float3 param_39 = _9912.direction;\n                    float param_40 = _9822;\n                    float param_41 = _9926;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9861.on)\n                {\n                    FaLayers param_42 = _9861;\n                    float3 param_43 = _9838;\n                    float3 param_44 = f0;\n                    float3 param_45 = _9798;\n                    float3 param_46 = _9738;\n                    float3 param_47 = _9912.direction;\n                    float3 param_48 = _9931;\n                    float param_49 = _9920;\n                    float param_50 = _9822;\n                    float param_51 = _9936;\n                    float param_52 = _9941;\n                    float param_53 = _9813;\n                    float param_54 = _9817;\n                    int param_55 = _9896;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _9926));\n                }\n                else\n                {\n                    float _10050 = ((_9936 * _9936) * (_9817 - 1.0f)) + 1.0f;\n                    int param_56 = _9896;\n                    lit += (((_9838 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _9941, 5.0f))) * (((_9817 / ((3.1415927410125732421875f * _10050) * _10050)) * (0.5f / max(lerp((2.0f * _9920) * _9822, _9920 + _9822, _9813), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _9920))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_9920 * _9926));\n                }\n            }\n        }\n        FaLayers param_57 = _9861;\n        float3 param_58 = _9798;\n        float3 param_59 = _9738;\n        float3 param_60 = f0;\n        float param_61 = _9809;\n        float param_62 = _10494;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_9829 > 0.0f)\n        {\n            float _10129;\n            if (_9861.on)\n            {\n                _10129 = _9861.f90;\n            }\n            else\n            {\n                _10129 = 1.0f;\n            }\n            float _10137;\n            if (_9861.on)\n            {\n                _10137 = _9861.base_scale;\n            }\n            else\n            {\n                _10137 = 1.0f;\n            }\n            Surface _10700 = { _10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499, _10500, _10501, _10502, _10503, _10504, _10505, _10506, _10507, _10508, _10509, _10510, _10511, _10512, _10513, _10514 };\n            Surface param_63 = _10700;\n            float3 param_64 = _9798;\n            float3 param_65 = _9738;\n            float param_66 = _9809;\n            float3 param_67 = f0;\n            float param_68 = _10129;\n            float param_69 = _10137;\n            float param_70 = _9829;\n            float param_71 = fa_tr_blend;\n            float3 _10161 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10161;\n        }\n        result = lit;\n    }\n    float3 _10168 = result;\n    float3 _10169 = _10168 + _10495;\n    result = _10169;\n    float3 param_72 = _10169;\n    float3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10178 = _694_fa_fog.w > 0.0f;\n    bool _10185;\n    if (!_10178)\n    {\n        _10185 = _694_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10185 = _10178;\n    }\n    if (_10185)\n    {\n        float3 _10194 = fa_world_pos - _694_fa_camera_pos.xyz;\n        float _10200 = dot(_10194, _694_fa_fog_c.xyz);\n        bool _10204 = _694_fa_fog_c.w > 0.5f;\n        float _10205;\n        if (_10204)\n        {\n            _10205 = _10200;\n        }\n        else\n        {\n            _10205 = length(_10194);\n        }\n        float _10217 = _10205 - _694_fa_fog_b.x;\n        if (_10217 > 0.0f)\n        {\n            float _10226 = _694_fa_fog.w * _10217;\n            float tau = _10226 * _10226;\n            if (_694_fa_fog_b.y > 0.0f)\n            {\n                float _10242;\n                if (_10204)\n                {\n                    _10242 = fa_world_pos.y - (_694_fa_fog_c.y * _10200);\n                }\n                else\n                {\n                    _10242 = _694_fa_camera_pos.y;\n                }\n                float _10263 = lerp(_10242, fa_world_pos.y, clamp(_694_fa_fog_b.x / _10205, 0.0f, 1.0f));\n                float _10267 = fa_world_pos.y - _10263;\n                float _10272 = _10263 - _694_fa_fog_b.z;\n                float _10277 = fa_world_pos.y - _694_fa_fog_b.z;\n                bool _10280 = _10272 <= 0.0f;\n                bool _10281 = !_10280;\n                bool _10287;\n                if (_10281)\n                {\n                    _10287 = _694_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10287 = _10280;\n                }\n                float _10288;\n                if (_10287)\n                {\n                    _10288 = _694_fa_fog_b.y;\n                }\n                else\n                {\n                    _10288 = _694_fa_fog_b.y * exp(-min(_694_fa_fog_b.w * _10272, 80.0f));\n                }\n                bool _10315;\n                if (_10281)\n                {\n                    _10315 = _694_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10315 = _10280;\n                }\n                float _10316;\n                if (_10315)\n                {\n                    _10316 = _694_fa_fog_b.y * _10272;\n                }\n                else\n                {\n                    _10316 = (_694_fa_fog_b.y * (1.0f - exp(-min(_694_fa_fog_b.w * _10272, 80.0f)))) / _694_fa_fog_b.w;\n                }\n                bool _10341 = _10277 <= 0.0f;\n                bool _10348;\n                if (!_10341)\n                {\n                    _10348 = _694_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10348 = _10341;\n                }\n                float _10349;\n                if (_10348)\n                {\n                    _10349 = _694_fa_fog_b.y * _10277;\n                }\n                else\n                {\n                    _10349 = (_694_fa_fog_b.y * (1.0f - exp(-min(_694_fa_fog_b.w * _10277, 80.0f)))) / _694_fa_fog_b.w;\n                }\n                float _10376;\n                if (abs(_10267) < 0.001000000047497451305389404296875f)\n                {\n                    _10376 = _10288;\n                }\n                else\n                {\n                    _10376 = (_10349 - _10316) / _10267;\n                }\n                tau += (_10217 * max(_10376, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_694_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10205 - _694_fa_retro_b.x) / max(_694_fa_retro_b.y - _694_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _694_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _10429 = 1.0f - fa_tr_blend;\n        result /= _10429.xxx;\n        _10490 *= _10429;\n    }\n    if (_694_fa_retro.x > 0.0f)\n    {\n        float3 param_74 = result;\n        float3 _10446 = fa_retro_depth(param_74);\n        result = _10446;\n    }\n    fa_frag_color = float4(result, _10490);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_694",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2356",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8060",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_694",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2356",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8060",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_694",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2356",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8060",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_694",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2356",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8060",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _147_boost : packoffset(c0);\n    float _147_fa_pad0 : packoffset(c0.y);\n    float _147_fa_pad1 : packoffset(c0.z);\n    float _147_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _234_fa_camera_pos : packoffset(c0);\n    float4 _234_fa_ambient : packoffset(c1);\n    float4 _234_fa_base_color : packoffset(c2);\n    float4 _234_fa_emissive : packoffset(c3);\n    float4 _234_fa_model_emissive : packoffset(c4);\n    float4 _234_fa_pbr : packoffset(c5);\n    float4 _234_fa_maps : packoffset(c6);\n    float4 _234_fa_fog : packoffset(c7);\n    float4 _234_fa_fog_b : packoffset(c8);\n    float4 _234_fa_fog_c : packoffset(c9);\n    float4 _234_fa_counts : packoffset(c10);\n    float4 _234_fa_env_sky : packoffset(c11);\n    float4 _234_fa_env_horizon : packoffset(c12);\n    float4 _234_fa_time : packoffset(c13);\n    float4 _234_fa_cl_vpx : packoffset(c14);\n    float4 _234_fa_cl_vpy : packoffset(c15);\n    float4 _234_fa_cl_vpw : packoffset(c16);\n    float4 _234_fa_cl_fwd : packoffset(c17);\n    float4 _234_fa_cl_grid : packoffset(c18);\n    float4 _234_fa_cl_info : packoffset(c19);\n    float4 _234_fa_layers_a : packoffset(c20);\n    float4 _234_fa_layers_b : packoffset(c21);\n    float4 _234_fa_layers_c : packoffset(c22);\n    float4 _234_fa_layers_d : packoffset(c23);\n    float4 _234_fa_ct_a : packoffset(c24);\n    float4 _234_fa_ct_b : packoffset(c25);\n    float4 _234_fa_ct_vpx : packoffset(c26);\n    float4 _234_fa_ct_vpy : packoffset(c27);\n    float4 _234_fa_ct_vpw : packoffset(c28);\n    float4 _234_fa_ct_fwd : packoffset(c29);\n    float4 _234_fa_tr_a : packoffset(c30);\n    float4 _234_fa_tr_b : packoffset(c31);\n    float4 _234_fa_probe_sh[9] : packoffset(c32);\n    float4 _234_fa_atlas : packoffset(c41);\n    float4 _234_fa_rpa_tile : packoffset(c42);\n    float4 _234_fa_rpa_pos : packoffset(c43);\n    float4 _234_fa_rpa_bx : packoffset(c44);\n    float4 _234_fa_rpa_by : packoffset(c45);\n    float4 _234_fa_rpa_bz : packoffset(c46);\n    float4 _234_fa_rpb_tile : packoffset(c47);\n    float4 _234_fa_rpb_pos : packoffset(c48);\n    float4 _234_fa_rpb_bx : packoffset(c49);\n    float4 _234_fa_rpb_by : packoffset(c50);\n    float4 _234_fa_rpb_bz : packoffset(c51);\n    float4 _234_fa_gi : packoffset(c52);\n    float4 _234_fa_gi_px : packoffset(c53);\n    float4 _234_fa_retro : packoffset(c54);\n    float4 _234_fa_retro_b : packoffset(c55);\n    float4 _234_fa_layers_e : packoffset(c56);\n    float4 _234_fa_layers_f : packoffset(c57);\n    float4 _234_fa_weather : packoffset(c58);\n    float4 _234_fa_weather2 : packoffset(c59);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float4 fa_inst_v0;\nstatic float4 fa_inst_v1;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    nointerpolation float4 fa_inst_v0 : TEXCOORD0;\n    nointerpolation float4 fa_inst_v1 : TEXCOORD1;\n    float3 fa_world_pos : TEXCOORD2;\n    float3 fa_world_normal : TEXCOORD3;\n    float4 fa_world_tangent : TEXCOORD4;\n    float2 fa_uv : TEXCOORD5;\n    float4 fa_vertex_color : TEXCOORD6;\n    float fa_pre_depth : TEXCOORD7;\n    float3 fa_pre_r0 : TEXCOORD8;\n    float3 fa_pre_r1 : TEXCOORD9;\n    float3 fa_pre_r2 : TEXCOORD10;\n    float3 fa_vel_cur : TEXCOORD11;\n    float3 fa_vel_prev : TEXCOORD12;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float raise;\nstatic float4 tint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_instance_unpack(float4 fa_d0, float4 fa_d1, float4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = 0.0f.xxxx;\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _239;\n    if (_234_fa_retro_b.z > 0.5f)\n    {\n        _239 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _239 = uv;\n    }\n    return _239;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _217 = fa_linear_to_srgb(param);\n        c = _217;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _226 = fa_srgb_to_linear(param_1);\n            c = _226;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_68, _92) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    float param = _234_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _291 = fa_tex_fix(param_2, param_3);\n    float4 _972 = base_t;\n    _972.x = _291.x;\n    _972.y = _291.y;\n    _972.z = _291.z;\n    base_t = _972;\n    float4 _307 = (_972 * _234_fa_base_color) * i.vertex_color;\n    float3 _915 = i.world_normal;\n    float2 _938 = 0.0f.xx;\n    if (_234_fa_maps.z > 0.5f)\n    {\n        float param_4 = _234_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _345 = fa_tex_fix(param_6, param_7);\n        float3 m = (_345 * 2.0f) - 1.0f.xxx;\n        bool _353 = _234_fa_layers_f.w > 0.5f;\n        bool _360;\n        if (_353)\n        {\n            _360 = _234_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _360 = _353;\n        }\n        if (_360)\n        {\n            _938 = m.xy;\n        }\n        else\n        {\n            float3 _369 = m;\n            float2 _371 = _369.xy * _234_fa_maps.x;\n            float3 _980 = _369;\n            _980.x = _371.x;\n            _980.y = _371.y;\n            m = _980;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _980;\n            _915 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    float param_10 = _234_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _402 = fa_tex_fix(param_12, param_13);\n    float4 _983 = mrt;\n    _983.x = _402.x;\n    _983.y = _402.y;\n    _983.z = _402.z;\n    mrt = _983;\n    float4 _434 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w);\n    float param_14 = _234_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _434.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _446 = fa_tex_fix(param_16, param_17);\n    float param_18 = _234_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _234_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _478 = fa_tex_fix(param_20, param_21);\n    float _920 = _234_fa_layers_a.x;\n    float _921 = _234_fa_layers_a.y;\n    float _924 = _234_fa_layers_a.z;\n    float _923 = _234_fa_layers_b.w;\n    float _926 = _234_fa_layers_c.x;\n    if (_234_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_234_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _920 *= _446.y;\n            _921 *= _446.z;\n            _923 *= _434.w;\n        }\n        if (_234_fa_layers_c.z > 1.5f)\n        {\n            _924 *= mrt.x;\n            _926 *= mrt.w;\n        }\n    }\n    Surface _965 = { _307.xyz, _307.w, _915, clamp(_234_fa_pbr.x * _402.z, 0.0f, 1.0f), clamp(_234_fa_pbr.y * _402.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_234_fa_maps.y * (_446.x - 1.0f)), _234_fa_emissive.xyz + (_234_fa_model_emissive.xyz * _478), _920, _921, _234_fa_layers_b.xyz, _923, _924, _234_fa_layers_a.w, _926, _234_fa_layers_c.y, _234_fa_layers_d.xyz, _234_fa_tr_a.x, _234_fa_tr_a.y, _234_fa_tr_b.xyz, _234_fa_tr_a.z, _234_fa_layers_e.x, _234_fa_layers_e.y, _234_fa_layers_e.z, _234_fa_layers_f.xyz, _234_fa_layers_e.w, _938 };\n    return _965;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * _147_boost);\n}\n\nvoid frag_main()\n{\n    fa_inst_load();\n    float3 _786 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _786 = -_786;\n    }\n    float2 param = fa_uv;\n    float2 _638 = fa_retro_uv(param);\n    float3 _648 = normalize(_234_fa_camera_pos.xyz - fa_world_pos);\n    SurfaceInput _799 = { fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing };\n    SurfaceInput param_1 = _799;\n    SurfaceInput _807 = { fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing };\n    SurfaceInput param_2 = _807;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _663 = normalize(param_3.normal);\n    float3 _678 = normalize(float3(dot(fa_pre_r0, _663), dot(fa_pre_r1, _663), dot(fa_pre_r2, _663)));\n    float _690 = _678.z;\n    float2 e = _678.xy / ((abs(_678.x) + abs(_678.y)) + abs(_690)).xx;\n    if (_690 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _733 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _740;\n    if (_733)\n    {\n        _740 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _740 = _733;\n    }\n    if (_740)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_inst_v0 = stage_input.fa_inst_v0;\n    fa_inst_v1 = stage_input.fa_inst_v1;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 960,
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
            "size": 960,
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
            "size": 960,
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
            "size": 960,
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
