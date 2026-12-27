{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fb9743b6ea0b009fb4899e39d23f6f28553cea09c2e56a1b58f4f204a8209aee",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5352[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _741_fa_camera_pos : packoffset(c0);\n    float4 _741_fa_ambient : packoffset(c1);\n    float4 _741_fa_base_color : packoffset(c2);\n    float4 _741_fa_emissive : packoffset(c3);\n    float4 _741_fa_model_emissive : packoffset(c4);\n    float4 _741_fa_pbr : packoffset(c5);\n    float4 _741_fa_maps : packoffset(c6);\n    float4 _741_fa_fog : packoffset(c7);\n    float4 _741_fa_fog_b : packoffset(c8);\n    float4 _741_fa_fog_c : packoffset(c9);\n    float4 _741_fa_counts : packoffset(c10);\n    float4 _741_fa_env_sky : packoffset(c11);\n    float4 _741_fa_env_horizon : packoffset(c12);\n    float4 _741_fa_time : packoffset(c13);\n    float4 _741_fa_cl_vpx : packoffset(c14);\n    float4 _741_fa_cl_vpy : packoffset(c15);\n    float4 _741_fa_cl_vpw : packoffset(c16);\n    float4 _741_fa_cl_fwd : packoffset(c17);\n    float4 _741_fa_cl_grid : packoffset(c18);\n    float4 _741_fa_cl_info : packoffset(c19);\n    float4 _741_fa_layers_a : packoffset(c20);\n    float4 _741_fa_layers_b : packoffset(c21);\n    float4 _741_fa_layers_c : packoffset(c22);\n    float4 _741_fa_layers_d : packoffset(c23);\n    float4 _741_fa_ct_a : packoffset(c24);\n    float4 _741_fa_ct_b : packoffset(c25);\n    float4 _741_fa_ct_vpx : packoffset(c26);\n    float4 _741_fa_ct_vpy : packoffset(c27);\n    float4 _741_fa_ct_vpw : packoffset(c28);\n    float4 _741_fa_ct_fwd : packoffset(c29);\n    float4 _741_fa_tr_a : packoffset(c30);\n    float4 _741_fa_tr_b : packoffset(c31);\n    float4 _741_fa_probe_sh[9] : packoffset(c32);\n    float4 _741_fa_atlas : packoffset(c41);\n    float4 _741_fa_rpa_tile : packoffset(c42);\n    float4 _741_fa_rpa_pos : packoffset(c43);\n    float4 _741_fa_rpa_bx : packoffset(c44);\n    float4 _741_fa_rpa_by : packoffset(c45);\n    float4 _741_fa_rpa_bz : packoffset(c46);\n    float4 _741_fa_rpb_tile : packoffset(c47);\n    float4 _741_fa_rpb_pos : packoffset(c48);\n    float4 _741_fa_rpb_bx : packoffset(c49);\n    float4 _741_fa_rpb_by : packoffset(c50);\n    float4 _741_fa_rpb_bz : packoffset(c51);\n    float4 _741_fa_gi : packoffset(c52);\n    float4 _741_fa_gi_px : packoffset(c53);\n    float4 _741_fa_retro : packoffset(c54);\n    float4 _741_fa_retro_b : packoffset(c55);\n    float4 _741_fa_layers_e : packoffset(c56);\n    float4 _741_fa_layers_f : packoffset(c57);\n    float4 _741_fa_leaf_a : packoffset(c58);\n    float4 _741_fa_leaf_b : packoffset(c59);\n    float4 _741_fa_weather : packoffset(c60);\n    float4 _741_fa_weather2 : packoffset(c61);\n    float4 _741_fa_weather3 : packoffset(c62);\n    float4 _741_fa_weather4 : packoffset(c63);\n    float4 _741_fa_camera_pos_r : packoffset(c64);\n    float4 _741_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2435_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2435_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2435_fa_shadow_info[4] : packoffset(c20);\n    float4 _2435_fa_shadow_split : packoffset(c24);\n    float4 _2435_fa_shadow_cfg : packoffset(c25);\n    float4 _2435_fa_shadow_bias : packoffset(c26);\n    float4 _2435_fa_shadow_eye : packoffset(c27);\n    float4 _2435_fa_shadow_fwd : packoffset(c28);\n    float4 _2435_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8556;\n    if (_741_fa_retro_b.z > 0.5f)\n    {\n        _8556 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8556 = uv;\n    }\n    return _8556;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1699 = _741_fa_cl_info.x < 0.0f;\n    bool _1706;\n    if (!_1699)\n    {\n        _1706 = _741_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1706 = _1699;\n    }\n    bool _1714;\n    if (!_1706)\n    {\n        _1714 = _741_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1714 = _1706;\n    }\n    bool _1721;\n    if (!_1714)\n    {\n        _1721 = _741_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1721 = _1714;\n    }\n    bool _1728;\n    if (!_1721)\n    {\n        _1728 = _741_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1728 = _1721;\n    }\n    if (_1728)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1738 = float4(world_pos, 1.0f);\n    float _1744 = dot(_741_fa_cl_vpw, _1738);\n    if (!(_1744 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1766 = float2(dot(_741_fa_cl_vpx, _1738), dot(_741_fa_cl_vpy, _1738)) / _1744.xx;\n    int _1770 = int(_741_fa_cl_grid.x);\n    int _1774 = int(_741_fa_cl_grid.y);\n    int param = (int(_741_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_741_fa_cl_fwd.xyz, world_pos) + _741_fa_cl_fwd.w, _741_fa_cl_grid.w) / _741_fa_cl_grid.w) * _741_fa_cl_grid.z)), 0, int(_741_fa_cl_info.y) - 1) * _1774) + clamp(int(floor(((_1766.y * 0.5f) + 0.5f) * _741_fa_cl_grid.y)), 0, _1774 - 1)) * _1770)) + clamp(int(floor(((_1766.x * 0.5f) + 0.5f) * _741_fa_cl_grid.x)), 0, _1770 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1850 = fa_cluster_texel(param);\n    return int2(int(_1850.x), int(_1850.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7298 = dot(_741_fa_ct_fwd.xyz, world_pos) + _741_fa_ct_fwd.w;\n    float _7301 = fwidth(_7298);\n    bool _7304 = _741_fa_ct_b.y > 0.5f;\n    bool _7311;\n    if (!_7304)\n    {\n        _7311 = _741_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7311 = _7304;\n    }\n    if (_7311)\n    {\n        fa_rt_slope = min(1.5f * _7301, 0.100000001490116119384765625f * _7298);\n    }\n    fa_cl_ndir = int(_741_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7326 = fa_cluster_lookup(param);\n    fa_cl_slot = _7326.x;\n    fa_cl_local = _7326.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8540 = fa_linear_to_srgb(param);\n        c = _8540;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8548 = fa_srgb_to_linear(param_1);\n            c = _8548;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _625;\n    if (i.front_facing)\n    {\n        _625 = i.world_normal;\n    }\n    else\n    {\n        _625 = -i.world_normal;\n    }\n    float3 _649 = normalize(i.world_tangent.xyz - (_625 * dot(_625, i.world_tangent.xyz)));\n    float3 _676 = normalize(((_649 * m.x) + ((cross(_625, _649) * i.world_tangent.w) * m.y)) + (_625 * m.z));\n    float3 _679;\n    if (i.front_facing)\n    {\n        _679 = _676;\n    }\n    else\n    {\n        _679 = -_676;\n    }\n    return _679;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w);\n    float param = _741_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8702 = fa_tex_fix(param_2, param_3);\n    float4 _12164 = base_t;\n    _12164.x = _8702.x;\n    _12164.y = _8702.y;\n    _12164.z = _8702.z;\n    base_t = _12164;\n    float4 _8716 = (_12164 * _741_fa_base_color) * i.vertex_color;\n    float3 _11879 = i.world_normal;\n    float2 _11902 = 0.0f.xx;\n    if (_741_fa_maps.z > 0.5f)\n    {\n        float param_4 = _741_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8751 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8751 * 2.0f) - 1.0f.xxx;\n        bool _8758 = _741_fa_layers_f.w > 0.5f;\n        bool _8765;\n        if (_8758)\n        {\n            _8765 = _741_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8765 = _8758;\n        }\n        if (_8765)\n        {\n            _11902 = m.xy;\n        }\n        else\n        {\n            float3 _8774 = m;\n            float2 _8776 = _8774.xy * _741_fa_maps.x;\n            float3 _12172 = _8774;\n            _12172.x = _8776.x;\n            _12172.y = _8776.y;\n            m = _12172;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12172;\n            _11879 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w);\n    float param_10 = _741_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8806 = fa_tex_fix(param_12, param_13);\n    float4 _12175 = mrt;\n    _12175.x = _8806.x;\n    _12175.y = _8806.y;\n    _12175.z = _8806.z;\n    mrt = _12175;\n    float4 _8836 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w);\n    float param_14 = _741_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8836.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8847 = fa_tex_fix(param_16, param_17);\n    float param_18 = _741_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8879 = fa_tex_fix(param_20, param_21);\n    float _11884 = _741_fa_layers_a.x;\n    float _11885 = _741_fa_layers_a.y;\n    float _11888 = _741_fa_layers_a.z;\n    float _11887 = _741_fa_layers_b.w;\n    float _11890 = _741_fa_layers_c.x;\n    if (_741_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_741_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11884 *= _8847.y;\n            _11885 *= _8847.z;\n            _11887 *= _8836.w;\n        }\n        if (_741_fa_layers_c.z > 1.5f)\n        {\n            _11888 *= mrt.x;\n            _11890 *= mrt.w;\n        }\n    }\n    Surface _11929 = { _8716.xyz, _8716.w, _11879, clamp(_741_fa_pbr.x * _8806.z, 0.0f, 1.0f), clamp(_741_fa_pbr.y * _8806.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_741_fa_maps.y * (_8847.x - 1.0f)), _741_fa_emissive.xyz + (_741_fa_model_emissive.xyz * _8879), _11884, _11885, _741_fa_layers_b.xyz, _11887, _11888, _741_fa_layers_a.w, _11890, _741_fa_layers_c.y, _741_fa_layers_d.xyz, _741_fa_tr_a.x, _741_fa_tr_a.y, _741_fa_tr_b.xyz, _741_fa_tr_a.z, _741_fa_layers_e.x, _741_fa_layers_e.y, _741_fa_layers_e.z, _741_fa_layers_f.xyz, _741_fa_layers_e.w, _11902 };\n    return _11929;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0f));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1930 = rect.zw - rect.xy;\n    float2 _1934 = _1930 * atlas;\n    float2 _1938 = ddx * _1934;\n    float2 _1942 = ddy * _1934;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1930), clamp(0.5f * log2(max(max(dot(_1938, _1938), dot(_1942, _1942)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1975 = _741_fa_counts.y < 0.5f;\n    bool _1982;\n    if (!_1975)\n    {\n        _1982 = _741_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1982 = _1975;\n    }\n    if (_1982)\n    {\n        return;\n    }\n    float3 _1988 = ddx(world_pos);\n    float3 _1991 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1995 = fa_cluster_texel(param);\n    int _1999 = int(_1995.w);\n    if (_1999 < 1)\n    {\n        return;\n    }\n    int _2009 = int(_741_fa_counts.y + 0.5f);\n    int param_1 = _2009;\n    float4 _2013 = fa_light_texel(param_1);\n    float2 _2016 = _2013.yz;\n    int _2020 = int(_2013.w);\n    int param_2 = _2009 + 1;\n    float4 _2025 = fa_light_texel(param_2);\n    float _2026 = _2025.x;\n    int _2032 = int(_741_fa_counts.w + 0.5f) - 1;\n    int _2036 = int(_1995.z);\n    float3 _2301;\n    for (int k = 0; k < _1999; k++)\n    {\n        int _2049 = _2036 + k;\n        int param_3 = _2020 + (_2049 >> 2);\n        int _2066 = (_2009 + 2) + (int(fa_light_texel(param_3)[_2049 & 3]) * 7);\n        int param_4 = _2066 + 6;\n        float4 _2071 = fa_light_texel(param_4);\n        if (((int(_2071.w + 0.5f) >> _2032) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2066;\n        float4 _2086 = fa_light_texel(param_5);\n        int param_6 = _2066 + 1;\n        float4 _2091 = fa_light_texel(param_6);\n        int param_7 = _2066 + 2;\n        float4 _2096 = fa_light_texel(param_7);\n        float3 _2099 = _2086.xyz;\n        float _2104 = dot(_2099, world_pos) + _2086.w;\n        float3 _2106 = _2091.xyz;\n        float _2111 = dot(_2106, world_pos) + _2091.w;\n        float3 _2113 = _2096.xyz;\n        float _2118 = dot(_2113, world_pos) + _2096.w;\n        bool _2123 = abs(_2104) > 0.5f;\n        bool _2131;\n        if (!_2123)\n        {\n            _2131 = abs(_2111) > 0.5f;\n        }\n        else\n        {\n            _2131 = _2123;\n        }\n        bool _2139;\n        if (!_2131)\n        {\n            _2139 = abs(_2118) > 0.5f;\n        }\n        else\n        {\n            _2139 = _2131;\n        }\n        if (_2139)\n        {\n            continue;\n        }\n        float _2154 = clamp(dot(geo_normal, normalize(_2113)) * _2071.z, 0.0f, 1.0f);\n        if (_2154 <= 0.0f)\n        {\n            continue;\n        }\n        float _2174 = (clamp((0.5f - abs(_2118)) * 10.0f, 0.0f, 1.0f) * _2154) * _2071.x;\n        float2 _2182 = float2(_2104 + 0.5f, 0.5f - _2111);\n        float2 _2192 = float2(dot(_2099, _1988), dot(_2106, _1988));\n        float2 _2202 = float2(dot(_2099, _1991), dot(_2106, _1991));\n        int param_8 = _2066 + 5;\n        float4 _2207 = fa_light_texel(param_8);\n        int param_9 = _2066 + 3;\n        float4 _2212 = fa_light_texel(param_9);\n        int param_10 = _2066 + 4;\n        float4 _2217 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2207.xyz;\n        bool _2227 = _2212.z > _2212.x;\n        if (_2227)\n        {\n            float4 param_11 = _2212;\n            float2 param_12 = _2182;\n            float2 param_13 = _2016;\n            float2 param_14 = _2192;\n            float2 param_15 = _2202;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2026 > 0.5f) && (_2026 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2253 = fa_dc_to_linear(param_16);\n                float4 _11980 = tx;\n                _11980.x = _2253.x;\n                _11980.y = _2253.y;\n                _11980.z = _2253.z;\n                tx = _11980;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2174 * tex_a) * _2207.w, 0.0f, 1.0f).xxx);\n        if (_2217.z > _2217.x)\n        {\n            float4 param_17 = _2217;\n            float2 param_18 = _2182;\n            float2 param_19 = _2016;\n            float2 param_20 = _2192;\n            float2 param_21 = _2202;\n            float4 _2297 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2026 > 1.5f)\n            {\n                float3 param_22 = _2297.xyz;\n                float3 _2307 = fa_dc_to_srgb(param_22);\n                _2301 = _2307;\n            }\n            else\n            {\n                _2301 = _2297.xyz;\n            }\n            float3 _2316 = (_2301 * 2.0f) - 1.0f.xxx;\n            float2 _2321 = _2316.xy * _2071.y;\n            float3 _2343 = (normalize(_2099) * _2321.x) + (normalize(_2106) * _2321.y);\n            float3 _2346 = normalize(normal);\n            normal = normalize(lerp(_2346, normalize((_2346 * max(_2316.z, 0.0500000007450580596923828125f)) + (_2343 - (_2346 * dot(_2346, _2343)))), clamp(_2174 * (_2227 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9208 = ix < org.x;\n    bool _9217;\n    if (!_9208)\n    {\n        _9217 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9217 = _9208;\n    }\n    bool _9225;\n    if (!_9217)\n    {\n        _9225 = iz < org.y;\n    }\n    else\n    {\n        _9225 = _9217;\n    }\n    bool _9234;\n    if (!_9225)\n    {\n        _9234 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9234 = _9225;\n    }\n    if (_9234)\n    {\n        return 0.0f;\n    }\n    int _9244 = ((ix & 31) * 32) + (iz & 31);\n    int _9249 = base + (_9244 >> 2);\n    float4 _9260 = fa_light_tex.Load(int3(int2(_9249 & 1023, _9249 >> 10), 0));\n    int _9263 = _9244 & 3;\n    float _9267;\n    if (_9263 == 0)\n    {\n        _9267 = _9260.x;\n    }\n    else\n    {\n        float _9275;\n        if (_9263 == 1)\n        {\n            _9275 = _9260.y;\n        }\n        else\n        {\n            float _9283;\n            if (_9263 == 2)\n            {\n                _9283 = _9260.z;\n            }\n            else\n            {\n                _9283 = _9260.w;\n            }\n            _9275 = _9283;\n        }\n        _9267 = _9275;\n    }\n    return float(y < (_9267 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_741_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9313 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9318 = _9313.xz - 0.5f.xx;\n    float2 _9321 = floor(_9318);\n    float2 _9325 = _9318 - _9321;\n    int _9329 = int(_9321.x);\n    int _9333 = int(_9321.y);\n    int _9337 = int(_741_fa_weather3.x);\n    int2 _9345 = int2(int(_741_fa_weather3.y), int(_741_fa_weather3.z));\n    int param = _9329;\n    int param_1 = _9333;\n    float _9353 = _9313.y;\n    float param_2 = _9353;\n    int param_3 = _9337;\n    int2 param_4 = _9345;\n    int _9361 = _9329 + 1;\n    int param_5 = _9361;\n    int param_6 = _9333;\n    float param_7 = _9353;\n    int param_8 = _9337;\n    int2 param_9 = _9345;\n    int _9375 = _9333 + 1;\n    int param_10 = _9329;\n    int param_11 = _9375;\n    float param_12 = _9353;\n    int param_13 = _9337;\n    int2 param_14 = _9345;\n    int param_15 = _9361;\n    int param_16 = _9375;\n    float param_17 = _9353;\n    int param_18 = _9337;\n    int2 param_19 = _9345;\n    float _9405 = _9325.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9405), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9405), _9325.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _741_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8995 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9005 = _8995 + dot(_8995, _8995.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9005.x + _9005.y) * _9005.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9019 = floor(p);\n    float2 _9022 = frac(p);\n    float2 _9030 = (_9022 * _9022) * (3.0f.xx - (_9022 * 2.0f));\n    float2 _9035 = mod(_9019, period.xx);\n    float2 _9042 = mod(_9019 + 1.0f.xx, period.xx);\n    float2 param = _9035;\n    float2 param_1 = float2(_9042.x, _9035.y);\n    float _9054 = _9030.x;\n    float2 param_2 = float2(_9035.x, _9042.y);\n    float2 param_3 = _9042;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9054), lerp(fa_hash21(param_2), fa_hash21(param_3), _9054), _9030.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9097 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9097 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9105 = xz * 3.0f;\n    float2 _9111 = mod(floor(_9105), 3840.0f.xx);\n    float2 param = _9111 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9129 = frac(_9105) - 0.5f.xx;\n    float2 param_1 = _9111 + 3.0f.xx;\n    float2 param_2 = _9111 + 29.0f.xx;\n    float2 _9147 = _9129 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9111 + 17.0f.xx;\n    float _9159 = frac((_741_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9162 = length(_9147);\n    float _9167 = _9162 - (_9159 * 0.3499999940395355224609375f);\n    return (_9147 / max(_9162, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9167 * 70.0f) * (((1.0f - _9159) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9167)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9129.x), abs(_9129.y))))) * _9097);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9421 = clamp(_741_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9421;\n    float _9425 = clamp(_741_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9425;\n    float _9429 = clamp(_741_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9429;\n    if (((_9421 <= 0.0f) && (_9425 <= 0.0f)) && (_9429 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9447 = 1.0f - fa_shelter(param);\n    float _9449 = wet;\n    float _9450 = _9449 * _9447;\n    wet = _9450;\n    float _9452 = snow;\n    float _9453 = _9452 * _9447;\n    snow = _9453;\n    float _9455 = pud;\n    float _9456 = _9455 * _9447;\n    pud = _9456;\n    if (((_9450 <= 0.0f) && (_9453 <= 0.0f)) && (_9456 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9471 = s.normal;\n    float _9475 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9471).y);\n    float _9478 = s.metallic;\n    float _9480 = 1.0f - clamp(_9478, 0.0f, 1.0f);\n    float _9484 = 1.0f - _9475;\n    float _9485 = wet * _9484;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9485) * _9480));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9485);\n    float _9508 = (0.300000011920928955078125f * _9485) * _9480;\n    if (_9508 > s.clearcoat)\n    {\n        s.clearcoat = _9508;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9521;\n    if (pud > 0.0f)\n    {\n        _9521 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9521 = 0.0f;\n    }\n    if (_9521 > 0.0f)\n    {\n        float2 _9539 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9539 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9539 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9572 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9521) * _9484;\n        if (_9572 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9572.xxx);\n            float _9587 = clamp(_741_fa_weather2.x, 0.0f, 1.0f);\n            if (_9587 > 0.0f)\n            {\n                float2 param_5 = _9539;\n                float param_6 = _9587;\n                float param_7 = fa_footprint;\n                float2 _9599 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9599.x, 0.0f, _9599.y) * _9572);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9572));\n            s.metallic *= (1.0f - _9572);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9572);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9572);\n            s.clearcoat = max(s.clearcoat, _9572);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_741_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9475 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9484;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9475);\n    s.clearcoat *= _9484;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5278 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5286 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5289 = int(_5278);\n    int _5292 = int(_5286);\n    float _5302 = _5286 - float(_5292);\n    int _5356 = (_5289 * 9) + _5292;\n    int _5376 = ((_5289 + 1) * 9) + _5292;\n    return lerp(lerp(_5352[_5356], _5352[_5356 + 1], _5302), lerp(_5352[_5376], _5352[_5376 + 1], _5302), _5278 - float(_5289));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11788 = false;\n    float _11789 = 1.0f;\n    float _11790 = 1.0f;\n    float _11791 = 1.0f;\n    float _11792 = 0.0f;\n    float _11793 = 0.0f;\n    float _11794 = 0.0f;\n    float _11795 = 0.0f;\n    float _11797 = 1.0f;\n    bool _11798 = false;\n    float3 _11799 = 0.0f.xxx;\n    float _11800 = 1.0f;\n    float _11801 = 1.0f;\n    float _11802 = 1.0f;\n    float _11803 = 0.0f;\n    float _11804 = 0.0f;\n    float3 _11805 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11806 = float3(0.0f, 0.0f, 1.0f);\n    float _11807 = 1.0f;\n    float _11808 = 1.0f;\n    bool _11809 = false;\n    float _11810 = 0.0f;\n    float3 _11811 = float3(1.0f, 0.0f, 0.0f);\n    float _11812 = 0.0f;\n    float _11813 = 0.0f;\n    float3 _11814 = 1.0f.xxx;\n    float _11815 = 0.0f;\n    float _5436 = clamp(s.specular, 0.0f, 1.0f);\n    float _5440 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5445 = (_5436 != 1.0f) || (_5440 != 1.5f);\n    bool _5454;\n    if (!_5445)\n    {\n        _5454 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5454 = _5445;\n    }\n    if (_5454)\n    {\n        float _5462 = (_5440 - 1.0f) / (_5440 + 1.0f);\n        f0 = lerp(min((_5462 * _5462).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5436, s.albedo, metallic.xxx);\n        _11789 = lerp(_5436, 1.0f, metallic);\n        _11788 = true;\n    }\n    float _5489 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5489 > 0.0f)\n    {\n        float _5497 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11792 = _5489;\n        _11793 = _5497;\n        float _5504 = _5497 * _5497;\n        _11794 = _5504;\n        _11795 = _5504 * _5504;\n        float _5516 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11797 = _5516;\n        _11790 = 1.0f - (_5489 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5516, 0.0f, 1.0f), 5.0f))));\n        _11788 = true;\n    }\n    float3 _5535 = max(s.sheen_color, 0.0f.xxx);\n    float _5544 = max(_5535.x, max(_5535.y, _5535.z));\n    if (_5544 > 0.0f)\n    {\n        float _5552 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11798 = true;\n        _11799 = _5535;\n        _11800 = _5552;\n        _11801 = _5552 * _5552;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5552;\n        float _5569 = fa_sheen_albedo(param, param_1);\n        _11803 = _5569;\n        _11802 = 1.0f - min(_5544 * _5569, 1.0f);\n        _11788 = true;\n    }\n    _11791 = _11790 * _11802;\n    float _5588 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5588 != 0.0f)\n    {\n        float3 _5603 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5603;\n        if (dot(_5603, _5603) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5615 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5615.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5615.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5615.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5619 = t;\n        float3 _5620 = normalize(_5619);\n        t = _5620;\n        float3 _5645 = normalize((_5620 * cos(s.anisotropy_rotation)) + ((cross(n, _5620) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11805 = _5645;\n        _11806 = cross(n, _5645);\n        float _5655 = roughness * roughness;\n        float _5661 = lerp(_5655, 1.0f, _5588 * _5588);\n        bool _5663 = _5588 > 0.0f;\n        _11807 = _5663 ? _5661 : _5655;\n        _11808 = _5663 ? _5655 : _5661;\n        _11804 = _5588;\n        _11788 = true;\n    }\n    float _5680 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5680 > 0.0f)\n    {\n        float3 _5695 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5695;\n        if (dot(_5695, _5695) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5706 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5706.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5706.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5706.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5710 = t_1;\n        float3 _5711 = normalize(_5710);\n        t_1 = _5711;\n        float3 _5720 = cross(n, _5711) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11811 = normalize((t_1 * s.hair_flow.x) + (_5720 * s.hair_flow.y));\n        }\n        else\n        {\n            _11811 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5720 * sin(s.anisotropy_rotation)));\n        }\n        _11809 = true;\n        _11810 = _5680;\n        _11812 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11813 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11814 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11815 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5680;\n        _11788 = true;\n    }\n    FaLayers _11844 = { _11788, _11789, _11790, _11791, _11792, _11793, _11794, _11795, i.world_normal, _11797, _11798, _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815 };\n    return _11844;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4492_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4492_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_741_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4433 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4433;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_741_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5089 = (1.0f - _741_fa_rpa_tile.w) - _741_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5094 = _741_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5089 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5094)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _741_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5089;\n            }\n        }\n        else\n        {\n            amb = _741_fa_ambient.xyz * _5089;\n        }\n    }\n    bool _5145 = _741_fa_rpa_tile.w > 0.0f;\n    if (_5145)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _741_fa_rpa_tile.xy;\n            float param_4 = _741_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _741_fa_rpa_tile.w);\n        }\n    }\n    bool _5176 = _741_fa_rpb_tile.w > 0.0f;\n    if (_5176)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _741_fa_rpb_tile.xy;\n            float param_7 = _741_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _741_fa_rpb_tile.w);\n        }\n    }\n    if ((_5094 || _5145) || _5176)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4453 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4456 = _4453.x;\n    float _4458 = _4453.z;\n    float2 e = float2(_4456, _4458);\n    if (_4453.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4458)) * ((_4456 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4456)) * ((_4458 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9688 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9693 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9698 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9703 = fa_light_texel(param_3);\n    bool _9706 = _9703.z < 0.5f;\n    bool _9714;\n    if (!_9706)\n    {\n        _9714 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9714 = _9706;\n    }\n    if (_9714)\n    {\n        return 0.0f.xxx;\n    }\n    float _9721 = max(_9688.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9724 = _9693.xyz;\n    float3 _9728 = _9688.xyz;\n    float3 _9732 = (fa_world_pos - _9728) / _9721.xxx;\n    float3 _9741 = min(_9732 + 0.5f.xxx, (_9724 - 0.5f.xxx) - _9732);\n    float _9750 = min(_9741.x, min(_9741.y, _9741.z));\n    if (!(_9750 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9765 = _9724 - 1.0f.xxx;\n    float3 _9766 = clamp(_9732, 0.0f.xxx, _9765);\n    float3 _9774 = min(floor(_9766), max(_9724 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9778 = _9766 - _9774;\n    float3 _9789 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9721));\n    int _9794 = int(_9698.y + 0.5f);\n    float _9799 = 0.3257350027561187744140625f * n.y;\n    float _9803 = 0.3257350027561187744140625f * n.z;\n    float _9807 = 0.3257350027561187744140625f * n.x;\n    float _9814 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9821 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9830 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9837 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9850 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9857 = 8 + int(_9703.w);\n    float _9884;\n    float _9897;\n    float _9911;\n    for (int k = 0; k < _9857; k++)\n    {\n        float _9870 = float(k & 1);\n        float _9874 = float((k >> 1) & 1);\n        float _9878 = float((k >> 2) & 1);\n        if (_9870 > 0.5f)\n        {\n            _9884 = _9778.x;\n        }\n        else\n        {\n            _9884 = 1.0f - _9778.x;\n        }\n        if (_9874 > 0.5f)\n        {\n            _9897 = _9778.y;\n        }\n        else\n        {\n            _9897 = 1.0f - _9778.y;\n        }\n        if (_9878 > 0.5f)\n        {\n            _9911 = _9778.z;\n        }\n        else\n        {\n            _9911 = 1.0f - _9778.z;\n        }\n        float _9921 = (_9884 * _9897) * _9911;\n        if (!(_9921 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9934 = min(_9774 + float3(_9870, _9874, _9878), _9765);\n        int _9954 = int(((_9698.x + _9934.x) + (_9693.x * (_9934.y + (_9693.y * _9934.z)))) + 0.5f);\n        float2 _9969 = float2(float(_9954 % _9794) * 10.0f, 1024.0f + (float(_9954 / _9794) * 11.0f));\n        float2 param_4 = _9969 + float2(9.5f, 10.5f);\n        float4 _9977 = fa_gi_fetch(param_4);\n        bool _9980 = _9977.y < 0.5f;\n        bool _9989;\n        if (!_9980)\n        {\n            _9989 = _9977.x > _9703.y;\n        }\n        else\n        {\n            _9989 = _9980;\n        }\n        if (_9989)\n        {\n            continue;\n        }\n        float3 _10001 = _9789 - (_9728 + (_9934 * _9721));\n        float _10004 = length(_10001);\n        float3 _10010 = _10001 / max(_10004, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10020 = max(9.9999997473787516355514526367188e-05f, (dot(-_10010, n) + 1.0f) * 0.5f);\n        float w = _9921 * (_10020 * _10020);\n        float3 param_5 = _10010;\n        float2 param_6 = (_9969 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10039 = fa_gi_fetch(param_6);\n        float _10046 = _10004 / max(_9698.z, 9.9999997473787516355514526367188e-05f);\n        float _10049 = _10039.x;\n        if (_10046 > _10049)\n        {\n            float _10062 = max(_10039.y - (_10049 * _10049), 0.0f);\n            float _10067 = _10046 - _10049;\n            float _10076 = _10062 / max(_10062 + (_10067 * _10067), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10076 * _10076) * _10076);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9969 + float2(0.5f, 10.5f);\n        float2 param_8 = _9969 + float2(1.5f, 10.5f);\n        float2 param_9 = _9969 + float2(2.5f, 10.5f);\n        float2 param_10 = _9969 + float2(3.5f, 10.5f);\n        float2 param_11 = _9969 + float2(4.5f, 10.5f);\n        float2 param_12 = _9969 + float2(5.5f, 10.5f);\n        float2 param_13 = _9969 + float2(6.5f, 10.5f);\n        float2 param_14 = _9969 + float2(7.5f, 10.5f);\n        float2 param_15 = _9969 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9799)) + (fa_gi_fetch(param_9).xyz * _9803)) + (fa_gi_fetch(param_10).xyz * _9807)) + (fa_gi_fetch(param_11).xyz * _9814)) + (fa_gi_fetch(param_12).xyz * _9821)) + (fa_gi_fetch(param_13).xyz * _9830)) + (fa_gi_fetch(param_14).xyz * _9837)) + (fa_gi_fetch(param_15).xyz * _9850)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9750 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10200;\n    if (_741_fa_gi.z > 0.5f)\n    {\n        _10200 = _9703.x;\n    }\n    else\n    {\n        _10200 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9698.w * _10200);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _10221 = _741_fa_stereo_px.x > 0.0f;\n    bool _10229;\n    if (_10221)\n    {\n        _10229 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n    }\n    else\n    {\n        _10229 = _10221;\n    }\n    float4 _10230;\n    if (_10229)\n    {\n        _10230 = _741_fa_camera_pos_r;\n    }\n    else\n    {\n        _10230 = _741_fa_camera_pos;\n    }\n    float3 _10242 = normalize(_10230.xyz - fa_world_pos);\n    int _10247 = int(_741_fa_gi.x + 0.5f);\n    int _10252 = int(_741_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10252) && (k < 8); k++)\n    {\n        int param = _10247 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10242;\n        float3 _10277 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10282 = param_3 * left;\n        acc += (_10277 * _10282);\n        left -= _10282;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_741_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10311 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10311;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_741_fa_gi_px.x > 0.5f)\n    {\n        float4 _10353 = float4(fa_world_pos, 1.0f);\n        float2 _10372 = float2(dot(_741_fa_ct_vpx, _10353), dot(_741_fa_ct_vpy, _10353)) / max(dot(_741_fa_ct_vpw, _10353), 9.9999997473787516355514526367188e-05f).xx;\n        float _10381;\n        if (_741_fa_ct_a.y > 0.5f)\n        {\n            _10381 = (_10372.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10381 = 0.5f - (_10372.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10372.x * 0.5f) + 0.5f, _10381) * _741_fa_ct_a.zw), int2(0, 0), int2(_741_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_741_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _741_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_741_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_741_fa_cl_info.x) + int(_741_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_741_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7268;\n    if (fa_lm.z > 0.5f)\n    {\n        _7268 = 0.0f;\n    }\n    else\n    {\n        _7268 = 1.0f - clamp(_741_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7279 = _7268 < 1.0f;\n    bool _7285;\n    if (_7279)\n    {\n        int param = li;\n        _7285 = fa_light_baked(param);\n    }\n    else\n    {\n        _7285 = _7279;\n    }\n    return _7285 ? _7268 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7506 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7512;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7512 = normalize(_7506);\n    }\n    else\n    {\n        _7512 = normalize(_7506 - world_pos);\n    }\n    float3 _7527;\n    if (dot(gn, _7512) < 0.0f)\n    {\n        _7527 = -gn;\n    }\n    else\n    {\n        _7527 = gn;\n    }\n    return _7527;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _809_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _809_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _927 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _940 = (c - (ru * hx)) - p;\n        float3 _946 = ru * (2.0f * hx);\n        float _952 = max(dot(_946, _946), 9.9999999392252902907785028219223e-09f);\n        float _956 = dot(_940, _946);\n        float t = clamp((-_956) / _952, 0.0f, 1.0f);\n        if (_927)\n        {\n            float _971 = dot(r, _946);\n            float _977 = _952 - (_971 * _971);\n            if (abs(_977) > (9.9999997473787516355514526367188e-06f * _952))\n            {\n                t = clamp(((dot(r, _940) * _971) - _956) / _977, 0.0f, 1.0f);\n            }\n        }\n        return (p + _940) + (_946 * t);\n    }\n    float3 q = p;\n    float _1009 = dot(r, axis);\n    bool _1017;\n    if (_927)\n    {\n        _1017 = abs(_1009) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1017 = _927;\n    }\n    if (_1017)\n    {\n        float _1027 = dot(c - p, axis) / _1009;\n        if (_1027 > 0.0f)\n        {\n            q = p + (r * _1027);\n        }\n    }\n    float3 _1040 = q - c;\n    float2 xy = float2(dot(_1040, ru), dot(_1040, uu));\n    if (shape > 0.5f)\n    {\n        float _1055 = length(xy);\n        if (_1055 > hx)\n        {\n            xy *= (hx / _1055);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _691 = abs(d);\n    float _693 = _691.x;\n    float _695 = _691.y;\n    bool _696 = _693 >= _695;\n    bool _704;\n    if (_696)\n    {\n        _704 = _693 >= _691.z;\n    }\n    else\n    {\n        _704 = _696;\n    }\n    int _705;\n    if (_704)\n    {\n        _705 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _718;\n        if (_695 >= _691.z)\n        {\n            _718 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _718 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _705 = _718;\n    }\n    return _705;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _847 = dot(d, right);\n    float _851 = dot(d, up);\n    float _862;\n    if (((_847 * _847) + (_851 * _851)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _862 = atan2(_851, _847) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _862 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_862 - floor(_862)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1093 = fa_light_base(param);\n    bool _1097 = _741_fa_ambient.w > 4.5f;\n    int param_1 = _1093;\n    float4 _1101 = fa_light_texel(param_1);\n    int param_2 = _1093 + 1;\n    float4 _1106 = fa_light_texel(param_2);\n    float _1109 = _1106.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1119 = _1097 && (_1109 > 2.5f);\n    fa_light_is_area = _1119;\n    bool _1121 = _1109 < 0.5f;\n    float3 l;\n    if (_1121)\n    {\n        l = normalize(_1101.xyz);\n        if (_1097)\n        {\n            int param_3 = _1093 + 6;\n            float4 _1135 = fa_light_texel(param_3);\n            if (_1135.z > 0.5f)\n            {\n                int param_4 = _1093 + 4;\n                float4 _1145 = fa_light_texel(param_4);\n                int param_5 = _1093 + 5;\n                float4 _1150 = fa_light_texel(param_5);\n                float2 param_6 = _1135.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1145.xyz) * _1145.w, (-dot(world_pos, _1150.xyz)) * _1150.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1180 = _1101.xyz;\n        float3 _1182 = _1180 - world_pos;\n        float3 to_light = _1182;\n        float _1185 = length(_1182);\n        float reach = _1185;\n        bool front = true;\n        if (_1119)\n        {\n            int param_8 = _1093 + 7;\n            reach = max(_1185 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1093 + 4;\n            float4 _1209 = fa_light_texel(param_9);\n            int param_10 = _1093 + 5;\n            float4 _1214 = fa_light_texel(param_10);\n            int param_11 = _1093 + 6;\n            float4 _1219 = fa_light_texel(param_11);\n            float _1220 = _1219.w;\n            int param_12 = _1093 + 2;\n            float3 _1227 = normalize(fa_light_texel(param_12).xyz);\n            bool _1229 = _1220 > 1.5f;\n            bool _1237;\n            if (!_1229)\n            {\n                _1237 = dot(_1227, to_light) < 0.0f;\n            }\n            else\n            {\n                _1237 = _1229;\n            }\n            front = _1237;\n            float3 r = 0.0f.xxx;\n            bool _1244 = _741_fa_stereo_px.x > 0.0f;\n            bool _1255;\n            if (_1244)\n            {\n                _1255 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n            }\n            else\n            {\n                _1255 = _1244;\n            }\n            float4 _1256;\n            if (_1255)\n            {\n                _1256 = _741_fa_camera_pos_r;\n            }\n            else\n            {\n                _1256 = _741_fa_camera_pos;\n            }\n            float3 _1269 = _1256.xyz - world_pos;\n            bool _1273 = dot(n, n) > 0.5f;\n            bool _1281;\n            if (_1273)\n            {\n                _1281 = dot(_1269, _1269) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1281 = _1273;\n            }\n            if (_1281)\n            {\n                r = reflect(-normalize(_1269), normalize(n));\n            }\n            float3 param_13 = _1180;\n            float3 param_14 = _1227;\n            float3 param_15 = _1209.xyz;\n            float3 param_16 = _1214.xyz;\n            float param_17 = _1209.w;\n            float param_18 = _1214.w;\n            float param_19 = _1220;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1317 = length(to_light);\n        dist = _1317;\n        l = to_light / max(_1317, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1331 = reach / max(_1101.w, 0.001000000047497451305389404296875f);\n        float _1337 = clamp(1.0f - (_1331 * _1331), 0.0f, 1.0f);\n        float _1339;\n        if (front)\n        {\n            _1339 = _1337 * _1337;\n        }\n        else\n        {\n            _1339 = 0.0f;\n        }\n        atten = _1339;\n        bool _1350 = _1109 < 2.5f;\n        if ((_1109 > 1.5f) && _1350)\n        {\n            int param_22 = _1093 + 2;\n            float4 _1358 = fa_light_texel(param_22);\n            float _1368 = _1358.w;\n            int param_23 = _1093 + 3;\n            float4 _1373 = fa_light_texel(param_23);\n            float _1374 = _1373.x;\n            float cos_inner = _1374;\n            if (_1374 > 1.5f)\n            {\n                cos_inner = lerp(_1368, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1368, cos_inner, dot(-l, normalize(_1358.xyz)));\n        }\n        if (_1097 && (_1109 < 1.5f))\n        {\n            int param_24 = _1093 + 6;\n            float4 _1398 = fa_light_texel(param_24);\n            if (_1398.z > 0.5f)\n            {\n                float3 _1406 = -to_light;\n                int param_25 = _1093 + 4;\n                int param_26 = _1093 + 5;\n                float3 _1420 = fa_light_texel(param_25).xyz;\n                float3 _1424 = fa_light_texel(param_26).xyz;\n                float3 _1433 = float3(dot(_1406, _1420), dot(_1406, _1424), dot(_1406, cross(_1420, _1424)));\n                float3 param_27 = _1433;\n                int _1437 = fa_cube_face(param_27);\n                int param_28 = _1437;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1464 = float2(dot(_1433, cross(param_29, param_30)), dot(_1433, param_30)) / max(dot(_1433, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1468 = _1437 / 3;\n                float2 param_31 = _1398.xy + (float2(float(_1437 - (_1468 * 3)), float(_1468)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1464.x), 0.5f - (0.5f * _1464.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1093 + 7;\n            float4 _1498 = fa_light_texel(param_33);\n            if (_1498.z > 0.5f)\n            {\n                int param_34 = _1093 + 2;\n                int param_35 = _1093 + 4;\n                int param_36 = _1093 + 5;\n                float2 param_37 = _1498.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1097 && _1350)\n            {\n                int param_42 = _1093 + 6;\n                float4 _1545 = fa_light_texel(param_42);\n                int param_43 = _1093 + 7;\n                float4 _1550 = fa_light_texel(param_43);\n                bool _1553 = _1545.z > 0.5f;\n                bool _1560;\n                if (!_1553)\n                {\n                    _1560 = _1550.z > 0.5f;\n                }\n                else\n                {\n                    _1560 = _1553;\n                }\n                if (_1560)\n                {\n                    int param_44 = _1093 + 2;\n                    float4 _1567 = fa_light_texel(param_44);\n                    float3 _1571 = normalize(_1567.xyz);\n                    int param_45 = _1093 + 4;\n                    float4 _1576 = fa_light_texel(param_45);\n                    int param_46 = _1093 + 5;\n                    float4 _1581 = fa_light_texel(param_46);\n                    if (_1553)\n                    {\n                        float3 _1589 = -to_light;\n                        float _1596 = _1567.w;\n                        float _1612 = 0.5f / max(dot(_1589, _1571) * (sqrt(max(1.0f - (_1596 * _1596), 0.0f)) / max(_1596, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1545.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1589, _1576.xyz) * _1612), 0.5f - (dot(_1589, _1581.xyz) * _1612));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1550.z > 0.5f)\n                    {\n                        float2 param_49 = _1550.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1571;\n                        float3 param_52 = _1576.xyz;\n                        float3 param_53 = _1581.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11776 = _1106.xyz * atten;\n    if (_1097)\n    {\n        _11776 *= fa_light_tint;\n    }\n    int _1681;\n    if (_1121)\n    {\n        _1681 = 0;\n    }\n    else\n    {\n        _1681 = ((_1109 > 1.5f) && (_1109 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11787 = { l, _11776, atten, 1.0f, dist, _1681 };\n    return _11787;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2425;\n    if (i == 0)\n    {\n        _2425 = _2435_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2441;\n        if (i == 1)\n        {\n            _2441 = _2435_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2449;\n            if (i == 2)\n            {\n                _2449 = _2435_fa_shadow_split.z;\n            }\n            else\n            {\n                _2449 = _2435_fa_shadow_split.w;\n            }\n            _2441 = _2449;\n        }\n        _2425 = _2441;\n    }\n    return _2425;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2482 = fa_shadow_depth(param, param_1);\n    float _2486;\n    if (conv.x < 0.5f)\n    {\n        _2486 = _2482;\n    }\n    else\n    {\n        _2486 = (conv.y * conv.z) / (conv.z - (_2482 * (conv.z - conv.y)));\n    }\n    return _2486;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2386;\n    if (gl_FragCoord.x >= _741_fa_stereo_px.x)\n    {\n        _2386 = _741_fa_stereo_px.x;\n    }\n    else\n    {\n        _2386 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2386, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2532 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2538 = float2(cos(_2532), sin(_2532));\n    float2 dir = _2538;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2547;\n        if (k < 0.0f)\n        {\n            _2547 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2547 = k;\n        }\n        float _2566 = clamp((_2547 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2585 = sqrt((float(i) + 0.5f) * 0.0625f) * _2566;\n            float2 param_3 = uv + (dir * (_2435_fa_shadow_bias.zw * _2585));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2599 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2599 < (zr - (_2585 * plane)))\n            {\n                sum += _2599;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2627 = sum / cnt;\n        float _2637;\n        if (k < 0.0f)\n        {\n            _2637 = (-k) / max(_2627, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2637 = k;\n        }\n        radius = clamp(((max(zr - _2627, 0.0f) * unit) * _2637) / texel_m, 1.5f, 16.0f);\n        dir = _2538;\n    }\n    float lit = 0.0f;\n    int _2663 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2663; i_1++)\n    {\n        float _2682 = sqrt((float(i_1) + 0.5f) / float(_2663)) * radius;\n        float2 param_7 = uv + (dir * (_2435_fa_shadow_bias.zw * _2682));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2682 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2663);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2728 = max(_2435_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2733 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2739 = sqrt(1.0f - (_2733 * _2733));\n    float _2747 = min(_2739 / max(_2733, 0.20000000298023223876953125f), 4.0f);\n    float _2752;\n    if (_2435_fa_shadow_bias.y > 0.0f)\n    {\n        _2752 = _2435_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2752 = 1.5f * _2435_fa_shadow_info[ci].x;\n    }\n    float4 _2777 = mul(float4(world + (n * (_2752 * _2739)), 1.0f), _2435_fa_shadow_mat[ci]);\n    float _2784 = _2777.x;\n    bool _2787 = _2784 < _2435_fa_shadow_rect[ci].x;\n    bool _2796;\n    if (!_2787)\n    {\n        _2796 = _2784 > _2435_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2796 = _2787;\n    }\n    bool _2805;\n    if (!_2796)\n    {\n        _2805 = _2777.y < _2435_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2805 = _2796;\n    }\n    bool _2814;\n    if (!_2805)\n    {\n        _2814 = _2777.y > _2435_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2814 = _2805;\n    }\n    bool _2821;\n    if (!_2814)\n    {\n        _2821 = _2777.z > 1.0f;\n    }\n    else\n    {\n        _2821 = _2814;\n    }\n    if (_2821)\n    {\n        return -1.0f;\n    }\n    float _2829;\n    if (_2435_fa_shadow_bias.x > 0.0f)\n    {\n        _2829 = _2435_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2829 = 1.5f * _2435_fa_shadow_info[ci].x;\n    }\n    float2 param = _2777.xy;\n    float4 param_1 = _2435_fa_shadow_rect[ci];\n    float param_2 = _2777.z - ((_2829 * (1.0f + (0.5f * _2747))) / _2728);\n    float param_3 = _2435_fa_shadow_info[ci].x;\n    float param_4 = _2728;\n    float param_5 = _2728 * 0.25f;\n    float param_6 = ((_2435_fa_shadow_info[ci].x * min(_2747, 3.0f)) * 0.5f) / _2728;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2435_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2435_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_741_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3207 = int(_2435_fa_shadow_cfg.x + 0.5f);\n    if (_3207 < 1)\n    {\n        return 1.0f;\n    }\n    float _3222 = dot(world - _2435_fa_shadow_eye.xyz, _2435_fa_shadow_fwd.xyz);\n    int param = _3207 - 1;\n    if (_3222 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3234 = _3207 > 1;\n    bool _3241;\n    if (_3234)\n    {\n        _3241 = _3222 > _2435_fa_shadow_split.x;\n    }\n    else\n    {\n        _3241 = _3234;\n    }\n    if (_3241)\n    {\n        ci = 1;\n    }\n    bool _3245 = _3207 > 2;\n    bool _3252;\n    if (_3245)\n    {\n        _3252 = _3222 > _2435_fa_shadow_split.y;\n    }\n    else\n    {\n        _3252 = _3245;\n    }\n    if (_3252)\n    {\n        ci = 2;\n    }\n    bool _3256 = _3207 > 3;\n    bool _3263;\n    if (_3256)\n    {\n        _3263 = _3222 > _2435_fa_shadow_split.z;\n    }\n    else\n    {\n        _3263 = _3256;\n    }\n    if (_3263)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3274 = min(_3207, 4);\n    float _3315;\n    for (int c = ci; c < _3274; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3294 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3294;\n            break;\n        }\n        if (_3294 < 0.0f)\n        {\n            continue;\n        }\n        s = _3294;\n        ci = c;\n        if (_2435_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3315 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3315 = _2435_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3334 = _2435_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3315, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3222 - (fa_shadow_split_at(param_7) - _3334)) / _3334, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3366;\n        if ((ci + 1) < _3207)\n        {\n            _3366 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3366 = 1.0f;\n        }\n        s = lerp(s, _3366, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3492 = _741_fa_ct_b.y > 0.5f;\n    bool _3498;\n    if (_3492)\n    {\n        _3498 = _741_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3498 = _3492;\n    }\n    if (_3498)\n    {\n        float _3512 = dot(_741_fa_ct_fwd.xyz, fa_world_pos) + _741_fa_ct_fwd.w;\n        float4 _3520 = float4(fa_world_pos, 1.0f);\n        float _3526 = dot(_741_fa_ct_vpw, _3520);\n        if (_3526 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3545 = float2(dot(_741_fa_ct_vpx, _3520), dot(_741_fa_ct_vpy, _3520)) / _3526.xx;\n            float _3550 = (_3545.x * 0.5f) + 0.5f;\n            float _3554;\n            if (_741_fa_ct_a.y > 0.5f)\n            {\n                _3554 = (_3545.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3554 = 0.5f - (_3545.y * 0.5f);\n            }\n            bool _3570 = _3550 >= 0.0f;\n            bool _3576;\n            if (_3570)\n            {\n                _3576 = _3550 < 1.0f;\n            }\n            else\n            {\n                _3576 = _3570;\n            }\n            bool _3582;\n            if (_3576)\n            {\n                _3582 = _3554 >= 0.0f;\n            }\n            else\n            {\n                _3582 = _3576;\n            }\n            bool _3588;\n            if (_3582)\n            {\n                _3588 = _3554 < 1.0f;\n            }\n            else\n            {\n                _3588 = _3582;\n            }\n            if (_3588)\n            {\n                int2 _3604 = clamp(int2(float2(_3550, _3554) * _741_fa_ct_a.zw), int2(0, 0), int2(_741_fa_ct_a.zw) - int2(1, 1));\n                float4 _3612 = fa_screen_tex.Load(int3(_3604, 0));\n                bool _3615 = _3612.w > 0.5f;\n                bool _3631;\n                if (_3615)\n                {\n                    _3631 = abs(_3512 - _3612.x) <= (((0.00200000009499490261077880859375f * _3512) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3631 = _3615;\n                }\n                if (_3631)\n                {\n                    rt_hit = true;\n                    rt_vis = _3612.y;\n                    if (_741_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _3651 = fa_screen_tex.Load(int3(_3604 + int2(int(_741_fa_ct_a.z), 0), 0));\n                        float _3652 = _3651.x;\n                        if (_3652 < 16777214.0f)\n                        {\n                            float param = _3652;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3665 = _741_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _3665)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3683;\n        if (_3665)\n        {\n            _3683 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3683 = rt_vis;\n        }\n        return _3683;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _3701 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3708 = fa_screen_tex.Load(int3(_3701, 0));\n    bool _3711 = _3708.w > 0.5f;\n    bool _3721;\n    if (_3711)\n    {\n        _3721 = abs(d - _3708.x) <= tol;\n    }\n    else\n    {\n        _3721 = _3711;\n    }\n    if (_3721)\n    {\n        best = min(best, mod(floor(_3708.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _3701;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2887 = _741_fa_pbr.z < 0.5f;\n    bool _2894;\n    if (!_2887)\n    {\n        _2894 = _2435_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2894 = _2887;\n    }\n    if (_2894)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2435_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2907 = fa_light_texel(param);\n    float _2908 = _2907.x;\n    if (_2908 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2917 = int(_2908 + 0.5f);\n    int param_1 = _2917;\n    float4 _2921 = fa_light_texel(param_1);\n    int param_2 = _2917 + 1;\n    float4 _2926 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2929 = _2921.y;\n    if (_2929 > 0.0f)\n    {\n        float _2946 = 1.0f - smoothstep(0.75f * _2929, _2929, length(world - _2435_fa_shadow_eye.xyz));\n        fade = _2946;\n        if (_2946 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2921.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2970 = (_2917 + 2) + (face * 6);\n    int param_4 = _2970;\n    int param_5 = _2970 + 1;\n    int param_6 = _2970 + 3;\n    float4 _2984 = fa_light_texel(param_6);\n    int param_7 = _2970 + 4;\n    float4 _2989 = fa_light_texel(param_7);\n    int param_8 = _2970 + 5;\n    float4 _2994 = fa_light_texel(param_8);\n    float _3006 = _2994.x * max(dot(_2984, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3011 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3034 = clamp(dot(n, _2984.xyz), -1.0f, 1.0f);\n    float _3053 = min(sqrt(1.0f - (_3034 * _3034)) / max(abs(dot(n, world - lpos)) / max(dot(_2984, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3056 = _2926.y;\n    float _3058;\n    if (_3056 > 0.0f)\n    {\n        _3058 = _3056;\n    }\n    else\n    {\n        _3058 = 1.5f * _3006;\n    }\n    float4 _3078 = float4(world + (n * (_3058 * sqrt(1.0f - (_3011 * _3011)))), 1.0f);\n    float _3082 = dot(_2984, _3078);\n    float _3085 = _2994.y;\n    if (_3082 < _3085)\n    {\n        return 1.0f;\n    }\n    float2 _3100 = float2(dot(fa_light_texel(param_4), _3078), dot(fa_light_texel(param_5), _3078)) / _3082.xx;\n    float _3102 = _3100.x;\n    bool _3105 = _3102 < _2989.x;\n    bool _3114;\n    if (!_3105)\n    {\n        _3114 = _3102 > _2989.z;\n    }\n    else\n    {\n        _3114 = _3105;\n    }\n    bool _3123;\n    if (!_3114)\n    {\n        _3123 = _3100.y < _2989.y;\n    }\n    else\n    {\n        _3123 = _3114;\n    }\n    bool _3132;\n    if (!_3123)\n    {\n        _3132 = _3100.y > _2989.w;\n    }\n    else\n    {\n        _3132 = _3123;\n    }\n    if (_3132)\n    {\n        return 1.0f;\n    }\n    float _3138 = _2926.x;\n    float _3140;\n    if (_3138 > 0.0f)\n    {\n        _3140 = _3138;\n    }\n    else\n    {\n        _3140 = 1.5f * _3006;\n    }\n    float2 param_9 = _3100;\n    float4 param_10 = _2989;\n    float param_11 = _3082 - (_3140 * (1.0f + (0.5f * _3053)));\n    float param_12 = _3006;\n    float param_13 = 1.0f;\n    float param_14 = _2994.z * 0.25f;\n    float param_15 = (_3006 * min(_3053, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3085, _2994.z);\n    int param_17 = int(_2921.z + 0.5f);\n    float param_18 = _2921.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3970 = _741_fa_ct_b.w > 0.5f;\n    bool _3976;\n    if (_3970)\n    {\n        _3976 = _741_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3976 = _3970;\n    }\n    bool _3982;\n    if (_3976)\n    {\n        _3982 = _2435_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3982 = _3976;\n    }\n    if (_3982)\n    {\n        int param = (int(_2435_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3994 = fa_light_texel(param);\n        float _3995 = _3994.z;\n        if (_3995 > 0.5f)\n        {\n            traced = true;\n            float _4008 = dot(_741_fa_ct_fwd.xyz, world) + _741_fa_ct_fwd.w;\n            float _4013 = fa_rt_slope;\n            float _4014 = ((0.00200000009499490261077880859375f * _4008) + 0.00999999977648258209228515625f) + _4013;\n            float4 _4020 = float4(world, 1.0f);\n            float _4025 = dot(_741_fa_ct_vpw, _4020);\n            if (_4025 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4042 = float2(dot(_741_fa_ct_vpx, _4020), dot(_741_fa_ct_vpy, _4020)) / _4025.xx;\n                float _4047 = (_4042.x * 0.5f) + 0.5f;\n                float _4051;\n                if (_741_fa_ct_a.y > 0.5f)\n                {\n                    _4051 = (_4042.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4051 = 0.5f - (_4042.y * 0.5f);\n                }\n                bool _4067 = _4047 >= 0.0f;\n                bool _4073;\n                if (_4067)\n                {\n                    _4073 = _4047 < 1.0f;\n                }\n                else\n                {\n                    _4073 = _4067;\n                }\n                bool _4079;\n                if (_4073)\n                {\n                    _4079 = _4051 >= 0.0f;\n                }\n                else\n                {\n                    _4079 = _4073;\n                }\n                bool _4085;\n                if (_4079)\n                {\n                    _4085 = _4051 < 1.0f;\n                }\n                else\n                {\n                    _4085 = _4079;\n                }\n                if (_4085)\n                {\n                    int2 _4092 = int2(_741_fa_ct_a.zw);\n                    int2 _4103 = clamp(int2(float2(_4047, _4051) * _741_fa_ct_a.zw), int2(0, 0), _4092 - int2(1, 1));\n                    bool _4106 = _3995 < 1.5f;\n                    float _4107;\n                    if (_4106)\n                    {\n                        _4107 = 1.0f;\n                    }\n                    else\n                    {\n                        _4107 = (_3995 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4121 = fa_screen_tex.Load(int3(_4103, 0));\n                    bool _4124 = _4121.w > 0.5f;\n                    bool _4134;\n                    if (_4124)\n                    {\n                        _4134 = abs(_4008 - _4121.x) <= _4014;\n                    }\n                    else\n                    {\n                        _4134 = _4124;\n                    }\n                    if (_4134)\n                    {\n                        best = mod(floor(_4121.z / _4107), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _4103;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4103 + int2(-1, -1);\n                        int2 param_2 = _4092;\n                        float param_3 = _4008;\n                        float param_4 = _4014;\n                        float param_5 = _4107;\n                        float param_6 = best;\n                        float _4159 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4159;\n                        int2 param_7 = _4103 + int2(0, -1);\n                        int2 param_8 = _4092;\n                        float param_9 = _4008;\n                        float param_10 = _4014;\n                        float param_11 = _4107;\n                        float param_12 = _4159;\n                        float _4173 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4173;\n                        int2 param_13 = _4103 + int2(1, -1);\n                        int2 param_14 = _4092;\n                        float param_15 = _4008;\n                        float param_16 = _4014;\n                        float param_17 = _4107;\n                        float param_18 = _4173;\n                        float _4187 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4187;\n                        int2 param_19 = _4103 + int2(-1, 0);\n                        int2 param_20 = _4092;\n                        float param_21 = _4008;\n                        float param_22 = _4014;\n                        float param_23 = _4107;\n                        float param_24 = _4187;\n                        float _4201 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4201;\n                        int2 param_25 = _4103 + int2(1, 0);\n                        int2 param_26 = _4092;\n                        float param_27 = _4008;\n                        float param_28 = _4014;\n                        float param_29 = _4107;\n                        float param_30 = _4201;\n                        float _4215 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4215;\n                        int2 param_31 = _4103 + int2(-1, 1);\n                        int2 param_32 = _4092;\n                        float param_33 = _4008;\n                        float param_34 = _4014;\n                        float param_35 = _4107;\n                        float param_36 = _4215;\n                        float _4229 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4229;\n                        int2 param_37 = _4103 + int2(0, 1);\n                        int2 param_38 = _4092;\n                        float param_39 = _4008;\n                        float param_40 = _4014;\n                        float param_41 = _4107;\n                        float param_42 = _4229;\n                        float _4243 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4243;\n                        int2 param_43 = _4103 + int2(1, 1);\n                        int2 param_44 = _4092;\n                        float param_45 = _4008;\n                        float param_46 = _4014;\n                        float param_47 = _4107;\n                        float param_48 = _4243;\n                        float _4257 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4257;\n                    }\n                    if ((_741_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _4276 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_4092.x, 0), 0));\n                        float _4280;\n                        if (_4106)\n                        {\n                            _4280 = _4276.y;\n                        }\n                        else\n                        {\n                            float _4288;\n                            if (_3995 < 2.5f)\n                            {\n                                _4288 = _4276.z;\n                            }\n                            else\n                            {\n                                _4288 = _4276.w;\n                            }\n                            _4280 = _4288;\n                        }\n                        if (_4280 < 16777214.0f)\n                        {\n                            float param_49 = _4280;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4307 = !traced;\n    bool _4314;\n    if (!_4307)\n    {\n        _4314 = _741_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4314 = _4307;\n    }\n    if (_4314)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6465 = _741_fa_ct_a.x < 0.5f;\n    bool _6472;\n    if (!_6465)\n    {\n        _6472 = _2435_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6472 = _6465;\n    }\n    if (_6472)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2435_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6485 = fa_light_texel(param);\n    float _6486 = _6485.y;\n    float len = _6486;\n    if (_6486 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6496 = _741_fa_stereo_px.x > 0.0f;\n    bool _6504;\n    if (_6496)\n    {\n        _6504 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n    }\n    else\n    {\n        _6504 = _6496;\n    }\n    float4 _6505;\n    if (_6504)\n    {\n        _6505 = _741_fa_camera_pos_r;\n    }\n    else\n    {\n        _6505 = _741_fa_camera_pos;\n    }\n    float _6516 = length(world - _6505.xyz);\n    float _6525 = 1.0f - smoothstep(0.5f * _741_fa_ct_b.x, _741_fa_ct_b.x, _6516);\n    if (_6525 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6531 = len;\n    float _6534 = min(_6531, 0.89999997615814208984375f * dist);\n    len = _6534;\n    float _6539 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6516);\n    float _6544 = _6539 + (0.5f * _6534);\n    float3 _6550 = world + (gn * _6539);\n    float _6552 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6613;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6567 = (float(k) + _6552) * 0.083333335816860198974609375f;\n        float3 _6575 = _6550 + (l * (_6567 * len));\n        float4 _6581 = float4(_6575, 1.0f);\n        float _6586 = dot(_741_fa_ct_vpw, _6581);\n        if (_6586 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6604 = float2(dot(_741_fa_ct_vpx, _6581), dot(_741_fa_ct_vpy, _6581)) / _6586.xx;\n        float _6608 = _6604.x * 0.5f;\n        float _6609 = _6608 + 0.5f;\n        if (_741_fa_ct_a.y > 0.5f)\n        {\n            _6613 = (_6604.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6613 = 0.5f - (_6604.y * 0.5f);\n        }\n        bool _6629 = _6609 < 0.0f;\n        bool _6636;\n        if (!_6629)\n        {\n            _6636 = _6609 >= 1.0f;\n        }\n        else\n        {\n            _6636 = _6629;\n        }\n        bool _6643;\n        if (!_6636)\n        {\n            _6643 = _6613 < 0.0f;\n        }\n        else\n        {\n            _6643 = _6636;\n        }\n        bool _6650;\n        if (!_6643)\n        {\n            _6650 = _6613 >= 1.0f;\n        }\n        else\n        {\n            _6650 = _6643;\n        }\n        if (_6650)\n        {\n            break;\n        }\n        float4 _6674 = fa_screen_tex.Load(int3(clamp(int2(float2(_6609, _6613) * _741_fa_ct_a.zw), int2(0, 0), int2(_741_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6674.w < 0.5f)\n        {\n            continue;\n        }\n        float _6692 = (dot(_741_fa_ct_fwd.xyz, _6575) + _741_fa_ct_fwd.w) - _6674.x;\n        if ((_6692 > _6539) && (_6692 < _6544))\n        {\n            occ = max(occ, (1.0f - (_6567 * _6567)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6609, 0.5f - _6608), min(_6613, 1.0f - _6613))));\n        }\n    }\n    return 1.0f - (occ * _6525);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7352 = fa_baked_keep(param);\n    if (_7352 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11857 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11857;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7378 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11859 = _7378.color;\n    float _11860 = _7378.attenuation;\n    float _11861 = _7378.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7381 = _7378.type == 0;\n    if (_7381 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7378.direction;\n        float _7392 = fa_shadow_factor(param_5, param_6);\n        _11861 = _7392;\n        _11859 = (_11859 * _7392) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7405 = _7378.type != 0;\n        bool _7411;\n        if (_7405)\n        {\n            _7411 = _11860 > 0.0f;\n        }\n        else\n        {\n            _7411 = _7405;\n        }\n        if (_7411)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7378.direction;\n            float _7430 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11861 = _7430;\n            _11859 = (_11859 * _7430) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7445 = _741_fa_ct_a.x > 0.5f;\n    bool _7451;\n    if (_7445)\n    {\n        _7451 = _11860 > 0.0f;\n    }\n    else\n    {\n        _7451 = _7445;\n    }\n    if (_7451)\n    {\n        float _7458;\n        if (_7381)\n        {\n            _7458 = 1000000000.0f;\n        }\n        else\n        {\n            _7458 = _7378._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7378.direction;\n        float param_18 = _7458;\n        float _7476 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11861 *= _7476;\n        _11859 *= _7476;\n    }\n    float _7489 = _11860;\n    float _7490 = _7489 * _7352;\n    _11860 = _7490;\n    float3 _7494 = _11859;\n    float3 _7495 = _7494 * _7352;\n    _11859 = _7495;\n    LightSample _11876 = { _7378.direction, _7495, _7490, _11861, _7378._distance, _7378.type };\n    return _11876;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7566 = v - (n * dot(v, n));\n    float3 t = _7566;\n    float _7570 = dot(_7566, _7566);\n    float l2 = _7570;\n    if (_7570 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7580;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7580 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7580 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7580;\n        l2 = dot(_7580, _7580);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7967;\n    if ((j == 0) || (j == 7))\n    {\n        _7967 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7977;\n        if ((j == 3) || (j == 4))\n        {\n            _7977 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7977 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7967 = _7977;\n    }\n    float _7998;\n    if ((j == 1) || (j == 2))\n    {\n        _7998 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8007;\n        if ((j == 5) || (j == 6))\n        {\n            _8007 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8007 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7998 = _8007;\n    }\n    return (pc + (ex * _7967)) + (ey * _7998);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7615 = dot(a, a);\n    float _7619 = dot(b, b);\n    if ((_7615 < 1.0000000195414813782625560981111e-24f) || (_7619 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7633 = a * rsqrt(_7615);\n    float3 _7638 = b * rsqrt(_7619);\n    float _7642 = dot(_7633, _7638);\n    float _7645 = abs(_7642);\n    float g = (((((((((((0.0416471660137176513671875f * _7645) - 0.1924748718738555908203125f) * _7645) + 0.4179156124591827392578125f) * _7645) - 0.616057217121124267578125f) * _7645) + 0.777722418308258056640625f) * _7645) - 0.999542415142059326171875f) * _7645) + 1.570791721343994140625f;\n    if (_7642 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7642 * _7642), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7633, _7638) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7702 = a.z > 0.0f;\n    bool _7706 = b.z > 0.0f;\n    if (_7702 && _7706)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7702 != _7706)\n        {\n            float3 _7741 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7741.z = 0.0f;\n            if (_7702)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7741;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7741;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7741;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7741;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7790 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7816 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7842 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7868 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7790;\n    float3 param_1 = _7816;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7816;\n    float3 param_7 = _7842;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7842;\n    float3 param_13 = _7868;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7868;\n    float3 param_19 = _7790;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _8036 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _8054;\n    for (int k = 0; k < (2 * _8036); k++)\n    {\n        bool _8051 = k >= _8036;\n        if (_8051)\n        {\n            _8054 = k - _8036;\n        }\n        else\n        {\n            _8054 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8036 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8100 = 2 * _8054;\n            int param_4 = _8100 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8100 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8100 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _8137 = _8051.xxxx;\n        float4 param_16 = float4(_8137.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _8137.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _8137.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _8137.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8148 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8051)\n        {\n            float2 _12141 = sum;\n            _12141.y = _12141.y + _8148;\n            sum = _12141;\n        }\n        else\n        {\n            float2 _12144 = sum;\n            _12144.x = _12144.x + _8148;\n            sum = _12144;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8172 = fa_light_base(param);\n    int param_1 = _8172;\n    int param_2 = _8172 + 1;\n    int param_3 = _8172 + 2;\n    int param_4 = _8172 + 4;\n    float4 _8194 = fa_light_texel(param_4);\n    int param_5 = _8172 + 5;\n    float4 _8199 = fa_light_texel(param_5);\n    int param_6 = _8172 + 6;\n    float4 _8204 = fa_light_texel(param_6);\n    float _8205 = _8204.w;\n    float3 _8210 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8212 = _8205 < 1.5f;\n    bool _8219;\n    if (_8212)\n    {\n        _8219 = dot(normalize(fa_light_texel(param_3).xyz), _8210) >= 0.0f;\n    }\n    else\n    {\n        _8219 = _8212;\n    }\n    if (_8219)\n    {\n        return 0.0f.xxx;\n    }\n    bool _8228 = (_8205 > 0.5f) && _8212;\n    float _8232 = _8228 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8235 = _8194.xyz;\n    float _8237 = _8194.w;\n    float3 _8243 = _8199.xyz;\n    float _8245 = _8199.w;\n    float3 up = _8243 * (_8245 * _8232);\n    float _8251;\n    if (_8228)\n    {\n        _8251 = (3.1415927410125732421875f * _8237) * _8237;\n    }\n    else\n    {\n        _8251 = (4.0f * _8237) * _8245;\n    }\n    if (_8205 > 1.5f)\n    {\n        float3 _8277 = cross(_8235, -_8210);\n        float3 perp = _8277;\n        float _8281 = dot(_8277, _8277);\n        float3 _8284;\n        if (_8281 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8284 = perp * rsqrt(_8281);\n        }\n        else\n        {\n            _8284 = _8243;\n        }\n        perp = _8284;\n        up = _8284 * _8245;\n    }\n    float _8305 = max(_8251, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8315 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8315;\n    float3 param_10 = n;\n    float3 param_11 = _8210;\n    float3 param_12 = _8315;\n    float3 param_13 = n;\n    float3 param_14 = _8235 * (_8237 * _8232);\n    float3 param_15 = _8315;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8346 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8346;\n    float2 param_21 = _8346 + float2(64.0f, 0.0f);\n    float4 _8356 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8205;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8368 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8368.x) + (((f0 * _8356.x) + ((f90.xxx - f0) * _8356.y)) * _8368.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_8210, _8210)) + _8305) / _8305) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6076 = 1.0f / alpha;\n    return ((2.0f + _6076) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _6076)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _6111 = max(dot(L.nc, l), 0.0f);\n    float _6117 = max(dot(L.nc, h), 0.0f);\n    float _6126 = ((_6117 * _6117) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _6126) * _6126)) * (0.5f / max(lerp((2.0f * _6111) * L.coat_ndv, _6111 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _6111)) * _6111;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8405;\n    if (L.sheen_on)\n    {\n        _8405 = L.sheen_scale;\n    }\n    else\n    {\n        _8405 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8405);\n    float3 _8418 = normalize(l + v);\n    int param = li;\n    float3 _8429 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8438 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8418), 0.0f);\n        float param_3 = _8438;\n        float param_4 = ndv;\n        result += ((L.sheen * _8429) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8438)) * _8438) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8418;\n        float param_8 = max(dot(v, _8418), 0.0f);\n        result += (_8429 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5979 = tdh / at;\n    float _5983 = bdh / ab;\n    float _5995 = ((_5979 * _5979) + (_5983 * _5983)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5995) * _5995);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _6179 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _6183 = max(_6179 * 0.25f, 1.0f);\n    float _6205 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6209 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _6205) * pow(sqrt(max(1.0f - (_6205 * _6205), 0.0f)), _6179)) * (_6179 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _6209) * pow(sqrt(max(1.0f - (_6209 * _6209), 0.0f)), _6183)) * (_6183 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6256 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6269 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6335 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6335) * _6335);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6269 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6256);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6269;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6269 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6256, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6256));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _3742 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3749 = fa_screen_tex.Load(int3(_3742, 0));\n    float _3755 = abs(d - _3749.x);\n    if ((_3749.w > 0.5f) && (_3755 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3755;\n        fa_rt_many_px = _3742;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _3772 = float4(world, 1.0f);\n    float2 _3791 = float2(dot(_741_fa_ct_vpx, _3772), dot(_741_fa_ct_vpy, _3772)) / max(dot(_741_fa_ct_vpw, _3772), 9.9999997473787516355514526367188e-05f).xx;\n    float _3800;\n    if (_741_fa_ct_a.y > 0.5f)\n    {\n        _3800 = (_3791.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _3800 = 0.5f - (_3791.y * 0.5f);\n    }\n    int2 _3818 = int2(_741_fa_ct_a.zw);\n    int2 _3829 = clamp(int2(float2((_3791.x * 0.5f) + 0.5f, _3800) * _741_fa_ct_a.zw), int2(0, 0), _3818 - int2(1, 1));\n    float _3838 = dot(_741_fa_ct_fwd.xyz, world) + _741_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _3829;\n    int2 param_1 = _3818;\n    float param_2 = _3838;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _3838)))\n    {\n        int2 param_3 = _3829 + int2(-1, 0);\n        int2 param_4 = _3818;\n        float param_5 = _3838;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _3829 + int2(1, 0);\n        int2 param_7 = _3818;\n        float param_8 = _3838;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _3829 + int2(0, -1);\n        int2 param_10 = _3818;\n        float param_11 = _3838;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _3829 + int2(0, 1);\n        int2 param_13 = _3818;\n        float param_14 = _3838;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _3829 + int2(-1, -1);\n        int2 param_16 = _3818;\n        float param_17 = _3838;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _3829 + int2(1, -1);\n        int2 param_19 = _3818;\n        float param_20 = _3838;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _3829 + int2(-1, 1);\n        int2 param_22 = _3818;\n        float param_23 = _3838;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _3829 + int2(1, 1);\n        int2 param_25 = _3818;\n        float param_26 = _3838;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _3938 = _3818.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _3938, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_3938, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5242 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5245 = _5242.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5245 * _5245, exp2((-9.27999973297119140625f) * ndv)) * _5245) + _5242.y)) + _5242.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4673 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4680 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4687 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4693 = dot(bx.xyz, d);\n    float _4697 = dot(by.xyz, d);\n    float _4701 = dot(bz.xyz, d);\n    float _4707;\n    if (_4693 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4707 = (1.0f - _4673) / _4693;\n    }\n    else\n    {\n        float _4721;\n        if (_4693 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4721 = ((-1.0f) - _4673) / _4693;\n        }\n        else\n        {\n            _4721 = 1000000015047466219876688855040.0f;\n        }\n        _4707 = _4721;\n    }\n    float tx = _4707;\n    float _4738;\n    if (_4697 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4738 = (1.0f - _4680) / _4697;\n    }\n    else\n    {\n        float _4751;\n        if (_4697 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4751 = ((-1.0f) - _4680) / _4697;\n        }\n        else\n        {\n            _4751 = 1000000015047466219876688855040.0f;\n        }\n        _4738 = _4751;\n    }\n    float ty = _4738;\n    float _4767;\n    if (_4701 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4767 = (1.0f - _4687) / _4701;\n    }\n    else\n    {\n        float _4780;\n        if (_4701 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4780 = ((-1.0f) - _4687) / _4701;\n        }\n        else\n        {\n            _4780 = 1000000015047466219876688855040.0f;\n        }\n        _4767 = _4780;\n    }\n    float _4792 = tx;\n    float _4795 = (_4792 > 0.0f) ? _4792 : 1000000015047466219876688855040.0f;\n    tx = _4795;\n    float _4796 = ty;\n    float _4799 = (_4796 > 0.0f) ? _4796 : 1000000015047466219876688855040.0f;\n    ty = _4799;\n    float _4809 = min(_4795, min(_4799, (_4767 > 0.0f) ? _4767 : 1000000015047466219876688855040.0f));\n    if (_4809 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4825 = (fa_world_pos + (d * _4809)) - posw.xyz;\n    float3 _4830;\n    if (dot(_4825, _4825) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4830 = normalize(_4825);\n    }\n    else\n    {\n        _4830 = d;\n    }\n    return _4830;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4505;\n    if (lv == 0)\n    {\n        _4505 = 0.0f;\n    }\n    else\n    {\n        _4505 = res + 2.0f;\n    }\n    float _4515;\n    if (lv == 0)\n    {\n        _4515 = 0.0f;\n    }\n    else\n    {\n        _4515 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4505, _4515)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4561;\n    if (res > 64.5f)\n    {\n        _4561 = 5.0f;\n    }\n    else\n    {\n        _4561 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4576 = clamp(rough, 0.0f, 1.0f) * (_4561 - 1.0f);\n    int _4583 = int(min(floor(_4576), _4561 - 2.0f));\n    float _4588 = _4576 - float(_4583);\n    float3 param = d;\n    float2 _4592 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4583;\n    float2 param_4 = _4592;\n    float3 _4602 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4588 < 0.00200000009499490261077880859375f)\n    {\n        return _4602;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4583 + 1;\n    float2 param_8 = _4592;\n    return lerp(_4602, fa_probe_level(param_5, param_6, param_7, param_8), _4588.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4856 = (1.0f - _741_fa_rpa_tile.w) - _741_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4860 = _4856 > 0.0005000000237487256526947021484375f;\n    bool _4867;\n    if (_4860)\n    {\n        _4867 = _741_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4867 = _4860;\n    }\n    if (_4867)\n    {\n        float _4873 = rough * rough;\n        float _4904 = 0.60000002384185791015625f * _4873;\n        outc = lerp(lerp(_741_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_741_fa_env_horizon.xyz, _741_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4873)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4904, 0.0500000007450580596923828125f + _4904, d.y).xxx), ((_741_fa_env_sky.xyz + _741_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4873 * 0.60000002384185791015625f).xxx) * _4856;\n    }\n    float4 _4968;\n    float4 _4989;\n    float4 _5003;\n    float4 _5017;\n    float4 _5031;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _741_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4856;\n        bool _4958;\n        if (_4860)\n        {\n            _4958 = _741_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4958 = _4860;\n        }\n        bool run = _4958;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4968 = _741_fa_rpa_tile;\n            }\n            else\n            {\n                _4968 = _741_fa_rpb_tile;\n            }\n            origin = _4968.xy;\n            res = _4968.z;\n            wgt = _4968.w;\n            run = _4968.w > 0.0f;\n            if (t == 1)\n            {\n                _4989 = _741_fa_rpa_pos;\n            }\n            else\n            {\n                _4989 = _741_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5003 = _741_fa_rpa_bx;\n            }\n            else\n            {\n                _5003 = _741_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5017 = _741_fa_rpa_by;\n            }\n            else\n            {\n                _5017 = _741_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5031 = _741_fa_rpa_bz;\n            }\n            else\n            {\n                _5031 = _741_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4989;\n                float4 param_2 = _5003;\n                float4 param_3 = _5017;\n                float4 param_4 = _5031;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5799 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5799, _5799) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5799), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5827;\n            if (L.aniso >= 0.0f)\n            {\n                _5827 = L.b;\n            }\n            else\n            {\n                _5827 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5827, v), _5827), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5858 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5858.x) + (L.f90.xxx * _5858.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5928 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5928.x) + _5928.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_741_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_741_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6796 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6800 = fa_xm_origin(param_1);\n    float2 _6806 = (uv * _6796) - 0.5f.xx;\n    float2 _6809 = frac(_6806);\n    float2 _6812 = floor(_6806);\n    float2 param_2 = _6796;\n    float2 param_3 = _6800;\n    float2 param_4 = _6812;\n    float2 param_5 = _6796;\n    float2 param_6 = _6800;\n    float2 param_7 = _6812 + float2(1.0f, 0.0f);\n    float2 param_8 = _6796;\n    float2 param_9 = _6800;\n    float2 param_10 = _6812 + float2(0.0f, 1.0f);\n    float2 param_11 = _6796;\n    float2 param_12 = _6800;\n    float2 param_13 = _6812 + 1.0f.xx;\n    float3 _6854 = _6809.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6854), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6854), _6809.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6873 = max(_741_fa_tr_b.w - 1.0f, 0.0f);\n    float _6877 = clamp(lod, 0.0f, _6873);\n    int _6881 = int(floor(_6877));\n    int param = _6881;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6891 = float(_6881);\n    float _6892 = _6877 - _6891;\n    bool _6894 = _6892 > 0.001000000047497451305389404296875f;\n    bool _6901;\n    if (_6894)\n    {\n        _6901 = _6891 < _6873;\n    }\n    else\n    {\n        _6901 = _6894;\n    }\n    if (_6901)\n    {\n        int param_2 = _6881 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6892.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6927 = fa_env_brdf(param, param_1);\n    float3 _6951 = ((1.0f.xxx - clamp((f0 * _6927.x) + (f90.xxx * _6927.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6951;\n    float _6957 = max(s.thickness, 0.0f);\n    bool _6962 = _6957 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6962)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6957);\n    }\n    bool _6987 = _741_fa_tr_a.w > 1.5f;\n    bool _6993;\n    if (_6987)\n    {\n        _6993 = _741_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6993 = _6987;\n    }\n    bool _7000;\n    if (!_6993)\n    {\n        _7000 = _741_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _7000 = _6993;\n    }\n    if (_7000)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _7015 = float4(fa_world_pos, 1.0f);\n    float _7020 = dot(_741_fa_ct_vpw, _7015);\n    float2 uv0 = 0.5f.xx;\n    if (_7020 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _7038 = float2(dot(_741_fa_ct_vpx, _7015), dot(_741_fa_ct_vpy, _7015)) / _7020.xx;\n        float _7046;\n        if (_741_fa_ct_a.y > 0.5f)\n        {\n            _7046 = (_7038.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7046 = 0.5f - (_7038.y * 0.5f);\n        }\n        uv0 = float2((_7038.x * 0.5f) + 0.5f, _7046);\n    }\n    if (_741_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _7067 = fa_xm_size(param_2);\n        float2 _7075 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _7067);\n        if (fa_screen_tex.Load(int3(int2(_7075), 0)).w > 0.5f)\n        {\n            int _7095 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7118 = abs(dx) > _7095;\n                    bool _7126;\n                    if (!_7118)\n                    {\n                        _7126 = abs(dy) > _7095;\n                    }\n                    else\n                    {\n                        _7126 = _7118;\n                    }\n                    if (_7126)\n                    {\n                        continue;\n                    }\n                    float4 _7147 = fa_screen_tex.Load(int3(int2(clamp(_7075 + float2(float(dx), float(dy)), 0.0f.xx, _7067 - 1.0f.xx)), 0));\n                    if (_7147.w > 0.5f)\n                    {\n                        acc += _7147.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6951 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6962)\n    {\n        float4 _7195 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6957), 1.0f);\n        float _7200 = dot(_741_fa_ct_vpw, _7195);\n        uv = 0.5f.xx;\n        if (_7200 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _7217 = float2(dot(_741_fa_ct_vpx, _7195), dot(_741_fa_ct_vpy, _7195)) / _7200.xx;\n            float _7225;\n            if (_741_fa_ct_a.y > 0.5f)\n            {\n                _7225 = (_7217.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _7225 = 0.5f - (_7217.y * 0.5f);\n            }\n            uv = float2((_7217.x * 0.5f) + 0.5f, _7225);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_741_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2435_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3394 = int(_2435_fa_shadow_cfg.x + 0.5f);\n    float _3404 = dot(world - _2435_fa_shadow_eye.xyz, _2435_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3409 = _3394 > 0;\n    bool _3418;\n    if (_3409)\n    {\n        int param = _3394 - 1;\n        _3418 = _3404 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3418 = _3409;\n    }\n    if (_3418)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3424 = _3394 > 1;\n        bool _3431;\n        if (_3424)\n        {\n            _3431 = _3404 > _2435_fa_shadow_split.x;\n        }\n        else\n        {\n            _3431 = _3424;\n        }\n        if (_3431)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3437 = _3394 > 2;\n        bool _3444;\n        if (_3437)\n        {\n            _3444 = _3404 > _2435_fa_shadow_split.y;\n        }\n        else\n        {\n            _3444 = _3437;\n        }\n        if (_3444)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3450 = _3394 > 3;\n        bool _3457;\n        if (_3450)\n        {\n            _3457 = _3404 > _2435_fa_shadow_split.z;\n        }\n        else\n        {\n            _3457 = _3450;\n        }\n        if (_3457)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8572 = int2(frag) & int2(3, 3);\n    int _8575 = _8572.x;\n    int _8578 = _8572.y;\n    int _8579 = _8578 & 1;\n    int _8592 = _8578 >> 1;\n    return (float((4 * ((2 * ((_8575 & 1) ^ _8579)) + _8579)) + ((2 * ((_8575 >> 1) ^ _8592)) + _8592)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8615 = _741_fa_retro.z > 0.5f;\n    if (_8615)\n    {\n        float3 param = c;\n        float3 _8620 = fa_linear_to_srgb(param);\n        c = _8620;\n    }\n    float _8625 = exp2(_741_fa_retro.x) - 1.0f;\n    float _8630;\n    if (_741_fa_retro.y > 0.5f)\n    {\n        float _8640;\n        if (gl_FragCoord.x >= _741_fa_stereo_px.x)\n        {\n            _8640 = _741_fa_stereo_px.x;\n        }\n        else\n        {\n            _8640 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8640, 0.0f);\n        _8630 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8630 = 0.5f;\n    }\n    c = floor((c * _8625) + _8630.xxx) / _8625.xxx;\n    if (_8615)\n    {\n        float3 param_2 = c;\n        float3 _8670 = fa_srgb_to_linear(param_2);\n        c = _8670;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11380 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11380 = -_11380;\n    }\n    float2 param = fa_uv;\n    float2 _10487 = fa_retro_uv(param);\n    bool _10494 = _741_fa_stereo_px.x > 0.0f;\n    bool _10502;\n    if (_10494)\n    {\n        _10502 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n    }\n    else\n    {\n        _10502 = _10494;\n    }\n    float4 _10503;\n    if (_10502)\n    {\n        _10503 = _741_fa_camera_pos_r;\n    }\n    else\n    {\n        _10503 = _741_fa_camera_pos;\n    }\n    float3 _10515 = normalize(_10503.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11393 = { fa_world_pos, _11380, fa_world_tangent, _10487, fa_vertex_color, _10515, gl_FrontFacing };\n    SurfaceInput param_2 = _11393;\n    Surface _10523 = fa_standard_surface(param_2);\n    float3 _11411 = _10523.albedo;\n    float _11412 = _10523.alpha;\n    float3 _11413 = _10523.normal;\n    float _11414 = _10523.metallic;\n    float _11415 = _10523.roughness;\n    float _11416 = _10523.occlusion;\n    float3 _11417 = _10523.emission;\n    float _11418 = _10523.clearcoat;\n    float _11419 = _10523.clearcoat_roughness;\n    float3 _11420 = _10523.sheen_color;\n    float _11421 = _10523.sheen_roughness;\n    float _11422 = _10523.anisotropy;\n    float _11423 = _10523.anisotropy_rotation;\n    float _11424 = _10523.specular;\n    float _11425 = _10523.ior;\n    float3 _11426 = _10523.specular_color;\n    float _11427 = _10523.transmission;\n    float _11428 = _10523.thickness;\n    float3 _11429 = _10523.attenuation_color;\n    float _11430 = _10523.attenuation_distance;\n    float _11431 = _10523.hair;\n    float _11432 = _10523.hair_shift;\n    float _11433 = _10523.hair_secondary_shift;\n    float3 _11434 = _10523.hair_secondary_color;\n    float _11435 = _10523.hair_wrap;\n    float2 _11436 = _10523.hair_flow;\n    SurfaceInput _11401 = { fa_world_pos, _11380, fa_world_tangent, _10487, fa_vertex_color, _10515, gl_FrontFacing };\n    SurfaceInput param_3 = _11401;\n    Surface param_4 = _10523;\n    surface(param_3, param_4);\n    _11411 = param_4.albedo;\n    _11412 = param_4.alpha;\n    _11413 = param_4.normal;\n    _11414 = param_4.metallic;\n    _11415 = param_4.roughness;\n    _11416 = param_4.occlusion;\n    _11417 = param_4.emission;\n    _11418 = param_4.clearcoat;\n    _11419 = param_4.clearcoat_roughness;\n    _11420 = param_4.sheen_color;\n    _11421 = param_4.sheen_roughness;\n    _11422 = param_4.anisotropy;\n    _11423 = param_4.anisotropy_rotation;\n    _11424 = param_4.specular;\n    _11425 = param_4.ior;\n    _11426 = param_4.specular_color;\n    _11427 = param_4.transmission;\n    _11428 = param_4.thickness;\n    _11429 = param_4.attenuation_color;\n    _11430 = param_4.attenuation_distance;\n    _11431 = param_4.hair;\n    _11432 = param_4.hair_shift;\n    _11433 = param_4.hair_secondary_shift;\n    _11434 = param_4.hair_secondary_color;\n    _11435 = param_4.hair_wrap;\n    _11436 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11380;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11411 = param_7;\n    _11413 = param_8;\n    if (_741_fa_emissive.w < 0.5f)\n    {\n        Surface _11542 = { _11411, _11412, _11413, _11414, _11415, _11416, _11417, _11418, _11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436 };\n        Surface param_9 = _11542;\n        float3 param_10 = _11380;\n        fa_apply_weather(param_9, param_10);\n        _11411 = param_9.albedo;\n        _11412 = param_9.alpha;\n        _11413 = param_9.normal;\n        _11414 = param_9.metallic;\n        _11415 = param_9.roughness;\n        _11416 = param_9.occlusion;\n        _11417 = param_9.emission;\n        _11418 = param_9.clearcoat;\n        _11419 = param_9.clearcoat_roughness;\n        _11420 = param_9.sheen_color;\n        _11421 = param_9.sheen_roughness;\n        _11422 = param_9.anisotropy;\n        _11423 = param_9.anisotropy_rotation;\n        _11424 = param_9.specular;\n        _11425 = param_9.ior;\n        _11426 = param_9.specular_color;\n        _11427 = param_9.transmission;\n        _11428 = param_9.thickness;\n        _11429 = param_9.attenuation_color;\n        _11430 = param_9.attenuation_distance;\n        _11431 = param_9.hair;\n        _11432 = param_9.hair_shift;\n        _11433 = param_9.hair_secondary_shift;\n        _11434 = param_9.hair_secondary_color;\n        _11435 = param_9.hair_wrap;\n        _11436 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_741_fa_emissive.w > 0.5f)\n    {\n        result = _11411;\n    }\n    else\n    {\n        float3 _10575 = normalize(_11413);\n        float _10582 = clamp(_11414, 0.0f, 1.0f);\n        float _10586 = clamp(_11415, 0.0500000007450580596923828125f, 1.0f);\n        float _10590 = _10586 * _10586;\n        float _10594 = _10590 * _10590;\n        float _10599 = max(dot(_10575, _10515), 9.9999997473787516355514526367188e-05f);\n        float _10605 = 1.0f - _10582;\n        float _10606 = clamp(_11427, 0.0f, 1.0f) * _10605;\n        float3 _10615 = (_11411 * _10605) * (1.0f - _10606);\n        float3 _10622 = lerp(0.039999999105930328369140625f.xxx, _11411, _10582.xxx);\n        float3 f0 = _10622;\n        SurfaceInput _11409 = { fa_world_pos, _11380, fa_world_tangent, _10487, fa_vertex_color, _10515, gl_FrontFacing };\n        SurfaceInput param_11 = _11409;\n        Surface _11595 = { _11411, _11412, _11413, _11414, _11415, _11416, _11417, _11418, _11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436 };\n        Surface param_12 = _11595;\n        float3 param_13 = _10575;\n        float3 param_14 = _10515;\n        float param_15 = _10582;\n        float param_16 = _10586;\n        float3 param_17 = _10622;\n        FaLayers _10638 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10575;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10615) * _11416;\n        if (_10638.on)\n        {\n            lit *= _10638.base_scale;\n        }\n        int _10660 = fa_cl_ndir + fa_cl_local;\n        float _10765;\n        for (int ln = 0; ln < _10660; ln++)\n        {\n            int param_19 = ln;\n            int _10673 = fa_cl_light(param_19);\n            int param_20 = _10673;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            bool _10687 = (_741_fa_gi_px.y > 0.5f) && (ln >= fa_cl_ndir);\n            bool _10694;\n            if (_10687)\n            {\n                int param_21 = _10673;\n                _10694 = !fa_light_baked(param_21);\n            }\n            else\n            {\n                _10694 = _10687;\n            }\n            if (_10694)\n            {\n                continue;\n            }\n            float3 sgn = _11380;\n            bool _10703 = _741_fa_leaf_a.x > 0.0f;\n            bool _10710;\n            if (_10703)\n            {\n                int param_22 = _10673;\n                _10710 = fa_light_type(param_22) < 2.5f;\n            }\n            else\n            {\n                _10710 = _10703;\n            }\n            if (_10710)\n            {\n                int param_23 = _10673;\n                float3 param_24 = fa_world_pos;\n                float3 param_25 = _11380;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            int param_26 = _10673;\n            float3 param_27 = fa_world_pos;\n            float3 param_28 = sgn;\n            LightSample _10729 = fa_light_shadowed(param_26, param_27, param_28);\n            float _10736 = dot(_10575, _10729.direction);\n            float _10737 = max(_10736, 0.0f);\n            float _10743 = _10729.attenuation * _10729.shadow;\n            float3 _10748 = normalize(_10729.direction + _10515);\n            float _10753 = max(dot(_10575, _10748), 0.0f);\n            float _10758 = max(dot(_10515, _10748), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10638.on)\n                {\n                    _10765 = _10638.f90;\n                }\n                else\n                {\n                    _10765 = 1.0f;\n                }\n                int param_29 = _10673;\n                float3 param_30 = fa_world_pos;\n                float3 param_31 = _10575;\n                float3 param_32 = _10515;\n                float3 param_33 = _10615;\n                float3 param_34 = f0;\n                float param_35 = _10765;\n                float param_36 = _10586;\n                float param_37 = _10599;\n                float param_38 = _10743;\n                float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                if (_10638.on)\n                {\n                    FaLayers param_39 = _10638;\n                    float3 param_40 = area;\n                    int param_41 = _10673;\n                    float3 param_42 = _10575;\n                    float3 param_43 = _10515;\n                    float3 param_44 = _10729.direction;\n                    float param_45 = _10599;\n                    float param_46 = _10743;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10638.on)\n                {\n                    FaLayers param_47 = _10638;\n                    float3 param_48 = _10615;\n                    float3 param_49 = f0;\n                    float3 param_50 = _10575;\n                    float3 param_51 = _10515;\n                    float3 param_52 = _10729.direction;\n                    float3 param_53 = _10748;\n                    float param_54 = _10737;\n                    float param_55 = _10599;\n                    float param_56 = _10753;\n                    float param_57 = _10758;\n                    float param_58 = _10590;\n                    float param_59 = _10594;\n                    int param_60 = _10673;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10743));\n                }\n                else\n                {\n                    float _10869 = ((_10753 * _10753) * (_10594 - 1.0f)) + 1.0f;\n                    int param_61 = _10673;\n                    lit += (((_10615 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10758, 5.0f))) * (((_10594 / ((3.1415927410125732421875f * _10869) * _10869)) * (0.5f / max(lerp((2.0f * _10737) * _10599, _10737 + _10599, _10590), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10737))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10737 * _10743));\n                }\n            }\n            if (_10703 && (!fa_light_is_area))\n            {\n                float _10937 = clamp(-_10736, 0.0f, 1.0f);\n                if (_10937 > 0.0f)\n                {\n                    int param_62 = _10673;\n                    lit += (((_10615 * _741_fa_leaf_b.xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10743 * _10937) * pow(clamp(dot(_10515, -_10729.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _741_fa_leaf_a.y)) * _741_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_741_fa_gi_px.y > 0.5f)\n        {\n            float3 param_63 = fa_world_pos;\n            float3 param_64 = _10615;\n            float3 param_65 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _10989 = fa_rt_many(param_63, param_64, param_65);\n            lit += _10989;\n        }\n        FaLayers param_66 = _10638;\n        float3 param_67 = _10575;\n        float3 param_68 = _10515;\n        float3 param_69 = f0;\n        float param_70 = _10586;\n        float param_71 = _11416;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71);\n        if (_10606 > 0.0f)\n        {\n            float _11014;\n            if (_10638.on)\n            {\n                _11014 = _10638.f90;\n            }\n            else\n            {\n                _11014 = 1.0f;\n            }\n            float _11022;\n            if (_10638.on)\n            {\n                _11022 = _10638.base_scale;\n            }\n            else\n            {\n                _11022 = 1.0f;\n            }\n            Surface _11622 = { _11411, _11412, _11413, _11414, _11415, _11416, _11417, _11418, _11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436 };\n            Surface param_72 = _11622;\n            float3 param_73 = _10575;\n            float3 param_74 = _10515;\n            float param_75 = _10586;\n            float3 param_76 = f0;\n            float param_77 = _11014;\n            float param_78 = _11022;\n            float param_79 = _10606;\n            float param_80 = fa_tr_blend;\n            float3 _11046 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80);\n            fa_tr_blend = param_80;\n            lit += _11046;\n        }\n        result = lit;\n    }\n    float3 _11053 = result;\n    float3 _11054 = _11053 + _11417;\n    result = _11054;\n    float3 param_81 = _11054;\n    float3 param_82 = fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82);\n    bool _11063 = _741_fa_fog.w > 0.0f;\n    bool _11070;\n    if (!_11063)\n    {\n        _11070 = _741_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11070 = _11063;\n    }\n    if (_11070)\n    {\n        bool _11086;\n        if (_10494)\n        {\n            _11086 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n        }\n        else\n        {\n            _11086 = _10494;\n        }\n        float4 _11087;\n        if (_11086)\n        {\n            _11087 = _741_fa_camera_pos_r;\n        }\n        else\n        {\n            _11087 = _741_fa_camera_pos;\n        }\n        float3 _11097 = fa_world_pos - _11087.xyz;\n        float _11103 = dot(_11097, _741_fa_fog_c.xyz);\n        bool _11107 = _741_fa_fog_c.w > 0.5f;\n        float _11108;\n        if (_11107)\n        {\n            _11108 = _11103;\n        }\n        else\n        {\n            _11108 = length(_11097);\n        }\n        float _11120 = _11108 - _741_fa_fog_b.x;\n        if (_11120 > 0.0f)\n        {\n            float _11129 = _741_fa_fog.w * _11120;\n            float tau = _11129 * _11129;\n            if (_741_fa_fog_b.y > 0.0f)\n            {\n                float _11145;\n                if (_11107)\n                {\n                    _11145 = fa_world_pos.y - (_741_fa_fog_c.y * _11103);\n                }\n                else\n                {\n                    bool _11165;\n                    if (_10494)\n                    {\n                        _11165 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11165 = _10494;\n                    }\n                    float4 _11166;\n                    if (_11165)\n                    {\n                        _11166 = _741_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11166 = _741_fa_camera_pos;\n                    }\n                    _11145 = _11166.y;\n                }\n                float _11185 = lerp(_11145, fa_world_pos.y, clamp(_741_fa_fog_b.x / _11108, 0.0f, 1.0f));\n                float _11189 = fa_world_pos.y - _11185;\n                float _11194 = _11185 - _741_fa_fog_b.z;\n                float _11199 = fa_world_pos.y - _741_fa_fog_b.z;\n                bool _11202 = _11194 <= 0.0f;\n                bool _11203 = !_11202;\n                bool _11209;\n                if (_11203)\n                {\n                    _11209 = _741_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11209 = _11202;\n                }\n                float _11210;\n                if (_11209)\n                {\n                    _11210 = _741_fa_fog_b.y;\n                }\n                else\n                {\n                    _11210 = _741_fa_fog_b.y * exp(-min(_741_fa_fog_b.w * _11194, 80.0f));\n                }\n                bool _11237;\n                if (_11203)\n                {\n                    _11237 = _741_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11237 = _11202;\n                }\n                float _11238;\n                if (_11237)\n                {\n                    _11238 = _741_fa_fog_b.y * _11194;\n                }\n                else\n                {\n                    _11238 = (_741_fa_fog_b.y * (1.0f - exp(-min(_741_fa_fog_b.w * _11194, 80.0f)))) / _741_fa_fog_b.w;\n                }\n                bool _11263 = _11199 <= 0.0f;\n                bool _11270;\n                if (!_11263)\n                {\n                    _11270 = _741_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11270 = _11263;\n                }\n                float _11271;\n                if (_11270)\n                {\n                    _11271 = _741_fa_fog_b.y * _11199;\n                }\n                else\n                {\n                    _11271 = (_741_fa_fog_b.y * (1.0f - exp(-min(_741_fa_fog_b.w * _11199, 80.0f)))) / _741_fa_fog_b.w;\n                }\n                float _11298;\n                if (abs(_11189) < 0.001000000047497451305389404296875f)\n                {\n                    _11298 = _11210;\n                }\n                else\n                {\n                    _11298 = (_11271 - _11238) / _11189;\n                }\n                tau += (_11120 * max(_11298, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_741_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11108 - _741_fa_retro_b.x) / max(_741_fa_retro_b.y - _741_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _741_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _11351 = 1.0f - fa_tr_blend;\n        result /= _11351.xxx;\n        _11412 *= _11351;\n    }\n    if (_741_fa_retro.x > 0.0f)\n    {\n        float3 param_83 = result;\n        float3 _11368 = fa_retro_depth(param_83);\n        result = _11368;\n    }\n    fa_frag_color = float4(result, _11412);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_741",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
            "inst_name": "_741",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
            "inst_name": "_741",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
            "inst_name": "_741",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
