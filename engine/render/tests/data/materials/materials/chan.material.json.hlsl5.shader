{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "17255c20d05f4c6c86153eb367504a5db811b03f6b1f83d61602e4592ec0f44a",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "vertexAttributes": [
    "color1",
    "uv1"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n    row_major float4x4 _67_fa_view_proj_r : packoffset(c16);\n    float4 _67_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _507 = { mul(float4(position, 1.0f), model).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _507;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _76 = _67_fa_stereo.x > 0.5f;\n    bool _86;\n    if (_76)\n    {\n        _86 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67_fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67_fa_view_proj;\n    }\n    return _88;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _105 = _67_fa_retro.x > 0.0f;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0f;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67_fa_retro.x * _67_fa_retro.y, _67_fa_retro.x) * 0.5f;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / _129.xx) * _125) + 0.5f.xx) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _153;\n    if (_67_fa_retro.z > 0.5f)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _511 = _321.uv;\n    VertexData param_6 = _321;\n    vertex(param_6);\n    _511 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _350 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _350;\n    float4 param_7 = _350;\n    float4 _353 = fa_retro_snap(param_7);\n    clip = _353;\n    float2 param_8 = _511;\n    float4 param_9 = _353;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_67_fa_stereo.x > 0.5f)\n    {\n        float _372 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _533 = clip;\n        inside = _533.w + (_372 * _533.x);\n        _533.x = (0.5f * _533.x) + ((0.5f * _372) * _533.w);\n        clip = _533;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = float3((fa_attr_uv1 * _67_fa_lm_so.xy) + _67_fa_lm_so.zw, float(_67_fa_lm_so.x > 0.0f));\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5691[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _735_fa_camera_pos : packoffset(c0);\n    float4 _735_fa_ambient : packoffset(c1);\n    float4 _735_fa_base_color : packoffset(c2);\n    float4 _735_fa_emissive : packoffset(c3);\n    float4 _735_fa_model_emissive : packoffset(c4);\n    float4 _735_fa_pbr : packoffset(c5);\n    float4 _735_fa_maps : packoffset(c6);\n    float4 _735_fa_fog : packoffset(c7);\n    float4 _735_fa_fog_b : packoffset(c8);\n    float4 _735_fa_fog_c : packoffset(c9);\n    float4 _735_fa_counts : packoffset(c10);\n    float4 _735_fa_env_sky : packoffset(c11);\n    float4 _735_fa_env_horizon : packoffset(c12);\n    float4 _735_fa_time : packoffset(c13);\n    float4 _735_fa_cl_vpx : packoffset(c14);\n    float4 _735_fa_cl_vpy : packoffset(c15);\n    float4 _735_fa_cl_vpw : packoffset(c16);\n    float4 _735_fa_cl_fwd : packoffset(c17);\n    float4 _735_fa_cl_grid : packoffset(c18);\n    float4 _735_fa_cl_info : packoffset(c19);\n    float4 _735_fa_layers_a : packoffset(c20);\n    float4 _735_fa_layers_b : packoffset(c21);\n    float4 _735_fa_layers_c : packoffset(c22);\n    float4 _735_fa_layers_d : packoffset(c23);\n    float4 _735_fa_ct_a : packoffset(c24);\n    float4 _735_fa_ct_b : packoffset(c25);\n    float4 _735_fa_ct_vpx : packoffset(c26);\n    float4 _735_fa_ct_vpy : packoffset(c27);\n    float4 _735_fa_ct_vpw : packoffset(c28);\n    float4 _735_fa_ct_fwd : packoffset(c29);\n    float4 _735_fa_tr_a : packoffset(c30);\n    float4 _735_fa_tr_b : packoffset(c31);\n    float4 _735_fa_probe_sh[9] : packoffset(c32);\n    float4 _735_fa_atlas : packoffset(c41);\n    float4 _735_fa_rpa_tile : packoffset(c42);\n    float4 _735_fa_rpa_pos : packoffset(c43);\n    float4 _735_fa_rpa_bx : packoffset(c44);\n    float4 _735_fa_rpa_by : packoffset(c45);\n    float4 _735_fa_rpa_bz : packoffset(c46);\n    float4 _735_fa_rpb_tile : packoffset(c47);\n    float4 _735_fa_rpb_pos : packoffset(c48);\n    float4 _735_fa_rpb_bx : packoffset(c49);\n    float4 _735_fa_rpb_by : packoffset(c50);\n    float4 _735_fa_rpb_bz : packoffset(c51);\n    float4 _735_fa_gi : packoffset(c52);\n    float4 _735_fa_gi_px : packoffset(c53);\n    float4 _735_fa_retro : packoffset(c54);\n    float4 _735_fa_retro_b : packoffset(c55);\n    float4 _735_fa_layers_e : packoffset(c56);\n    float4 _735_fa_layers_f : packoffset(c57);\n    float4 _735_fa_leaf_a : packoffset(c58);\n    float4 _735_fa_leaf_b : packoffset(c59);\n    float4 _735_fa_weather : packoffset(c60);\n    float4 _735_fa_weather2 : packoffset(c61);\n    float4 _735_fa_weather3 : packoffset(c62);\n    float4 _735_fa_weather4 : packoffset(c63);\n    float4 _735_fa_camera_pos_r : packoffset(c64);\n    float4 _735_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2432_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2432_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2432_fa_shadow_info[4] : packoffset(c20);\n    float4 _2432_fa_shadow_split : packoffset(c24);\n    float4 _2432_fa_shadow_cfg : packoffset(c25);\n    float4 _2432_fa_shadow_bias : packoffset(c26);\n    float4 _2432_fa_shadow_eye : packoffset(c27);\n    float4 _2432_fa_shadow_fwd : packoffset(c28);\n    float4 _2432_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8886;\n    if (_735_fa_retro_b.z > 0.5f)\n    {\n        _8886 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8886 = uv;\n    }\n    return _8886;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1696 = _735_fa_cl_info.x < 0.0f;\n    bool _1703;\n    if (!_1696)\n    {\n        _1703 = _735_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1703 = _1696;\n    }\n    bool _1711;\n    if (!_1703)\n    {\n        _1711 = _735_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1711 = _1703;\n    }\n    bool _1718;\n    if (!_1711)\n    {\n        _1718 = _735_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1718 = _1711;\n    }\n    bool _1725;\n    if (!_1718)\n    {\n        _1725 = _735_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1725 = _1718;\n    }\n    if (_1725)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1735 = float4(world_pos, 1.0f);\n    float _1741 = dot(_735_fa_cl_vpw, _1735);\n    if (!(_1741 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1763 = float2(dot(_735_fa_cl_vpx, _1735), dot(_735_fa_cl_vpy, _1735)) / _1741.xx;\n    int _1767 = int(_735_fa_cl_grid.x);\n    int _1771 = int(_735_fa_cl_grid.y);\n    int param = (int(_735_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_735_fa_cl_fwd.xyz, world_pos) + _735_fa_cl_fwd.w, _735_fa_cl_grid.w) / _735_fa_cl_grid.w) * _735_fa_cl_grid.z)), 0, int(_735_fa_cl_info.y) - 1) * _1771) + clamp(int(floor(((_1763.y * 0.5f) + 0.5f) * _735_fa_cl_grid.y)), 0, _1771 - 1)) * _1767)) + clamp(int(floor(((_1763.x * 0.5f) + 0.5f) * _735_fa_cl_grid.x)), 0, _1767 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1847 = fa_cluster_texel(param);\n    return int2(int(_1847.x), int(_1847.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7635 = dot(_735_fa_ct_fwd.xyz, world_pos) + _735_fa_ct_fwd.w;\n    float _7638 = fwidth(_7635);\n    bool _7641 = _735_fa_ct_b.y > 0.5f;\n    bool _7648;\n    if (!_7641)\n    {\n        _7648 = _735_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7648 = _7641;\n    }\n    if (_7648)\n    {\n        fa_rt_slope = min(1.5f * _7638, 0.100000001490116119384765625f * _7635);\n    }\n    fa_cl_ndir = int(_735_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7663 = fa_cluster_lookup(param);\n    fa_cl_slot = _7663.x;\n    fa_cl_local = _7663.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8870 = fa_linear_to_srgb(param);\n        c = _8870;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8878 = fa_srgb_to_linear(param_1);\n            c = _8878;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _618;\n    if (i.front_facing)\n    {\n        _618 = i.world_normal;\n    }\n    else\n    {\n        _618 = -i.world_normal;\n    }\n    float3 _642 = normalize(i.world_tangent.xyz - (_618 * dot(_618, i.world_tangent.xyz)));\n    float3 _669 = normalize(((_642 * m.x) + ((cross(_618, _642) * i.world_tangent.w) * m.y)) + (_618 * m.z));\n    float3 _672;\n    if (i.front_facing)\n    {\n        _672 = _669;\n    }\n    else\n    {\n        _672 = -_669;\n    }\n    return _672;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w);\n    float param = _735_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9032 = fa_tex_fix(param_2, param_3);\n    float4 _12465 = base_t;\n    _12465.x = _9032.x;\n    _12465.y = _9032.y;\n    _12465.z = _9032.z;\n    base_t = _12465;\n    float4 _9046 = (_12465 * _735_fa_base_color) * i.vertex_color;\n    float3 _12172 = i.world_normal;\n    float2 _12195 = 0.0f.xx;\n    if (_735_fa_maps.z > 0.5f)\n    {\n        float param_4 = _735_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9081 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9081 * 2.0f) - 1.0f.xxx;\n        bool _9088 = _735_fa_layers_f.w > 0.5f;\n        bool _9095;\n        if (_9088)\n        {\n            _9095 = _735_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _9095 = _9088;\n        }\n        if (_9095)\n        {\n            _12195 = m.xy;\n        }\n        else\n        {\n            float3 _9104 = m;\n            float2 _9106 = _9104.xy * _735_fa_maps.x;\n            float3 _12473 = _9104;\n            _12473.x = _9106.x;\n            _12473.y = _9106.y;\n            m = _12473;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12473;\n            _12172 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w);\n    float param_10 = _735_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _9136 = fa_tex_fix(param_12, param_13);\n    float4 _12476 = mrt;\n    _12476.x = _9136.x;\n    _12476.y = _9136.y;\n    _12476.z = _9136.z;\n    mrt = _12476;\n    float4 _9166 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w);\n    float param_14 = _735_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _9166.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _9177 = fa_tex_fix(param_16, param_17);\n    float param_18 = _735_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _9209 = fa_tex_fix(param_20, param_21);\n    float _12177 = _735_fa_layers_a.x;\n    float _12178 = _735_fa_layers_a.y;\n    float _12181 = _735_fa_layers_a.z;\n    float _12180 = _735_fa_layers_b.w;\n    float _12183 = _735_fa_layers_c.x;\n    if (_735_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_735_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12177 *= _9177.y;\n            _12178 *= _9177.z;\n            _12180 *= _9166.w;\n        }\n        if (_735_fa_layers_c.z > 1.5f)\n        {\n            _12181 *= mrt.x;\n            _12183 *= mrt.w;\n        }\n    }\n    Surface _12222 = { _9046.xyz, _9046.w, _12172, clamp(_735_fa_pbr.x * _9136.z, 0.0f, 1.0f), clamp(_735_fa_pbr.y * _9136.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_735_fa_maps.y * (_9177.x - 1.0f)), _735_fa_emissive.xyz + (_735_fa_model_emissive.xyz * _9209), _12177, _12178, _735_fa_layers_b.xyz, _12180, _12181, _735_fa_layers_a.w, _12183, _735_fa_layers_c.y, _735_fa_layers_d.xyz, _735_fa_tr_a.x, _735_fa_tr_a.y, _735_fa_tr_b.xyz, _735_fa_tr_a.z, _735_fa_layers_e.x, _735_fa_layers_e.y, _735_fa_layers_e.z, _735_fa_layers_f.xyz, _735_fa_layers_e.w, _12195 };\n    return _12222;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0f));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1927 = rect.zw - rect.xy;\n    float2 _1931 = _1927 * atlas;\n    float2 _1935 = ddx * _1931;\n    float2 _1939 = ddy * _1931;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1927), clamp(0.5f * log2(max(max(dot(_1935, _1935), dot(_1939, _1939)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1972 = _735_fa_counts.y < 0.5f;\n    bool _1979;\n    if (!_1972)\n    {\n        _1979 = _735_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1979 = _1972;\n    }\n    if (_1979)\n    {\n        return;\n    }\n    float3 _1985 = ddx(world_pos);\n    float3 _1988 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1992 = fa_cluster_texel(param);\n    int _1996 = int(_1992.w);\n    if (_1996 < 1)\n    {\n        return;\n    }\n    int _2006 = int(_735_fa_counts.y + 0.5f);\n    int param_1 = _2006;\n    float4 _2010 = fa_light_texel(param_1);\n    float2 _2013 = _2010.yz;\n    int _2017 = int(_2010.w);\n    int param_2 = _2006 + 1;\n    float4 _2022 = fa_light_texel(param_2);\n    float _2023 = _2022.x;\n    int _2029 = int(_735_fa_counts.w + 0.5f) - 1;\n    int _2033 = int(_1992.z);\n    float3 _2298;\n    for (int k = 0; k < _1996; k++)\n    {\n        int _2046 = _2033 + k;\n        int param_3 = _2017 + (_2046 >> 2);\n        int _2063 = (_2006 + 2) + (int(fa_light_texel(param_3)[_2046 & 3]) * 7);\n        int param_4 = _2063 + 6;\n        float4 _2068 = fa_light_texel(param_4);\n        if (((int(_2068.w + 0.5f) >> _2029) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2063;\n        float4 _2083 = fa_light_texel(param_5);\n        int param_6 = _2063 + 1;\n        float4 _2088 = fa_light_texel(param_6);\n        int param_7 = _2063 + 2;\n        float4 _2093 = fa_light_texel(param_7);\n        float3 _2096 = _2083.xyz;\n        float _2101 = dot(_2096, world_pos) + _2083.w;\n        float3 _2103 = _2088.xyz;\n        float _2108 = dot(_2103, world_pos) + _2088.w;\n        float3 _2110 = _2093.xyz;\n        float _2115 = dot(_2110, world_pos) + _2093.w;\n        bool _2120 = abs(_2101) > 0.5f;\n        bool _2128;\n        if (!_2120)\n        {\n            _2128 = abs(_2108) > 0.5f;\n        }\n        else\n        {\n            _2128 = _2120;\n        }\n        bool _2136;\n        if (!_2128)\n        {\n            _2136 = abs(_2115) > 0.5f;\n        }\n        else\n        {\n            _2136 = _2128;\n        }\n        if (_2136)\n        {\n            continue;\n        }\n        float _2151 = clamp(dot(geo_normal, normalize(_2110)) * _2068.z, 0.0f, 1.0f);\n        if (_2151 <= 0.0f)\n        {\n            continue;\n        }\n        float _2171 = (clamp((0.5f - abs(_2115)) * 10.0f, 0.0f, 1.0f) * _2151) * _2068.x;\n        float2 _2179 = float2(_2101 + 0.5f, 0.5f - _2108);\n        float2 _2189 = float2(dot(_2096, _1985), dot(_2103, _1985));\n        float2 _2199 = float2(dot(_2096, _1988), dot(_2103, _1988));\n        int param_8 = _2063 + 5;\n        float4 _2204 = fa_light_texel(param_8);\n        int param_9 = _2063 + 3;\n        float4 _2209 = fa_light_texel(param_9);\n        int param_10 = _2063 + 4;\n        float4 _2214 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2204.xyz;\n        bool _2224 = _2209.z > _2209.x;\n        if (_2224)\n        {\n            float4 param_11 = _2209;\n            float2 param_12 = _2179;\n            float2 param_13 = _2013;\n            float2 param_14 = _2189;\n            float2 param_15 = _2199;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2023 > 0.5f) && (_2023 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2250 = fa_dc_to_linear(param_16);\n                float4 _12273 = tx;\n                _12273.x = _2250.x;\n                _12273.y = _2250.y;\n                _12273.z = _2250.z;\n                tx = _12273;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2171 * tex_a) * _2204.w, 0.0f, 1.0f).xxx);\n        if (_2214.z > _2214.x)\n        {\n            float4 param_17 = _2214;\n            float2 param_18 = _2179;\n            float2 param_19 = _2013;\n            float2 param_20 = _2189;\n            float2 param_21 = _2199;\n            float4 _2294 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2023 > 1.5f)\n            {\n                float3 param_22 = _2294.xyz;\n                float3 _2304 = fa_dc_to_srgb(param_22);\n                _2298 = _2304;\n            }\n            else\n            {\n                _2298 = _2294.xyz;\n            }\n            float3 _2313 = (_2298 * 2.0f) - 1.0f.xxx;\n            float2 _2318 = _2313.xy * _2068.y;\n            float3 _2340 = (normalize(_2096) * _2318.x) + (normalize(_2103) * _2318.y);\n            float3 _2343 = normalize(normal);\n            normal = normalize(lerp(_2343, normalize((_2343 * max(_2313.z, 0.0500000007450580596923828125f)) + (_2340 - (_2343 * dot(_2343, _2340)))), clamp(_2171 * (_2224 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9538 = ix < org.x;\n    bool _9547;\n    if (!_9538)\n    {\n        _9547 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9547 = _9538;\n    }\n    bool _9555;\n    if (!_9547)\n    {\n        _9555 = iz < org.y;\n    }\n    else\n    {\n        _9555 = _9547;\n    }\n    bool _9564;\n    if (!_9555)\n    {\n        _9564 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9564 = _9555;\n    }\n    if (_9564)\n    {\n        return 0.0f;\n    }\n    int _9574 = ((ix & 31) * 32) + (iz & 31);\n    int _9579 = base + (_9574 >> 2);\n    float4 _9590 = fa_light_tex.Load(int3(int2(_9579 & 1023, _9579 >> 10), 0));\n    int _9593 = _9574 & 3;\n    float _9597;\n    if (_9593 == 0)\n    {\n        _9597 = _9590.x;\n    }\n    else\n    {\n        float _9605;\n        if (_9593 == 1)\n        {\n            _9605 = _9590.y;\n        }\n        else\n        {\n            float _9613;\n            if (_9593 == 2)\n            {\n                _9613 = _9590.z;\n            }\n            else\n            {\n                _9613 = _9590.w;\n            }\n            _9605 = _9613;\n        }\n        _9597 = _9605;\n    }\n    return float(y < (_9597 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_735_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9643 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9648 = _9643.xz - 0.5f.xx;\n    float2 _9651 = floor(_9648);\n    float2 _9655 = _9648 - _9651;\n    int _9659 = int(_9651.x);\n    int _9663 = int(_9651.y);\n    int _9667 = int(_735_fa_weather3.x);\n    int2 _9675 = int2(int(_735_fa_weather3.y), int(_735_fa_weather3.z));\n    int param = _9659;\n    int param_1 = _9663;\n    float _9683 = _9643.y;\n    float param_2 = _9683;\n    int param_3 = _9667;\n    int2 param_4 = _9675;\n    int _9691 = _9659 + 1;\n    int param_5 = _9691;\n    int param_6 = _9663;\n    float param_7 = _9683;\n    int param_8 = _9667;\n    int2 param_9 = _9675;\n    int _9705 = _9663 + 1;\n    int param_10 = _9659;\n    int param_11 = _9705;\n    float param_12 = _9683;\n    int param_13 = _9667;\n    int2 param_14 = _9675;\n    int param_15 = _9691;\n    int param_16 = _9705;\n    float param_17 = _9683;\n    int param_18 = _9667;\n    int2 param_19 = _9675;\n    float _9735 = _9655.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9735), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9735), _9655.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _735_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9325 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9335 = _9325 + dot(_9325, _9325.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9335.x + _9335.y) * _9335.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9349 = floor(p);\n    float2 _9352 = frac(p);\n    float2 _9360 = (_9352 * _9352) * (3.0f.xx - (_9352 * 2.0f));\n    float2 _9365 = mod(_9349, period.xx);\n    float2 _9372 = mod(_9349 + 1.0f.xx, period.xx);\n    float2 param = _9365;\n    float2 param_1 = float2(_9372.x, _9365.y);\n    float _9384 = _9360.x;\n    float2 param_2 = float2(_9365.x, _9372.y);\n    float2 param_3 = _9372;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9384), lerp(fa_hash21(param_2), fa_hash21(param_3), _9384), _9360.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9427 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9427 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9435 = xz * 3.0f;\n    float2 _9441 = mod(floor(_9435), 3840.0f.xx);\n    float2 param = _9441 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9459 = frac(_9435) - 0.5f.xx;\n    float2 param_1 = _9441 + 3.0f.xx;\n    float2 param_2 = _9441 + 29.0f.xx;\n    float2 _9477 = _9459 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9441 + 17.0f.xx;\n    float _9489 = frac((_735_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9492 = length(_9477);\n    float _9497 = _9492 - (_9489 * 0.3499999940395355224609375f);\n    return (_9477 / max(_9492, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9497 * 70.0f) * (((1.0f - _9489) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9497)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9459.x), abs(_9459.y))))) * _9427);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9751 = clamp(_735_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9751;\n    float _9755 = clamp(_735_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9755;\n    float _9759 = clamp(_735_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9759;\n    if (((_9751 <= 0.0f) && (_9755 <= 0.0f)) && (_9759 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9777 = 1.0f - fa_shelter(param);\n    float _9779 = wet;\n    float _9780 = _9779 * _9777;\n    wet = _9780;\n    float _9782 = snow;\n    float _9783 = _9782 * _9777;\n    snow = _9783;\n    float _9785 = pud;\n    float _9786 = _9785 * _9777;\n    pud = _9786;\n    if (((_9780 <= 0.0f) && (_9783 <= 0.0f)) && (_9786 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9801 = s.normal;\n    float _9805 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9801).y);\n    float _9808 = s.metallic;\n    float _9810 = 1.0f - clamp(_9808, 0.0f, 1.0f);\n    float _9814 = 1.0f - _9805;\n    float _9815 = wet * _9814;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9815) * _9810));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9815);\n    float _9838 = (0.300000011920928955078125f * _9815) * _9810;\n    if (_9838 > s.clearcoat)\n    {\n        s.clearcoat = _9838;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9851;\n    if (pud > 0.0f)\n    {\n        _9851 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9851 = 0.0f;\n    }\n    if (_9851 > 0.0f)\n    {\n        float2 _9869 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9869 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9869 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9902 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9851) * _9814;\n        if (_9902 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9902.xxx);\n            float _9917 = clamp(_735_fa_weather2.x, 0.0f, 1.0f);\n            if (_9917 > 0.0f)\n            {\n                float2 param_5 = _9869;\n                float param_6 = _9917;\n                float param_7 = fa_footprint;\n                float2 _9929 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9929.x, 0.0f, _9929.y) * _9902);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9902));\n            s.metallic *= (1.0f - _9902);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9902);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9902);\n            s.clearcoat = max(s.clearcoat, _9902);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_735_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9805 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9814;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9805);\n    s.clearcoat *= _9814;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5616 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5624 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5627 = int(_5616);\n    int _5630 = int(_5624);\n    float _5640 = _5624 - float(_5630);\n    int _5695 = (_5627 * 9) + _5630;\n    int _5715 = ((_5627 + 1) * 9) + _5630;\n    return lerp(lerp(_5691[_5695], _5691[_5695 + 1], _5640), lerp(_5691[_5715], _5691[_5715 + 1], _5640), _5616 - float(_5627));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _12081 = false;\n    float _12082 = 1.0f;\n    float _12083 = 1.0f;\n    float _12084 = 1.0f;\n    float _12085 = 0.0f;\n    float _12086 = 0.0f;\n    float _12087 = 0.0f;\n    float _12088 = 0.0f;\n    float _12090 = 1.0f;\n    bool _12091 = false;\n    float3 _12092 = 0.0f.xxx;\n    float _12093 = 1.0f;\n    float _12094 = 1.0f;\n    float _12095 = 1.0f;\n    float _12096 = 0.0f;\n    float _12097 = 0.0f;\n    float3 _12098 = float3(1.0f, 0.0f, 0.0f);\n    float3 _12099 = float3(0.0f, 0.0f, 1.0f);\n    float _12100 = 1.0f;\n    float _12101 = 1.0f;\n    bool _12102 = false;\n    float _12103 = 0.0f;\n    float3 _12104 = float3(1.0f, 0.0f, 0.0f);\n    float _12105 = 0.0f;\n    float _12106 = 0.0f;\n    float3 _12107 = 1.0f.xxx;\n    float _12108 = 0.0f;\n    float _5774 = clamp(s.specular, 0.0f, 1.0f);\n    float _5778 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5783 = (_5774 != 1.0f) || (_5778 != 1.5f);\n    bool _5791;\n    if (!_5783)\n    {\n        _5791 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5791 = _5783;\n    }\n    if (_5791)\n    {\n        float _5799 = (_5778 - 1.0f) / (_5778 + 1.0f);\n        f0 = lerp(min((_5799 * _5799).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5774, s.albedo, metallic.xxx);\n        _12082 = lerp(_5774, 1.0f, metallic);\n        _12081 = true;\n    }\n    float _5826 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5826 > 0.0f)\n    {\n        float _5834 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _12085 = _5826;\n        _12086 = _5834;\n        float _5841 = _5834 * _5834;\n        _12087 = _5841;\n        _12088 = _5841 * _5841;\n        float _5853 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _12090 = _5853;\n        _12083 = 1.0f - (_5826 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5853, 0.0f, 1.0f), 5.0f))));\n        _12081 = true;\n    }\n    float3 _5872 = max(s.sheen_color, 0.0f.xxx);\n    float _5881 = max(_5872.x, max(_5872.y, _5872.z));\n    if (_5881 > 0.0f)\n    {\n        float _5889 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _12091 = true;\n        _12092 = _5872;\n        _12093 = _5889;\n        _12094 = _5889 * _5889;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5889;\n        float _5906 = fa_sheen_albedo(param, param_1);\n        _12096 = _5906;\n        _12095 = 1.0f - min(_5881 * _5906, 1.0f);\n        _12081 = true;\n    }\n    _12084 = _12083 * _12095;\n    float _5925 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5925 != 0.0f)\n    {\n        float3 _5940 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5940;\n        if (dot(_5940, _5940) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5952 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5952.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5952.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5952.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5956 = t;\n        float3 _5957 = normalize(_5956);\n        t = _5957;\n        float3 _5982 = normalize((_5957 * cos(s.anisotropy_rotation)) + ((cross(n, _5957) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _12098 = _5982;\n        _12099 = cross(n, _5982);\n        float _5992 = roughness * roughness;\n        float _5998 = lerp(_5992, 1.0f, _5925 * _5925);\n        bool _6000 = _5925 > 0.0f;\n        _12100 = _6000 ? _5998 : _5992;\n        _12101 = _6000 ? _5992 : _5998;\n        _12097 = _5925;\n        _12081 = true;\n    }\n    float _6017 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6017 > 0.0f)\n    {\n        float3 _6032 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6032;\n        if (dot(_6032, _6032) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6043 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6043.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6043.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6043.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6047 = t_1;\n        float3 _6048 = normalize(_6047);\n        t_1 = _6048;\n        float3 _6057 = cross(n, _6048) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _12104 = normalize((t_1 * s.hair_flow.x) + (_6057 * s.hair_flow.y));\n        }\n        else\n        {\n            _12104 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6057 * sin(s.anisotropy_rotation)));\n        }\n        _12102 = true;\n        _12103 = _6017;\n        _12105 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _12106 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _12107 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _12108 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6017;\n        _12081 = true;\n    }\n    FaLayers _12137 = { _12081, _12082, _12083, _12084, _12085, _12086, _12087, _12088, i.world_normal, _12090, _12091, _12092, _12093, _12094, _12095, _12096, _12097, _12098, _12099, _12100, _12101, _12102, _12103, _12104, _12105, _12106, _12107, _12108 };\n    return _12137;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4833_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4833_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_735_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4774 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4774;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_735_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5427 = (1.0f - _735_fa_rpa_tile.w) - _735_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5432 = _735_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5427 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5432)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _735_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5427;\n            }\n        }\n        else\n        {\n            amb = _735_fa_ambient.xyz * _5427;\n        }\n    }\n    bool _5483 = _735_fa_rpa_tile.w > 0.0f;\n    if (_5483)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _735_fa_rpa_tile.xy;\n            float param_4 = _735_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _735_fa_rpa_tile.w);\n        }\n    }\n    bool _5514 = _735_fa_rpb_tile.w > 0.0f;\n    if (_5514)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _735_fa_rpb_tile.xy;\n            float param_7 = _735_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _735_fa_rpb_tile.w);\n        }\n    }\n    if ((_5432 || _5483) || _5514)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4794 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4797 = _4794.x;\n    float _4799 = _4794.z;\n    float2 e = float2(_4797, _4799);\n    if (_4794.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4799)) * ((_4797 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4797)) * ((_4799 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10017 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10022 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10027 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10032 = fa_light_texel(param_3);\n    bool _10035 = _10032.z < 0.5f;\n    bool _10043;\n    if (!_10035)\n    {\n        _10043 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10043 = _10035;\n    }\n    if (_10043)\n    {\n        return 0.0f.xxx;\n    }\n    float _10050 = max(_10017.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10053 = _10022.xyz;\n    float3 _10057 = _10017.xyz;\n    float3 _10061 = (fa_world_pos - _10057) / _10050.xxx;\n    float3 _10070 = min(_10061 + 0.5f.xxx, (_10053 - 0.5f.xxx) - _10061);\n    float _10079 = min(_10070.x, min(_10070.y, _10070.z));\n    if (!(_10079 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10094 = _10053 - 1.0f.xxx;\n    float3 _10095 = clamp(_10061, 0.0f.xxx, _10094);\n    float3 _10103 = min(floor(_10095), max(_10053 - 2.0f.xxx, 0.0f.xxx));\n    float3 _10107 = _10095 - _10103;\n    float3 _10118 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10050));\n    int _10123 = int(_10027.y + 0.5f);\n    float _10128 = 0.3257350027561187744140625f * n.y;\n    float _10132 = 0.3257350027561187744140625f * n.z;\n    float _10136 = 0.3257350027561187744140625f * n.x;\n    float _10143 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10150 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10159 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10166 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10179 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _10186 = 8 + int(_10032.w);\n    float _10213;\n    float _10226;\n    float _10240;\n    for (int k = 0; k < _10186; k++)\n    {\n        float _10199 = float(k & 1);\n        float _10203 = float((k >> 1) & 1);\n        float _10207 = float((k >> 2) & 1);\n        if (_10199 > 0.5f)\n        {\n            _10213 = _10107.x;\n        }\n        else\n        {\n            _10213 = 1.0f - _10107.x;\n        }\n        if (_10203 > 0.5f)\n        {\n            _10226 = _10107.y;\n        }\n        else\n        {\n            _10226 = 1.0f - _10107.y;\n        }\n        if (_10207 > 0.5f)\n        {\n            _10240 = _10107.z;\n        }\n        else\n        {\n            _10240 = 1.0f - _10107.z;\n        }\n        float _10250 = (_10213 * _10226) * _10240;\n        if (!(_10250 > 0.0f))\n        {\n            continue;\n        }\n        float3 _10263 = min(_10103 + float3(_10199, _10203, _10207), _10094);\n        int _10283 = int(((_10027.x + _10263.x) + (_10022.x * (_10263.y + (_10022.y * _10263.z)))) + 0.5f);\n        float2 _10297 = float2(float(_10283 % _10123) * 10.0f, 1024.0f + (float(_10283 / _10123) * 11.0f));\n        float2 param_4 = _10297 + float2(9.5f, 10.5f);\n        float4 _10305 = fa_gi_fetch(param_4);\n        bool _10308 = _10305.y < 0.5f;\n        bool _10317;\n        if (!_10308)\n        {\n            _10317 = _10305.x > _10032.y;\n        }\n        else\n        {\n            _10317 = _10308;\n        }\n        if (_10317)\n        {\n            continue;\n        }\n        float3 _10329 = _10118 - (_10057 + (_10263 * _10050));\n        float _10332 = length(_10329);\n        float3 _10338 = _10329 / max(_10332, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10348 = max(9.9999997473787516355514526367188e-05f, (dot(-_10338, n) + 1.0f) * 0.5f);\n        float w = _10250 * (_10348 * _10348);\n        float3 param_5 = _10338;\n        float2 param_6 = (_10297 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10367 = fa_gi_fetch(param_6);\n        float _10374 = _10332 / max(_10027.z, 9.9999997473787516355514526367188e-05f);\n        float _10377 = _10367.x;\n        if (_10374 > _10377)\n        {\n            float _10390 = max(_10367.y - (_10377 * _10377), 0.0f);\n            float _10395 = _10374 - _10377;\n            float _10404 = _10390 / max(_10390 + (_10395 * _10395), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10404 * _10404) * _10404);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10297 + float2(0.5f, 10.5f);\n        float2 param_8 = _10297 + float2(1.5f, 10.5f);\n        float2 param_9 = _10297 + float2(2.5f, 10.5f);\n        float2 param_10 = _10297 + float2(3.5f, 10.5f);\n        float2 param_11 = _10297 + float2(4.5f, 10.5f);\n        float2 param_12 = _10297 + float2(5.5f, 10.5f);\n        float2 param_13 = _10297 + float2(6.5f, 10.5f);\n        float2 param_14 = _10297 + float2(7.5f, 10.5f);\n        float2 param_15 = _10297 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _10128)) + (fa_gi_fetch(param_9).xyz * _10132)) + (fa_gi_fetch(param_10).xyz * _10136)) + (fa_gi_fetch(param_11).xyz * _10143)) + (fa_gi_fetch(param_12).xyz * _10150)) + (fa_gi_fetch(param_13).xyz * _10159)) + (fa_gi_fetch(param_14).xyz * _10166)) + (fa_gi_fetch(param_15).xyz * _10179)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10079 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10528;\n    if (_735_fa_gi.z > 0.5f)\n    {\n        _10528 = _10032.x;\n    }\n    else\n    {\n        _10528 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10027.w * _10528);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _10549 = _735_fa_stereo_px.x > 0.0f;\n    bool _10557;\n    if (_10549)\n    {\n        _10557 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n    }\n    else\n    {\n        _10557 = _10549;\n    }\n    float4 _10558;\n    if (_10557)\n    {\n        _10558 = _735_fa_camera_pos_r;\n    }\n    else\n    {\n        _10558 = _735_fa_camera_pos;\n    }\n    float3 _10570 = normalize(_10558.xyz - fa_world_pos);\n    int _10575 = int(_735_fa_gi.x + 0.5f);\n    int _10580 = int(_735_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10580) && (k < 8); k++)\n    {\n        int param = _10575 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10570;\n        float3 _10605 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10610 = param_3 * left;\n        acc += (_10605 * _10610);\n        left -= _10610;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_735_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10639 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10639;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_735_fa_gi_px.x > 0.5f)\n    {\n        float4 _10681 = float4(fa_world_pos, 1.0f);\n        float2 _10700 = float2(dot(_735_fa_ct_vpx, _10681), dot(_735_fa_ct_vpy, _10681)) / max(dot(_735_fa_ct_vpw, _10681), 9.9999997473787516355514526367188e-05f).xx;\n        float _10709;\n        if (_735_fa_ct_a.y > 0.5f)\n        {\n            _10709 = (_10700.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10709 = 0.5f - (_10700.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10700.x * 0.5f) + 0.5f, _10709) * _735_fa_ct_a.zw), int2(0, 0), int2(_735_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_735_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _735_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_735_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_735_fa_cl_info.x) + int(_735_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_735_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7605;\n    if (fa_lm.z > 0.5f)\n    {\n        _7605 = 0.0f;\n    }\n    else\n    {\n        _7605 = 1.0f - clamp(_735_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7616 = _7605 < 1.0f;\n    bool _7622;\n    if (_7616)\n    {\n        int param = li;\n        _7622 = fa_light_baked(param);\n    }\n    else\n    {\n        _7622 = _7616;\n    }\n    return _7622 ? _7605 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7836 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7842;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7842 = normalize(_7836);\n    }\n    else\n    {\n        _7842 = normalize(_7836 - world_pos);\n    }\n    float3 _7857;\n    if (dot(gn, _7842) < 0.0f)\n    {\n        _7857 = -gn;\n    }\n    else\n    {\n        _7857 = gn;\n    }\n    return _7857;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _803_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _803_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _922 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _935 = (c - (ru * hx)) - p;\n        float3 _941 = ru * (2.0f * hx);\n        float _947 = max(dot(_941, _941), 9.9999999392252902907785028219223e-09f);\n        float _951 = dot(_935, _941);\n        float t = clamp((-_951) / _947, 0.0f, 1.0f);\n        if (_922)\n        {\n            float _966 = dot(r, _941);\n            float _972 = _947 - (_966 * _966);\n            if (abs(_972) > (9.9999997473787516355514526367188e-06f * _947))\n            {\n                t = clamp(((dot(r, _935) * _966) - _951) / _972, 0.0f, 1.0f);\n            }\n        }\n        return (p + _935) + (_941 * t);\n    }\n    float3 q = p;\n    float _1004 = dot(r, axis);\n    bool _1012;\n    if (_922)\n    {\n        _1012 = abs(_1004) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1012 = _922;\n    }\n    if (_1012)\n    {\n        float _1022 = dot(c - p, axis) / _1004;\n        if (_1022 > 0.0f)\n        {\n            q = p + (r * _1022);\n        }\n    }\n    float3 _1035 = q - c;\n    float2 xy = float2(dot(_1035, ru), dot(_1035, uu));\n    if (shape > 0.5f)\n    {\n        float _1050 = length(xy);\n        if (_1050 > hx)\n        {\n            xy *= (hx / _1050);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _684 = abs(d);\n    float _686 = _684.x;\n    float _688 = _684.y;\n    bool _689 = _686 >= _688;\n    bool _697;\n    if (_689)\n    {\n        _697 = _686 >= _684.z;\n    }\n    else\n    {\n        _697 = _689;\n    }\n    int _698;\n    if (_697)\n    {\n        _698 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _712;\n        if (_688 >= _684.z)\n        {\n            _712 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _712 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _698 = _712;\n    }\n    return _698;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _842 = dot(d, right);\n    float _846 = dot(d, up);\n    float _857;\n    if (((_842 * _842) + (_846 * _846)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _857 = atan2(_846, _842) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _857 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_857 - floor(_857)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1088 = fa_light_base(param);\n    bool _1092 = _735_fa_ambient.w > 4.5f;\n    int param_1 = _1088;\n    float4 _1096 = fa_light_texel(param_1);\n    int param_2 = _1088 + 1;\n    float4 _1101 = fa_light_texel(param_2);\n    float _1104 = _1101.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1116 = _1092 && (_1104 > 2.5f);\n    fa_light_is_area = _1116;\n    bool _1118 = _1104 < 0.5f;\n    float3 l;\n    if (_1118)\n    {\n        l = normalize(_1096.xyz);\n        if (_1092)\n        {\n            int param_3 = _1088 + 6;\n            float4 _1132 = fa_light_texel(param_3);\n            if (_1132.z > 0.5f)\n            {\n                int param_4 = _1088 + 4;\n                float4 _1142 = fa_light_texel(param_4);\n                int param_5 = _1088 + 5;\n                float4 _1147 = fa_light_texel(param_5);\n                float2 param_6 = _1132.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1142.xyz) * _1142.w, (-dot(world_pos, _1147.xyz)) * _1147.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1177 = _1096.xyz;\n        float3 _1179 = _1177 - world_pos;\n        float3 to_light = _1179;\n        float _1182 = length(_1179);\n        float reach = _1182;\n        bool front = true;\n        if (_1116)\n        {\n            int param_8 = _1088 + 7;\n            reach = max(_1182 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1088 + 4;\n            float4 _1206 = fa_light_texel(param_9);\n            int param_10 = _1088 + 5;\n            float4 _1211 = fa_light_texel(param_10);\n            int param_11 = _1088 + 6;\n            float4 _1216 = fa_light_texel(param_11);\n            float _1217 = _1216.w;\n            int param_12 = _1088 + 2;\n            float3 _1224 = normalize(fa_light_texel(param_12).xyz);\n            bool _1226 = _1217 > 1.5f;\n            bool _1234;\n            if (!_1226)\n            {\n                _1234 = dot(_1224, to_light) < 0.0f;\n            }\n            else\n            {\n                _1234 = _1226;\n            }\n            front = _1234;\n            float3 r = 0.0f.xxx;\n            bool _1241 = _735_fa_stereo_px.x > 0.0f;\n            bool _1252;\n            if (_1241)\n            {\n                _1252 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n            }\n            else\n            {\n                _1252 = _1241;\n            }\n            float4 _1253;\n            if (_1252)\n            {\n                _1253 = _735_fa_camera_pos_r;\n            }\n            else\n            {\n                _1253 = _735_fa_camera_pos;\n            }\n            float3 _1266 = _1253.xyz - world_pos;\n            bool _1270 = dot(n, n) > 0.5f;\n            bool _1278;\n            if (_1270)\n            {\n                _1278 = dot(_1266, _1266) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1278 = _1270;\n            }\n            if (_1278)\n            {\n                r = reflect(-normalize(_1266), normalize(n));\n            }\n            float3 param_13 = _1177;\n            float3 param_14 = _1224;\n            float3 param_15 = _1206.xyz;\n            float3 param_16 = _1211.xyz;\n            float param_17 = _1206.w;\n            float param_18 = _1211.w;\n            float param_19 = _1217;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1314 = length(to_light);\n        dist = _1314;\n        l = to_light / max(_1314, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1328 = reach / max(_1096.w, 0.001000000047497451305389404296875f);\n        float _1334 = clamp(1.0f - (_1328 * _1328), 0.0f, 1.0f);\n        float _1336;\n        if (front)\n        {\n            _1336 = _1334 * _1334;\n        }\n        else\n        {\n            _1336 = 0.0f;\n        }\n        atten = _1336;\n        bool _1347 = _1104 < 2.5f;\n        if ((_1104 > 1.5f) && _1347)\n        {\n            int param_22 = _1088 + 2;\n            float4 _1355 = fa_light_texel(param_22);\n            float _1365 = _1355.w;\n            int param_23 = _1088 + 3;\n            float4 _1370 = fa_light_texel(param_23);\n            float _1371 = _1370.x;\n            float cos_inner = _1371;\n            if (_1371 > 1.5f)\n            {\n                cos_inner = lerp(_1365, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1365, cos_inner, dot(-l, normalize(_1355.xyz)));\n        }\n        if (_1092 && (_1104 < 1.5f))\n        {\n            int param_24 = _1088 + 6;\n            float4 _1395 = fa_light_texel(param_24);\n            if (_1395.z > 0.5f)\n            {\n                float3 _1403 = -to_light;\n                int param_25 = _1088 + 4;\n                int param_26 = _1088 + 5;\n                float3 _1417 = fa_light_texel(param_25).xyz;\n                float3 _1421 = fa_light_texel(param_26).xyz;\n                float3 _1430 = float3(dot(_1403, _1417), dot(_1403, _1421), dot(_1403, cross(_1417, _1421)));\n                float3 param_27 = _1430;\n                int _1434 = fa_cube_face(param_27);\n                int param_28 = _1434;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1461 = float2(dot(_1430, cross(param_29, param_30)), dot(_1430, param_30)) / max(dot(_1430, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1465 = _1434 / 3;\n                float2 param_31 = _1395.xy + (float2(float(_1434 - (_1465 * 3)), float(_1465)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1461.x), 0.5f - (0.5f * _1461.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1088 + 7;\n            float4 _1495 = fa_light_texel(param_33);\n            if (_1495.z > 0.5f)\n            {\n                int param_34 = _1088 + 2;\n                int param_35 = _1088 + 4;\n                int param_36 = _1088 + 5;\n                float2 param_37 = _1495.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1092 && _1347)\n            {\n                int param_42 = _1088 + 6;\n                float4 _1542 = fa_light_texel(param_42);\n                int param_43 = _1088 + 7;\n                float4 _1547 = fa_light_texel(param_43);\n                bool _1550 = _1542.z > 0.5f;\n                bool _1557;\n                if (!_1550)\n                {\n                    _1557 = _1547.z > 0.5f;\n                }\n                else\n                {\n                    _1557 = _1550;\n                }\n                if (_1557)\n                {\n                    int param_44 = _1088 + 2;\n                    float4 _1564 = fa_light_texel(param_44);\n                    float3 _1568 = normalize(_1564.xyz);\n                    int param_45 = _1088 + 4;\n                    float4 _1573 = fa_light_texel(param_45);\n                    int param_46 = _1088 + 5;\n                    float4 _1578 = fa_light_texel(param_46);\n                    if (_1550)\n                    {\n                        float3 _1586 = -to_light;\n                        float _1593 = _1564.w;\n                        float _1609 = 0.5f / max(dot(_1586, _1568) * (sqrt(max(1.0f - (_1593 * _1593), 0.0f)) / max(_1593, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1542.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1586, _1573.xyz) * _1609), 0.5f - (dot(_1586, _1578.xyz) * _1609));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1547.z > 0.5f)\n                    {\n                        float2 param_49 = _1547.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1568;\n                        float3 param_52 = _1573.xyz;\n                        float3 param_53 = _1578.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12069 = _1101.xyz * atten;\n    if (_1092)\n    {\n        _12069 *= fa_light_tint;\n    }\n    int _1678;\n    if (_1118)\n    {\n        _1678 = 0;\n    }\n    else\n    {\n        _1678 = ((_1104 > 1.5f) && (_1104 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12080 = { l, _12069, atten, 1.0f, dist, _1678 };\n    return _12080;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2432_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2479 = fa_shadow_depth(param, param_1);\n    float _2483;\n    if (conv.x < 0.5f)\n    {\n        _2483 = _2479;\n    }\n    else\n    {\n        _2483 = (conv.y * conv.z) / (conv.z - (_2479 * (conv.z - conv.y)));\n    }\n    return _2483;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2383;\n    if (gl_FragCoord.x >= _735_fa_stereo_px.x)\n    {\n        _2383 = _735_fa_stereo_px.x;\n    }\n    else\n    {\n        _2383 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2383, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2529 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2535 = float2(cos(_2529), sin(_2529));\n    float2 dir = _2535;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2544;\n        if (k < 0.0f)\n        {\n            _2544 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2544 = k;\n        }\n        float _2567 = clamp((_2544 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2585 = sqrt((float(i) + 0.5f) * 0.0625f) * _2567;\n            float2 param_3 = uv + (dir * (_2432_fa_shadow_bias.zw * _2585));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2599 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2599 < (zr - (_2585 * plane)))\n            {\n                sum += _2599;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2627 = sum / cnt;\n        float _2637;\n        if (k < 0.0f)\n        {\n            _2637 = (-k) / max(_2627, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2637 = k;\n        }\n        fa_shadow_want = ((max(zr - _2627, 0.0f) * unit) * _2637) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2535;\n    }\n    float lit = 0.0f;\n    int _2665 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2665; i_1++)\n    {\n        float _2684 = sqrt((float(i_1) + 0.5f) / float(_2665)) * radius;\n        float2 param_7 = uv + (dir * (_2432_fa_shadow_bias.zw * _2684));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2684 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2665);\n}\n\nfloat fa_vsm_sample(int level, float3 world, float3 n, float3 l)\n{\n    int param = level;\n    float4 _2901 = fa_vsm_texel(param);\n    int param_1 = 12;\n    float4 _2905 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    float4 _2909 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    float4 _2912 = fa_vsm_texel(param_3);\n    float _2917 = exp2(float(level));\n    float3 _2922 = _2905.xyz;\n    float3 _2926 = _2909.xyz;\n    float2 _2930 = _2901.xy;\n    float2 _2933 = (0.125f * _2917).xx;\n    float2 _2935 = floor((float2(dot(world, _2922), dot(world, _2926)) - _2930) / _2933);\n    float _2937 = _2935.x;\n    bool _2938 = _2937 < 0.0f;\n    bool _2945;\n    if (!_2938)\n    {\n        _2945 = _2935.y < 0.0f;\n    }\n    else\n    {\n        _2945 = _2938;\n    }\n    bool _2952;\n    if (!_2945)\n    {\n        _2952 = _2937 >= 64.0f;\n    }\n    else\n    {\n        _2952 = _2945;\n    }\n    bool _2959;\n    if (!_2952)\n    {\n        _2959 = _2935.y >= 64.0f;\n    }\n    else\n    {\n        _2959 = _2952;\n    }\n    if (_2959)\n    {\n        return -1.0f;\n    }\n    int2 _2973 = (int2(_2901.zw + 0.5f.xx) + int2(_2935)) & int2(63, 63);\n    int _2981 = (_2973.y * 64) + _2973.x;\n    int param_4 = (1024 * (1 + level)) + (_2981 >> 2);\n    float4 _2991 = fa_vsm_texel(param_4);\n    int _2994 = _2981 & 3;\n    float _2998;\n    if (_2994 == 0)\n    {\n        _2998 = _2991.x;\n    }\n    else\n    {\n        float _3006;\n        if (_2994 == 1)\n        {\n            _3006 = _2991.y;\n        }\n        else\n        {\n            float _3014;\n            if (_2994 == 2)\n            {\n                _3014 = _2991.z;\n            }\n            else\n            {\n                _3014 = _2991.w;\n            }\n            _3006 = _3014;\n        }\n        _2998 = _3006;\n    }\n    if (_2998 < 0.5f)\n    {\n        return -1.0f;\n    }\n    float _3034 = float(_2998 > 8191.5f);\n    int _3043 = int((_2998 - (_3034 * 8192.0f)) + 0.5f) - 1;\n    int _3048 = int(_2912.w + 0.5f);\n    int param_5 = 16;\n    float4 _3051 = fa_vsm_texel(param_5);\n    float _3055 = _2917 * 0.0009765625f;\n    float _3060 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3066 = sqrt(1.0f - (_3060 * _3060));\n    float _3072 = min(_3066 / max(_3060, 0.20000000298023223876953125f), 4.0f);\n    float _3077;\n    if (_2432_fa_shadow_bias.y > 0.0f)\n    {\n        _3077 = _2432_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3077 = _2917 * 0.00146484375f;\n    }\n    float3 _3093 = world + (n * (_3077 * _3066));\n    int _3123 = _3043 / _3048;\n    float2 _3139 = (float2(float(_3043 - (_3123 * _3048)), float(_3123)) * 136.0f) + float2(4.0f, 4.0f + _3051.w);\n    float2 _3145 = _3051.xy;\n    float _3170 = max(_3051.z, 0.001000000047497451305389404296875f);\n    float _3175;\n    if (_2432_fa_shadow_bias.x > 0.0f)\n    {\n        _3175 = _2432_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3175 = _2917 * 0.00146484375f;\n    }\n    fa_vsm_fresh = _3034;\n    float2 param_6 = (_3139 + clamp((((float2(dot(_3093, _2922), dot(_3093, _2926)) - _2930) / _2933) - _2935) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _3145;\n    float4 param_7 = float4((_3139 - 3.5f.xx) / _3145, (_3139 + 131.5f.xx) / _3145);\n    float param_8 = clamp((dot(_3093, _2912.xyz) - _2905.w) * _2909.w, 0.0f, 1.0f) - ((_3175 * (1.0f + (0.5f * _3072))) / _3170);\n    float param_9 = _3055;\n    float param_10 = _3170;\n    float param_11 = _3170 * 0.25f;\n    float param_12 = ((_3055 * min(_3072, 3.0f)) * 0.5f) / _3170;\n    float3 param_13 = 0.0f.xxx;\n    int param_14 = int(_2432_fa_shadow_cfg.z + 0.5f);\n    float param_15 = _2432_fa_shadow_cfg.w;\n    float _3237 = fa_shadow_filter(param_6, param_7, param_8, param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n    return _3237;\n}\n\nfloat fa_vsm_sun(float3 world, float3 n, float3 l)\n{\n    float _3249 = dot(world - _2432_fa_shadow_eye.xyz, _2432_fa_shadow_fwd.xyz);\n    if (_3249 > _2432_fa_shadow_split.x)\n    {\n        return 1.0f;\n    }\n    int param = 15;\n    float4 _3261 = fa_vsm_texel(param);\n    int _3266 = int(_3261.w + 0.5f);\n    float _3281 = log2(max(((_3261.x * _3249) + _3261.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _3261.z;\n    int _3287 = clamp(int(floor(_3281)), 0, _3266);\n    bool _3299 = _3287 < _3266;\n    float _3301;\n    if (((_2432_fa_shadow_cfg.y > 0.0f) && (_3281 > 0.0f)) && _3299)\n    {\n        _3301 = clamp((frac(_3281) - (1.0f - _2432_fa_shadow_cfg.y)) / _2432_fa_shadow_cfg.y, 0.0f, 1.0f);\n    }\n    else\n    {\n        _3301 = 0.0f;\n    }\n    bool _3323 = (int(_2432_fa_shadow_cfg.z + 0.5f) == 2) && _3299;\n    bool wide = _3323;\n    int _3326;\n    if (_3323)\n    {\n        _3326 = min((_3287 + 2), _3266);\n    }\n    else\n    {\n        _3326 = _3287;\n    }\n    int level = _3326;\n    fa_shadow_rmax = 3.5f;\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int shown = -1;\n    float shown_fresh = 0.0f;\n    int _3342 = _3266 + 3;\n    for (int i = 0; i < _3342; i++)\n    {\n        if (level > _3266)\n        {\n            break;\n        }\n        int param_1 = level;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3367 = fa_vsm_sample(param_1, param_2, param_3, param_4);\n        if (wide)\n        {\n            wide = false;\n            bool _3377 = (_3367 >= 0.0f) && (_3367 < 1.0f);\n            bool _3388;\n            if (_3377)\n            {\n                _3388 = (fa_shadow_want * exp2(float(level - _3287))) > 3.5f;\n            }\n            else\n            {\n                _3388 = _3377;\n            }\n            if (!_3388)\n            {\n                level = _3287;\n                continue;\n            }\n            s = _3367;\n            shown = level;\n            shown_fresh = fa_vsm_fresh;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = _3367;\n            break;\n        }\n        if (_3367 < 0.0f)\n        {\n            level++;\n            continue;\n        }\n        s = _3367;\n        shown = level;\n        shown_fresh = fa_vsm_fresh;\n        if ((_3301 <= 0.0f) || (level != _3287))\n        {\n            break;\n        }\n        level++;\n    }\n    fa_shadow_rmax = 16.0f;\n    fa_vsm_level = shown;\n    fa_vsm_fresh = shown_fresh;\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (s2 >= 0.0f)\n    {\n        s = lerp(s, s2, _3301);\n    }\n    float _3448 = max(_2432_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2432_fa_shadow_split.x;\n    return lerp(s, 1.0f, clamp((_3249 - (_2432_fa_shadow_split.x - _3448)) / _3448, 0.0f, 1.0f));\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2422;\n    if (i == 0)\n    {\n        _2422 = _2432_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2438;\n        if (i == 1)\n        {\n            _2438 = _2432_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2446;\n            if (i == 2)\n            {\n                _2446 = _2432_fa_shadow_split.z;\n            }\n            else\n            {\n                _2446 = _2432_fa_shadow_split.w;\n            }\n            _2438 = _2446;\n        }\n        _2422 = _2438;\n    }\n    return _2422;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2730 = max(_2432_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2735 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2741 = sqrt(1.0f - (_2735 * _2735));\n    float _2749 = min(_2741 / max(_2735, 0.20000000298023223876953125f), 4.0f);\n    float _2754;\n    if (_2432_fa_shadow_bias.y > 0.0f)\n    {\n        _2754 = _2432_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2754 = 1.5f * _2432_fa_shadow_info[ci].x;\n    }\n    float4 _2779 = mul(float4(world + (n * (_2754 * _2741)), 1.0f), _2432_fa_shadow_mat[ci]);\n    float _2786 = _2779.x;\n    bool _2789 = _2786 < _2432_fa_shadow_rect[ci].x;\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2786 > _2432_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    bool _2807;\n    if (!_2798)\n    {\n        _2807 = _2779.y < _2432_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2807 = _2798;\n    }\n    bool _2816;\n    if (!_2807)\n    {\n        _2816 = _2779.y > _2432_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2816 = _2807;\n    }\n    bool _2823;\n    if (!_2816)\n    {\n        _2823 = _2779.z > 1.0f;\n    }\n    else\n    {\n        _2823 = _2816;\n    }\n    if (_2823)\n    {\n        return -1.0f;\n    }\n    float _2831;\n    if (_2432_fa_shadow_bias.x > 0.0f)\n    {\n        _2831 = _2432_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2831 = 1.5f * _2432_fa_shadow_info[ci].x;\n    }\n    float2 param = _2779.xy;\n    float4 param_1 = _2432_fa_shadow_rect[ci];\n    float param_2 = _2779.z - ((_2831 * (1.0f + (0.5f * _2749))) / _2730);\n    float param_3 = _2432_fa_shadow_info[ci].x;\n    float param_4 = _2730;\n    float param_5 = _2730 * 0.25f;\n    float param_6 = ((_2432_fa_shadow_info[ci].x * min(_2749, 3.0f)) * 0.5f) / _2730;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2432_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2432_fa_shadow_cfg.w;\n    float _2884 = fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n    return _2884;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_735_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3783 = int(_2432_fa_shadow_cfg.x + 0.5f);\n    if (_3783 < 1)\n    {\n        return 1.0f;\n    }\n    if (_2432_fa_shadow_lcfg.y > 0.5f)\n    {\n        float3 param = world;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _3800 = fa_vsm_sun(param, param_1, param_2);\n        return _3800;\n    }\n    float _3811 = dot(world - _2432_fa_shadow_eye.xyz, _2432_fa_shadow_fwd.xyz);\n    int param_3 = _3783 - 1;\n    if (_3811 > fa_shadow_split_at(param_3))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3823 = _3783 > 1;\n    bool _3830;\n    if (_3823)\n    {\n        _3830 = _3811 > _2432_fa_shadow_split.x;\n    }\n    else\n    {\n        _3830 = _3823;\n    }\n    if (_3830)\n    {\n        ci = 1;\n    }\n    bool _3834 = _3783 > 2;\n    bool _3841;\n    if (_3834)\n    {\n        _3841 = _3811 > _2432_fa_shadow_split.y;\n    }\n    else\n    {\n        _3841 = _3834;\n    }\n    if (_3841)\n    {\n        ci = 2;\n    }\n    bool _3845 = _3783 > 3;\n    bool _3852;\n    if (_3845)\n    {\n        _3852 = _3811 > _2432_fa_shadow_split.z;\n    }\n    else\n    {\n        _3852 = _3845;\n    }\n    if (_3852)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3863 = min(_3783, 4);\n    float _3904;\n    for (int c = ci; c < _3863; c++)\n    {\n        int param_4 = c;\n        float3 param_5 = world;\n        float3 param_6 = n;\n        float3 param_7 = l;\n        float _3883 = fa_shadow_cascade(param_4, param_5, param_6, param_7);\n        if (s >= 0.0f)\n        {\n            s2 = _3883;\n            break;\n        }\n        if (_3883 < 0.0f)\n        {\n            continue;\n        }\n        s = _3883;\n        ci = c;\n        if (_2432_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_8 = ci - 1;\n                _3904 = fa_shadow_split_at(param_8);\n            }\n            else\n            {\n                _3904 = _2432_fa_shadow_fwd.w;\n            }\n            int param_9 = ci;\n            float _3923 = _2432_fa_shadow_cfg.y * max(fa_shadow_split_at(param_9) - _3904, 9.9999997473787516355514526367188e-05f);\n            int param_10 = ci;\n            t = clamp((_3811 - (fa_shadow_split_at(param_10) - _3923)) / _3923, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3955;\n        if ((ci + 1) < _3783)\n        {\n            _3955 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3955 = 1.0f;\n        }\n        s = lerp(s, _3955, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4124 = _735_fa_ct_b.y > 0.5f;\n    bool _4130;\n    if (_4124)\n    {\n        _4130 = _735_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4130 = _4124;\n    }\n    if (_4130)\n    {\n        float _4144 = dot(_735_fa_ct_fwd.xyz, fa_world_pos) + _735_fa_ct_fwd.w;\n        float4 _4152 = float4(fa_world_pos, 1.0f);\n        float _4158 = dot(_735_fa_ct_vpw, _4152);\n        if (_4158 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4177 = float2(dot(_735_fa_ct_vpx, _4152), dot(_735_fa_ct_vpy, _4152)) / _4158.xx;\n            float _4182 = (_4177.x * 0.5f) + 0.5f;\n            float _4186;\n            if (_735_fa_ct_a.y > 0.5f)\n            {\n                _4186 = (_4177.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4186 = 0.5f - (_4177.y * 0.5f);\n            }\n            bool _4202 = _4182 >= 0.0f;\n            bool _4208;\n            if (_4202)\n            {\n                _4208 = _4182 < 1.0f;\n            }\n            else\n            {\n                _4208 = _4202;\n            }\n            bool _4214;\n            if (_4208)\n            {\n                _4214 = _4186 >= 0.0f;\n            }\n            else\n            {\n                _4214 = _4208;\n            }\n            bool _4220;\n            if (_4214)\n            {\n                _4220 = _4186 < 1.0f;\n            }\n            else\n            {\n                _4220 = _4214;\n            }\n            if (_4220)\n            {\n                float4 _4245 = fa_screen_tex.Load(int3(clamp(int2(float2(_4182, _4186) * _735_fa_ct_a.zw), int2(0, 0), int2(_735_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4248 = _4245.w > 0.5f;\n                bool _4264;\n                if (_4248)\n                {\n                    _4264 = abs(_4144 - _4245.x) <= (((0.00200000009499490261077880859375f * _4144) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4264 = _4248;\n                }\n                if (_4264)\n                {\n                    rt_hit = true;\n                    rt_vis = _4245.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4271 = !rt_hit;\n    bool _4278;\n    if (!_4271)\n    {\n        _4278 = _735_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4278 = _4271;\n    }\n    if (_4278)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4287 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4287;\n    }\n    if (rt_hit)\n    {\n        float _4294;\n        if (_735_fa_ct_b.z > 0.5f)\n        {\n            _4294 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4294 = rt_vis;\n        }\n        return _4294;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4317 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4320 = _4317.w > 0.5f;\n    bool _4330;\n    if (_4320)\n    {\n        _4330 = abs(d - _4317.x) <= tol;\n    }\n    else\n    {\n        _4330 = _4320;\n    }\n    if (_4330)\n    {\n        best = min(best, mod(floor(_4317.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3463 = _735_fa_pbr.z < 0.5f;\n    bool _3470;\n    if (!_3463)\n    {\n        _3470 = _2432_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3470 = _3463;\n    }\n    if (_3470)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2432_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3483 = fa_light_texel(param);\n    float _3484 = _3483.x;\n    if (_3484 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3493 = int(_3484 + 0.5f);\n    int param_1 = _3493;\n    float4 _3497 = fa_light_texel(param_1);\n    int param_2 = _3493 + 1;\n    float4 _3502 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3505 = _3497.y;\n    if (_3505 > 0.0f)\n    {\n        float _3522 = 1.0f - smoothstep(0.75f * _3505, _3505, length(world - _2432_fa_shadow_eye.xyz));\n        fade = _3522;\n        if (_3522 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_3497.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3546 = (_3493 + 2) + (face * 6);\n    int param_4 = _3546;\n    int param_5 = _3546 + 1;\n    int param_6 = _3546 + 3;\n    float4 _3560 = fa_light_texel(param_6);\n    int param_7 = _3546 + 4;\n    float4 _3565 = fa_light_texel(param_7);\n    int param_8 = _3546 + 5;\n    float4 _3570 = fa_light_texel(param_8);\n    float _3582 = _3570.x * max(dot(_3560, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3587 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3610 = clamp(dot(n, _3560.xyz), -1.0f, 1.0f);\n    float _3629 = min(sqrt(1.0f - (_3610 * _3610)) / max(abs(dot(n, world - lpos)) / max(dot(_3560, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3632 = _3502.y;\n    float _3634;\n    if (_3632 > 0.0f)\n    {\n        _3634 = _3632;\n    }\n    else\n    {\n        _3634 = 1.5f * _3582;\n    }\n    float4 _3654 = float4(world + (n * (_3634 * sqrt(1.0f - (_3587 * _3587)))), 1.0f);\n    float _3658 = dot(_3560, _3654);\n    float _3661 = _3570.y;\n    if (_3658 < _3661)\n    {\n        return 1.0f;\n    }\n    float2 _3676 = float2(dot(fa_light_texel(param_4), _3654), dot(fa_light_texel(param_5), _3654)) / _3658.xx;\n    float _3678 = _3676.x;\n    bool _3681 = _3678 < _3565.x;\n    bool _3690;\n    if (!_3681)\n    {\n        _3690 = _3678 > _3565.z;\n    }\n    else\n    {\n        _3690 = _3681;\n    }\n    bool _3699;\n    if (!_3690)\n    {\n        _3699 = _3676.y < _3565.y;\n    }\n    else\n    {\n        _3699 = _3690;\n    }\n    bool _3708;\n    if (!_3699)\n    {\n        _3708 = _3676.y > _3565.w;\n    }\n    else\n    {\n        _3708 = _3699;\n    }\n    if (_3708)\n    {\n        return 1.0f;\n    }\n    float _3714 = _3502.x;\n    float _3716;\n    if (_3714 > 0.0f)\n    {\n        _3716 = _3714;\n    }\n    else\n    {\n        _3716 = 1.5f * _3582;\n    }\n    float2 param_9 = _3676;\n    float4 param_10 = _3565;\n    float param_11 = _3658 - (_3716 * (1.0f + (0.5f * _3629)));\n    float param_12 = _3582;\n    float param_13 = 1.0f;\n    float param_14 = _3570.z * 0.25f;\n    float param_15 = (_3582 * min(_3629, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3661, _3570.z);\n    int param_17 = int(_3497.z + 0.5f);\n    float param_18 = _3497.w;\n    float _3767 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return lerp(1.0f, _3767, fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4350 = _735_fa_ct_b.w > 0.5f;\n    bool _4356;\n    if (_4350)\n    {\n        _4356 = _735_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4356 = _4350;\n    }\n    bool _4362;\n    if (_4356)\n    {\n        _4362 = _2432_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4362 = _4356;\n    }\n    if (_4362)\n    {\n        int param = (int(_2432_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4374 = fa_light_texel(param);\n        float _4375 = _4374.z;\n        if (_4375 > 0.5f)\n        {\n            traced = true;\n            float _4388 = dot(_735_fa_ct_fwd.xyz, world) + _735_fa_ct_fwd.w;\n            float _4394 = ((0.00200000009499490261077880859375f * _4388) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _4400 = float4(world, 1.0f);\n            float _4405 = dot(_735_fa_ct_vpw, _4400);\n            if (_4405 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4422 = float2(dot(_735_fa_ct_vpx, _4400), dot(_735_fa_ct_vpy, _4400)) / _4405.xx;\n                float _4427 = (_4422.x * 0.5f) + 0.5f;\n                float _4431;\n                if (_735_fa_ct_a.y > 0.5f)\n                {\n                    _4431 = (_4422.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4431 = 0.5f - (_4422.y * 0.5f);\n                }\n                bool _4447 = _4427 >= 0.0f;\n                bool _4453;\n                if (_4447)\n                {\n                    _4453 = _4427 < 1.0f;\n                }\n                else\n                {\n                    _4453 = _4447;\n                }\n                bool _4459;\n                if (_4453)\n                {\n                    _4459 = _4431 >= 0.0f;\n                }\n                else\n                {\n                    _4459 = _4453;\n                }\n                bool _4465;\n                if (_4459)\n                {\n                    _4465 = _4431 < 1.0f;\n                }\n                else\n                {\n                    _4465 = _4459;\n                }\n                if (_4465)\n                {\n                    int2 _4472 = int2(_735_fa_ct_a.zw);\n                    int2 _4483 = clamp(int2(float2(_4427, _4431) * _735_fa_ct_a.zw), int2(0, 0), _4472 - int2(1, 1));\n                    float _4487;\n                    if (_4375 < 1.5f)\n                    {\n                        _4487 = 1.0f;\n                    }\n                    else\n                    {\n                        _4487 = (_4375 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4502 = fa_screen_tex.Load(int3(_4483, 0));\n                    bool _4505 = _4502.w > 0.5f;\n                    bool _4515;\n                    if (_4505)\n                    {\n                        _4515 = abs(_4388 - _4502.x) <= _4394;\n                    }\n                    else\n                    {\n                        _4515 = _4505;\n                    }\n                    if (_4515)\n                    {\n                        best = mod(floor(_4502.z / _4487), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4483 + int2(-1, -1);\n                        int2 param_2 = _4472;\n                        float param_3 = _4388;\n                        float param_4 = _4394;\n                        float param_5 = _4487;\n                        float param_6 = best;\n                        float _4540 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4540;\n                        int2 param_7 = _4483 + int2(0, -1);\n                        int2 param_8 = _4472;\n                        float param_9 = _4388;\n                        float param_10 = _4394;\n                        float param_11 = _4487;\n                        float param_12 = _4540;\n                        float _4555 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4555;\n                        int2 param_13 = _4483 + int2(1, -1);\n                        int2 param_14 = _4472;\n                        float param_15 = _4388;\n                        float param_16 = _4394;\n                        float param_17 = _4487;\n                        float param_18 = _4555;\n                        float _4570 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4570;\n                        int2 param_19 = _4483 + int2(-1, 0);\n                        int2 param_20 = _4472;\n                        float param_21 = _4388;\n                        float param_22 = _4394;\n                        float param_23 = _4487;\n                        float param_24 = _4570;\n                        float _4585 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4585;\n                        int2 param_25 = _4483 + int2(1, 0);\n                        int2 param_26 = _4472;\n                        float param_27 = _4388;\n                        float param_28 = _4394;\n                        float param_29 = _4487;\n                        float param_30 = _4585;\n                        float _4600 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4600;\n                        int2 param_31 = _4483 + int2(-1, 1);\n                        int2 param_32 = _4472;\n                        float param_33 = _4388;\n                        float param_34 = _4394;\n                        float param_35 = _4487;\n                        float param_36 = _4600;\n                        float _4615 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4615;\n                        int2 param_37 = _4483 + int2(0, 1);\n                        int2 param_38 = _4472;\n                        float param_39 = _4388;\n                        float param_40 = _4394;\n                        float param_41 = _4487;\n                        float param_42 = _4615;\n                        float _4630 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4630;\n                        int2 param_43 = _4483 + int2(1, 1);\n                        int2 param_44 = _4472;\n                        float param_45 = _4388;\n                        float param_46 = _4394;\n                        float param_47 = _4487;\n                        float param_48 = _4630;\n                        float _4645 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4645;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4648 = !traced;\n    bool _4655;\n    if (!_4648)\n    {\n        _4655 = _735_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4655 = _4648;\n    }\n    if (_4655)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _4668 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4668;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6802 = _735_fa_ct_a.x < 0.5f;\n    bool _6809;\n    if (!_6802)\n    {\n        _6809 = _2432_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6809 = _6802;\n    }\n    if (_6809)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2432_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6822 = fa_light_texel(param);\n    float _6823 = _6822.y;\n    float len = _6823;\n    if (_6823 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6833 = _735_fa_stereo_px.x > 0.0f;\n    bool _6841;\n    if (_6833)\n    {\n        _6841 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n    }\n    else\n    {\n        _6841 = _6833;\n    }\n    float4 _6842;\n    if (_6841)\n    {\n        _6842 = _735_fa_camera_pos_r;\n    }\n    else\n    {\n        _6842 = _735_fa_camera_pos;\n    }\n    float _6853 = length(world - _6842.xyz);\n    float _6862 = 1.0f - smoothstep(0.5f * _735_fa_ct_b.x, _735_fa_ct_b.x, _6853);\n    if (_6862 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6868 = len;\n    float _6871 = min(_6868, 0.89999997615814208984375f * dist);\n    len = _6871;\n    float _6876 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6853);\n    float _6881 = _6876 + (0.5f * _6871);\n    float3 _6887 = world + (gn * _6876);\n    float _6889 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6950;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6904 = (float(k) + _6889) * 0.083333335816860198974609375f;\n        float3 _6912 = _6887 + (l * (_6904 * len));\n        float4 _6918 = float4(_6912, 1.0f);\n        float _6923 = dot(_735_fa_ct_vpw, _6918);\n        if (_6923 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6941 = float2(dot(_735_fa_ct_vpx, _6918), dot(_735_fa_ct_vpy, _6918)) / _6923.xx;\n        float _6945 = _6941.x * 0.5f;\n        float _6946 = _6945 + 0.5f;\n        if (_735_fa_ct_a.y > 0.5f)\n        {\n            _6950 = (_6941.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6950 = 0.5f - (_6941.y * 0.5f);\n        }\n        bool _6966 = _6946 < 0.0f;\n        bool _6973;\n        if (!_6966)\n        {\n            _6973 = _6946 >= 1.0f;\n        }\n        else\n        {\n            _6973 = _6966;\n        }\n        bool _6980;\n        if (!_6973)\n        {\n            _6980 = _6950 < 0.0f;\n        }\n        else\n        {\n            _6980 = _6973;\n        }\n        bool _6987;\n        if (!_6980)\n        {\n            _6987 = _6950 >= 1.0f;\n        }\n        else\n        {\n            _6987 = _6980;\n        }\n        if (_6987)\n        {\n            break;\n        }\n        float4 _7011 = fa_screen_tex.Load(int3(clamp(int2(float2(_6946, _6950) * _735_fa_ct_a.zw), int2(0, 0), int2(_735_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7011.w < 0.5f)\n        {\n            continue;\n        }\n        float _7029 = (dot(_735_fa_ct_fwd.xyz, _6912) + _735_fa_ct_fwd.w) - _7011.x;\n        if ((_7029 > _6876) && (_7029 < _6881))\n        {\n            occ = max(occ, (1.0f - (_6904 * _6904)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6946, 0.5f - _6945), min(_6950, 1.0f - _6950))));\n        }\n    }\n    return 1.0f - (occ * _6862);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7689 = fa_baked_keep(param);\n    if (_7689 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12150 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12150;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7715 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12152 = _7715.color;\n    float _12153 = _7715.attenuation;\n    float _12154 = _7715.shadow;\n    bool _7718 = _7715.type == 0;\n    if (_7718 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7715.direction;\n        float _7729 = fa_shadow_factor(param_5, param_6);\n        _12154 = _7729;\n        _12152 *= _7729;\n    }\n    else\n    {\n        bool _7740 = _7715.type != 0;\n        bool _7746;\n        if (_7740)\n        {\n            _7746 = _12153 > 0.0f;\n        }\n        else\n        {\n            _7746 = _7740;\n        }\n        if (_7746)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7715.direction;\n            float _7765 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12154 = _7765;\n            _12152 *= _7765;\n        }\n    }\n    bool _7775 = _735_fa_ct_a.x > 0.5f;\n    bool _7781;\n    if (_7775)\n    {\n        _7781 = _12153 > 0.0f;\n    }\n    else\n    {\n        _7781 = _7775;\n    }\n    if (_7781)\n    {\n        float _7788;\n        if (_7718)\n        {\n            _7788 = 1000000000.0f;\n        }\n        else\n        {\n            _7788 = _7715._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7715.direction;\n        float param_18 = _7788;\n        float _7806 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12154 *= _7806;\n        _12152 *= _7806;\n    }\n    float _7819 = _12153;\n    float _7820 = _7819 * _7689;\n    _12153 = _7820;\n    float3 _7824 = _12152;\n    float3 _7825 = _7824 * _7689;\n    _12152 = _7825;\n    LightSample _12169 = { _7715.direction, _7825, _7820, _12154, _7715._distance, _7715.type };\n    return _12169;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7896 = v - (n * dot(v, n));\n    float3 t = _7896;\n    float _7900 = dot(_7896, _7896);\n    float l2 = _7900;\n    if (_7900 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7910;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7910 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7910 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7910;\n        l2 = dot(_7910, _7910);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _8297;\n    if ((j == 0) || (j == 7))\n    {\n        _8297 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8307;\n        if ((j == 3) || (j == 4))\n        {\n            _8307 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8307 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8297 = _8307;\n    }\n    float _8328;\n    if ((j == 1) || (j == 2))\n    {\n        _8328 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8337;\n        if ((j == 5) || (j == 6))\n        {\n            _8337 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8337 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8328 = _8337;\n    }\n    return (pc + (ex * _8297)) + (ey * _8328);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7945 = dot(a, a);\n    float _7949 = dot(b, b);\n    if ((_7945 < 1.0000000195414813782625560981111e-24f) || (_7949 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7963 = a * rsqrt(_7945);\n    float3 _7968 = b * rsqrt(_7949);\n    float _7972 = dot(_7963, _7968);\n    float _7975 = abs(_7972);\n    float g = (((((((((((0.0416471660137176513671875f * _7975) - 0.1924748718738555908203125f) * _7975) + 0.4179156124591827392578125f) * _7975) - 0.616057217121124267578125f) * _7975) + 0.777722418308258056640625f) * _7975) - 0.999542415142059326171875f) * _7975) + 1.570791721343994140625f;\n    if (_7972 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7972 * _7972), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7963, _7968) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8032 = a.z > 0.0f;\n    bool _8036 = b.z > 0.0f;\n    if (_8032 && _8036)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8032 != _8036)\n        {\n            float3 _8071 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8071.z = 0.0f;\n            if (_8032)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8071;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8071;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8071;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8071;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _8120 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _8146 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _8172 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _8198 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _8120;\n    float3 param_1 = _8146;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _8146;\n    float3 param_7 = _8172;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _8172;\n    float3 param_13 = _8198;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _8198;\n    float3 param_19 = _8120;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _8366 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _8384;\n    for (int k = 0; k < (2 * _8366); k++)\n    {\n        bool _8381 = k >= _8366;\n        if (_8381)\n        {\n            _8384 = k - _8366;\n        }\n        else\n        {\n            _8384 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8366 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8430 = 2 * _8384;\n            int param_4 = _8430 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8430 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8430 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _8467 = _8381.xxxx;\n        float4 param_16 = float4(_8467.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _8467.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _8467.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _8467.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8478 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8381)\n        {\n            float2 _12442 = sum;\n            _12442.y = _12442.y + _8478;\n            sum = _12442;\n        }\n        else\n        {\n            float2 _12445 = sum;\n            _12445.x = _12445.x + _8478;\n            sum = _12445;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8502 = fa_light_base(param);\n    int param_1 = _8502;\n    int param_2 = _8502 + 1;\n    int param_3 = _8502 + 2;\n    int param_4 = _8502 + 4;\n    float4 _8524 = fa_light_texel(param_4);\n    int param_5 = _8502 + 5;\n    float4 _8529 = fa_light_texel(param_5);\n    int param_6 = _8502 + 6;\n    float4 _8534 = fa_light_texel(param_6);\n    float _8535 = _8534.w;\n    float3 _8540 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8542 = _8535 < 1.5f;\n    bool _8549;\n    if (_8542)\n    {\n        _8549 = dot(normalize(fa_light_texel(param_3).xyz), _8540) >= 0.0f;\n    }\n    else\n    {\n        _8549 = _8542;\n    }\n    if (_8549)\n    {\n        return 0.0f.xxx;\n    }\n    bool _8558 = (_8535 > 0.5f) && _8542;\n    float _8562 = _8558 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8565 = _8524.xyz;\n    float _8567 = _8524.w;\n    float3 _8573 = _8529.xyz;\n    float _8575 = _8529.w;\n    float3 up = _8573 * (_8575 * _8562);\n    float _8581;\n    if (_8558)\n    {\n        _8581 = (3.1415927410125732421875f * _8567) * _8567;\n    }\n    else\n    {\n        _8581 = (4.0f * _8567) * _8575;\n    }\n    if (_8535 > 1.5f)\n    {\n        float3 _8607 = cross(_8565, -_8540);\n        float3 perp = _8607;\n        float _8611 = dot(_8607, _8607);\n        float3 _8614;\n        if (_8611 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8614 = perp * rsqrt(_8611);\n        }\n        else\n        {\n            _8614 = _8573;\n        }\n        perp = _8614;\n        up = _8614 * _8575;\n    }\n    float _8635 = max(_8581, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8645 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8645;\n    float3 param_10 = n;\n    float3 param_11 = _8540;\n    float3 param_12 = _8645;\n    float3 param_13 = n;\n    float3 param_14 = _8565 * (_8567 * _8562);\n    float3 param_15 = _8645;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8676 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8676;\n    float2 param_21 = _8676 + float2(64.0f, 0.0f);\n    float4 _8686 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8535;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8698 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8698.x) + (((f0 * _8686.x) + ((f90.xxx - f0) * _8686.y)) * _8698.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_8540, _8540)) + _8635) / _8635) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6413 = 1.0f / alpha;\n    return ((2.0f + _6413) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _6413)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _6448 = max(dot(L.nc, l), 0.0f);\n    float _6454 = max(dot(L.nc, h), 0.0f);\n    float _6463 = ((_6454 * _6454) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _6463) * _6463)) * (0.5f / max(lerp((2.0f * _6448) * L.coat_ndv, _6448 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _6448)) * _6448;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8735;\n    if (L.sheen_on)\n    {\n        _8735 = L.sheen_scale;\n    }\n    else\n    {\n        _8735 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8735);\n    float3 _8748 = normalize(l + v);\n    int param = li;\n    float3 _8759 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8768 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8748), 0.0f);\n        float param_3 = _8768;\n        float param_4 = ndv;\n        result += ((L.sheen * _8759) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8768)) * _8768) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8748;\n        float param_8 = max(dot(v, _8748), 0.0f);\n        result += (_8759 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6316 = tdh / at;\n    float _6320 = bdh / ab;\n    float _6332 = ((_6316 * _6316) + (_6320 * _6320)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _6332) * _6332);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _6516 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _6520 = max(_6516 * 0.25f, 1.0f);\n    float _6542 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6546 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _6542) * pow(sqrt(max(1.0f - (_6542 * _6542), 0.0f)), _6516)) * (_6516 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _6546) * pow(sqrt(max(1.0f - (_6546 * _6546), 0.0f)), _6520)) * (_6520 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6593 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6606 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6672 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6672) * _6672);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6606 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6593);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6606;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6606 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6593, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6593));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5580 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5583 = _5580.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5583 * _5583, exp2((-9.27999973297119140625f) * ndv)) * _5583) + _5580.y)) + _5580.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5013 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5020 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5027 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5033 = dot(bx.xyz, d);\n    float _5037 = dot(by.xyz, d);\n    float _5041 = dot(bz.xyz, d);\n    float _5047;\n    if (_5033 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5047 = (1.0f - _5013) / _5033;\n    }\n    else\n    {\n        float _5061;\n        if (_5033 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5061 = ((-1.0f) - _5013) / _5033;\n        }\n        else\n        {\n            _5061 = 1000000015047466219876688855040.0f;\n        }\n        _5047 = _5061;\n    }\n    float tx = _5047;\n    float _5078;\n    if (_5037 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5078 = (1.0f - _5020) / _5037;\n    }\n    else\n    {\n        float _5091;\n        if (_5037 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5091 = ((-1.0f) - _5020) / _5037;\n        }\n        else\n        {\n            _5091 = 1000000015047466219876688855040.0f;\n        }\n        _5078 = _5091;\n    }\n    float ty = _5078;\n    float _5107;\n    if (_5041 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5107 = (1.0f - _5027) / _5041;\n    }\n    else\n    {\n        float _5120;\n        if (_5041 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5120 = ((-1.0f) - _5027) / _5041;\n        }\n        else\n        {\n            _5120 = 1000000015047466219876688855040.0f;\n        }\n        _5107 = _5120;\n    }\n    float _5132 = tx;\n    float _5135 = (_5132 > 0.0f) ? _5132 : 1000000015047466219876688855040.0f;\n    tx = _5135;\n    float _5136 = ty;\n    float _5139 = (_5136 > 0.0f) ? _5136 : 1000000015047466219876688855040.0f;\n    ty = _5139;\n    float _5149 = min(_5135, min(_5139, (_5107 > 0.0f) ? _5107 : 1000000015047466219876688855040.0f));\n    if (_5149 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5165 = (fa_world_pos + (d * _5149)) - posw.xyz;\n    float3 _5170;\n    if (dot(_5165, _5165) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5170 = normalize(_5165);\n    }\n    else\n    {\n        _5170 = d;\n    }\n    return _5170;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4846;\n    if (lv == 0)\n    {\n        _4846 = 0.0f;\n    }\n    else\n    {\n        _4846 = res + 2.0f;\n    }\n    float _4856;\n    if (lv == 0)\n    {\n        _4856 = 0.0f;\n    }\n    else\n    {\n        _4856 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4846, _4856)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4902;\n    if (res > 64.5f)\n    {\n        _4902 = 5.0f;\n    }\n    else\n    {\n        _4902 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4917 = clamp(rough, 0.0f, 1.0f) * (_4902 - 1.0f);\n    int _4924 = int(min(floor(_4917), _4902 - 2.0f));\n    float _4929 = _4917 - float(_4924);\n    float3 param = d;\n    float2 _4933 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4924;\n    float2 param_4 = _4933;\n    float3 _4943 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4929 < 0.00200000009499490261077880859375f)\n    {\n        return _4943;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4924 + 1;\n    float2 param_8 = _4933;\n    return lerp(_4943, fa_probe_level(param_5, param_6, param_7, param_8), _4929.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5196 = (1.0f - _735_fa_rpa_tile.w) - _735_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5200 = _5196 > 0.0005000000237487256526947021484375f;\n    bool _5207;\n    if (_5200)\n    {\n        _5207 = _735_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5207 = _5200;\n    }\n    if (_5207)\n    {\n        float _5213 = rough * rough;\n        float _5242 = 0.60000002384185791015625f * _5213;\n        outc = lerp(lerp(_735_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_735_fa_env_horizon.xyz, _735_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5213)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5242, 0.0500000007450580596923828125f + _5242, d.y).xxx), ((_735_fa_env_sky.xyz + _735_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5213 * 0.60000002384185791015625f).xxx) * _5196;\n    }\n    float4 _5306;\n    float4 _5327;\n    float4 _5341;\n    float4 _5355;\n    float4 _5369;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _735_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5196;\n        bool _5296;\n        if (_5200)\n        {\n            _5296 = _735_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5296 = _5200;\n        }\n        bool run = _5296;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5306 = _735_fa_rpa_tile;\n            }\n            else\n            {\n                _5306 = _735_fa_rpb_tile;\n            }\n            origin = _5306.xy;\n            res = _5306.z;\n            wgt = _5306.w;\n            run = _5306.w > 0.0f;\n            if (t == 1)\n            {\n                _5327 = _735_fa_rpa_pos;\n            }\n            else\n            {\n                _5327 = _735_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5341 = _735_fa_rpa_bx;\n            }\n            else\n            {\n                _5341 = _735_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5355 = _735_fa_rpa_by;\n            }\n            else\n            {\n                _5355 = _735_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5369 = _735_fa_rpa_bz;\n            }\n            else\n            {\n                _5369 = _735_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5327;\n                float4 param_2 = _5341;\n                float4 param_3 = _5355;\n                float4 param_4 = _5369;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6136 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6136, _6136) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6136), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6164;\n            if (L.aniso >= 0.0f)\n            {\n                _6164 = L.b;\n            }\n            else\n            {\n                _6164 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6164, v), _6164), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6195 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6195.x) + (L.f90.xxx * _6195.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6265 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6265.x) + _6265.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_735_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_735_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7133 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7137 = fa_xm_origin(param_1);\n    float2 _7143 = (uv * _7133) - 0.5f.xx;\n    float2 _7146 = frac(_7143);\n    float2 _7149 = floor(_7143);\n    float2 param_2 = _7133;\n    float2 param_3 = _7137;\n    float2 param_4 = _7149;\n    float2 param_5 = _7133;\n    float2 param_6 = _7137;\n    float2 param_7 = _7149 + float2(1.0f, 0.0f);\n    float2 param_8 = _7133;\n    float2 param_9 = _7137;\n    float2 param_10 = _7149 + float2(0.0f, 1.0f);\n    float2 param_11 = _7133;\n    float2 param_12 = _7137;\n    float2 param_13 = _7149 + 1.0f.xx;\n    float3 _7191 = _7146.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7191), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7191), _7146.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _7210 = max(_735_fa_tr_b.w - 1.0f, 0.0f);\n    float _7214 = clamp(lod, 0.0f, _7210);\n    int _7218 = int(floor(_7214));\n    int param = _7218;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _7228 = float(_7218);\n    float _7229 = _7214 - _7228;\n    bool _7231 = _7229 > 0.001000000047497451305389404296875f;\n    bool _7238;\n    if (_7231)\n    {\n        _7238 = _7228 < _7210;\n    }\n    else\n    {\n        _7238 = _7231;\n    }\n    if (_7238)\n    {\n        int param_2 = _7218 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _7229.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7264 = fa_env_brdf(param, param_1);\n    float3 _7288 = ((1.0f.xxx - clamp((f0 * _7264.x) + (f90.xxx * _7264.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _7288;\n    float _7294 = max(s.thickness, 0.0f);\n    bool _7299 = _7294 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _7299)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _7294);\n    }\n    bool _7324 = _735_fa_tr_a.w > 1.5f;\n    bool _7330;\n    if (_7324)\n    {\n        _7330 = _735_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _7330 = _7324;\n    }\n    bool _7337;\n    if (!_7330)\n    {\n        _7337 = _735_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _7337 = _7330;\n    }\n    if (_7337)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _7352 = float4(fa_world_pos, 1.0f);\n    float _7357 = dot(_735_fa_ct_vpw, _7352);\n    float2 uv0 = 0.5f.xx;\n    if (_7357 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _7375 = float2(dot(_735_fa_ct_vpx, _7352), dot(_735_fa_ct_vpy, _7352)) / _7357.xx;\n        float _7383;\n        if (_735_fa_ct_a.y > 0.5f)\n        {\n            _7383 = (_7375.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7383 = 0.5f - (_7375.y * 0.5f);\n        }\n        uv0 = float2((_7375.x * 0.5f) + 0.5f, _7383);\n    }\n    if (_735_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _7404 = fa_xm_size(param_2);\n        float2 _7412 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _7404);\n        if (fa_screen_tex.Load(int3(int2(_7412), 0)).w > 0.5f)\n        {\n            int _7432 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7455 = abs(dx) > _7432;\n                    bool _7463;\n                    if (!_7455)\n                    {\n                        _7463 = abs(dy) > _7432;\n                    }\n                    else\n                    {\n                        _7463 = _7455;\n                    }\n                    if (_7463)\n                    {\n                        continue;\n                    }\n                    float4 _7484 = fa_screen_tex.Load(int3(int2(clamp(_7412 + float2(float(dx), float(dy)), 0.0f.xx, _7404 - 1.0f.xx)), 0));\n                    if (_7484.w > 0.5f)\n                    {\n                        acc += _7484.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _7288 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_7299)\n    {\n        float4 _7532 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _7294), 1.0f);\n        float _7537 = dot(_735_fa_ct_vpw, _7532);\n        uv = 0.5f.xx;\n        if (_7537 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _7554 = float2(dot(_735_fa_ct_vpx, _7532), dot(_735_fa_ct_vpy, _7532)) / _7537.xx;\n            float _7562;\n            if (_735_fa_ct_a.y > 0.5f)\n            {\n                _7562 = (_7554.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _7562 = 0.5f - (_7554.y * 0.5f);\n            }\n            uv = float2((_7554.x * 0.5f) + 0.5f, _7562);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_735_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2432_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if (_2432_fa_shadow_lcfg.y > 0.5f)\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _3996 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _3999;\n            if (_3996 == 0)\n            {\n                _3999 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4007;\n                if (_3996 == 1)\n                {\n                    _4007 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4015;\n                    if (_3996 == 2)\n                    {\n                        _4015 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4023;\n                        if (_3996 == 3)\n                        {\n                            _4023 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4033 = (_3996 == 4).xxx;\n                            _4023 = float3(_4033.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4033.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4033.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4015 = _4023;\n                    }\n                    _4007 = _4015;\n                }\n                _3999 = _4007;\n            }\n            paint = lerp(_3999, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4055 = int(_2432_fa_shadow_cfg.x + 0.5f);\n    float _4065 = dot(world - _2432_fa_shadow_eye.xyz, _2432_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4068 = _4055 > 0;\n    bool _4077;\n    if (_4068)\n    {\n        int param = _4055 - 1;\n        _4077 = _4065 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4077 = _4068;\n    }\n    if (_4077)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4081 = _4055 > 1;\n        bool _4088;\n        if (_4081)\n        {\n            _4088 = _4065 > _2432_fa_shadow_split.x;\n        }\n        else\n        {\n            _4088 = _4081;\n        }\n        if (_4088)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4092 = _4055 > 2;\n        bool _4099;\n        if (_4092)\n        {\n            _4099 = _4065 > _2432_fa_shadow_split.y;\n        }\n        else\n        {\n            _4099 = _4092;\n        }\n        if (_4099)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4103 = _4055 > 3;\n        bool _4110;\n        if (_4103)\n        {\n            _4110 = _4065 > _2432_fa_shadow_split.z;\n        }\n        else\n        {\n            _4110 = _4103;\n        }\n        if (_4110)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8902 = int2(frag) & int2(3, 3);\n    int _8905 = _8902.x;\n    int _8908 = _8902.y;\n    int _8909 = _8908 & 1;\n    int _8922 = _8908 >> 1;\n    return (float((4 * ((2 * ((_8905 & 1) ^ _8909)) + _8909)) + ((2 * ((_8905 >> 1) ^ _8922)) + _8922)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8945 = _735_fa_retro.z > 0.5f;\n    if (_8945)\n    {\n        float3 param = c;\n        float3 _8950 = fa_linear_to_srgb(param);\n        c = _8950;\n    }\n    float _8955 = exp2(_735_fa_retro.x) - 1.0f;\n    float _8960;\n    if (_735_fa_retro.y > 0.5f)\n    {\n        float _8970;\n        if (gl_FragCoord.x >= _735_fa_stereo_px.x)\n        {\n            _8970 = _735_fa_stereo_px.x;\n        }\n        else\n        {\n            _8970 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8970, 0.0f);\n        _8960 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8960 = 0.5f;\n    }\n    c = floor((c * _8955) + _8960.xxx) / _8955.xxx;\n    if (_8945)\n    {\n        float3 param_2 = c;\n        float3 _9000 = fa_srgb_to_linear(param_2);\n        c = _9000;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11673 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11673 = -_11673;\n    }\n    float2 param = fa_uv;\n    float2 _10815 = fa_retro_uv(param);\n    bool _10822 = _735_fa_stereo_px.x > 0.0f;\n    bool _10830;\n    if (_10822)\n    {\n        _10830 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n    }\n    else\n    {\n        _10830 = _10822;\n    }\n    float4 _10831;\n    if (_10830)\n    {\n        _10831 = _735_fa_camera_pos_r;\n    }\n    else\n    {\n        _10831 = _735_fa_camera_pos;\n    }\n    float3 _10843 = normalize(_10831.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11686 = { fa_world_pos, _11673, fa_world_tangent, _10815, fa_vertex_color, _10843, gl_FrontFacing };\n    SurfaceInput param_2 = _11686;\n    Surface _10851 = fa_standard_surface(param_2);\n    float3 _11704 = _10851.albedo;\n    float _11705 = _10851.alpha;\n    float3 _11706 = _10851.normal;\n    float _11707 = _10851.metallic;\n    float _11708 = _10851.roughness;\n    float _11709 = _10851.occlusion;\n    float3 _11710 = _10851.emission;\n    float _11711 = _10851.clearcoat;\n    float _11712 = _10851.clearcoat_roughness;\n    float3 _11713 = _10851.sheen_color;\n    float _11714 = _10851.sheen_roughness;\n    float _11715 = _10851.anisotropy;\n    float _11716 = _10851.anisotropy_rotation;\n    float _11717 = _10851.specular;\n    float _11718 = _10851.ior;\n    float3 _11719 = _10851.specular_color;\n    float _11720 = _10851.transmission;\n    float _11721 = _10851.thickness;\n    float3 _11722 = _10851.attenuation_color;\n    float _11723 = _10851.attenuation_distance;\n    float _11724 = _10851.hair;\n    float _11725 = _10851.hair_shift;\n    float _11726 = _10851.hair_secondary_shift;\n    float3 _11727 = _10851.hair_secondary_color;\n    float _11728 = _10851.hair_wrap;\n    float2 _11729 = _10851.hair_flow;\n    SurfaceInput _11694 = { fa_world_pos, _11673, fa_world_tangent, _10815, fa_vertex_color, _10843, gl_FrontFacing };\n    SurfaceInput param_3 = _11694;\n    Surface param_4 = _10851;\n    surface(param_3, param_4);\n    _11704 = param_4.albedo;\n    _11705 = param_4.alpha;\n    _11706 = param_4.normal;\n    _11707 = param_4.metallic;\n    _11708 = param_4.roughness;\n    _11709 = param_4.occlusion;\n    _11710 = param_4.emission;\n    _11711 = param_4.clearcoat;\n    _11712 = param_4.clearcoat_roughness;\n    _11713 = param_4.sheen_color;\n    _11714 = param_4.sheen_roughness;\n    _11715 = param_4.anisotropy;\n    _11716 = param_4.anisotropy_rotation;\n    _11717 = param_4.specular;\n    _11718 = param_4.ior;\n    _11719 = param_4.specular_color;\n    _11720 = param_4.transmission;\n    _11721 = param_4.thickness;\n    _11722 = param_4.attenuation_color;\n    _11723 = param_4.attenuation_distance;\n    _11724 = param_4.hair;\n    _11725 = param_4.hair_shift;\n    _11726 = param_4.hair_secondary_shift;\n    _11727 = param_4.hair_secondary_color;\n    _11728 = param_4.hair_wrap;\n    _11729 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11673;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11704 = param_7;\n    _11706 = param_8;\n    if (_735_fa_emissive.w < 0.5f)\n    {\n        Surface _11835 = { _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725, _11726, _11727, _11728, _11729 };\n        Surface param_9 = _11835;\n        float3 param_10 = _11673;\n        fa_apply_weather(param_9, param_10);\n        _11704 = param_9.albedo;\n        _11705 = param_9.alpha;\n        _11706 = param_9.normal;\n        _11707 = param_9.metallic;\n        _11708 = param_9.roughness;\n        _11709 = param_9.occlusion;\n        _11710 = param_9.emission;\n        _11711 = param_9.clearcoat;\n        _11712 = param_9.clearcoat_roughness;\n        _11713 = param_9.sheen_color;\n        _11714 = param_9.sheen_roughness;\n        _11715 = param_9.anisotropy;\n        _11716 = param_9.anisotropy_rotation;\n        _11717 = param_9.specular;\n        _11718 = param_9.ior;\n        _11719 = param_9.specular_color;\n        _11720 = param_9.transmission;\n        _11721 = param_9.thickness;\n        _11722 = param_9.attenuation_color;\n        _11723 = param_9.attenuation_distance;\n        _11724 = param_9.hair;\n        _11725 = param_9.hair_shift;\n        _11726 = param_9.hair_secondary_shift;\n        _11727 = param_9.hair_secondary_color;\n        _11728 = param_9.hair_wrap;\n        _11729 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_735_fa_emissive.w > 0.5f)\n    {\n        result = _11704;\n    }\n    else\n    {\n        float3 _10903 = normalize(_11706);\n        float _10910 = clamp(_11707, 0.0f, 1.0f);\n        float _10914 = clamp(_11708, 0.0500000007450580596923828125f, 1.0f);\n        float _10918 = _10914 * _10914;\n        float _10922 = _10918 * _10918;\n        float _10927 = max(dot(_10903, _10843), 9.9999997473787516355514526367188e-05f);\n        float _10933 = 1.0f - _10910;\n        float _10934 = clamp(_11720, 0.0f, 1.0f) * _10933;\n        float3 _10943 = (_11704 * _10933) * (1.0f - _10934);\n        float3 _10950 = lerp(0.039999999105930328369140625f.xxx, _11704, _10910.xxx);\n        float3 f0 = _10950;\n        SurfaceInput _11702 = { fa_world_pos, _11673, fa_world_tangent, _10815, fa_vertex_color, _10843, gl_FrontFacing };\n        SurfaceInput param_11 = _11702;\n        Surface _11888 = { _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725, _11726, _11727, _11728, _11729 };\n        Surface param_12 = _11888;\n        float3 param_13 = _10903;\n        float3 param_14 = _10843;\n        float param_15 = _10910;\n        float param_16 = _10914;\n        float3 param_17 = _10950;\n        FaLayers _10966 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10903;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10943) * _11709;\n        if (_10966.on)\n        {\n            lit *= _10966.base_scale;\n        }\n        int _10988 = fa_cl_ndir + fa_cl_local;\n        float _11076;\n        for (int ln = 0; ln < _10988; ln++)\n        {\n            int param_19 = ln;\n            int _11001 = fa_cl_light(param_19);\n            int param_20 = _11001;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _11673;\n            bool _11014 = _735_fa_leaf_a.x > 0.0f;\n            bool _11021;\n            if (_11014)\n            {\n                int param_21 = _11001;\n                _11021 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _11021 = _11014;\n            }\n            if (_11021)\n            {\n                int param_22 = _11001;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _11673;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11001;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _11040 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11047 = dot(_10903, _11040.direction);\n            float _11048 = max(_11047, 0.0f);\n            float _11054 = _11040.attenuation * _11040.shadow;\n            float3 _11059 = normalize(_11040.direction + _10843);\n            float _11064 = max(dot(_10903, _11059), 0.0f);\n            float _11069 = max(dot(_10843, _11059), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10966.on)\n                {\n                    _11076 = _10966.f90;\n                }\n                else\n                {\n                    _11076 = 1.0f;\n                }\n                int param_28 = _11001;\n                float3 param_29 = fa_world_pos;\n                float3 param_30 = _10903;\n                float3 param_31 = _10843;\n                float3 param_32 = _10943;\n                float3 param_33 = f0;\n                float param_34 = _11076;\n                float param_35 = _10914;\n                float param_36 = _10927;\n                float param_37 = _11054;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10966.on)\n                {\n                    FaLayers param_38 = _10966;\n                    float3 param_39 = area;\n                    int param_40 = _11001;\n                    float3 param_41 = _10903;\n                    float3 param_42 = _10843;\n                    float3 param_43 = _11040.direction;\n                    float param_44 = _10927;\n                    float param_45 = _11054;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10966.on)\n                {\n                    FaLayers param_46 = _10966;\n                    float3 param_47 = _10943;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10903;\n                    float3 param_50 = _10843;\n                    float3 param_51 = _11040.direction;\n                    float3 param_52 = _11059;\n                    float param_53 = _11048;\n                    float param_54 = _10927;\n                    float param_55 = _11064;\n                    float param_56 = _11069;\n                    float param_57 = _10918;\n                    float param_58 = _10922;\n                    int param_59 = _11001;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11054));\n                }\n                else\n                {\n                    float _11178 = ((_11064 * _11064) * (_10922 - 1.0f)) + 1.0f;\n                    int param_60 = _11001;\n                    lit += (((_10943 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _11069, 5.0f))) * (((_10922 / ((3.1415927410125732421875f * _11178) * _11178)) * (0.5f / max(lerp((2.0f * _11048) * _10927, _11048 + _10927, _10918), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _11048))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11048 * _11054));\n                }\n            }\n            if (_11014 && (!fa_light_is_area))\n            {\n                float _11246 = clamp(-_11047, 0.0f, 1.0f);\n                if (_11246 > 0.0f)\n                {\n                    int param_61 = _11001;\n                    lit += (((_10943 * _735_fa_leaf_b.xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11054 * _11246) * pow(clamp(dot(_10843, -_11040.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _735_fa_leaf_a.y)) * _735_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10966;\n        float3 param_63 = _10903;\n        float3 param_64 = _10843;\n        float3 param_65 = f0;\n        float param_66 = _10914;\n        float param_67 = _11709;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10934 > 0.0f)\n        {\n            float _11307;\n            if (_10966.on)\n            {\n                _11307 = _10966.f90;\n            }\n            else\n            {\n                _11307 = 1.0f;\n            }\n            float _11315;\n            if (_10966.on)\n            {\n                _11315 = _10966.base_scale;\n            }\n            else\n            {\n                _11315 = 1.0f;\n            }\n            Surface _11915 = { _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725, _11726, _11727, _11728, _11729 };\n            Surface param_68 = _11915;\n            float3 param_69 = _10903;\n            float3 param_70 = _10843;\n            float param_71 = _10914;\n            float3 param_72 = f0;\n            float param_73 = _11307;\n            float param_74 = _11315;\n            float param_75 = _10934;\n            float param_76 = fa_tr_blend;\n            float3 _11339 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _11339;\n        }\n        result = lit;\n    }\n    float3 _11346 = result;\n    float3 _11347 = _11346 + _11710;\n    result = _11347;\n    float3 param_77 = _11347;\n    float3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _11356 = _735_fa_fog.w > 0.0f;\n    bool _11363;\n    if (!_11356)\n    {\n        _11363 = _735_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11363 = _11356;\n    }\n    if (_11363)\n    {\n        bool _11379;\n        if (_10822)\n        {\n            _11379 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n        }\n        else\n        {\n            _11379 = _10822;\n        }\n        float4 _11380;\n        if (_11379)\n        {\n            _11380 = _735_fa_camera_pos_r;\n        }\n        else\n        {\n            _11380 = _735_fa_camera_pos;\n        }\n        float3 _11390 = fa_world_pos - _11380.xyz;\n        float _11396 = dot(_11390, _735_fa_fog_c.xyz);\n        bool _11400 = _735_fa_fog_c.w > 0.5f;\n        float _11401;\n        if (_11400)\n        {\n            _11401 = _11396;\n        }\n        else\n        {\n            _11401 = length(_11390);\n        }\n        float _11413 = _11401 - _735_fa_fog_b.x;\n        if (_11413 > 0.0f)\n        {\n            float _11422 = _735_fa_fog.w * _11413;\n            float tau = _11422 * _11422;\n            if (_735_fa_fog_b.y > 0.0f)\n            {\n                float _11438;\n                if (_11400)\n                {\n                    _11438 = fa_world_pos.y - (_735_fa_fog_c.y * _11396);\n                }\n                else\n                {\n                    bool _11458;\n                    if (_10822)\n                    {\n                        _11458 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11458 = _10822;\n                    }\n                    float4 _11459;\n                    if (_11458)\n                    {\n                        _11459 = _735_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11459 = _735_fa_camera_pos;\n                    }\n                    _11438 = _11459.y;\n                }\n                float _11478 = lerp(_11438, fa_world_pos.y, clamp(_735_fa_fog_b.x / _11401, 0.0f, 1.0f));\n                float _11482 = fa_world_pos.y - _11478;\n                float _11487 = _11478 - _735_fa_fog_b.z;\n                float _11492 = fa_world_pos.y - _735_fa_fog_b.z;\n                bool _11495 = _11487 <= 0.0f;\n                bool _11496 = !_11495;\n                bool _11502;\n                if (_11496)\n                {\n                    _11502 = _735_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11502 = _11495;\n                }\n                float _11503;\n                if (_11502)\n                {\n                    _11503 = _735_fa_fog_b.y;\n                }\n                else\n                {\n                    _11503 = _735_fa_fog_b.y * exp(-min(_735_fa_fog_b.w * _11487, 80.0f));\n                }\n                bool _11530;\n                if (_11496)\n                {\n                    _11530 = _735_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11530 = _11495;\n                }\n                float _11531;\n                if (_11530)\n                {\n                    _11531 = _735_fa_fog_b.y * _11487;\n                }\n                else\n                {\n                    _11531 = (_735_fa_fog_b.y * (1.0f - exp(-min(_735_fa_fog_b.w * _11487, 80.0f)))) / _735_fa_fog_b.w;\n                }\n                bool _11556 = _11492 <= 0.0f;\n                bool _11563;\n                if (!_11556)\n                {\n                    _11563 = _735_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11563 = _11556;\n                }\n                float _11564;\n                if (_11563)\n                {\n                    _11564 = _735_fa_fog_b.y * _11492;\n                }\n                else\n                {\n                    _11564 = (_735_fa_fog_b.y * (1.0f - exp(-min(_735_fa_fog_b.w * _11492, 80.0f)))) / _735_fa_fog_b.w;\n                }\n                float _11591;\n                if (abs(_11482) < 0.001000000047497451305389404296875f)\n                {\n                    _11591 = _11503;\n                }\n                else\n                {\n                    _11591 = (_11564 - _11531) / _11482;\n                }\n                tau += (_11413 * max(_11591, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_735_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11401 - _735_fa_retro_b.x) / max(_735_fa_retro_b.y - _735_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _735_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _11644 = 1.0f - fa_tr_blend;\n        result /= _11644.xxx;\n        _11705 *= _11644;\n    }\n    if (_735_fa_retro.x > 0.0f)\n    {\n        float3 param_79 = result;\n        float3 _11661 = fa_retro_depth(param_79);\n        result = _11661;\n    }\n    fa_frag_color = float4(result, _11705);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_735",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _98_fa_view_proj : packoffset(c0);\n    row_major float4x4 _98_fa_light_vp : packoffset(c4);\n    float4 _98_fa_uv_scale : packoffset(c8);\n    float4 _98_fa_time : packoffset(c9);\n    float4 _98_fa_lm_so : packoffset(c10);\n    float4 _98_fa_retro : packoffset(c11);\n    float4 _98_fa_weather : packoffset(c12);\n    float4 _98_fa_weather2 : packoffset(c13);\n    float4 _98_fa_wind_a : packoffset(c14);\n    float4 _98_fa_wind_b : packoffset(c15);\n    row_major float4x4 _98_fa_view_proj_r : packoffset(c16);\n    float4 _98_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _379 = int(_376_fa_skin_info.y);\n    return (_379 == (-2)) ? fa_anim_header : _379;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _389 = fa_morph_header();\n    if (_389 < 0)\n    {\n        return;\n    }\n    int param = _389;\n    float4 _398 = fa_pal_texel(param);\n    int _404 = min(int(_398.x), 64);\n    int _408 = int(_398.y);\n    int _413 = max(int(_398.z), 1);\n    int _417 = int(_398.w);\n    int _420 = _417 & 1;\n    int _421 = 1 + _420;\n    int _425 = _421 + ((_417 >> 1) & 1);\n    if (gl_VertexIndex >= _408)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _464;\n    for (int i = 0; i < _404; i++)\n    {\n        int param_1 = (_389 + 1) + (i >> 1);\n        float4 _459 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _464 = _459.xy;\n        }\n        else\n        {\n            _464 = _459.zw;\n        }\n        int _482 = ((int(_464.x) * _408) + gl_VertexIndex) * _425;\n        int param_2 = _482;\n        int param_3 = _413;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _464.y);\n        if (shading)\n        {\n            if (_420 != 0)\n            {\n                int param_4 = _482 + 1;\n                int param_5 = _413;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _464.y);\n            }\n            if ((_417 & 2) != 0)\n            {\n                int param_6 = _482 + _421;\n                int param_7 = _413;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _464.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _541 = tangent;\n    float3 _543 = _541.xyz + dt;\n    tangent.x = _543.x;\n    tangent.y = _543.y;\n    tangent.z = _543.z;\n    bool _557;\n    if (shading)\n    {\n        _557 = int(_376_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _557 = shading;\n    }\n    if (_557)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_417 & 2) != 0)\n        {\n            float4 _573 = tangent;\n            float4 _575 = tangent;\n            float4 _580 = tangent;\n            float3 _582 = _580.xyz * rsqrt(max(dot(_573.xyz, _575.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _582.x;\n            tangent.y = _582.y;\n            tangent.z = _582.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _263 = cross(model[1].xyz, model[2].xyz);\n    float _267 = (dot(model[0].xyz, _263) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _819 = { mul(float4(position, 1.0f), model).xyz, (((_263 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _267, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _267), texcoord0 * _98_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _819;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _106 = _98_fa_stereo.x > 0.5f;\n    bool _116;\n    if (_106)\n    {\n        _116 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _116 = _106;\n    }\n    float4x4 _118;\n    if (_116)\n    {\n        _118 = _98_fa_view_proj_r;\n    }\n    else\n    {\n        _118 = _98_fa_view_proj;\n    }\n    return _118;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _135 = _98_fa_retro.x > 0.0f;\n    bool _142;\n    if (_135)\n    {\n        _142 = p.w > 0.0f;\n    }\n    else\n    {\n        _142 = _135;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_98_fa_retro.x * _98_fa_retro.y, _98_fa_retro.x) * 0.5f;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / _159.xx) * _155) + 0.5f.xx) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _183;\n    if (_98_fa_retro.z > 0.5f)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _614 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _823 = _614.uv;\n    VertexData param_6 = _614;\n    vertex(param_6);\n    _823 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _643 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _643;\n    float4 param_7 = _643;\n    float4 _646 = fa_retro_snap(param_7);\n    clip = _646;\n    float2 param_8 = _823;\n    float4 param_9 = _646;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_98_fa_stereo.x > 0.5f)\n    {\n        float _665 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _853 = clip;\n        inside = _853.w + (_665 * _853.x);\n        _853.x = (0.5f * _853.x) + ((0.5f * _665) * _853.w);\n        clip = _853;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = float3((fa_attr_uv1 * _98_fa_lm_so.xy) + _98_fa_lm_so.zw, float(_98_fa_lm_so.x > 0.0f));\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_94",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_347",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_735",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n    row_major float4x4 _89_fa_view_proj_r : packoffset(c16);\n    float4 _89_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _388_fa_skin_info : packoffset(c0);\n    float4 _388_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _354 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _354) & 65535u);\n    return float((weights[i >> 1] >> _354) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_388_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _401 = int(_388_fa_skin_layout.x);\n    if (_401 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _418 = asfloat(weights[i]);\n            int _431 = base + ((int(joints[i]) + ((_418 < 0.0f) ? 256 : 0)) * 3);\n            float _434 = abs(_418);\n            int param = _431;\n            r0 += (fa_pal_texel(param) * _434);\n            int param_1 = _431 + 1;\n            r1 += (fa_pal_texel(param_1) * _434);\n            int param_2 = _431 + 2;\n            r2 += (fa_pal_texel(param_2) * _434);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _401)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _485 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_485 == 0.0f)\n            {\n                break;\n            }\n            int _496 = base + (param_6 * 3);\n            total += _485;\n            int param_7 = _496;\n            r0 += (fa_pal_texel(param_7) * _485);\n            int param_8 = _496 + 1;\n            r1 += (fa_pal_texel(param_8) * _485);\n            int param_9 = _496 + 2;\n            r2 += (fa_pal_texel(param_9) * _485);\n        }\n        if ((_401 < 8) && (total > 0.0f))\n        {\n            float4 _534 = total.xxxx;\n            r0 /= _534;\n            r1 /= _534;\n            r2 /= _534;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _792 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _792;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _96 = _89_fa_stereo.x > 0.5f;\n    bool _106;\n    if (_96)\n    {\n        _106 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _106 = _96;\n    }\n    float4x4 _108;\n    if (_106)\n    {\n        _108 = _89_fa_view_proj_r;\n    }\n    else\n    {\n        _108 = _89_fa_view_proj;\n    }\n    return _108;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _125 = _89_fa_retro.x > 0.0f;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0f;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / _149.xx) * _145) + 0.5f.xx) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _173;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _608 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _796 = _608.uv;\n    VertexData param_6 = _608;\n    vertex(param_6);\n    _796 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _637 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _637;\n    float4 param_7 = _637;\n    float4 _640 = fa_retro_snap(param_7);\n    clip = _640;\n    float2 param_8 = _796;\n    float4 param_9 = _640;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_89_fa_stereo.x > 0.5f)\n    {\n        float _659 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _830 = clip;\n        inside = _830.w + (_659 * _830.x);\n        _830.x = (0.5f * _830.x) + ((0.5f * _659) * _830.w);\n        clip = _830;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _758 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_758, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_84",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_358",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_735",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _114_fa_view_proj : packoffset(c0);\n    row_major float4x4 _114_fa_light_vp : packoffset(c4);\n    float4 _114_fa_uv_scale : packoffset(c8);\n    float4 _114_fa_time : packoffset(c9);\n    float4 _114_fa_lm_so : packoffset(c10);\n    float4 _114_fa_retro : packoffset(c11);\n    float4 _114_fa_weather : packoffset(c12);\n    float4 _114_fa_weather2 : packoffset(c13);\n    float4 _114_fa_wind_a : packoffset(c14);\n    float4 _114_fa_wind_b : packoffset(c15);\n    row_major float4x4 _114_fa_view_proj_r : packoffset(c16);\n    float4 _114_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _413_fa_skin_info : packoffset(c0);\n    float4 _413_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _638 = int(_413_fa_skin_info.y);\n    return (_638 == (-2)) ? fa_anim_header : _638;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _648 = fa_morph_header();\n    if (_648 < 0)\n    {\n        return;\n    }\n    int param = _648;\n    float4 _657 = fa_pal_texel(param);\n    int _663 = min(int(_657.x), 64);\n    int _667 = int(_657.y);\n    int _672 = max(int(_657.z), 1);\n    int _676 = int(_657.w);\n    int _679 = _676 & 1;\n    int _680 = 1 + _679;\n    int _684 = _680 + ((_676 >> 1) & 1);\n    if (gl_VertexIndex >= _667)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _723;\n    for (int i = 0; i < _663; i++)\n    {\n        int param_1 = (_648 + 1) + (i >> 1);\n        float4 _718 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _723 = _718.xy;\n        }\n        else\n        {\n            _723 = _718.zw;\n        }\n        int _741 = ((int(_723.x) * _667) + gl_VertexIndex) * _684;\n        int param_2 = _741;\n        int param_3 = _672;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _723.y);\n        if (shading)\n        {\n            if (_679 != 0)\n            {\n                int param_4 = _741 + 1;\n                int param_5 = _672;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _723.y);\n            }\n            if ((_676 & 2) != 0)\n            {\n                int param_6 = _741 + _680;\n                int param_7 = _672;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _723.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _800 = tangent;\n    float3 _802 = _800.xyz + dt;\n    tangent.x = _802.x;\n    tangent.y = _802.y;\n    tangent.z = _802.z;\n    bool _816;\n    if (shading)\n    {\n        _816 = int(_413_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _816 = shading;\n    }\n    if (_816)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_676 & 2) != 0)\n        {\n            float4 _832 = tangent;\n            float4 _834 = tangent;\n            float4 _839 = tangent;\n            float3 _841 = _839.xyz * rsqrt(max(dot(_832.xyz, _834.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _841.x;\n            tangent.y = _841.y;\n            tangent.z = _841.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _379 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _379) & 65535u);\n    return float((weights[i >> 1] >> _379) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_413_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _426 = int(_413_fa_skin_layout.x);\n    if (_426 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _443 = asfloat(weights[i]);\n            int _456 = base + ((int(joints[i]) + ((_443 < 0.0f) ? 256 : 0)) * 3);\n            float _459 = abs(_443);\n            int param = _456;\n            r0 += (fa_pal_texel(param) * _459);\n            int param_1 = _456 + 1;\n            r1 += (fa_pal_texel(param_1) * _459);\n            int param_2 = _456 + 2;\n            r2 += (fa_pal_texel(param_2) * _459);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _426)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _510 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_510 == 0.0f)\n            {\n                break;\n            }\n            int _521 = base + (param_6 * 3);\n            total += _510;\n            int param_7 = _521;\n            r0 += (fa_pal_texel(param_7) * _510);\n            int param_8 = _521 + 1;\n            r1 += (fa_pal_texel(param_8) * _510);\n            int param_9 = _521 + 2;\n            r2 += (fa_pal_texel(param_9) * _510);\n        }\n        if ((_426 < 8) && (total > 0.0f))\n        {\n            float4 _559 = total.xxxx;\n            r0 /= _559;\n            r1 /= _559;\n            r2 /= _559;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _278 = cross(model[1].xyz, model[2].xyz);\n    float _282 = (dot(model[0].xyz, _278) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1072 = { mul(float4(position, 1.0f), model).xyz, (((_278 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _282, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _282), texcoord0 * _114_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1072;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _121 = _114_fa_stereo.x > 0.5f;\n    bool _131;\n    if (_121)\n    {\n        _131 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _131 = _121;\n    }\n    float4x4 _133;\n    if (_131)\n    {\n        _133 = _114_fa_view_proj_r;\n    }\n    else\n    {\n        _133 = _114_fa_view_proj;\n    }\n    return _133;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _150 = _114_fa_retro.x > 0.0f;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0f;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_114_fa_retro.x * _114_fa_retro.y, _114_fa_retro.x) * 0.5f;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / _174.xx) * _170) + 0.5f.xx) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _198;\n    if (_114_fa_retro.z > 0.5f)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _873 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1076 = _873.uv;\n    VertexData param_6 = _873;\n    vertex(param_6);\n    _1076 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _902 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _902;\n    float4 param_7 = _902;\n    float4 _905 = fa_retro_snap(param_7);\n    clip = _905;\n    float2 param_8 = _1076;\n    float4 param_9 = _905;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_114_fa_stereo.x > 0.5f)\n    {\n        float _924 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1118 = clip;\n        inside = _1118.w + (_924 * _1118.x);\n        _1118.x = (0.5f * _1118.x) + ((0.5f * _924) * _1118.w);\n        clip = _1118;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1043 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1043, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_384",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_735",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _83_fa_view_proj : packoffset(c0);\n    row_major float4x4 _83_fa_light_vp : packoffset(c4);\n    float4 _83_fa_uv_scale : packoffset(c8);\n    float4 _83_fa_time : packoffset(c9);\n    float4 _83_fa_lm_so : packoffset(c10);\n    float4 _83_fa_retro : packoffset(c11);\n    float4 _83_fa_weather : packoffset(c12);\n    float4 _83_fa_weather2 : packoffset(c13);\n    float4 _83_fa_wind_a : packoffset(c14);\n    float4 _83_fa_wind_b : packoffset(c15);\n    row_major float4x4 _83_fa_view_proj_r : packoffset(c16);\n    float4 _83_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _383_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _383_fa_vel_prev_vp : packoffset(c4);\n    float4 _383_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nfloat4 fa_time_now()\n{\n    return _83_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _657 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _83_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _657;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _92 = _83_fa_stereo.x > 0.5f;\n    bool _102;\n    if (_92)\n    {\n        _102 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83_fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83_fa_view_proj;\n    }\n    return _104;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _83_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83_fa_retro.x * _83_fa_retro.y, _83_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_83_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _387;\n    if (has_prev)\n    {\n        _387 = _383_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _387 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _402 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _658 = _402.world_pos;\n    float2 _661 = _402.uv;\n    VertexData param_6 = _402;\n    vertex(param_6);\n    _658 = param_6.world_pos;\n    _661 = param_6.uv;\n    float4 _416 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _434 = mul(_416, fa_view_proj_eye());\n    float4 clip = _434;\n    float4 param_7 = _434;\n    float4 _440 = fa_retro_snap(param_7);\n    clip = _440;\n    float2 param_8 = _661;\n    float4 param_9 = _440;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_658, 1.0f), _83_fa_light_vp).z;\n    fa_pre_r0 = float3(_83_fa_light_vp[0].x, _83_fa_light_vp[1].x, _83_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83_fa_light_vp[0].y, _83_fa_light_vp[1].y, _83_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83_fa_light_vp[0].z, _83_fa_light_vp[1].z, _83_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_387)\n    {\n        fa_vtime.x = _383_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_416, _383_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _383_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _213_fa_camera_pos : packoffset(c0);\n    float4 _213_fa_ambient : packoffset(c1);\n    float4 _213_fa_base_color : packoffset(c2);\n    float4 _213_fa_emissive : packoffset(c3);\n    float4 _213_fa_model_emissive : packoffset(c4);\n    float4 _213_fa_pbr : packoffset(c5);\n    float4 _213_fa_maps : packoffset(c6);\n    float4 _213_fa_fog : packoffset(c7);\n    float4 _213_fa_fog_b : packoffset(c8);\n    float4 _213_fa_fog_c : packoffset(c9);\n    float4 _213_fa_counts : packoffset(c10);\n    float4 _213_fa_env_sky : packoffset(c11);\n    float4 _213_fa_env_horizon : packoffset(c12);\n    float4 _213_fa_time : packoffset(c13);\n    float4 _213_fa_cl_vpx : packoffset(c14);\n    float4 _213_fa_cl_vpy : packoffset(c15);\n    float4 _213_fa_cl_vpw : packoffset(c16);\n    float4 _213_fa_cl_fwd : packoffset(c17);\n    float4 _213_fa_cl_grid : packoffset(c18);\n    float4 _213_fa_cl_info : packoffset(c19);\n    float4 _213_fa_layers_a : packoffset(c20);\n    float4 _213_fa_layers_b : packoffset(c21);\n    float4 _213_fa_layers_c : packoffset(c22);\n    float4 _213_fa_layers_d : packoffset(c23);\n    float4 _213_fa_ct_a : packoffset(c24);\n    float4 _213_fa_ct_b : packoffset(c25);\n    float4 _213_fa_ct_vpx : packoffset(c26);\n    float4 _213_fa_ct_vpy : packoffset(c27);\n    float4 _213_fa_ct_vpw : packoffset(c28);\n    float4 _213_fa_ct_fwd : packoffset(c29);\n    float4 _213_fa_tr_a : packoffset(c30);\n    float4 _213_fa_tr_b : packoffset(c31);\n    float4 _213_fa_probe_sh[9] : packoffset(c32);\n    float4 _213_fa_atlas : packoffset(c41);\n    float4 _213_fa_rpa_tile : packoffset(c42);\n    float4 _213_fa_rpa_pos : packoffset(c43);\n    float4 _213_fa_rpa_bx : packoffset(c44);\n    float4 _213_fa_rpa_by : packoffset(c45);\n    float4 _213_fa_rpa_bz : packoffset(c46);\n    float4 _213_fa_rpb_tile : packoffset(c47);\n    float4 _213_fa_rpb_pos : packoffset(c48);\n    float4 _213_fa_rpb_bx : packoffset(c49);\n    float4 _213_fa_rpb_by : packoffset(c50);\n    float4 _213_fa_rpb_bz : packoffset(c51);\n    float4 _213_fa_gi : packoffset(c52);\n    float4 _213_fa_gi_px : packoffset(c53);\n    float4 _213_fa_retro : packoffset(c54);\n    float4 _213_fa_retro_b : packoffset(c55);\n    float4 _213_fa_layers_e : packoffset(c56);\n    float4 _213_fa_layers_f : packoffset(c57);\n    float4 _213_fa_leaf_a : packoffset(c58);\n    float4 _213_fa_leaf_b : packoffset(c59);\n    float4 _213_fa_weather : packoffset(c60);\n    float4 _213_fa_weather2 : packoffset(c61);\n    float4 _213_fa_weather3 : packoffset(c62);\n    float4 _213_fa_weather4 : packoffset(c63);\n    float4 _213_fa_camera_pos_r : packoffset(c64);\n    float4 _213_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _219;\n    if (_213_fa_retro_b.z > 0.5f)\n    {\n        _219 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _219 = uv;\n    }\n    return _219;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _196 = fa_linear_to_srgb(param);\n        c = _196;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _205 = fa_srgb_to_linear(param_1);\n            c = _205;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w);\n    float param = _213_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _271 = fa_tex_fix(param_2, param_3);\n    float4 _981 = base_t;\n    _981.x = _271.x;\n    _981.y = _271.y;\n    _981.z = _271.z;\n    base_t = _981;\n    float4 _286 = (_981 * _213_fa_base_color) * i.vertex_color;\n    float3 _924 = i.world_normal;\n    float2 _947 = 0.0f.xx;\n    if (_213_fa_maps.z > 0.5f)\n    {\n        float param_4 = _213_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _325 = fa_tex_fix(param_6, param_7);\n        float3 m = (_325 * 2.0f) - 1.0f.xxx;\n        bool _332 = _213_fa_layers_f.w > 0.5f;\n        bool _339;\n        if (_332)\n        {\n            _339 = _213_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _339 = _332;\n        }\n        if (_339)\n        {\n            _947 = m.xy;\n        }\n        else\n        {\n            float3 _348 = m;\n            float2 _350 = _348.xy * _213_fa_maps.x;\n            float3 _989 = _348;\n            _989.x = _350.x;\n            _989.y = _350.y;\n            m = _989;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _989;\n            _924 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w);\n    float param_10 = _213_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _381 = fa_tex_fix(param_12, param_13);\n    float4 _992 = mrt;\n    _992.x = _381.x;\n    _992.y = _381.y;\n    _992.z = _381.z;\n    mrt = _992;\n    float4 _413 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w);\n    float param_14 = _213_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _413.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _425 = fa_tex_fix(param_16, param_17);\n    float param_18 = _213_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _457 = fa_tex_fix(param_20, param_21);\n    float _929 = _213_fa_layers_a.x;\n    float _930 = _213_fa_layers_a.y;\n    float _933 = _213_fa_layers_a.z;\n    float _932 = _213_fa_layers_b.w;\n    float _935 = _213_fa_layers_c.x;\n    if (_213_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_213_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _929 *= _425.y;\n            _930 *= _425.z;\n            _932 *= _413.w;\n        }\n        if (_213_fa_layers_c.z > 1.5f)\n        {\n            _933 *= mrt.x;\n            _935 *= mrt.w;\n        }\n    }\n    Surface _974 = { _286.xyz, _286.w, _924, clamp(_213_fa_pbr.x * _381.z, 0.0f, 1.0f), clamp(_213_fa_pbr.y * _381.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_213_fa_maps.y * (_425.x - 1.0f)), _213_fa_emissive.xyz + (_213_fa_model_emissive.xyz * _457), _929, _930, _213_fa_layers_b.xyz, _932, _933, _213_fa_layers_a.w, _935, _213_fa_layers_c.y, _213_fa_layers_d.xyz, _213_fa_tr_a.x, _213_fa_tr_a.y, _213_fa_tr_b.xyz, _213_fa_tr_a.z, _213_fa_layers_e.x, _213_fa_layers_e.y, _213_fa_layers_e.z, _213_fa_layers_f.xyz, _213_fa_layers_e.w, _947 };\n    return _974;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0f));\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _795 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _795 = -_795;\n    }\n    float2 param = fa_uv;\n    float2 _627 = fa_retro_uv(param);\n    bool _635 = _213_fa_stereo_px.x > 0.0f;\n    bool _643;\n    if (_635)\n    {\n        _643 = gl_FragCoord.x >= _213_fa_stereo_px.x;\n    }\n    else\n    {\n        _643 = _635;\n    }\n    float4 _644;\n    if (_643)\n    {\n        _644 = _213_fa_camera_pos_r;\n    }\n    else\n    {\n        _644 = _213_fa_camera_pos;\n    }\n    float3 _657 = normalize(_644.xyz - fa_world_pos);\n    SurfaceInput _808 = { fa_world_pos, _795, fa_world_tangent, _627, fa_vertex_color, _657, gl_FrontFacing };\n    SurfaceInput param_1 = _808;\n    SurfaceInput _816 = { fa_world_pos, _795, fa_world_tangent, _627, fa_vertex_color, _657, gl_FrontFacing };\n    SurfaceInput param_2 = _816;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _672 = normalize(param_3.normal);\n    float3 _687 = normalize(float3(dot(fa_pre_r0, _672), dot(fa_pre_r1, _672), dot(fa_pre_r2, _672)));\n    float _699 = _687.z;\n    float2 e = _687.xy / ((abs(_687.x) + abs(_687.y)) + abs(_699)).xx;\n    if (_699 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _742 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _749;\n    if (_742)\n    {\n        _749 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _749 = _742;\n    }\n    if (_749)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_80",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_354",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _120_fa_view_proj : packoffset(c0);\n    row_major float4x4 _120_fa_light_vp : packoffset(c4);\n    float4 _120_fa_uv_scale : packoffset(c8);\n    float4 _120_fa_time : packoffset(c9);\n    float4 _120_fa_lm_so : packoffset(c10);\n    float4 _120_fa_retro : packoffset(c11);\n    float4 _120_fa_weather : packoffset(c12);\n    float4 _120_fa_weather2 : packoffset(c13);\n    float4 _120_fa_wind_a : packoffset(c14);\n    float4 _120_fa_wind_b : packoffset(c15);\n    row_major float4x4 _120_fa_view_proj_r : packoffset(c16);\n    float4 _120_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _400_fa_skin_info : packoffset(c0);\n    float4 _400_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _835_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _835_fa_vel_prev_vp : packoffset(c4);\n    float4 _835_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _403 = int(_400_fa_skin_info.y);\n    return (_403 == (-2)) ? fa_anim_header : _403;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _413 = fa_morph_header();\n    if (_413 < 0)\n    {\n        return;\n    }\n    int param = _413;\n    float4 _422 = fa_pal_texel(param);\n    int _428 = min(int(_422.x), 64);\n    int _432 = int(_422.y);\n    int _437 = max(int(_422.z), 1);\n    int _441 = int(_422.w);\n    int _444 = _441 & 1;\n    int _445 = 1 + _444;\n    int _449 = _445 + ((_441 >> 1) & 1);\n    if (gl_VertexIndex >= _432)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _488;\n    for (int i = 0; i < _428; i++)\n    {\n        int param_1 = (_413 + 1) + (i >> 1);\n        float4 _483 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _488 = _483.xy;\n        }\n        else\n        {\n            _488 = _483.zw;\n        }\n        int _506 = ((int(_488.x) * _432) + gl_VertexIndex) * _449;\n        int param_2 = _506;\n        int param_3 = _437;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _488.y);\n        if (shading)\n        {\n            if (_444 != 0)\n            {\n                int param_4 = _506 + 1;\n                int param_5 = _437;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _488.y);\n            }\n            if ((_441 & 2) != 0)\n            {\n                int param_6 = _506 + _445;\n                int param_7 = _437;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _488.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _565 = tangent;\n    float3 _567 = _565.xyz + dt;\n    tangent.x = _567.x;\n    tangent.y = _567.y;\n    tangent.z = _567.z;\n    bool _581;\n    if (shading)\n    {\n        _581 = int(_400_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _581 = shading;\n    }\n    if (_581)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_441 & 2) != 0)\n        {\n            float4 _597 = tangent;\n            float4 _599 = tangent;\n            float4 _604 = tangent;\n            float3 _606 = _604.xyz * rsqrt(max(dot(_597.xyz, _599.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _606.x;\n            tangent.y = _606.y;\n            tangent.z = _606.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _120_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _288 = cross(model[1].xyz, model[2].xyz);\n    float _292 = (dot(model[0].xyz, _288) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1131 = { mul(float4(position, 1.0f), model).xyz, (((_288 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _292, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _292), texcoord0 * _120_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1131;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _128 = _120_fa_stereo.x > 0.5f;\n    bool _138;\n    if (_128)\n    {\n        _138 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _138 = _128;\n    }\n    float4x4 _140;\n    if (_138)\n    {\n        _140 = _120_fa_view_proj_r;\n    }\n    else\n    {\n        _140 = _120_fa_view_proj;\n    }\n    return _140;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _156 = _120_fa_retro.x > 0.0f;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0f;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120_fa_retro.x * _120_fa_retro.y, _120_fa_retro.x) * 0.5f;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / _180.xx) * _176) + 0.5f.xx) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _204;\n    if (_120_fa_retro.z > 0.5f)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _633 = fa_pal_texel(param);\n    int _638 = min(int(_633.x), 64);\n    int _642 = int(_633.y);\n    int _647 = max(int(_633.z), 1);\n    int _651 = int(_633.w);\n    int _659 = (1 + (_651 & 1)) + ((_651 >> 1) & 1);\n    if (gl_VertexIndex >= _642)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _690;\n    for (int i = 0; i < _638; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _685 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _690 = _685.xy;\n        }\n        else\n        {\n            _690 = _685.zw;\n        }\n        int param_2 = ((int(_690.x) * _642) + gl_VertexIndex) * _659;\n        int param_3 = _647;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _690.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _726 = int(_400_fa_skin_info.z);\n    int hp = _726;\n    if (_726 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _839;\n    if (has_prev)\n    {\n        _839 = _835_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _839 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1132 = _854.world_pos;\n    float2 _1135 = _854.uv;\n    VertexData param_6 = _854;\n    vertex(param_6);\n    _1132 = param_6.world_pos;\n    _1135 = param_6.uv;\n    float4 _868 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _886 = mul(_868, fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_7 = _886;\n    float4 _892 = fa_retro_snap(param_7);\n    clip = _892;\n    float2 param_8 = _1135;\n    float4 param_9 = _892;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1132, 1.0f), _120_fa_light_vp).z;\n    fa_pre_r0 = float3(_120_fa_light_vp[0].x, _120_fa_light_vp[1].x, _120_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_120_fa_light_vp[0].y, _120_fa_light_vp[1].y, _120_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_120_fa_light_vp[0].z, _120_fa_light_vp[1].z, _120_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_839)\n    {\n        fa_vtime.x = _835_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_868, _835_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _835_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_117",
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_808",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _414_fa_skin_info : packoffset(c0);\n    float4 _414_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _894_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _894_fa_vel_prev_vp : packoffset(c4);\n    float4 _894_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    float4 fa_prev_r0 : TEXCOORD13;\n    float4 fa_prev_r1 : TEXCOORD14;\n    float4 fa_prev_r2 : TEXCOORD15;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _380 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _380) & 65535u);\n    return float((weights[i >> 1] >> _380) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_414_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _426 = int(_414_fa_skin_layout.x);\n    if (_426 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _443 = asfloat(weights[i]);\n            int _456 = base + ((int(joints[i]) + ((_443 < 0.0f) ? 256 : 0)) * 3);\n            float _459 = abs(_443);\n            int param = _456;\n            r0 += (fa_pal_texel(param) * _459);\n            int param_1 = _456 + 1;\n            r1 += (fa_pal_texel(param_1) * _459);\n            int param_2 = _456 + 2;\n            r2 += (fa_pal_texel(param_2) * _459);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _426)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _510 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_510 == 0.0f)\n            {\n                break;\n            }\n            int _521 = base + (param_6 * 3);\n            total += _510;\n            int param_7 = _521;\n            r0 += (fa_pal_texel(param_7) * _510);\n            int param_8 = _521 + 1;\n            r1 += (fa_pal_texel(param_8) * _510);\n            int param_9 = _521 + 2;\n            r2 += (fa_pal_texel(param_9) * _510);\n        }\n        if ((_426 < 8) && (total > 0.0f))\n        {\n            float4 _559 = total.xxxx;\n            r0 /= _559;\n            r1 /= _559;\n            r2 /= _559;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _113_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1194 = { mul(float4(position, 1.0f), model).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1194;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _148 = _113_fa_retro.x > 0.0f;\n    bool _155;\n    if (_148)\n    {\n        _155 = p.w > 0.0f;\n    }\n    else\n    {\n        _155 = _148;\n    }\n    if (_155)\n    {\n        float2 _168 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        float2 _184 = (floor(((_169.xy / _172.xx) * _168) + 0.5f.xx) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _196;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_414_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _644 = int(_414_fa_skin_layout.x);\n    if (_644 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _661 = asfloat(weights[i]);\n            int _673 = base + ((int(joints[i]) + ((_661 < 0.0f) ? 256 : 0)) * 3);\n            float _676 = abs(_661);\n            int param = _673;\n            r0 += (fa_prev_pal_texel(param) * _676);\n            int param_1 = _673 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _676);\n            int param_2 = _673 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _676);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _644)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _727 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_727 == 0.0f)\n            {\n                break;\n            }\n            int _738 = base + (param_6 * 3);\n            total += _727;\n            int param_7 = _738;\n            r0 += (fa_prev_pal_texel(param_7) * _727);\n            int param_8 = _738 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _727);\n            int param_9 = _738 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _727);\n        }\n        if ((_644 < 8) && (total > 0.0f))\n        {\n            float4 _776 = total.xxxx;\n            r0 /= _776;\n            r1 /= _776;\n            r2 /= _776;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1097 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1097, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _898;\n    if (has_prev)\n    {\n        _898 = _894_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _898 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _913 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1195 = _913.world_pos;\n    float2 _1198 = _913.uv;\n    VertexData param_6 = _913;\n    vertex(param_6);\n    _1195 = param_6.world_pos;\n    _1198 = param_6.uv;\n    float4 _927 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _945 = mul(_927, fa_view_proj_eye());\n    float4 clip = _945;\n    float4 param_7 = _945;\n    float4 _951 = fa_retro_snap(param_7);\n    clip = _951;\n    float2 param_8 = _1198;\n    float4 param_9 = _951;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1195, 1.0f), _113_fa_light_vp).z;\n    fa_pre_r0 = float3(_113_fa_light_vp[0].x, _113_fa_light_vp[1].x, _113_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_113_fa_light_vp[0].y, _113_fa_light_vp[1].y, _113_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_113_fa_light_vp[0].z, _113_fa_light_vp[1].z, _113_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_898)\n    {\n        fa_vtime.x = _894_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_927, _894_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _894_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1157 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1157, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_386",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_866",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _144_fa_view_proj : packoffset(c0);\n    row_major float4x4 _144_fa_light_vp : packoffset(c4);\n    float4 _144_fa_uv_scale : packoffset(c8);\n    float4 _144_fa_time : packoffset(c9);\n    float4 _144_fa_lm_so : packoffset(c10);\n    float4 _144_fa_retro : packoffset(c11);\n    float4 _144_fa_weather : packoffset(c12);\n    float4 _144_fa_weather2 : packoffset(c13);\n    float4 _144_fa_wind_a : packoffset(c14);\n    float4 _144_fa_wind_b : packoffset(c15);\n    row_major float4x4 _144_fa_view_proj_r : packoffset(c16);\n    float4 _144_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _445_fa_skin_info : packoffset(c0);\n    float4 _445_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1313_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1313_fa_vel_prev_vp : packoffset(c4);\n    float4 _1313_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    float4 fa_prev_r0 : TEXCOORD13;\n    float4 fa_prev_r1 : TEXCOORD14;\n    float4 fa_prev_r2 : TEXCOORD15;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _249 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_249 >> 16) & 255), float((_249 >> 8) & 255), float(_249 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _886 = int(_445_fa_skin_info.y);\n    return (_886 == (-2)) ? fa_anim_header : _886;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _896 = fa_morph_header();\n    if (_896 < 0)\n    {\n        return;\n    }\n    int param = _896;\n    float4 _905 = fa_pal_texel(param);\n    int _911 = min(int(_905.x), 64);\n    int _915 = int(_905.y);\n    int _920 = max(int(_905.z), 1);\n    int _924 = int(_905.w);\n    int _927 = _924 & 1;\n    int _928 = 1 + _927;\n    int _932 = _928 + ((_924 >> 1) & 1);\n    if (gl_VertexIndex >= _915)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _971;\n    for (int i = 0; i < _911; i++)\n    {\n        int param_1 = (_896 + 1) + (i >> 1);\n        float4 _966 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _971 = _966.xy;\n        }\n        else\n        {\n            _971 = _966.zw;\n        }\n        int _989 = ((int(_971.x) * _915) + gl_VertexIndex) * _932;\n        int param_2 = _989;\n        int param_3 = _920;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _971.y);\n        if (shading)\n        {\n            if (_927 != 0)\n            {\n                int param_4 = _989 + 1;\n                int param_5 = _920;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _971.y);\n            }\n            if ((_924 & 2) != 0)\n            {\n                int param_6 = _989 + _928;\n                int param_7 = _920;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _971.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1048 = tangent;\n    float3 _1050 = _1048.xyz + dt;\n    tangent.x = _1050.x;\n    tangent.y = _1050.y;\n    tangent.z = _1050.z;\n    bool _1064;\n    if (shading)\n    {\n        _1064 = int(_445_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1064 = shading;\n    }\n    if (_1064)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_924 & 2) != 0)\n        {\n            float4 _1080 = tangent;\n            float4 _1082 = tangent;\n            float4 _1087 = tangent;\n            float3 _1089 = _1087.xyz * rsqrt(max(dot(_1080.xyz, _1082.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1089.x;\n            tangent.y = _1089.y;\n            tangent.z = _1089.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _411 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _411) & 65535u);\n    return float((weights[i >> 1] >> _411) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_445_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _457 = int(_445_fa_skin_layout.x);\n    if (_457 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _474 = asfloat(weights[i]);\n            int _487 = base + ((int(joints[i]) + ((_474 < 0.0f) ? 256 : 0)) * 3);\n            float _490 = abs(_474);\n            int param = _487;\n            r0 += (fa_pal_texel(param) * _490);\n            int param_1 = _487 + 1;\n            r1 += (fa_pal_texel(param_1) * _490);\n            int param_2 = _487 + 2;\n            r2 += (fa_pal_texel(param_2) * _490);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _457)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _541 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_541 == 0.0f)\n            {\n                break;\n            }\n            int _552 = base + (param_6 * 3);\n            total += _541;\n            int param_7 = _552;\n            r0 += (fa_pal_texel(param_7) * _541);\n            int param_8 = _552 + 1;\n            r1 += (fa_pal_texel(param_8) * _541);\n            int param_9 = _552 + 2;\n            r2 += (fa_pal_texel(param_9) * _541);\n        }\n        if ((_457 < 8) && (total > 0.0f))\n        {\n            float4 _590 = total.xxxx;\n            r0 /= _590;\n            r1 /= _590;\n            r2 /= _590;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _144_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _311 = cross(model[1].xyz, model[2].xyz);\n    float _315 = (dot(model[0].xyz, _311) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1630 = { mul(float4(position, 1.0f), model).xyz, (((_311 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _315, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _315), texcoord0 * _144_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1630;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _151 = _144_fa_stereo.x > 0.5f;\n    bool _161;\n    if (_151)\n    {\n        _161 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _161 = _151;\n    }\n    float4x4 _163;\n    if (_161)\n    {\n        _163 = _144_fa_view_proj_r;\n    }\n    else\n    {\n        _163 = _144_fa_view_proj;\n    }\n    return _163;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _179 = _144_fa_retro.x > 0.0f;\n    bool _186;\n    if (_179)\n    {\n        _186 = p.w > 0.0f;\n    }\n    else\n    {\n        _186 = _179;\n    }\n    if (_186)\n    {\n        float2 _199 = float2(_144_fa_retro.x * _144_fa_retro.y, _144_fa_retro.x) * 0.5f;\n        float4 _200 = p;\n        float _203 = p.w;\n        float _214 = p.w;\n        float2 _215 = (floor(((_200.xy / _203.xx) * _199) + 0.5f.xx) / _199) * _214;\n        p.x = _215.x;\n        p.y = _215.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _227;\n    if (_144_fa_retro.z > 0.5f)\n    {\n        _227 = uv * p.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_445_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _675 = int(_445_fa_skin_layout.x);\n    if (_675 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _692 = asfloat(weights[i]);\n            int _704 = base + ((int(joints[i]) + ((_692 < 0.0f) ? 256 : 0)) * 3);\n            float _707 = abs(_692);\n            int param = _704;\n            r0 += (fa_prev_pal_texel(param) * _707);\n            int param_1 = _704 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _707);\n            int param_2 = _704 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _707);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _675)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _758 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_758 == 0.0f)\n            {\n                break;\n            }\n            int _769 = base + (param_6 * 3);\n            total += _758;\n            int param_7 = _769;\n            r0 += (fa_prev_pal_texel(param_7) * _758);\n            int param_8 = _769 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _758);\n            int param_9 = _769 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _758);\n        }\n        if ((_675 < 8) && (total > 0.0f))\n        {\n            float4 _807 = total.xxxx;\n            r0 /= _807;\n            r1 /= _807;\n            r2 /= _807;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1116 = fa_pal_texel(param);\n    int _1121 = min(int(_1116.x), 64);\n    int _1125 = int(_1116.y);\n    int _1130 = max(int(_1116.z), 1);\n    int _1134 = int(_1116.w);\n    int _1142 = (1 + (_1134 & 1)) + ((_1134 >> 1) & 1);\n    if (gl_VertexIndex >= _1125)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1173;\n    for (int i = 0; i < _1121; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1168 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1173 = _1168.xy;\n        }\n        else\n        {\n            _1173 = _1168.zw;\n        }\n        int param_2 = ((int(_1173.x) * _1125) + gl_VertexIndex) * _1142;\n        int param_3 = _1130;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1173.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1209 = int(_445_fa_skin_info.z);\n    int hp = _1209;\n    if (_1209 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1515 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1515, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1317;\n    if (has_prev)\n    {\n        _1317 = _1313_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1317 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1332 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1631 = _1332.world_pos;\n    float2 _1634 = _1332.uv;\n    VertexData param_6 = _1332;\n    vertex(param_6);\n    _1631 = param_6.world_pos;\n    _1634 = param_6.uv;\n    float4 _1346 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1364 = mul(_1346, fa_view_proj_eye());\n    float4 clip = _1364;\n    float4 param_7 = _1364;\n    float4 _1370 = fa_retro_snap(param_7);\n    clip = _1370;\n    float2 param_8 = _1634;\n    float4 param_9 = _1370;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1631, 1.0f), _144_fa_light_vp).z;\n    fa_pre_r0 = float3(_144_fa_light_vp[0].x, _144_fa_light_vp[1].x, _144_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_144_fa_light_vp[0].y, _144_fa_light_vp[1].y, _144_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_144_fa_light_vp[0].z, _144_fa_light_vp[1].z, _144_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1317)\n    {\n        fa_vtime.x = _1313_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1346, _1313_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1313_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1597 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1597, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_141",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_417",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1286",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _175_fa_view_proj : packoffset(c0);\n    row_major float4x4 _175_fa_light_vp : packoffset(c4);\n    float4 _175_fa_uv_scale : packoffset(c8);\n    float4 _175_fa_time : packoffset(c9);\n    float4 _175_fa_lm_so : packoffset(c10);\n    float4 _175_fa_retro : packoffset(c11);\n    float4 _175_fa_weather : packoffset(c12);\n    float4 _175_fa_weather2 : packoffset(c13);\n    float4 _175_fa_wind_a : packoffset(c14);\n    float4 _175_fa_wind_b : packoffset(c15);\n    row_major float4x4 _175_fa_view_proj_r : packoffset(c16);\n    float4 _175_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _338 = { mul(float4(position, 1.0f), model).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * _175_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _338;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _175_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_175",
            "hlsl_register_b_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _205_fa_view_proj : packoffset(c0);\n    row_major float4x4 _205_fa_light_vp : packoffset(c4);\n    float4 _205_fa_uv_scale : packoffset(c8);\n    float4 _205_fa_time : packoffset(c9);\n    float4 _205_fa_lm_so : packoffset(c10);\n    float4 _205_fa_retro : packoffset(c11);\n    float4 _205_fa_weather : packoffset(c12);\n    float4 _205_fa_weather2 : packoffset(c13);\n    float4 _205_fa_wind_a : packoffset(c14);\n    float4 _205_fa_wind_b : packoffset(c15);\n    row_major float4x4 _205_fa_view_proj_r : packoffset(c16);\n    float4 _205_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _269_fa_skin_info : packoffset(c0);\n    float4 _269_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _273 = int(_269_fa_skin_info.y);\n    return (_273 == (-2)) ? fa_anim_header : _273;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _283 = fa_morph_header();\n    if (_283 < 0)\n    {\n        return;\n    }\n    int param = _283;\n    float4 _292 = fa_pal_texel(param);\n    int _298 = min(int(_292.x), 64);\n    int _302 = int(_292.y);\n    int _307 = max(int(_292.z), 1);\n    int _311 = int(_292.w);\n    int _314 = _311 & 1;\n    int _315 = 1 + _314;\n    int _319 = _315 + ((_311 >> 1) & 1);\n    if (gl_VertexIndex >= _302)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _359;\n    for (int i = 0; i < _298; i++)\n    {\n        int param_1 = (_283 + 1) + (i >> 1);\n        float4 _354 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _359 = _354.xy;\n        }\n        else\n        {\n            _359 = _354.zw;\n        }\n        int _377 = ((int(_359.x) * _302) + gl_VertexIndex) * _319;\n        int param_2 = _377;\n        int param_3 = _307;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _359.y);\n        if (shading)\n        {\n            if (_314 != 0)\n            {\n                int param_4 = _377 + 1;\n                int param_5 = _307;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _359.y);\n            }\n            if ((_311 & 2) != 0)\n            {\n                int param_6 = _377 + _315;\n                int param_7 = _307;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _359.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _436 = tangent;\n    float3 _438 = _436.xyz + dt;\n    tangent.x = _438.x;\n    tangent.y = _438.y;\n    tangent.z = _438.z;\n    bool _452;\n    if (shading)\n    {\n        _452 = int(_269_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _452 = shading;\n    }\n    if (_452)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_311 & 2) != 0)\n        {\n            float4 _468 = tangent;\n            float4 _470 = tangent;\n            float4 _475 = tangent;\n            float3 _477 = _475.xyz * rsqrt(max(dot(_468.xyz, _470.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _477.x;\n            tangent.y = _477.y;\n            tangent.z = _477.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _654 = { mul(float4(position, 1.0f), model).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * _205_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _654;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _205_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_205",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_269",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _194_fa_view_proj : packoffset(c0);\n    row_major float4x4 _194_fa_light_vp : packoffset(c4);\n    float4 _194_fa_uv_scale : packoffset(c8);\n    float4 _194_fa_time : packoffset(c9);\n    float4 _194_fa_lm_so : packoffset(c10);\n    float4 _194_fa_retro : packoffset(c11);\n    float4 _194_fa_weather : packoffset(c12);\n    float4 _194_fa_weather2 : packoffset(c13);\n    float4 _194_fa_wind_a : packoffset(c14);\n    float4 _194_fa_wind_b : packoffset(c15);\n    row_major float4x4 _194_fa_view_proj_r : packoffset(c16);\n    float4 _194_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _280_fa_skin_info : packoffset(c0);\n    float4 _280_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _246 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _246) & 65535u);\n    return float((weights[i >> 1] >> _246) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_280_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _294 = int(_280_fa_skin_layout.x);\n    if (_294 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _311 = asfloat(weights[i]);\n            int _324 = base + ((int(joints[i]) + ((_311 < 0.0f) ? 256 : 0)) * 3);\n            float _327 = abs(_311);\n            int param = _324;\n            r0 += (fa_pal_texel(param) * _327);\n            int param_1 = _324 + 1;\n            r1 += (fa_pal_texel(param_1) * _327);\n            int param_2 = _324 + 2;\n            r2 += (fa_pal_texel(param_2) * _327);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _294)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _378 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_378 == 0.0f)\n            {\n                break;\n            }\n            int _389 = base + (param_6 * 3);\n            total += _378;\n            int param_7 = _389;\n            r0 += (fa_pal_texel(param_7) * _378);\n            int param_8 = _389 + 1;\n            r1 += (fa_pal_texel(param_8) * _378);\n            int param_9 = _389 + 2;\n            r2 += (fa_pal_texel(param_9) * _378);\n        }\n        if ((_294 < 8) && (total > 0.0f))\n        {\n            float4 _427 = total.xxxx;\n            r0 /= _427;\n            r1 /= _427;\n            r2 /= _427;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _640 = { mul(float4(position, 1.0f), model).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * _194_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _640;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _560 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_560, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _194_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 11,
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_194",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_280",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _220_fa_view_proj : packoffset(c0);\n    row_major float4x4 _220_fa_light_vp : packoffset(c4);\n    float4 _220_fa_uv_scale : packoffset(c8);\n    float4 _220_fa_time : packoffset(c9);\n    float4 _220_fa_lm_so : packoffset(c10);\n    float4 _220_fa_retro : packoffset(c11);\n    float4 _220_fa_weather : packoffset(c12);\n    float4 _220_fa_weather2 : packoffset(c13);\n    float4 _220_fa_wind_a : packoffset(c14);\n    float4 _220_fa_wind_b : packoffset(c15);\n    row_major float4x4 _220_fa_view_proj_r : packoffset(c16);\n    float4 _220_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _306_fa_skin_info : packoffset(c0);\n    float4 _306_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _272 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _272) & 65535u);\n    return float((weights[i >> 1] >> _272) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_306_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _320 = int(_306_fa_skin_layout.x);\n    if (_320 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _337 = asfloat(weights[i]);\n            int _350 = base + ((int(joints[i]) + ((_337 < 0.0f) ? 256 : 0)) * 3);\n            float _353 = abs(_337);\n            int param = _350;\n            r0 += (fa_pal_texel(param) * _353);\n            int param_1 = _350 + 1;\n            r1 += (fa_pal_texel(param_1) * _353);\n            int param_2 = _350 + 2;\n            r2 += (fa_pal_texel(param_2) * _353);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _320)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _404 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_404 == 0.0f)\n            {\n                break;\n            }\n            int _415 = base + (param_6 * 3);\n            total += _404;\n            int param_7 = _415;\n            r0 += (fa_pal_texel(param_7) * _404);\n            int param_8 = _415 + 1;\n            r1 += (fa_pal_texel(param_8) * _404);\n            int param_9 = _415 + 2;\n            r2 += (fa_pal_texel(param_9) * _404);\n        }\n        if ((_320 < 8) && (total > 0.0f))\n        {\n            float4 _453 = total.xxxx;\n            r0 /= _453;\n            r1 /= _453;\n            r2 /= _453;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _532 = int(_306_fa_skin_info.y);\n    return (_532 == (-2)) ? fa_anim_header : _532;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _542 = fa_morph_header();\n    if (_542 < 0)\n    {\n        return;\n    }\n    int param = _542;\n    float4 _551 = fa_pal_texel(param);\n    int _557 = min(int(_551.x), 64);\n    int _561 = int(_551.y);\n    int _566 = max(int(_551.z), 1);\n    int _570 = int(_551.w);\n    int _573 = _570 & 1;\n    int _574 = 1 + _573;\n    int _578 = _574 + ((_570 >> 1) & 1);\n    if (gl_VertexIndex >= _561)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _618;\n    for (int i = 0; i < _557; i++)\n    {\n        int param_1 = (_542 + 1) + (i >> 1);\n        float4 _613 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _618 = _613.xy;\n        }\n        else\n        {\n            _618 = _613.zw;\n        }\n        int _636 = ((int(_618.x) * _561) + gl_VertexIndex) * _578;\n        int param_2 = _636;\n        int param_3 = _566;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _618.y);\n        if (shading)\n        {\n            if (_573 != 0)\n            {\n                int param_4 = _636 + 1;\n                int param_5 = _566;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _618.y);\n            }\n            if ((_570 & 2) != 0)\n            {\n                int param_6 = _636 + _574;\n                int param_7 = _566;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _618.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _695 = tangent;\n    float3 _697 = _695.xyz + dt;\n    tangent.x = _697.x;\n    tangent.y = _697.y;\n    tangent.z = _697.z;\n    bool _711;\n    if (shading)\n    {\n        _711 = int(_306_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _711 = shading;\n    }\n    if (_711)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_570 & 2) != 0)\n        {\n            float4 _727 = tangent;\n            float4 _729 = tangent;\n            float4 _734 = tangent;\n            float3 _736 = _734.xyz * rsqrt(max(dot(_727.xyz, _729.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _736.x;\n            tangent.y = _736.y;\n            tangent.z = _736.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _161 = cross(model[1].xyz, model[2].xyz);\n    float _166 = (dot(model[0].xyz, _161) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _923 = { mul(float4(position, 1.0f), model).xyz, (((_161 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _166, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _166), texcoord0 * _220_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _923;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _827 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_827, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _220_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 11,
            "type": "vec2",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_220",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_306",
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
