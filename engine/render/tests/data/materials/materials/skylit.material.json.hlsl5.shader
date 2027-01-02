{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6524[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _785_fa_camera_pos : packoffset(c0);\n    float4 _785_fa_ambient : packoffset(c1);\n    float4 _785_fa_base_color : packoffset(c2);\n    float4 _785_fa_emissive : packoffset(c3);\n    float4 _785_fa_model_emissive : packoffset(c4);\n    float4 _785_fa_pbr : packoffset(c5);\n    float4 _785_fa_maps : packoffset(c6);\n    float4 _785_fa_fog : packoffset(c7);\n    float4 _785_fa_fog_b : packoffset(c8);\n    float4 _785_fa_fog_c : packoffset(c9);\n    float4 _785_fa_counts : packoffset(c10);\n    float4 _785_fa_env_sky : packoffset(c11);\n    float4 _785_fa_env_horizon : packoffset(c12);\n    float4 _785_fa_time : packoffset(c13);\n    float4 _785_fa_cl_vpx : packoffset(c14);\n    float4 _785_fa_cl_vpy : packoffset(c15);\n    float4 _785_fa_cl_vpw : packoffset(c16);\n    float4 _785_fa_cl_fwd : packoffset(c17);\n    float4 _785_fa_cl_grid : packoffset(c18);\n    float4 _785_fa_cl_info : packoffset(c19);\n    float4 _785_fa_layers_a : packoffset(c20);\n    float4 _785_fa_layers_b : packoffset(c21);\n    float4 _785_fa_layers_c : packoffset(c22);\n    float4 _785_fa_layers_d : packoffset(c23);\n    float4 _785_fa_ct_a : packoffset(c24);\n    float4 _785_fa_ct_b : packoffset(c25);\n    float4 _785_fa_ct_vpx : packoffset(c26);\n    float4 _785_fa_ct_vpy : packoffset(c27);\n    float4 _785_fa_ct_vpw : packoffset(c28);\n    float4 _785_fa_ct_fwd : packoffset(c29);\n    float4 _785_fa_tr_a : packoffset(c30);\n    float4 _785_fa_tr_b : packoffset(c31);\n    float4 _785_fa_probe_sh[9] : packoffset(c32);\n    float4 _785_fa_atlas : packoffset(c41);\n    float4 _785_fa_rpa_tile : packoffset(c42);\n    float4 _785_fa_rpa_pos : packoffset(c43);\n    float4 _785_fa_rpa_bx : packoffset(c44);\n    float4 _785_fa_rpa_by : packoffset(c45);\n    float4 _785_fa_rpa_bz : packoffset(c46);\n    float4 _785_fa_rpb_tile : packoffset(c47);\n    float4 _785_fa_rpb_pos : packoffset(c48);\n    float4 _785_fa_rpb_bx : packoffset(c49);\n    float4 _785_fa_rpb_by : packoffset(c50);\n    float4 _785_fa_rpb_bz : packoffset(c51);\n    float4 _785_fa_gi : packoffset(c52);\n    float4 _785_fa_gi_px : packoffset(c53);\n    float4 _785_fa_pv : packoffset(c54);\n    float4 _785_fa_retro : packoffset(c55);\n    float4 _785_fa_retro_b : packoffset(c56);\n    float4 _785_fa_layers_e : packoffset(c57);\n    float4 _785_fa_layers_f : packoffset(c58);\n    float4 _785_fa_leaf_a : packoffset(c59);\n    float4 _785_fa_leaf_b : packoffset(c60);\n    float4 _785_fa_weather : packoffset(c61);\n    float4 _785_fa_weather2 : packoffset(c62);\n    float4 _785_fa_vt[5] : packoffset(c63);\n    float4 _785_fa_weather3 : packoffset(c68);\n    float4 _785_fa_weather4 : packoffset(c69);\n    float4 _785_fa_camera_pos_r : packoffset(c70);\n    float4 _785_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2460_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2460_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2460_fa_shadow_info[4] : packoffset(c20);\n    float4 _2460_fa_shadow_split : packoffset(c24);\n    float4 _2460_fa_shadow_cfg : packoffset(c25);\n    float4 _2460_fa_shadow_bias : packoffset(c26);\n    float4 _2460_fa_shadow_eye : packoffset(c27);\n    float4 _2460_fa_shadow_fwd : packoffset(c28);\n    float4 _2460_fa_shadow_lcfg : packoffset(c29);\n    float4 _2460_fa_vsm_win[12] : packoffset(c30);\n    float4 _2460_fa_vsm_ax : packoffset(c42);\n    float4 _2460_fa_vsm_ay : packoffset(c43);\n    float4 _2460_fa_vsm_az : packoffset(c44);\n    float4 _2460_fa_vsm_sel : packoffset(c45);\n    float4 _2460_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8244;\n    if (_785_fa_retro_b.z > 0.5f)\n    {\n        _8244 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8244 = uv;\n    }\n    return _8244;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1722 = _785_fa_cl_info.x < 0.0f;\n    bool _1729;\n    if (!_1722)\n    {\n        _1729 = _785_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1729 = _1722;\n    }\n    bool _1737;\n    if (!_1729)\n    {\n        _1737 = _785_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1737 = _1729;\n    }\n    bool _1744;\n    if (!_1737)\n    {\n        _1744 = _785_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1744 = _1737;\n    }\n    bool _1751;\n    if (!_1744)\n    {\n        _1751 = _785_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1751 = _1744;\n    }\n    if (_1751)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1761 = float4(world_pos, 1.0f);\n    float _1767 = dot(_785_fa_cl_vpw, _1761);\n    if (!(_1767 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1789 = float2(dot(_785_fa_cl_vpx, _1761), dot(_785_fa_cl_vpy, _1761)) / _1767.xx;\n    int _1793 = int(_785_fa_cl_grid.x);\n    int _1797 = int(_785_fa_cl_grid.y);\n    int param = (int(_785_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_785_fa_cl_fwd.xyz, world_pos) + _785_fa_cl_fwd.w, _785_fa_cl_grid.w) / _785_fa_cl_grid.w) * _785_fa_cl_grid.z)), 0, int(_785_fa_cl_info.y) - 1) * _1797) + clamp(int(floor(((_1789.y * 0.5f) + 0.5f) * _785_fa_cl_grid.y)), 0, _1797 - 1)) * _1793)) + clamp(int(floor(((_1789.x * 0.5f) + 0.5f) * _785_fa_cl_grid.x)), 0, _1793 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1873 = fa_cluster_texel(param);\n    return int2(int(_1873.x), int(_1873.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7545 = dot(_785_fa_ct_fwd.xyz, world_pos) + _785_fa_ct_fwd.w;\n    float _7548 = fwidth(_7545);\n    bool _7551 = _785_fa_ct_b.y > 0.5f;\n    bool _7558;\n    if (!_7551)\n    {\n        _7558 = _785_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7558 = _7551;\n    }\n    if (_7558)\n    {\n        fa_rt_slope = min(1.5f * _7548, 0.100000001490116119384765625f * _7545);\n    }\n    fa_cl_ndir = int(_785_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7573 = fa_cluster_lookup(param);\n    fa_cl_slot = _7573.x;\n    fa_cl_local = _7573.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _7813;\n    if (info.x < 0.0f)\n    {\n        _7813 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _7813 = info.x;\n    }\n    int _7824 = int(_7813);\n    int param = _7824 + (level >> 1);\n    float4 _7831 = fa_vt_texel(param);\n    float2 _7836;\n    if ((level & 1) == 0)\n    {\n        _7836 = _7831.xy;\n    }\n    else\n    {\n        _7836 = _7831.zw;\n    }\n    float2 _7855 = float2(max((int2(info.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _7858 = frac(uv);\n    float2 _7872 = min(floor((_7858 * _7855) * 0.0078125f.xx), ceil(_7855 * 0.0078125f.xx) - 1.0f.xx);\n    int _7888 = (int(_7836.x) + (int(_7872.y) * int(_7836.y))) + int(_7872.x);\n    int param_1 = (_7824 + 8) + (_7888 >> 2);\n    float4 _7896 = fa_vt_texel(param_1);\n    int _7899 = _7888 & 3;\n    float _7903;\n    if (_7899 == 0)\n    {\n        _7903 = _7896.x;\n    }\n    else\n    {\n        float _7911;\n        if (_7899 == 1)\n        {\n            _7911 = _7896.y;\n        }\n        else\n        {\n            float _7919;\n            if (_7899 == 2)\n            {\n                _7919 = _7896.z;\n            }\n            else\n            {\n                _7919 = _7896.w;\n            }\n            _7911 = _7919;\n        }\n        _7903 = _7911;\n    }\n    float _7933 = max(_7903 - 1.0f, 0.0f);\n    float _7938 = floor(_7933 * 0.000244140625f);\n    float _7943 = _7933 - (_7938 * 4096.0f);\n    float _7947 = floor(_7943 * 0.015625f);\n    int _7957 = int(_7938);\n    float2 _7968 = float2(max((int2(info.yz + 0.5f.xx) >> _7957.xx), int2(1, 1)));\n    return float4((((float2(_7943 - (_7947 * 64.0f), _7947) * 136.0f) + 4.0f.xx) + clamp((_7858 * _7968) - (min(float2(int2(_7872 + 0.5f.xx) >> max((_7957 - level), 0).xx), ceil(_7968 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _7968 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _8024 = dx * info.yz;\n    float2 _8029 = dy * info.yz;\n    float _8033 = dot(_8024, _8024);\n    float _8037 = dot(_8029, _8029);\n    float _8058 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _8067 = clamp((0.5f * log2(max(max(min(_8033, _8037), max(_8033, _8037) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _8058);\n    float _8070 = floor(_8067);\n    weight = _8067 - _8070;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_8070);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_8070 + 1.0f, _8058));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _8097 = dx * tap.zw;\n    float2 _8102 = dy * tap.zw;\n    float _8110 = max(length(_8097), length(_8102)) * side;\n    float _8114;\n    if (_8110 > 4.0f)\n    {\n        _8114 = 4.0f / _8110;\n    }\n    else\n    {\n        _8114 = 1.0f;\n    }\n    return float4(_8097 * _8114, _8102 * _8114);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _8156 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _8162 = min(_8156, 128.0f.xx - _8156);\n    float3 _8175 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _8183 = (min(_8162.x, _8162.y) < 2.0f).xxx;\n    return float4(float3(_8183.x ? 0.0f.xxx.x : _8175.x, _8183.y ? 0.0f.xxx.y : _8175.y, _8183.z ? 0.0f.xxx.z : _8175.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8228 = fa_linear_to_srgb(param);\n        c = _8228;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8236 = fa_srgb_to_linear(param_1);\n            c = _8236;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _592;\n    if (i.front_facing)\n    {\n        _592 = i.world_normal;\n    }\n    else\n    {\n        _592 = -i.world_normal;\n    }\n    float3 _616 = normalize(i.world_tangent.xyz - (_592 * dot(_592, i.world_tangent.xyz)));\n    float3 _643 = normalize(((_616 * m.x) + ((cross(_592, _616) * i.world_tangent.w) * m.y)) + (_592 * m.z));\n    float3 _646;\n    if (i.front_facing)\n    {\n        _646 = _643;\n    }\n    else\n    {\n        _646 = -_643;\n    }\n    return _646;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _8373 = ddx(i.uv);\n    float2 _8377 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_785_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _785_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8373;\n        float2 param_3 = _8377;\n        float param_4 = _785_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _8373;\n        float2 param_9 = _8377;\n        float4 param_10 = param_5;\n        float param_11 = _785_fa_vt[0].w;\n        float4 _8417 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8373;\n        float2 param_13 = _8377;\n        float4 param_14 = param_6;\n        float param_15 = _785_fa_vt[0].w;\n        float4 _8428 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _8417.xy, _8417.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _8428.xy, _8428.zw), param_7.xxxx);\n        if (_785_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _785_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _785_fa_env_horizon.w);\n    }\n    float param_19 = _785_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8487 = fa_tex_fix(param_21, param_22);\n    float4 _13945 = base_t;\n    _13945.x = _8487.x;\n    _13945.y = _8487.y;\n    _13945.z = _8487.z;\n    base_t = _13945;\n    float4 _8501 = (_13945 * _785_fa_base_color) * i.vertex_color;\n    float3 _13636 = i.world_normal;\n    float2 _13659 = 0.0f.xx;\n    if (_785_fa_maps.z > 0.5f)\n    {\n        float2 _8521 = ddx(i.uv);\n        float2 _8525 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_785_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _785_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8521;\n            float2 param_26 = _8525;\n            float param_27 = _785_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _8521;\n            float2 param_32 = _8525;\n            float4 param_33 = param_28;\n            float param_34 = _785_fa_vt[1].w;\n            float4 _8564 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8521;\n            float2 param_36 = _8525;\n            float4 param_37 = param_29;\n            float param_38 = _785_fa_vt[1].w;\n            float4 _8575 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _8564.xy, _8564.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _8575.xy, _8575.zw), param_30.xxxx);\n            if (_785_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _785_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _785_fa_env_horizon.w);\n        }\n        float param_42 = _785_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8634 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8634 * 2.0f) - 1.0f.xxx;\n        bool _8641 = _785_fa_layers_f.w > 0.5f;\n        bool _8648;\n        if (_8641)\n        {\n            _8648 = _785_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8648 = _8641;\n        }\n        if (_8648)\n        {\n            _13659 = m.xy;\n        }\n        else\n        {\n            float3 _8657 = m;\n            float2 _8659 = _8657.xy * _785_fa_maps.x;\n            float3 _13954 = _8657;\n            _13954.x = _8659.x;\n            _13954.y = _8659.y;\n            m = _13954;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _13954;\n            _13636 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8673 = ddx(i.uv);\n    float2 _8677 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_785_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _785_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8673;\n        float2 param_51 = _8677;\n        float param_52 = _785_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _8673;\n        float2 param_57 = _8677;\n        float4 param_58 = param_53;\n        float param_59 = _785_fa_vt[2].w;\n        float4 _8716 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8673;\n        float2 param_61 = _8677;\n        float4 param_62 = param_54;\n        float param_63 = _785_fa_vt[2].w;\n        float4 _8727 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _8716.xy, _8716.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _8727.xy, _8727.zw), param_55.xxxx);\n        if (_785_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _785_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _785_fa_env_horizon.w);\n    }\n    float param_67 = _785_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8785 = fa_tex_fix(param_69, param_70);\n    float4 _13958 = mrt;\n    _13958.x = _8785.x;\n    _13958.y = _8785.y;\n    _13958.z = _8785.z;\n    mrt = _13958;\n    float2 _8809 = ddx(i.uv);\n    float2 _8813 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_785_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _785_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8809;\n        float2 param_74 = _8813;\n        float param_75 = _785_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _8809;\n        float2 param_80 = _8813;\n        float4 param_81 = param_76;\n        float param_82 = _785_fa_vt[3].w;\n        float4 _8852 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8809;\n        float2 param_84 = _8813;\n        float4 param_85 = param_77;\n        float param_86 = _785_fa_vt[3].w;\n        float4 _8863 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _8852.xy, _8852.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _8863.xy, _8863.zw), param_78.xxxx);\n        if (_785_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _785_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _785_fa_env_horizon.w);\n    }\n    float param_90 = _785_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8922 = fa_tex_fix(param_92, param_93);\n    float2 _8934 = ddx(i.uv);\n    float2 _8938 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_785_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _785_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8934;\n        float2 param_97 = _8938;\n        float param_98 = _785_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _8934;\n        float2 param_103 = _8938;\n        float4 param_104 = param_99;\n        float param_105 = _785_fa_vt[4].w;\n        float4 _8977 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8934;\n        float2 param_107 = _8938;\n        float4 param_108 = param_100;\n        float param_109 = _785_fa_vt[4].w;\n        float4 _8988 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _8977.xy, _8977.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _8988.xy, _8988.zw), param_101.xxxx);\n        if (_785_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _785_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _785_fa_env_horizon.w);\n    }\n    if (_785_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _785_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _9058 = fa_tex_fix(param_115, param_116);\n    float _13641 = _785_fa_layers_a.x;\n    float _13642 = _785_fa_layers_a.y;\n    float _13645 = _785_fa_layers_a.z;\n    float _13644 = _785_fa_layers_b.w;\n    float _13647 = _785_fa_layers_c.x;\n    if (_785_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_785_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _13641 *= _8922.y;\n            _13642 *= _8922.z;\n            _13644 *= occ_t.w;\n        }\n        if (_785_fa_layers_c.z > 1.5f)\n        {\n            _13645 *= mrt.x;\n            _13647 *= mrt.w;\n        }\n    }\n    Surface _13686 = { _8501.xyz, _8501.w, _13636, clamp(_785_fa_pbr.x * _8785.z, 0.0f, 1.0f), clamp(_785_fa_pbr.y * _8785.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_785_fa_maps.y * (_8922.x - 1.0f)), _785_fa_emissive.xyz + (_785_fa_model_emissive.xyz * _9058), _13641, _13642, _785_fa_layers_b.xyz, _13644, _13645, _785_fa_layers_a.w, _13647, _785_fa_layers_c.y, _785_fa_layers_d.xyz, _785_fa_tr_a.x, _785_fa_tr_a.y, _785_fa_tr_b.xyz, _785_fa_tr_a.z, _785_fa_layers_e.x, _785_fa_layers_e.y, _785_fa_layers_e.z, _785_fa_layers_f.xyz, _785_fa_layers_e.w, _13659 };\n    return _13686;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _11920 = fa_light_texel(param);\n    float2 _11925;\n    if ((level & 1) == 0)\n    {\n        _11925 = _11920.xy;\n    }\n    else\n    {\n        _11925 = _11920.zw;\n    }\n    float2 _11944 = float2(max((int2(g0.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _11958 = min(floor((uv * _11944) * 0.0078125f.xx), ceil(_11944 * 0.0078125f.xx) - 1.0f.xx);\n    int _11974 = (int(_11925.x) + (int(_11958.y) * int(_11925.y))) + int(_11958.x);\n    int param_1 = (base_levels + 8) + (_11974 >> 2);\n    float4 _11982 = fa_light_texel(param_1);\n    int _11985 = _11974 & 3;\n    float _11989;\n    if (_11985 == 0)\n    {\n        _11989 = _11982.x;\n    }\n    else\n    {\n        float _11997;\n        if (_11985 == 1)\n        {\n            _11997 = _11982.y;\n        }\n        else\n        {\n            float _12005;\n            if (_11985 == 2)\n            {\n                _12005 = _11982.z;\n            }\n            else\n            {\n                _12005 = _11982.w;\n            }\n            _11997 = _12005;\n        }\n        _11989 = _11997;\n    }\n    float _12019 = max(_11989 - 1.0f, 0.0f);\n    float _12023 = floor(_12019 * 0.000244140625f);\n    float _12028 = _12019 - (_12023 * 4096.0f);\n    float _12032 = floor(_12028 * 0.015625f);\n    int _12042 = int(_12023);\n    float2 _12053 = float2(max((int2(g0.yz + 0.5f.xx) >> _12042.xx), int2(1, 1)));\n    return float4(((float2(_12028 - (_12032 * 64.0f), _12032) * 136.0f) + 4.0f.xx) + clamp((uv * _12053) - (min(float2(int2(_11958 + 0.5f.xx) >> max((_12042 - level), 0).xx), ceil(_12053 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _12053);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _12103 = int(_785_fa_retro_b.w + 0.5f);\n    int param = _12103 - 1;\n    float4 _12108 = fa_light_texel(param);\n    int param_1 = _12103;\n    float4 _12113 = fa_light_texel(param_1);\n    int param_2 = _12103 + 1;\n    float4 _12118 = fa_light_texel(param_2);\n    int param_3 = _12103 + 2;\n    float4 _12123 = fa_light_texel(param_3);\n    int param_4 = _12103 + 3;\n    float4 _12128 = fa_light_texel(param_4);\n    int param_5 = _12103 + 4;\n    float4 _12133 = fa_light_texel(param_5);\n    float4 _12139 = float4(world, 1.0f);\n    float _12146 = dot(_12113, _12139);\n    float3 _12153 = ddx(world);\n    float3 _12156 = ddy(world);\n    float2 _12161 = _12128.xy;\n    float2 _12164 = (float3(dot(_12108, _12139), _12146, dot(_12118, _12139)).xz * _12161) + 0.5f.xx;\n    bool _12168 = any(bool2(_12164.x < 0.0f.xx.x, _12164.y < 0.0f.xx.y));\n    bool _12175;\n    if (!_12168)\n    {\n        _12175 = any(bool2(_12164.x > 1.0f.xx.x, _12164.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _12175 = _12168;\n    }\n    if (_12175)\n    {\n        return;\n    }\n    float3 _12181 = _12108.xyz;\n    float3 _12185 = _12118.xyz;\n    float2 _12193 = _12123.yz;\n    float2 _12194 = (float2(dot(_12181, _12153), dot(_12185, _12153)) * _12161) * _12193;\n    float2 _12210 = (float2(dot(_12181, _12156), dot(_12185, _12156)) * _12161) * _12193;\n    float _12214 = dot(_12194, _12194);\n    float _12218 = dot(_12210, _12210);\n    float4 param_6 = _12123;\n    int param_7 = int(_12123.x + 0.5f);\n    float2 param_8 = _12164;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_12214, _12218), max(_12214, _12218) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _12128.z - 1.0f));\n    float4 _12251 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _12256 = _12251.xy - 0.5f.xx;\n    float2 _12259 = floor(_12256);\n    int2 _12260 = int2(_12259);\n    float2 _12271 = _12256 - _12259;\n    float4 _12278 = fa_emissive_tex.Load(int3(_12260, 0));\n    float4 _12286 = fa_emissive_tex.Load(int3(_12260 + int2(1, 0), 0));\n    float4 _12294 = fa_emissive_tex.Load(int3(_12260 + int2(0, 1), 0));\n    float4 _12302 = fa_emissive_tex.Load(int3(_12260 + int2(1, 1), 0));\n    int2 _12309 = _12260 + int2(int(_12123.w + 0.5f), 0);\n    float4 _12311 = fa_emissive_tex.Load(int3(_12309, 0));\n    float4 _12321 = fa_emissive_tex.Load(int3(_12309 + int2(1, 0), 0));\n    float4 _12331 = fa_emissive_tex.Load(int3(_12309 + int2(0, 1), 0));\n    float4 _12341 = fa_emissive_tex.Load(int3(_12309 + int2(1, 1), 0));\n    float _12352 = ((_12278.w * 65280.0f) + (_12311.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12361 = ((_12286.w * 65280.0f) + (_12321.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12370 = ((_12294.w * 65280.0f) + (_12331.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12379 = ((_12302.w * 65280.0f) + (_12341.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12386 = _12271.x;\n    float _12394 = _12271.y;\n    float _12397 = _12133.y;\n    float _12412 = 1.0f - smoothstep(0.0f, _785_fa_leaf_b.w, (_12146 - (_12133.x + (lerp(lerp(_12352, _12361, _12386), lerp(_12370, _12379, _12386), _12394) * _12397))) * _12133.z);\n    if (_12412 <= 0.0f)\n    {\n        return;\n    }\n    float4 _12423 = _12386.xxxx;\n    float4 _12433 = _12394.xxxx;\n    float4 _12434 = lerp(lerp(_12278, _12286, _12423), lerp(_12294, _12302, _12423), _12433);\n    float4 _12451 = lerp(lerp(_12311, _12321, _12423), lerp(_12331, _12341, _12423), _12433);\n    float2 _12461 = 1.0f.xx / max(_12161 * _12251.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _12499 = (_12451.xy * 2.0f) - 1.0f.xx;\n    float3 _12519 = (normalize(float3(-((lerp(_12361 - _12352, _12379 - _12370, _12394) * _12397) / _12461.x), 1.0f, -((lerp(_12370 - _12352, _12379 - _12361, _12386) * _12397) / _12461.y))) * sqrt(max(1.0f - dot(_12499, _12499), 0.0f))) + float3(_12499.x, 0.0f, _12499.y);\n    float3 _12544;\n    if (_12128.w > 0.5f)\n    {\n        float3 param_10 = _12434.xyz;\n        float param_11 = 1.0f;\n        float3 _12551 = fa_tex_fix(param_10, param_11);\n        _12544 = _12551;\n    }\n    else\n    {\n        _12544 = _12434.xyz;\n    }\n    float3 _12557 = _12412.xxx;\n    s.albedo = lerp(s.albedo, _12544, _12557);\n    s.normal = normalize(lerp(s.normal, normalize(((_12181 * _12519.x) + (_12113.xyz * _12519.y)) + (_12185 * _12519.z)), _12557));\n    s.roughness = lerp(s.roughness, _12451.z, _12412);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1953 = rect.zw - rect.xy;\n    float2 _1957 = _1953 * atlas;\n    float2 _1961 = ddx * _1957;\n    float2 _1965 = ddy * _1957;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1953), clamp(0.5f * log2(max(max(dot(_1961, _1961), dot(_1965, _1965)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1998 = _785_fa_counts.y < 0.5f;\n    bool _2005;\n    if (!_1998)\n    {\n        _2005 = _785_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2005 = _1998;\n    }\n    if (_2005)\n    {\n        return;\n    }\n    float3 _2011 = ddx(world_pos);\n    float3 _2014 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2018 = fa_cluster_texel(param);\n    int _2022 = int(_2018.w);\n    if (_2022 < 1)\n    {\n        return;\n    }\n    int _2032 = int(_785_fa_counts.y + 0.5f);\n    int param_1 = _2032;\n    float4 _2036 = fa_light_texel(param_1);\n    float2 _2039 = _2036.yz;\n    int _2043 = int(_2036.w);\n    int param_2 = _2032 + 1;\n    float4 _2048 = fa_light_texel(param_2);\n    float _2049 = _2048.x;\n    int _2055 = int(_785_fa_counts.w + 0.5f) - 1;\n    int _2059 = int(_2018.z);\n    float3 _2324;\n    for (int k = 0; k < _2022; k++)\n    {\n        int _2072 = _2059 + k;\n        int param_3 = _2043 + (_2072 >> 2);\n        int _2089 = (_2032 + 2) + (int(fa_light_texel(param_3)[_2072 & 3]) * 7);\n        int param_4 = _2089 + 6;\n        float4 _2094 = fa_light_texel(param_4);\n        if (((int(_2094.w + 0.5f) >> _2055) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2089;\n        float4 _2109 = fa_light_texel(param_5);\n        int param_6 = _2089 + 1;\n        float4 _2114 = fa_light_texel(param_6);\n        int param_7 = _2089 + 2;\n        float4 _2119 = fa_light_texel(param_7);\n        float3 _2122 = _2109.xyz;\n        float _2127 = dot(_2122, world_pos) + _2109.w;\n        float3 _2129 = _2114.xyz;\n        float _2134 = dot(_2129, world_pos) + _2114.w;\n        float3 _2136 = _2119.xyz;\n        float _2141 = dot(_2136, world_pos) + _2119.w;\n        bool _2146 = abs(_2127) > 0.5f;\n        bool _2154;\n        if (!_2146)\n        {\n            _2154 = abs(_2134) > 0.5f;\n        }\n        else\n        {\n            _2154 = _2146;\n        }\n        bool _2162;\n        if (!_2154)\n        {\n            _2162 = abs(_2141) > 0.5f;\n        }\n        else\n        {\n            _2162 = _2154;\n        }\n        if (_2162)\n        {\n            continue;\n        }\n        float _2177 = clamp(dot(geo_normal, normalize(_2136)) * _2094.z, 0.0f, 1.0f);\n        if (_2177 <= 0.0f)\n        {\n            continue;\n        }\n        float _2197 = (clamp((0.5f - abs(_2141)) * 10.0f, 0.0f, 1.0f) * _2177) * _2094.x;\n        float2 _2205 = float2(_2127 + 0.5f, 0.5f - _2134);\n        float2 _2215 = float2(dot(_2122, _2011), dot(_2129, _2011));\n        float2 _2225 = float2(dot(_2122, _2014), dot(_2129, _2014));\n        int param_8 = _2089 + 5;\n        float4 _2230 = fa_light_texel(param_8);\n        int param_9 = _2089 + 3;\n        float4 _2235 = fa_light_texel(param_9);\n        int param_10 = _2089 + 4;\n        float4 _2240 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2230.xyz;\n        bool _2250 = _2235.z > _2235.x;\n        if (_2250)\n        {\n            float4 param_11 = _2235;\n            float2 param_12 = _2205;\n            float2 param_13 = _2039;\n            float2 param_14 = _2215;\n            float2 param_15 = _2225;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2049 > 0.5f) && (_2049 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2276 = fa_dc_to_linear(param_16);\n                float4 _13737 = tx;\n                _13737.x = _2276.x;\n                _13737.y = _2276.y;\n                _13737.z = _2276.z;\n                tx = _13737;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2197 * tex_a) * _2230.w, 0.0f, 1.0f).xxx);\n        if (_2240.z > _2240.x)\n        {\n            float4 param_17 = _2240;\n            float2 param_18 = _2205;\n            float2 param_19 = _2039;\n            float2 param_20 = _2215;\n            float2 param_21 = _2225;\n            float4 _2320 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2049 > 1.5f)\n            {\n                float3 param_22 = _2320.xyz;\n                float3 _2330 = fa_dc_to_srgb(param_22);\n                _2324 = _2330;\n            }\n            else\n            {\n                _2324 = _2320.xyz;\n            }\n            float3 _2339 = (_2324 * 2.0f) - 1.0f.xxx;\n            float2 _2344 = _2339.xy * _2094.y;\n            float3 _2366 = (normalize(_2122) * _2344.x) + (normalize(_2129) * _2344.y);\n            float3 _2369 = normalize(normal);\n            normal = normalize(lerp(_2369, normalize((_2369 * max(_2339.z, 0.0500000007450580596923828125f)) + (_2366 - (_2369 * dot(_2369, _2366)))), clamp(_2197 * (_2250 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9389 = ix < org.x;\n    bool _9398;\n    if (!_9389)\n    {\n        _9398 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9398 = _9389;\n    }\n    bool _9406;\n    if (!_9398)\n    {\n        _9406 = iz < org.y;\n    }\n    else\n    {\n        _9406 = _9398;\n    }\n    bool _9415;\n    if (!_9406)\n    {\n        _9415 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9415 = _9406;\n    }\n    if (_9415)\n    {\n        return 0.0f;\n    }\n    int _9425 = ((ix & 31) * 32) + (iz & 31);\n    int _9430 = base + (_9425 >> 2);\n    float4 _9441 = fa_light_tex.Load(int3(int2(_9430 & 1023, _9430 >> 10), 0));\n    int _9444 = _9425 & 3;\n    float _9448;\n    if (_9444 == 0)\n    {\n        _9448 = _9441.x;\n    }\n    else\n    {\n        float _9456;\n        if (_9444 == 1)\n        {\n            _9456 = _9441.y;\n        }\n        else\n        {\n            float _9464;\n            if (_9444 == 2)\n            {\n                _9464 = _9441.z;\n            }\n            else\n            {\n                _9464 = _9441.w;\n            }\n            _9456 = _9464;\n        }\n        _9448 = _9456;\n    }\n    return float(y < (_9448 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_785_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9494 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9499 = _9494.xz - 0.5f.xx;\n    float2 _9502 = floor(_9499);\n    float2 _9506 = _9499 - _9502;\n    int _9510 = int(_9502.x);\n    int _9514 = int(_9502.y);\n    int _9518 = int(_785_fa_weather3.x);\n    int2 _9526 = int2(int(_785_fa_weather3.y), int(_785_fa_weather3.z));\n    int param = _9510;\n    int param_1 = _9514;\n    float _9534 = _9494.y;\n    float param_2 = _9534;\n    int param_3 = _9518;\n    int2 param_4 = _9526;\n    int _9542 = _9510 + 1;\n    int param_5 = _9542;\n    int param_6 = _9514;\n    float param_7 = _9534;\n    int param_8 = _9518;\n    int2 param_9 = _9526;\n    int _9556 = _9514 + 1;\n    int param_10 = _9510;\n    int param_11 = _9556;\n    float param_12 = _9534;\n    int param_13 = _9518;\n    int2 param_14 = _9526;\n    int param_15 = _9542;\n    int param_16 = _9556;\n    float param_17 = _9534;\n    int param_18 = _9518;\n    int2 param_19 = _9526;\n    float _9586 = _9506.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9586), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9586), _9506.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _785_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9176 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9186 = _9176 + dot(_9176, _9176.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9186.x + _9186.y) * _9186.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9200 = floor(p);\n    float2 _9203 = frac(p);\n    float2 _9211 = (_9203 * _9203) * (3.0f.xx - (_9203 * 2.0f));\n    float2 _9216 = mod(_9200, period.xx);\n    float2 _9223 = mod(_9200 + 1.0f.xx, period.xx);\n    float2 param = _9216;\n    float2 param_1 = float2(_9223.x, _9216.y);\n    float _9235 = _9211.x;\n    float2 param_2 = float2(_9216.x, _9223.y);\n    float2 param_3 = _9223;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9235), lerp(fa_hash21(param_2), fa_hash21(param_3), _9235), _9211.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9278 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9278 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9286 = xz * 3.0f;\n    float2 _9292 = mod(floor(_9286), 3840.0f.xx);\n    float2 param = _9292 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9310 = frac(_9286) - 0.5f.xx;\n    float2 param_1 = _9292 + 3.0f.xx;\n    float2 param_2 = _9292 + 29.0f.xx;\n    float2 _9328 = _9310 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9292 + 17.0f.xx;\n    float _9340 = frac((_785_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9343 = length(_9328);\n    float _9348 = _9343 - (_9340 * 0.3499999940395355224609375f);\n    return (_9328 / max(_9343, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9348 * 70.0f) * (((1.0f - _9340) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9348)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9310.x), abs(_9310.y))))) * _9278);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9602 = clamp(_785_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9602;\n    float _9606 = clamp(_785_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9606;\n    float _9610 = clamp(_785_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9610;\n    if (((_9602 <= 0.0f) && (_9606 <= 0.0f)) && (_9610 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9628 = 1.0f - fa_shelter(param);\n    float _9630 = wet;\n    float _9631 = _9630 * _9628;\n    wet = _9631;\n    float _9633 = snow;\n    float _9634 = _9633 * _9628;\n    snow = _9634;\n    float _9636 = pud;\n    float _9637 = _9636 * _9628;\n    pud = _9637;\n    if (((_9631 <= 0.0f) && (_9634 <= 0.0f)) && (_9637 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9652 = s.normal;\n    float _9656 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9652).y);\n    float _9659 = s.metallic;\n    float _9661 = 1.0f - clamp(_9659, 0.0f, 1.0f);\n    float _9665 = 1.0f - _9656;\n    float _9666 = wet * _9665;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9666) * _9661));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9666);\n    float _9689 = (0.300000011920928955078125f * _9666) * _9661;\n    if (_9689 > s.clearcoat)\n    {\n        s.clearcoat = _9689;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9702;\n    if (pud > 0.0f)\n    {\n        _9702 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9702 = 0.0f;\n    }\n    if (_9702 > 0.0f)\n    {\n        float2 _9720 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9720 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9720 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9754 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9702) * _9665;\n        if (_9754 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9754.xxx);\n            float _9769 = clamp(_785_fa_weather2.x, 0.0f, 1.0f);\n            if (_9769 > 0.0f)\n            {\n                float2 param_5 = _9720;\n                float param_6 = _9769;\n                float param_7 = fa_footprint;\n                float2 _9781 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9781.x, 0.0f, _9781.y) * _9754);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9754));\n            s.metallic *= (1.0f - _9754);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9754);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9754);\n            s.clearcoat = max(s.clearcoat, _9754);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_785_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9656 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9665;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9656);\n    s.clearcoat *= _9665;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _10485 = float(3 << rootLevel);\n    float span = _10485;\n    float3 _10491 = floor(rel / _10485.xxx);\n    bool _10494 = any(bool3(_10491.x < 0.0f.xxx.x, _10491.y < 0.0f.xxx.y, _10491.z < 0.0f.xxx.z));\n    bool _10502;\n    if (!_10494)\n    {\n        _10502 = any(bool3(_10491.x >= dims.x, _10491.y >= dims.y, _10491.z >= dims.z));\n    }\n    else\n    {\n        _10502 = _10494;\n    }\n    if (_10502)\n    {\n        return 0;\n    }\n    int _10522 = int((_10491.x + (dims.x * (_10491.y + (dims.y * _10491.z)))) + 0.5f);\n    int param = base + (_10522 / 4);\n    int code = int(fa_light_texel(param)[_10522 & 3]);\n    float3 org = _10491 * span;\n    int _10540 = rootLevel + 2;\n    for (int k = 0; (k < _10540) && (code > 0); k++)\n    {\n        float _10553 = span;\n        float _10554 = _10553 * 0.5f;\n        span = _10554;\n        float3 _10556 = org;\n        float3 _10561 = step(_10556 + _10554.xxx, rel);\n        org = _10556 + (_10561 * _10554);\n        int _10579 = int(((_10561.x + (2.0f * _10561.y)) + (4.0f * _10561.z)) + 0.5f);\n        int param_1 = (base + code) + (_10579 / 4);\n        code = int(fa_light_texel(param_1)[_10579 & 3]);\n    }\n    int _10596;\n    if (code < 0)\n    {\n        _10596 = -code;\n    }\n    else\n    {\n        _10596 = 0;\n    }\n    return _10596;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5668_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5668_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5629 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5632 = _5629.x;\n    float _5634 = _5629.z;\n    float2 e = float2(_5632, _5634);\n    if (_5629.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5634)) * ((_5632 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5632)) * ((_5634 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _10611 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _10619 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _10627 = fa_light_texel(param_2);\n    float _10631 = max(_10611.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10639 = (fa_world_pos - _10611.xyz) / _10631.xxx;\n    int _10646 = region + int(_10627.x + 0.5f);\n    int param_3 = _10646;\n    float3 param_4 = _10639;\n    float3 param_5 = _10619.xyz;\n    int param_6 = int(_10619.w + 0.5f);\n    int _10660 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_10660 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _10674 = _10639 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _10678 = _10646 + _10660;\n    int param_7 = _10678;\n    float4 _10680 = fa_light_texel(param_7);\n    bool _10684 = _10680.x < 0.0f;\n    int _10687;\n    if (_10684)\n    {\n        _10687 = min(int(_10680.y + 0.5f), 8);\n    }\n    else\n    {\n        _10687 = 1;\n    }\n    float _10701 = 0.3257350027561187744140625f * n.y;\n    float _10705 = 0.3257350027561187744140625f * n.z;\n    float _10709 = 0.3257350027561187744140625f * n.x;\n    float _10716 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10723 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10732 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10739 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10752 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _10762 = 8 + int(_10627.w);\n    int _10774;\n    float _10930;\n    float _10943;\n    float _10957;\n    for (int i = 0; i < _10687; i++)\n    {\n        if (_10684)\n        {\n            int param_8 = (_10678 + 1) + (i / 4);\n            _10774 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10774 = _10660;\n        }\n        float4 brick = _10680;\n        if (_10684)\n        {\n            int param_9 = _10646 + _10774;\n            brick = fa_light_texel(param_9);\n        }\n        int _10807 = int(brick.x + 0.5f);\n        int _10810 = _10807 & 15;\n        float _10814 = float(1 << _10810);\n        bool _10817 = !_10684;\n        bool _10823;\n        if (_10817)\n        {\n            _10823 = (_10807 & 16) != 0;\n        }\n        else\n        {\n            _10823 = _10817;\n        }\n        bool _10827 = (_10807 & 32) != 0;\n        float3 spot = _10639;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_10684)\n        {\n            float3 _10836 = spot;\n            float3 _10845 = clamp(_10836, brick.yzw, brick.yzw + (3.0f * _10814).xxx);\n            float _10852 = 1.0f - (length(_10836 - _10845) / _10814);\n            within = _10852;\n            spot = _10845;\n            if (!(_10852 > 0.0f))\n            {\n                continue;\n            }\n            float _10862 = 1.0f - within;\n            pull = within / max(_10862 * _10862, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _10631 * _10814;\n            info.x = float(_10810);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _10889 = (spot - brick.yzw) / _10814.xxx;\n        float3 _10892 = floor(_10889);\n        float3 _10893 = clamp(_10892, 0.0f.xxx, 2.0f.xxx);\n        float3 _10898 = clamp(_10889 - _10893, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _10762; k++)\n        {\n            float _10916 = float(k & 1);\n            float _10920 = float((k >> 1) & 1);\n            float _10924 = float((k >> 2) & 1);\n            if (_10916 > 0.5f)\n            {\n                _10930 = _10898.x;\n            }\n            else\n            {\n                _10930 = 1.0f - _10898.x;\n            }\n            if (_10920 > 0.5f)\n            {\n                _10943 = _10898.y;\n            }\n            else\n            {\n                _10943 = 1.0f - _10898.y;\n            }\n            if (_10924 > 0.5f)\n            {\n                _10957 = _10898.z;\n            }\n            else\n            {\n                _10957 = 1.0f - _10898.z;\n            }\n            float w = (_10930 * _10943) * _10957;\n            float3 _10971 = _10893 + float3(_10916, _10920, _10924);\n            int _10984 = int(((_10971.x + (4.0f * _10971.y)) + (16.0f * _10971.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_10646 + _10774) + 1) + (_10984 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _11004 = int(blocks[_10984 & 3]);\n            if (_11004 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_11004 < 0))\n            {\n                continue;\n            }\n            float2 _11031 = float2(float(_11004 % 102) * 10.0f, 1024.0f + (float(_11004 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_10827)\n            {\n                float2 param_11 = _11031 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _11054 = ((_10674 - (brick.yzw + (_10971 * _10814))) * _10631) - moved;\n            float _11057 = length(_11054);\n            if (_11057 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _11066 = _11054 / _11057.xxx;\n                float _11073 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_11066, n)) * 0.5f);\n                w *= (_11073 * _11073);\n                if (!_10823)\n                {\n                    float3 param_12 = _11066;\n                    float2 param_13 = (_11031 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _11094 = fa_gi_fetch(param_13);\n                    float _11101 = min(_11057 / _10627.y, 1.0f);\n                    float _11104 = _11094.x;\n                    if (_11101 > _11104)\n                    {\n                        float _11117 = max(_11094.y - (_11104 * _11104), 0.0f);\n                        float _11122 = _11101 - _11104;\n                        float _11131 = _11117 / max(_11117 + (_11122 * _11122), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_11131 * _11131) * _11131);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _11031 + float2(0.5f, 10.5f);\n            float4 _11151 = fa_gi_fetch(param_14);\n            float2 param_15 = _11031 + float2(1.5f, 10.5f);\n            float4 _11156 = fa_gi_fetch(param_15);\n            float2 param_16 = _11031 + float2(2.5f, 10.5f);\n            float4 _11161 = fa_gi_fetch(param_16);\n            float2 param_17 = _11031 + float2(3.5f, 10.5f);\n            float4 _11166 = fa_gi_fetch(param_17);\n            float2 param_18 = _11031 + float2(4.5f, 10.5f);\n            float4 _11171 = fa_gi_fetch(param_18);\n            float2 param_19 = _11031 + float2(5.5f, 10.5f);\n            float4 _11176 = fa_gi_fetch(param_19);\n            float2 param_20 = _11031 + float2(6.5f, 10.5f);\n            here += ((((((((((_11151.xyz * 0.2820948064327239990234375f) + (float3(_11151.w, _11156.xy) * _10701)) + (float3(_11156.zw, _11161.x) * _10705)) + (_11161.yzw * _10709)) + (_11166.xyz * _10716)) + (float3(_11166.w, _11171.xy) * _10723)) + (float3(_11171.zw, _11176.x) * _10732)) + (_11176.yzw * _10739)) + (fa_gi_fetch(param_20).xyz * _10752)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _11267 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_11267 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_11267 / total));\n        weights += _11267;\n        if (_10817 || (_11267 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10892, 1.0f.xxx), 2.0f);\n        }\n        if (_10684 && (_11267 > strongest))\n        {\n            strongest = _11267;\n            spacing = _10631 * _10814;\n            info.x = float(_10810);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _10627.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _11341 = !moving;\n    bool _11348;\n    if (_11341)\n    {\n        _11348 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11348 = _11341;\n    }\n    if (_11348)\n    {\n        return;\n    }\n    float4 _11353 = slot;\n    float _11355 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11353;\n    spacing = _11355;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _11364 = left * layer.w;\n    bool _11367 = !(left > 0.001000000047497451305389404296875f);\n    bool _11374;\n    if (!_11367)\n    {\n        _11374 = !(_11364 > 0.0f);\n    }\n    else\n    {\n        _11374 = _11367;\n    }\n    if (_11374)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11364);\n    left -= _11364;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _11392 = int(_785_fa_pv.x + 0.5f);\n    int _11397 = int(_785_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _11397) && (i < 8); i++)\n    {\n        int param = _11392;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _11439 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _11439;\n        if (!(_11439.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11397 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_785_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5609 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5609;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_785_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6261 = (1.0f - _785_fa_rpa_tile.w) - _785_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6266 = _785_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6261 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6266)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _785_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6261;\n            }\n        }\n        else\n        {\n            amb = _785_fa_ambient.xyz * _6261;\n        }\n    }\n    bool _6316 = _785_fa_rpa_tile.w > 0.0f;\n    if (_6316)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _785_fa_rpa_tile.xy;\n            float param_4 = _785_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _785_fa_rpa_tile.w);\n        }\n    }\n    bool _6347 = _785_fa_rpb_tile.w > 0.0f;\n    if (_6347)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _785_fa_rpb_tile.xy;\n            float param_7 = _785_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _785_fa_rpb_tile.w);\n        }\n    }\n    if ((_6266 || _6316) || _6347)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9870 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9875 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9880 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9885 = fa_light_texel(param_3);\n    bool _9888 = _9885.z < 0.5f;\n    bool _9896;\n    if (!_9888)\n    {\n        _9896 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9896 = _9888;\n    }\n    if (_9896)\n    {\n        return 0.0f.xxx;\n    }\n    float _9903 = max(_9870.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9906 = _9875.xyz;\n    float3 _9910 = _9870.xyz;\n    float3 _9914 = (fa_world_pos - _9910) / _9903.xxx;\n    float3 _9923 = min(_9914 + 0.5f.xxx, (_9906 - 0.5f.xxx) - _9914);\n    float _9932 = min(_9923.x, min(_9923.y, _9923.z));\n    if (!(_9932 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9947 = _9906 - 1.0f.xxx;\n    float3 _9948 = clamp(_9914, 0.0f.xxx, _9947);\n    float3 _9956 = min(floor(_9948), max(_9906 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9960 = _9948 - _9956;\n    float3 _9971 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9903));\n    int _9976 = int(_9880.y + 0.5f);\n    float _9981 = 0.3257350027561187744140625f * n.y;\n    float _9985 = 0.3257350027561187744140625f * n.z;\n    float _9989 = 0.3257350027561187744140625f * n.x;\n    float _9996 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10003 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10012 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10019 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10032 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _10039 = 8 + int(_9885.w);\n    float _10066;\n    float _10079;\n    float _10093;\n    for (int k = 0; k < _10039; k++)\n    {\n        float _10052 = float(k & 1);\n        float _10056 = float((k >> 1) & 1);\n        float _10060 = float((k >> 2) & 1);\n        if (_10052 > 0.5f)\n        {\n            _10066 = _9960.x;\n        }\n        else\n        {\n            _10066 = 1.0f - _9960.x;\n        }\n        if (_10056 > 0.5f)\n        {\n            _10079 = _9960.y;\n        }\n        else\n        {\n            _10079 = 1.0f - _9960.y;\n        }\n        if (_10060 > 0.5f)\n        {\n            _10093 = _9960.z;\n        }\n        else\n        {\n            _10093 = 1.0f - _9960.z;\n        }\n        float _10103 = (_10066 * _10079) * _10093;\n        if (!(_10103 > 0.0f))\n        {\n            continue;\n        }\n        float3 _10116 = min(_9956 + float3(_10052, _10056, _10060), _9947);\n        int _10136 = int(((_9880.x + _10116.x) + (_9875.x * (_10116.y + (_9875.y * _10116.z)))) + 0.5f);\n        float2 _10150 = float2(float(_10136 % _9976) * 10.0f, 1024.0f + (float(_10136 / _9976) * 11.0f));\n        float2 param_4 = _10150 + float2(9.5f, 10.5f);\n        float4 _10158 = fa_gi_fetch(param_4);\n        bool _10161 = _10158.y < 0.5f;\n        bool _10170;\n        if (!_10161)\n        {\n            _10170 = _10158.x > _9885.y;\n        }\n        else\n        {\n            _10170 = _10161;\n        }\n        if (_10170)\n        {\n            continue;\n        }\n        float3 _10182 = _9971 - (_9910 + (_10116 * _9903));\n        float _10185 = length(_10182);\n        float3 _10191 = _10182 / max(_10185, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10201 = max(9.9999997473787516355514526367188e-05f, (dot(-_10191, n) + 1.0f) * 0.5f);\n        float w = _10103 * (_10201 * _10201);\n        float3 param_5 = _10191;\n        float2 param_6 = (_10150 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10220 = fa_gi_fetch(param_6);\n        float _10227 = _10185 / max(_9880.z, 9.9999997473787516355514526367188e-05f);\n        float _10230 = _10220.x;\n        if (_10227 > _10230)\n        {\n            float _10243 = max(_10220.y - (_10230 * _10230), 0.0f);\n            float _10248 = _10227 - _10230;\n            float _10257 = _10243 / max(_10243 + (_10248 * _10248), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10257 * _10257) * _10257);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10150 + float2(0.5f, 10.5f);\n        float2 param_8 = _10150 + float2(1.5f, 10.5f);\n        float2 param_9 = _10150 + float2(2.5f, 10.5f);\n        float2 param_10 = _10150 + float2(3.5f, 10.5f);\n        float2 param_11 = _10150 + float2(4.5f, 10.5f);\n        float2 param_12 = _10150 + float2(5.5f, 10.5f);\n        float2 param_13 = _10150 + float2(6.5f, 10.5f);\n        float2 param_14 = _10150 + float2(7.5f, 10.5f);\n        float2 param_15 = _10150 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9981)) + (fa_gi_fetch(param_9).xyz * _9985)) + (fa_gi_fetch(param_10).xyz * _9989)) + (fa_gi_fetch(param_11).xyz * _9996)) + (fa_gi_fetch(param_12).xyz * _10003)) + (fa_gi_fetch(param_13).xyz * _10012)) + (fa_gi_fetch(param_14).xyz * _10019)) + (fa_gi_fetch(param_15).xyz * _10032)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9932 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10382;\n    if (_785_fa_gi.z > 0.5f)\n    {\n        _10382 = _9885.x;\n    }\n    else\n    {\n        _10382 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9880.w * _10382);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _10402 = _785_fa_stereo_px.x > 0.0f;\n    bool _10410;\n    if (_10402)\n    {\n        _10410 = gl_FragCoord.x >= _785_fa_stereo_px.x;\n    }\n    else\n    {\n        _10410 = _10402;\n    }\n    float4 _10411;\n    if (_10410)\n    {\n        _10411 = _785_fa_camera_pos_r;\n    }\n    else\n    {\n        _10411 = _785_fa_camera_pos;\n    }\n    float3 _10423 = normalize(_10411.xyz - fa_world_pos);\n    int _10428 = int(_785_fa_gi.x + 0.5f);\n    int _10433 = int(_785_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10433) && (k < 8); k++)\n    {\n        int param = _10428 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10423;\n        float3 _10458 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10463 = param_3 * left;\n        acc += (_10458 * _10463);\n        left -= _10463;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _11739 = 1.0f - fa_pv_cover;\n    float left = _11739;\n    if ((_785_fa_gi.y > 0.5f) && (_11739 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _11754 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _11754;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_785_fa_gi_px.x > 0.5f)\n    {\n        float4 _11795 = float4(fa_world_pos, 1.0f);\n        float2 _11814 = float2(dot(_785_fa_ct_vpx, _11795), dot(_785_fa_ct_vpy, _11795)) / max(dot(_785_fa_ct_vpw, _11795), 9.9999997473787516355514526367188e-05f).xx;\n        float _11823;\n        if (_785_fa_ct_a.y > 0.5f)\n        {\n            _11823 = (_11814.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _11823 = 0.5f - (_11814.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_11814.x * 0.5f) + 0.5f, _11823) * _785_fa_ct_a.zw), int2(0, 0), int2(_785_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_785_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _785_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_785_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6449 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6457 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6460 = int(_6449);\n    int _6463 = int(_6457);\n    float _6473 = _6457 - float(_6463);\n    int _6528 = (_6460 * 9) + _6463;\n    int _6548 = ((_6460 + 1) * 9) + _6463;\n    return lerp(lerp(_6524[_6528], _6524[_6528 + 1], _6473), lerp(_6524[_6548], _6524[_6548 + 1], _6473), _6449 - float(_6460));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13460 = false;\n    float _13461 = 1.0f;\n    float _13462 = 1.0f;\n    float _13463 = 1.0f;\n    float _13464 = 0.0f;\n    float _13465 = 0.0f;\n    float _13466 = 0.0f;\n    float _13467 = 0.0f;\n    float _13469 = 1.0f;\n    bool _13470 = false;\n    float3 _13471 = 0.0f.xxx;\n    float _13472 = 1.0f;\n    float _13473 = 1.0f;\n    float _13474 = 1.0f;\n    float _13475 = 0.0f;\n    float _13476 = 0.0f;\n    float3 _13477 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13478 = float3(0.0f, 0.0f, 1.0f);\n    float _13479 = 1.0f;\n    float _13480 = 1.0f;\n    bool _13481 = false;\n    float _13482 = 0.0f;\n    float3 _13483 = float3(1.0f, 0.0f, 0.0f);\n    float _13484 = 0.0f;\n    float _13485 = 0.0f;\n    float3 _13486 = 1.0f.xxx;\n    float _13487 = 0.0f;\n    float _6607 = clamp(s.specular, 0.0f, 1.0f);\n    float _6611 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6616 = (_6607 != 1.0f) || (_6611 != 1.5f);\n    bool _6624;\n    if (!_6616)\n    {\n        _6624 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6624 = _6616;\n    }\n    if (_6624)\n    {\n        float _6632 = (_6611 - 1.0f) / (_6611 + 1.0f);\n        f0 = lerp(min((_6632 * _6632).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6607, s.albedo, metallic.xxx);\n        _13461 = lerp(_6607, 1.0f, metallic);\n        _13460 = true;\n    }\n    float _6659 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6659 > 0.0f)\n    {\n        float _6667 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13464 = _6659;\n        _13465 = _6667;\n        float _6674 = _6667 * _6667;\n        _13466 = _6674;\n        _13467 = _6674 * _6674;\n        float _6686 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13469 = _6686;\n        _13462 = 1.0f - (_6659 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6686, 0.0f, 1.0f), 5.0f))));\n        _13460 = true;\n    }\n    float3 _6705 = max(s.sheen_color, 0.0f.xxx);\n    float _6714 = max(_6705.x, max(_6705.y, _6705.z));\n    if (_6714 > 0.0f)\n    {\n        float _6722 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13470 = true;\n        _13471 = _6705;\n        _13472 = _6722;\n        _13473 = _6722 * _6722;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6722;\n        float _6739 = fa_sheen_albedo(param, param_1);\n        _13475 = _6739;\n        _13474 = 1.0f - min(_6714 * _6739, 1.0f);\n        _13460 = true;\n    }\n    _13463 = _13462 * _13474;\n    float _6758 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6758 != 0.0f)\n    {\n        float3 _6773 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6773;\n        if (dot(_6773, _6773) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6785 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6785.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6785.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6785.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6789 = t;\n        float3 _6790 = normalize(_6789);\n        t = _6790;\n        float3 _6815 = normalize((_6790 * cos(s.anisotropy_rotation)) + ((cross(n, _6790) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13477 = _6815;\n        _13478 = cross(n, _6815);\n        float _6825 = roughness * roughness;\n        float _6831 = lerp(_6825, 1.0f, _6758 * _6758);\n        bool _6833 = _6758 > 0.0f;\n        _13479 = _6833 ? _6831 : _6825;\n        _13480 = _6833 ? _6825 : _6831;\n        _13476 = _6758;\n        _13460 = true;\n    }\n    float _6850 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6850 > 0.0f)\n    {\n        float3 _6865 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6865;\n        if (dot(_6865, _6865) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6876 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6876.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6876.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6876.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6880 = t_1;\n        float3 _6881 = normalize(_6880);\n        t_1 = _6881;\n        float3 _6890 = cross(n, _6881) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13483 = normalize((t_1 * s.hair_flow.x) + (_6890 * s.hair_flow.y));\n        }\n        else\n        {\n            _13483 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6890 * sin(s.anisotropy_rotation)));\n        }\n        _13481 = true;\n        _13482 = _6850;\n        _13484 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13485 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13486 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13487 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6850;\n        _13460 = true;\n    }\n    FaLayers _13516 = { _13460, _13461, _13462, _13463, _13464, _13465, _13466, _13467, i.world_normal, _13469, _13470, _13471, _13472, _13473, _13474, _13475, _13476, _13477, _13478, _13479, _13480, _13481, _13482, _13483, _13484, _13485, _13486, _13487 };\n    return _13516;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6413 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6416 = _6413.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6416 * _6416, exp2((-9.27999973297119140625f) * ndv)) * _6416) + _6413.y)) + _6413.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5848 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5855 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5862 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5868 = dot(bx.xyz, d);\n    float _5872 = dot(by.xyz, d);\n    float _5876 = dot(bz.xyz, d);\n    float _5882;\n    if (_5868 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5882 = (1.0f - _5848) / _5868;\n    }\n    else\n    {\n        float _5896;\n        if (_5868 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5896 = ((-1.0f) - _5848) / _5868;\n        }\n        else\n        {\n            _5896 = 1000000015047466219876688855040.0f;\n        }\n        _5882 = _5896;\n    }\n    float tx = _5882;\n    float _5913;\n    if (_5872 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5913 = (1.0f - _5855) / _5872;\n    }\n    else\n    {\n        float _5926;\n        if (_5872 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5926 = ((-1.0f) - _5855) / _5872;\n        }\n        else\n        {\n            _5926 = 1000000015047466219876688855040.0f;\n        }\n        _5913 = _5926;\n    }\n    float ty = _5913;\n    float _5942;\n    if (_5876 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5942 = (1.0f - _5862) / _5876;\n    }\n    else\n    {\n        float _5955;\n        if (_5876 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5955 = ((-1.0f) - _5862) / _5876;\n        }\n        else\n        {\n            _5955 = 1000000015047466219876688855040.0f;\n        }\n        _5942 = _5955;\n    }\n    float _5967 = tx;\n    float _5970 = (_5967 > 0.0f) ? _5967 : 1000000015047466219876688855040.0f;\n    tx = _5970;\n    float _5971 = ty;\n    float _5974 = (_5971 > 0.0f) ? _5971 : 1000000015047466219876688855040.0f;\n    ty = _5974;\n    float _5984 = min(_5970, min(_5974, (_5942 > 0.0f) ? _5942 : 1000000015047466219876688855040.0f));\n    if (_5984 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6000 = (fa_world_pos + (d * _5984)) - posw.xyz;\n    float3 _6005;\n    if (dot(_6000, _6000) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6005 = normalize(_6000);\n    }\n    else\n    {\n        _6005 = d;\n    }\n    return _6005;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5681;\n    if (lv == 0)\n    {\n        _5681 = 0.0f;\n    }\n    else\n    {\n        _5681 = res + 2.0f;\n    }\n    float _5691;\n    if (lv == 0)\n    {\n        _5691 = 0.0f;\n    }\n    else\n    {\n        _5691 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5681, _5691)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5737;\n    if (res > 64.5f)\n    {\n        _5737 = 5.0f;\n    }\n    else\n    {\n        _5737 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5752 = clamp(rough, 0.0f, 1.0f) * (_5737 - 1.0f);\n    int _5759 = int(min(floor(_5752), _5737 - 2.0f));\n    float _5764 = _5752 - float(_5759);\n    float3 param = d;\n    float2 _5768 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5759;\n    float2 param_4 = _5768;\n    float3 _5778 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5764 < 0.00200000009499490261077880859375f)\n    {\n        return _5778;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5759 + 1;\n    float2 param_8 = _5768;\n    return lerp(_5778, fa_probe_level(param_5, param_6, param_7, param_8), _5764.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6031 = (1.0f - _785_fa_rpa_tile.w) - _785_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6035 = _6031 > 0.0005000000237487256526947021484375f;\n    bool _6041;\n    if (_6035)\n    {\n        _6041 = _785_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6041 = _6035;\n    }\n    if (_6041)\n    {\n        float _6047 = rough * rough;\n        float _6076 = 0.60000002384185791015625f * _6047;\n        outc = lerp(lerp(_785_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_785_fa_env_horizon.xyz, _785_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6047)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6076, 0.0500000007450580596923828125f + _6076, d.y).xxx), ((_785_fa_env_sky.xyz + _785_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6047 * 0.60000002384185791015625f).xxx) * _6031;\n    }\n    float4 _6140;\n    float4 _6161;\n    float4 _6175;\n    float4 _6189;\n    float4 _6203;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _785_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6031;\n        bool _6130;\n        if (_6035)\n        {\n            _6130 = _785_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6130 = _6035;\n        }\n        bool run = _6130;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6140 = _785_fa_rpa_tile;\n            }\n            else\n            {\n                _6140 = _785_fa_rpb_tile;\n            }\n            origin = _6140.xy;\n            res = _6140.z;\n            wgt = _6140.w;\n            run = _6140.w > 0.0f;\n            if (t == 1)\n            {\n                _6161 = _785_fa_rpa_pos;\n            }\n            else\n            {\n                _6161 = _785_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6175 = _785_fa_rpa_bx;\n            }\n            else\n            {\n                _6175 = _785_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6189 = _785_fa_rpa_by;\n            }\n            else\n            {\n                _6189 = _785_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6203 = _785_fa_rpa_bz;\n            }\n            else\n            {\n                _6203 = _785_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6161;\n                float4 param_2 = _6175;\n                float4 param_3 = _6189;\n                float4 param_4 = _6203;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6969 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6969, _6969) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6969), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6997;\n            if (L.aniso >= 0.0f)\n            {\n                _6997 = L.b;\n            }\n            else\n            {\n                _6997 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6997, v), _6997), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7028 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7028.x) + (L.f90.xxx * _7028.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7098 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7098.x) + _7098.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7149 = clamp(s.metallic, 0.0f, 1.0f);\n    float _7153 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _7164 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7164;\n    float3 param_3 = i.view_dir;\n    float param_4 = _7149;\n    float param_5 = _7153;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _7149.xxx);\n    FaLayers _7181 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7181;\n    float3 param_8 = _7164;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _7153;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_785_fa_cl_info.x) + int(_785_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_785_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7475;\n    if (fa_lm.z > 0.5f)\n    {\n        _7475 = 0.0f;\n    }\n    else\n    {\n        _7475 = (1.0f - clamp(_785_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7491 = _785_fa_gi_px.y > 0.5f;\n    if ((_7475 >= 1.0f) && (!_7491))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7506 = fa_light_texel(param_1);\n    bool _7521;\n    if (_7491)\n    {\n        _7521 = (int(_7506.y + 0.5f) & (int(_785_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7521 = _7491;\n    }\n    if (_7521)\n    {\n        return 0.0f;\n    }\n    bool _7526 = _7475 < 1.0f;\n    bool _7532;\n    if (_7526)\n    {\n        _7532 = _7506.w > 0.5f;\n    }\n    else\n    {\n        _7532 = _7526;\n    }\n    return _7532 ? _7475 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _833_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _833_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _952 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _965 = (c - (ru * hx)) - p;\n        float3 _971 = ru * (2.0f * hx);\n        float _977 = max(dot(_971, _971), 9.9999999392252902907785028219223e-09f);\n        float _981 = dot(_965, _971);\n        float t = clamp((-_981) / _977, 0.0f, 1.0f);\n        if (_952)\n        {\n            float _996 = dot(r, _971);\n            float _1002 = _977 - (_996 * _996);\n            if (abs(_1002) > (9.9999997473787516355514526367188e-06f * _977))\n            {\n                t = clamp(((dot(r, _965) * _996) - _981) / _1002, 0.0f, 1.0f);\n            }\n        }\n        return (p + _965) + (_971 * t);\n    }\n    float3 q = p;\n    float _1034 = dot(r, axis);\n    bool _1042;\n    if (_952)\n    {\n        _1042 = abs(_1034) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1042 = _952;\n    }\n    if (_1042)\n    {\n        float _1052 = dot(c - p, axis) / _1034;\n        if (_1052 > 0.0f)\n        {\n            q = p + (r * _1052);\n        }\n    }\n    float3 _1065 = q - c;\n    float2 xy = float2(dot(_1065, ru), dot(_1065, uu));\n    if (shape > 0.5f)\n    {\n        float _1080 = length(xy);\n        if (_1080 > hx)\n        {\n            xy *= (hx / _1080);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _658 = abs(d);\n    float _660 = _658.x;\n    float _662 = _658.y;\n    bool _663 = _660 >= _662;\n    bool _671;\n    if (_663)\n    {\n        _671 = _660 >= _658.z;\n    }\n    else\n    {\n        _671 = _663;\n    }\n    int _672;\n    if (_671)\n    {\n        _672 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _685;\n        if (_662 >= _658.z)\n        {\n            _685 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _685 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _672 = _685;\n    }\n    return _672;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _871 = dot(d, right);\n    float _875 = dot(d, up);\n    float _886;\n    if (((_871 * _871) + (_875 * _875)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _886 = atan2(_875, _871) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _886 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_886 - floor(_886)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1118 = fa_light_base(param);\n    bool _1122 = _785_fa_ambient.w > 4.5f;\n    int param_1 = _1118;\n    float4 _1126 = fa_light_texel(param_1);\n    int param_2 = _1118 + 1;\n    float4 _1131 = fa_light_texel(param_2);\n    float _1134 = _1131.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1144 = _1122 && (_1134 > 2.5f);\n    fa_light_is_area = _1144;\n    bool _1146 = _1134 < 0.5f;\n    float3 l;\n    if (_1146)\n    {\n        l = normalize(_1126.xyz);\n        if (_1122)\n        {\n            int param_3 = _1118 + 6;\n            float4 _1160 = fa_light_texel(param_3);\n            if (_1160.z > 0.5f)\n            {\n                int param_4 = _1118 + 4;\n                float4 _1170 = fa_light_texel(param_4);\n                int param_5 = _1118 + 5;\n                float4 _1175 = fa_light_texel(param_5);\n                float2 param_6 = _1160.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1170.xyz) * _1170.w, (-dot(world_pos, _1175.xyz)) * _1175.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1205 = _1126.xyz;\n        float3 _1207 = _1205 - world_pos;\n        float3 to_light = _1207;\n        float _1210 = length(_1207);\n        float reach = _1210;\n        bool front = true;\n        if (_1144)\n        {\n            int param_8 = _1118 + 7;\n            reach = max(_1210 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1118 + 4;\n            float4 _1234 = fa_light_texel(param_9);\n            int param_10 = _1118 + 5;\n            float4 _1239 = fa_light_texel(param_10);\n            int param_11 = _1118 + 6;\n            float4 _1244 = fa_light_texel(param_11);\n            float _1245 = _1244.w;\n            int param_12 = _1118 + 2;\n            float3 _1252 = normalize(fa_light_texel(param_12).xyz);\n            bool _1254 = _1245 > 1.5f;\n            bool _1262;\n            if (!_1254)\n            {\n                _1262 = dot(_1252, to_light) < 0.0f;\n            }\n            else\n            {\n                _1262 = _1254;\n            }\n            front = _1262;\n            float3 r = 0.0f.xxx;\n            bool _1268 = _785_fa_stereo_px.x > 0.0f;\n            bool _1279;\n            if (_1268)\n            {\n                _1279 = gl_FragCoord.x >= _785_fa_stereo_px.x;\n            }\n            else\n            {\n                _1279 = _1268;\n            }\n            float4 _1280;\n            if (_1279)\n            {\n                _1280 = _785_fa_camera_pos_r;\n            }\n            else\n            {\n                _1280 = _785_fa_camera_pos;\n            }\n            float3 _1293 = _1280.xyz - world_pos;\n            bool _1297 = dot(n, n) > 0.5f;\n            bool _1305;\n            if (_1297)\n            {\n                _1305 = dot(_1293, _1293) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1305 = _1297;\n            }\n            if (_1305)\n            {\n                r = reflect(-normalize(_1293), normalize(n));\n            }\n            float3 param_13 = _1205;\n            float3 param_14 = _1252;\n            float3 param_15 = _1234.xyz;\n            float3 param_16 = _1239.xyz;\n            float param_17 = _1234.w;\n            float param_18 = _1239.w;\n            float param_19 = _1245;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1341 = length(to_light);\n        dist = _1341;\n        l = to_light / max(_1341, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1355 = reach / max(_1126.w, 0.001000000047497451305389404296875f);\n        float _1361 = clamp(1.0f - (_1355 * _1355), 0.0f, 1.0f);\n        float _1363;\n        if (front)\n        {\n            _1363 = _1361 * _1361;\n        }\n        else\n        {\n            _1363 = 0.0f;\n        }\n        atten = _1363;\n        bool _1374 = _1134 < 2.5f;\n        if ((_1134 > 1.5f) && _1374)\n        {\n            int param_22 = _1118 + 2;\n            float4 _1382 = fa_light_texel(param_22);\n            float _1392 = _1382.w;\n            int param_23 = _1118 + 3;\n            float4 _1397 = fa_light_texel(param_23);\n            float _1398 = _1397.x;\n            float cos_inner = _1398;\n            if (_1398 > 1.5f)\n            {\n                cos_inner = lerp(_1392, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1392, cos_inner, dot(-l, normalize(_1382.xyz)));\n        }\n        if (_1122 && (_1134 < 1.5f))\n        {\n            int param_24 = _1118 + 6;\n            float4 _1422 = fa_light_texel(param_24);\n            if (_1422.z > 0.5f)\n            {\n                float3 _1430 = -to_light;\n                int param_25 = _1118 + 4;\n                int param_26 = _1118 + 5;\n                float3 _1444 = fa_light_texel(param_25).xyz;\n                float3 _1448 = fa_light_texel(param_26).xyz;\n                float3 _1457 = float3(dot(_1430, _1444), dot(_1430, _1448), dot(_1430, cross(_1444, _1448)));\n                float3 param_27 = _1457;\n                int _1461 = fa_cube_face(param_27);\n                int param_28 = _1461;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1488 = float2(dot(_1457, cross(param_29, param_30)), dot(_1457, param_30)) / max(dot(_1457, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1492 = _1461 / 3;\n                float2 param_31 = _1422.xy + (float2(float(_1461 - (_1492 * 3)), float(_1492)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1488.x), 0.5f - (0.5f * _1488.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1118 + 7;\n            float4 _1522 = fa_light_texel(param_33);\n            if (_1522.z > 0.5f)\n            {\n                int param_34 = _1118 + 2;\n                int param_35 = _1118 + 4;\n                int param_36 = _1118 + 5;\n                float2 param_37 = _1522.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1122 && _1374)\n            {\n                int param_42 = _1118 + 6;\n                float4 _1569 = fa_light_texel(param_42);\n                int param_43 = _1118 + 7;\n                float4 _1574 = fa_light_texel(param_43);\n                bool _1577 = _1569.z > 0.5f;\n                bool _1584;\n                if (!_1577)\n                {\n                    _1584 = _1574.z > 0.5f;\n                }\n                else\n                {\n                    _1584 = _1577;\n                }\n                if (_1584)\n                {\n                    int param_44 = _1118 + 2;\n                    float4 _1591 = fa_light_texel(param_44);\n                    float3 _1595 = normalize(_1591.xyz);\n                    int param_45 = _1118 + 4;\n                    float4 _1600 = fa_light_texel(param_45);\n                    int param_46 = _1118 + 5;\n                    float4 _1605 = fa_light_texel(param_46);\n                    if (_1577)\n                    {\n                        float3 _1613 = -to_light;\n                        float _1620 = _1591.w;\n                        float _1636 = 0.5f / max(dot(_1613, _1595) * (sqrt(max(1.0f - (_1620 * _1620), 0.0f)) / max(_1620, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1569.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1613, _1600.xyz) * _1636), 0.5f - (dot(_1613, _1605.xyz) * _1636));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1574.z > 0.5f)\n                    {\n                        float2 param_49 = _1574.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1595;\n                        float3 param_52 = _1600.xyz;\n                        float3 param_53 = _1605.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13448 = _1131.xyz * atten;\n    if (_1122)\n    {\n        _13448 *= fa_light_tint;\n    }\n    int _1704;\n    if (_1146)\n    {\n        _1704 = 0;\n    }\n    else\n    {\n        _1704 = ((_1134 > 1.5f) && (_1134 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13459 = { l, _13448, atten, 1.0f, dist, _1704 };\n    return _13459;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2448;\n    if (i == 0)\n    {\n        _2448 = _2460_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2466;\n        if (i == 1)\n        {\n            _2466 = _2460_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2474;\n            if (i == 2)\n            {\n                _2474 = _2460_fa_shadow_split.z;\n            }\n            else\n            {\n                _2474 = _2460_fa_shadow_split.w;\n            }\n            _2466 = _2474;\n        }\n        _2448 = _2466;\n    }\n    return _2448;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2460_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2917 = fa_vsm_texel(param);\n    int _2920 = entry & 3;\n    float _2923;\n    if (_2920 == 0)\n    {\n        _2923 = _2917.x;\n    }\n    else\n    {\n        float _2931;\n        if (_2920 == 1)\n        {\n            _2931 = _2917.y;\n        }\n        else\n        {\n            float _2939;\n            if (_2920 == 2)\n            {\n                _2939 = _2917.z;\n            }\n            else\n            {\n                _2939 = _2917.w;\n            }\n            _2931 = _2939;\n        }\n        _2923 = _2931;\n    }\n    return _2923;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2966 = 0.125f * exp2(float(level));\n    float _2972 = exp2(float(got - level));\n    float _2995 = _2966 * _2972;\n    return float4(_2460_fa_vsm_win[got].xy + (floor((page + floor(((_2460_fa_vsm_win[level].xy - _2460_fa_vsm_win[got].xy) / _2966.xx) + 0.5f.xx)) / _2972.xx) * _2995), _2995, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3014 = 0.125f * exp2(float(level));\n    float2 _3023 = floor((at - _2460_fa_vsm_win[level].xy) / _3014.xx);\n    float _3025 = _3023.x;\n    bool _3026 = _3025 < 0.0f;\n    bool _3033;\n    if (!_3026)\n    {\n        _3033 = _3023.y < 0.0f;\n    }\n    else\n    {\n        _3033 = _3026;\n    }\n    bool _3040;\n    if (!_3033)\n    {\n        _3040 = _3025 >= 64.0f;\n    }\n    else\n    {\n        _3040 = _3033;\n    }\n    bool _3047;\n    if (!_3040)\n    {\n        _3047 = _3023.y >= 64.0f;\n    }\n    else\n    {\n        _3047 = _3040;\n    }\n    if (_3047)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3063 = (int2(_2460_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3023)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3063.y * 64) + _3063.x;\n    float _3075 = fa_vsm_entry(param, param_1);\n    if (_3075 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3087 = (int(_3075 + 0.5f) >> 14) & 15;\n    if (_3087 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3087;\n        float2 param_4 = _3023;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3075);\n    }\n    return float4(_2460_fa_vsm_win[level].xy + (_3023 * _3014), _3014, _3075);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3124 = int(found.w + 0.5f);\n    int _3132 = (_3124 & 16383) - 1;\n    int _3138 = int(_2460_fa_vsm_az.w + 0.5f);\n    float _3142 = found.z * 0.0078125f;\n    float _3147;\n    if (_2460_fa_shadow_bias.y > 0.0f)\n    {\n        _3147 = _2460_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3147 = found.z * 0.01171875f;\n    }\n    float _3160 = _3147 * b.z;\n    int _3186 = _3132 / _3138;\n    float2 _3197 = float2(float(_3132 - (_3186 * _3138)), float(_3186)) * 136.0f;\n    uv = ((_3197 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3160)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2460_fa_vsm_atlas.xy;\n    rect = float4((_3197 + 0.5f.xx) / _2460_fa_vsm_atlas.xy, (_3197 + 135.5f.xx) / _2460_fa_vsm_atlas.xy);\n    float _3231 = max(_2460_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3236;\n    if (_2460_fa_shadow_bias.x > 0.0f)\n    {\n        _3236 = _2460_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3236 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3160)) - _2460_fa_vsm_ax.w) * _2460_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3236 * (1.0f + (0.5f * b.w))) / _3231), _3142, _3231, ((_3142 * min(b.w, 3.0f)) * 0.5f) / _3231);\n    fa_vsm_fresh = float(_3124 >> 18);\n    return (_3124 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2764 = max(_2460_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2769 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2775 = sqrt(1.0f - (_2769 * _2769));\n    float _2783 = min(_2775 / max(_2769, 0.20000000298023223876953125f), 4.0f);\n    float _2788;\n    if (_2460_fa_shadow_bias.y > 0.0f)\n    {\n        _2788 = _2460_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2788 = 1.5f * _2460_fa_shadow_info[ci].x;\n    }\n    float4 _2813 = mul(float4(world + (n * (_2788 * _2775)), 1.0f), _2460_fa_shadow_mat[ci]);\n    rect = _2460_fa_shadow_rect[ci];\n    uv = _2813.xy;\n    z = 0.0f.xxxx;\n    float _2821 = _2813.x;\n    bool _2824 = _2821 < rect.x;\n    bool _2833;\n    if (!_2824)\n    {\n        _2833 = _2821 > rect.z;\n    }\n    else\n    {\n        _2833 = _2824;\n    }\n    bool _2842;\n    if (!_2833)\n    {\n        _2842 = _2813.y < rect.y;\n    }\n    else\n    {\n        _2842 = _2833;\n    }\n    bool _2851;\n    if (!_2842)\n    {\n        _2851 = _2813.y > rect.w;\n    }\n    else\n    {\n        _2851 = _2842;\n    }\n    bool _2858;\n    if (!_2851)\n    {\n        _2858 = _2813.z > 1.0f;\n    }\n    else\n    {\n        _2858 = _2851;\n    }\n    if (_2858)\n    {\n        return false;\n    }\n    float _2867;\n    if (_2460_fa_shadow_bias.x > 0.0f)\n    {\n        _2867 = _2460_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2867 = 1.5f * _2460_fa_shadow_info[ci].x;\n    }\n    z = float4(_2813.z - ((_2867 * (1.0f + (0.5f * _2783))) / _2764), _2460_fa_shadow_info[ci].x, _2764, ((_2460_fa_shadow_info[ci].x * min(_2783, 3.0f)) * 0.5f) / _2764);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2507 = fa_shadow_depth(param, param_1);\n    float _2511;\n    if (conv.x < 0.5f)\n    {\n        _2511 = _2507;\n    }\n    else\n    {\n        _2511 = (conv.y * conv.z) / (conv.z - (_2507 * (conv.z - conv.y)));\n    }\n    return _2511;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2409;\n    if (gl_FragCoord.x >= _785_fa_stereo_px.x)\n    {\n        _2409 = _785_fa_stereo_px.x;\n    }\n    else\n    {\n        _2409 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2409, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2557 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2563 = float2(cos(_2557), sin(_2557));\n    float2 dir = _2563;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2572;\n        if (k < 0.0f)\n        {\n            _2572 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2572 = k;\n        }\n        float _2595 = clamp((_2572 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2613 = sqrt((float(i) + 0.5f) * 0.0625f) * _2595;\n            float2 param_3 = uv + (dir * (_2460_fa_shadow_bias.zw * _2613));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2627 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2627 < (zr - (_2613 * plane)))\n            {\n                sum += _2627;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2655 = sum / cnt;\n        float _2665;\n        if (k < 0.0f)\n        {\n            _2665 = (-k) / max(_2655, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2665 = k;\n        }\n        fa_shadow_want = ((max(zr - _2655, 0.0f) * unit) * _2665) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2563;\n    }\n    float lit = 0.0f;\n    int _2699 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2699; i_1++)\n    {\n        float _2718 = sqrt((float(i_1) + 0.5f) / float(_2699)) * radius;\n        float2 param_7 = uv + (dir * (_2460_fa_shadow_bias.zw * _2718));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2718 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2699);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_785_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4220 = int(_2460_fa_shadow_cfg.x + 0.5f);\n    if (_4220 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4229 = _2460_fa_shadow_lcfg.y > 0.5f;\n    float _4239 = dot(world - _2460_fa_shadow_eye.xyz, _2460_fa_shadow_fwd.xyz);\n    float _4242;\n    if (_4229)\n    {\n        _4242 = _2460_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4220 - 1;\n        _4242 = fa_shadow_split_at(param);\n    }\n    if (_4239 > _4242)\n    {\n        return 1.0f;\n    }\n    int _4264 = int(_2460_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4229)\n    {\n        int _4281 = int(_2460_fa_vsm_sel.w + 0.5f);\n        float _4296 = log2(max(((_2460_fa_vsm_sel.x * _4239) + _2460_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2460_fa_vsm_sel.z;\n        int _4301 = clamp(int(floor(_4296)), 0, _4281);\n        own = _4301;\n        if (((_2460_fa_shadow_cfg.y > 0.0f) && (_4296 > 0.0f)) && (_4301 < _4281))\n        {\n            t = clamp((frac(_4296) - (1.0f - _2460_fa_shadow_cfg.y)) / _2460_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4326 = (_4264 == 2) && (own < _4281);\n        wide = _4326;\n        int _4328;\n        if (_4326)\n        {\n            _4328 = min((own + 2), _4281);\n        }\n        else\n        {\n            _4328 = own;\n        }\n        m = _4328;\n        end = _4281 + 1;\n        tries = _4281 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4344 = _4220 > 1;\n        bool _4351;\n        if (_4344)\n        {\n            _4351 = _4239 > _2460_fa_shadow_split.x;\n        }\n        else\n        {\n            _4351 = _4344;\n        }\n        if (_4351)\n        {\n            m = 1;\n        }\n        bool _4355 = _4220 > 2;\n        bool _4362;\n        if (_4355)\n        {\n            _4362 = _4239 > _2460_fa_shadow_split.y;\n        }\n        else\n        {\n            _4362 = _4355;\n        }\n        if (_4362)\n        {\n            m = 2;\n        }\n        bool _4366 = _4220 > 3;\n        bool _4373;\n        if (_4366)\n        {\n            _4373 = _4239 > _2460_fa_shadow_split.z;\n        }\n        else\n        {\n            _4373 = _4366;\n        }\n        if (_4373)\n        {\n            m = 3;\n        }\n        int _4377 = min(_4220, 4);\n        end = _4377;\n        tries = _4377;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4229)\n    {\n        pa = float4(dot(world, _2460_fa_vsm_ax.xyz), dot(world, _2460_fa_vsm_ay.xyz), dot(n, _2460_fa_vsm_ax.xyz), dot(n, _2460_fa_vsm_ay.xyz));\n        float _4413 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4419 = sqrt(1.0f - (_4413 * _4413));\n        pb = float4(dot(world, _2460_fa_vsm_az.xyz), dot(n, _2460_fa_vsm_az.xyz), _4419, min(_4419 / max(_4413, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4512;\n    int _4583;\n    float _4611;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4229)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4466 = fa_vsm_page_at(param_1, param_2);\n            float _4468 = _4466.w;\n            bool _4469 = _4468 >= 0.0f;\n            has = _4469;\n            none = (_4468 > (-1.5f)) && (!_4469);\n            if (_4469)\n            {\n                float4 param_3 = _4466;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4489 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4489;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4505 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4505;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4512 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4512 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4264;\n            float param_25 = _2460_fa_shadow_cfg.w;\n            float param_26 = _4512;\n            float _4554 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4554;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4583 = end;\n            }\n            else\n            {\n                _4583 = m + 1;\n            }\n            m = _4583;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4229)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2460_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4611 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4611 = _2460_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4630 = _2460_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4611, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4239 - (fa_shadow_split_at(param_29) - _4630)) / _4630, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4229)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4229)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4679 = max(_2460_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2460_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4239 - (_2460_fa_shadow_split.x - _4679)) / _4679, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4700;\n        if ((found + 1) < _4220)\n        {\n            _4700 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4700 = 1.0f;\n        }\n        s = lerp(s, _4700, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4890 = _785_fa_ct_b.y > 0.5f;\n    bool _4896;\n    if (_4890)\n    {\n        _4896 = _785_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4896 = _4890;\n    }\n    if (_4896)\n    {\n        float _4910 = dot(_785_fa_ct_fwd.xyz, fa_world_pos) + _785_fa_ct_fwd.w;\n        float4 _4918 = float4(fa_world_pos, 1.0f);\n        float _4924 = dot(_785_fa_ct_vpw, _4918);\n        if (_4924 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4943 = float2(dot(_785_fa_ct_vpx, _4918), dot(_785_fa_ct_vpy, _4918)) / _4924.xx;\n            float _4948 = (_4943.x * 0.5f) + 0.5f;\n            float _4952;\n            if (_785_fa_ct_a.y > 0.5f)\n            {\n                _4952 = (_4943.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4952 = 0.5f - (_4943.y * 0.5f);\n            }\n            bool _4968 = _4948 >= 0.0f;\n            bool _4974;\n            if (_4968)\n            {\n                _4974 = _4948 < 1.0f;\n            }\n            else\n            {\n                _4974 = _4968;\n            }\n            bool _4980;\n            if (_4974)\n            {\n                _4980 = _4952 >= 0.0f;\n            }\n            else\n            {\n                _4980 = _4974;\n            }\n            bool _4986;\n            if (_4980)\n            {\n                _4986 = _4952 < 1.0f;\n            }\n            else\n            {\n                _4986 = _4980;\n            }\n            if (_4986)\n            {\n                int2 _5002 = clamp(int2(float2(_4948, _4952) * _785_fa_ct_a.zw), int2(0, 0), int2(_785_fa_ct_a.zw) - int2(1, 1));\n                float4 _5010 = fa_screen_tex.Load(int3(_5002, 0));\n                bool _5013 = _5010.w > 0.5f;\n                bool _5029;\n                if (_5013)\n                {\n                    _5029 = abs(_4910 - _5010.x) <= (((0.00200000009499490261077880859375f * _4910) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5029 = _5013;\n                }\n                if (_5029)\n                {\n                    rt_hit = true;\n                    rt_vis = _5010.y;\n                    if (_785_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5049 = fa_screen_tex.Load(int3(_5002 + int2(int(_785_fa_ct_a.z), 0), 0));\n                        float _5050 = _5049.x;\n                        if (_5050 < 16777214.0f)\n                        {\n                            float param = _5050;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5063 = _785_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5063)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5076 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5076;\n    }\n    if (rt_hit)\n    {\n        float _5081;\n        if (_5063)\n        {\n            _5081 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5081 = rt_vis;\n        }\n        return _5081;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5099 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5106 = fa_screen_tex.Load(int3(_5099, 0));\n    bool _5109 = _5106.w > 0.5f;\n    bool _5119;\n    if (_5109)\n    {\n        _5119 = abs(d - _5106.x) <= tol;\n    }\n    else\n    {\n        _5119 = _5109;\n    }\n    if (_5119)\n    {\n        best = min(best, mod(floor(_5106.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5099;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3295 = int(face.y + 0.5f);\n    int _3306 = 32 >> _3295;\n    int _3309 = 32 >> ((want < _3295) ? _3295 : want);\n    int n = _3309;\n    float2 _3321 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3333 = int2(clamp(floor(_3321 * float(_3309)), 0.0f.xx, float(_3309 - 1).xx));\n    int2 page = _3333;\n    int _3351 = (((((_3306 * _3306) - (_3309 * _3309)) * 4) / 3) + (_3333.y * _3309)) + _3333.x;\n    int param = int(face.x + 0.5f) + (_3351 >> 2);\n    float4 _3361 = fa_light_texel(param);\n    int _3364 = _3351 & 3;\n    float _3368;\n    if (_3364 == 0)\n    {\n        _3368 = _3361.x;\n    }\n    else\n    {\n        float _3376;\n        if (_3364 == 1)\n        {\n            _3376 = _3361.y;\n        }\n        else\n        {\n            float _3384;\n            if (_3364 == 2)\n            {\n                _3384 = _3361.z;\n            }\n            else\n            {\n                _3384 = _3361.w;\n            }\n            _3376 = _3384;\n        }\n        _3368 = _3376;\n    }\n    if (_3368 < 0.5f)\n    {\n        return -1;\n    }\n    int _3403 = int(_3368 + 0.5f);\n    int _3407 = (_3403 >> 14) & 15;\n    int _3409 = 32 >> _3407;\n    n = _3409;\n    float _3412 = float(_3409);\n    page = int2(clamp(floor(_3321 * _3412), 0.0f.xx, float(_3409 - 1).xx));\n    int _3424 = (_3403 & 16383) - 1;\n    int _3429 = int(_2460_fa_vsm_az.w + 0.5f);\n    float _3440 = ((2.0f * face.z) * q.z) / (_3412 * 128.0f);\n    float _3445;\n    if (biases.y > 0.0f)\n    {\n        _3445 = biases.y;\n    }\n    else\n    {\n        _3445 = 1.5f * _3440;\n    }\n    float3 _3459 = q + (dq * _3445);\n    float _3467 = _3459.z;\n    int _3487 = _3424 / _3429;\n    float2 _3497 = float2(float(_3424 - (_3487 * _3429)), float(_3487)) * 136.0f;\n    uv = ((_3497 + 4.0f.xx) + clamp(((((_3459.xy / ((2.0f * face.z) * max(_3467, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2460_fa_vsm_atlas.xy;\n    rect = float4((_3497 + 0.5f.xx) / _2460_fa_vsm_atlas.xy, (_3497 + 135.5f.xx) / _2460_fa_vsm_atlas.xy);\n    float _3527;\n    if (biases.x > 0.0f)\n    {\n        _3527 = biases.x;\n    }\n    else\n    {\n        _3527 = 1.5f * _3440;\n    }\n    z = float4(_3467 - (_3527 * (1.0f + (0.5f * biases.z))), _3440, (_3440 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3403 >> 18);\n    return _3407;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3561 = _785_fa_pbr.z < 0.5f;\n    bool _3568;\n    if (!_3561)\n    {\n        _3568 = _2460_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3568 = _3561;\n    }\n    if (_3568)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2460_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3581 = fa_light_texel(param);\n    float _3582 = _3581.x;\n    if (_3582 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3591 = int(_3582 + 0.5f);\n    int param_1 = _3591;\n    float4 _3595 = fa_light_texel(param_1);\n    int param_2 = _3591 + 1;\n    float4 _3600 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3603 = _3595.y;\n    if (_3603 > 0.0f)\n    {\n        float _3620 = 1.0f - smoothstep(0.75f * _3603, _3603, length(world - _2460_fa_shadow_eye.xyz));\n        fade = _3620;\n        if (_3620 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3628 = _3595.x;\n    bool _3629 = _3628 > 2.5f;\n    int face = 0;\n    bool _3633 = _3628 > 3.5f;\n    bool _3645;\n    if (!_3633)\n    {\n        bool _3638 = !_3629;\n        bool _3644;\n        if (_3638)\n        {\n            _3644 = _3628 > 1.5f;\n        }\n        else\n        {\n            _3644 = _3638;\n        }\n        _3645 = _3644;\n    }\n    else\n    {\n        _3645 = _3633;\n    }\n    if (_3645)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3659 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3665 = sqrt(1.0f - (_3659 * _3659));\n    int _3670 = int(_3595.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3629)\n    {\n        int param_4 = _3591 + 2;\n        float4 _3689 = fa_light_texel(param_4);\n        int param_5 = (_3591 + 3) + face;\n        float4 _3696 = fa_light_texel(param_5);\n        if (_3696.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3707 = world - lpos;\n        float3 axis;\n        if (_3633)\n        {\n            int param_6 = face;\n            float3 param_7 = _3707;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3665;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3591 + 4;\n            float3 _3737 = fa_light_texel(param_12).xyz;\n            int param_13 = _3591 + 5;\n            float3 _3743 = fa_light_texel(param_13).xyz;\n            int param_14 = _3591 + 6;\n            float3 _3749 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3707, _3737), dot(_3707, _3743), dot(_3707, _3749));\n            float3 _3769 = float3(dot(n, _3737), dot(n, _3743), dot(n, _3749));\n            axis = _3769;\n            dq = _3769 * _3665;\n        }\n        planes = _3689.xy;\n        bool _3779 = q.z < _3689.x;\n        bool _3788;\n        if (!_3779)\n        {\n            _3788 = q.z > planes.y;\n        }\n        else\n        {\n            _3788 = _3779;\n        }\n        bool _3801;\n        if (!_3788)\n        {\n            _3801 = abs(q.x) > (_3689.w * q.z);\n        }\n        else\n        {\n            _3801 = _3788;\n        }\n        bool _3814;\n        if (!_3801)\n        {\n            _3814 = abs(q.y) > (_3689.w * q.z);\n        }\n        else\n        {\n            _3814 = _3801;\n        }\n        if (_3814)\n        {\n            return 1.0f;\n        }\n        float _3821 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3600.xy, min(sqrt(1.0f - (_3821 * _3821)) / max(abs(dot(n, _3707)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3696.xy, _3689.w, 0.0f);\n        int _3894 = clamp(int(floor(log2(max(max((_2460_fa_vsm_sel.x * dot(world - _2460_fa_shadow_eye.xyz, _2460_fa_shadow_fwd.xyz)) + _2460_fa_vsm_sel.y, 0.0f) / max(_3689.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3600.z)), int(_3696.z + 0.5f), 5);\n        own = _3894;\n        bool _3899 = (_3670 == 2) && (_3894 < 5);\n        wide = _3899;\n        tries = _3899 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3908 = (_3591 + 2) + (face * 6);\n        int param_15 = _3908;\n        int param_16 = _3908 + 1;\n        int param_17 = _3908 + 3;\n        float4 _3922 = fa_light_texel(param_17);\n        int param_18 = _3908 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3908 + 5;\n        float4 _3931 = fa_light_texel(param_19);\n        float _3943 = _3931.x * max(dot(_3922, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3960 = clamp(dot(n, _3922.xyz), -1.0f, 1.0f);\n        float _3979 = min(sqrt(1.0f - (_3960 * _3960)) / max(abs(dot(n, world - lpos)) / max(dot(_3922, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3982 = _3600.y;\n        float _3984;\n        if (_3982 > 0.0f)\n        {\n            _3984 = _3982;\n        }\n        else\n        {\n            _3984 = 1.5f * _3943;\n        }\n        float4 _4004 = float4(world + (n * (_3984 * _3665)), 1.0f);\n        float _4008 = dot(_3922, _4004);\n        if (_4008 < _3931.y)\n        {\n            return 1.0f;\n        }\n        float2 _4025 = float2(dot(fa_light_texel(param_15), _4004), dot(fa_light_texel(param_16), _4004)) / _4008.xx;\n        uv = _4025;\n        bool _4030 = _4025.x < rect.x;\n        bool _4039;\n        if (!_4030)\n        {\n            _4039 = uv.x > rect.z;\n        }\n        else\n        {\n            _4039 = _4030;\n        }\n        bool _4048;\n        if (!_4039)\n        {\n            _4048 = uv.y < rect.y;\n        }\n        else\n        {\n            _4048 = _4039;\n        }\n        bool _4057;\n        if (!_4048)\n        {\n            _4057 = uv.y > rect.w;\n        }\n        else\n        {\n            _4057 = _4048;\n        }\n        if (_4057)\n        {\n            return 1.0f;\n        }\n        float _4063 = _3600.x;\n        float _4065;\n        if (_4063 > 0.0f)\n        {\n            _4065 = _4063;\n        }\n        else\n        {\n            _4065 = 1.5f * _3943;\n        }\n        z = float4(_4008 - (_4065 * (1.0f + (0.5f * _3979))), _3943, (_3943 * min(_3979, 3.0f)) * 0.5f, 0.0f);\n        planes = _3931.yz;\n    }\n    float s = -1.0f;\n    int _4105;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4137;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3629)\n        {\n            if (wide)\n            {\n                _4105 = min((own + 2), 5);\n            }\n            else\n            {\n                _4105 = own;\n            }\n            int param_20 = _4105;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4126 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4126;\n            if (_4126 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4137 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4137 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3670;\n        float param_37 = _3595.w;\n        float param_38 = _4137;\n        float _4180 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4180 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4180;\n        if (_3629)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4200;\n    if (s < 0.0f)\n    {\n        _4200 = 1.0f;\n    }\n    else\n    {\n        _4200 = lerp(1.0f, s, fade);\n    }\n    return _4200;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5139 = _785_fa_ct_b.w > 0.5f;\n    bool _5145;\n    if (_5139)\n    {\n        _5145 = _785_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5145 = _5139;\n    }\n    bool _5151;\n    if (_5145)\n    {\n        _5151 = _2460_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5151 = _5145;\n    }\n    if (_5151)\n    {\n        int param = (int(_2460_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5163 = fa_light_texel(param);\n        float _5164 = _5163.z;\n        if (_5164 > 0.5f)\n        {\n            traced = true;\n            float _5177 = dot(_785_fa_ct_fwd.xyz, world) + _785_fa_ct_fwd.w;\n            float _5182 = fa_rt_slope;\n            float _5183 = ((0.00200000009499490261077880859375f * _5177) + 0.00999999977648258209228515625f) + _5182;\n            float4 _5189 = float4(world, 1.0f);\n            float _5194 = dot(_785_fa_ct_vpw, _5189);\n            if (_5194 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5211 = float2(dot(_785_fa_ct_vpx, _5189), dot(_785_fa_ct_vpy, _5189)) / _5194.xx;\n                float _5216 = (_5211.x * 0.5f) + 0.5f;\n                float _5220;\n                if (_785_fa_ct_a.y > 0.5f)\n                {\n                    _5220 = (_5211.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5220 = 0.5f - (_5211.y * 0.5f);\n                }\n                bool _5236 = _5216 >= 0.0f;\n                bool _5242;\n                if (_5236)\n                {\n                    _5242 = _5216 < 1.0f;\n                }\n                else\n                {\n                    _5242 = _5236;\n                }\n                bool _5248;\n                if (_5242)\n                {\n                    _5248 = _5220 >= 0.0f;\n                }\n                else\n                {\n                    _5248 = _5242;\n                }\n                bool _5254;\n                if (_5248)\n                {\n                    _5254 = _5220 < 1.0f;\n                }\n                else\n                {\n                    _5254 = _5248;\n                }\n                if (_5254)\n                {\n                    int2 _5261 = int2(_785_fa_ct_a.zw);\n                    int2 _5272 = clamp(int2(float2(_5216, _5220) * _785_fa_ct_a.zw), int2(0, 0), _5261 - int2(1, 1));\n                    bool _5275 = _5164 < 1.5f;\n                    float _5276;\n                    if (_5275)\n                    {\n                        _5276 = 1.0f;\n                    }\n                    else\n                    {\n                        _5276 = (_5164 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5290 = fa_screen_tex.Load(int3(_5272, 0));\n                    bool _5293 = _5290.w > 0.5f;\n                    bool _5303;\n                    if (_5293)\n                    {\n                        _5303 = abs(_5177 - _5290.x) <= _5183;\n                    }\n                    else\n                    {\n                        _5303 = _5293;\n                    }\n                    if (_5303)\n                    {\n                        best = mod(floor(_5290.z / _5276), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5272;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5272 + int2(-1, -1);\n                        int2 param_2 = _5261;\n                        float param_3 = _5177;\n                        float param_4 = _5183;\n                        float param_5 = _5276;\n                        float param_6 = best;\n                        float _5328 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5328;\n                        int2 param_7 = _5272 + int2(0, -1);\n                        int2 param_8 = _5261;\n                        float param_9 = _5177;\n                        float param_10 = _5183;\n                        float param_11 = _5276;\n                        float param_12 = _5328;\n                        float _5343 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5343;\n                        int2 param_13 = _5272 + int2(1, -1);\n                        int2 param_14 = _5261;\n                        float param_15 = _5177;\n                        float param_16 = _5183;\n                        float param_17 = _5276;\n                        float param_18 = _5343;\n                        float _5358 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5358;\n                        int2 param_19 = _5272 + int2(-1, 0);\n                        int2 param_20 = _5261;\n                        float param_21 = _5177;\n                        float param_22 = _5183;\n                        float param_23 = _5276;\n                        float param_24 = _5358;\n                        float _5373 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5373;\n                        int2 param_25 = _5272 + int2(1, 0);\n                        int2 param_26 = _5261;\n                        float param_27 = _5177;\n                        float param_28 = _5183;\n                        float param_29 = _5276;\n                        float param_30 = _5373;\n                        float _5388 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5388;\n                        int2 param_31 = _5272 + int2(-1, 1);\n                        int2 param_32 = _5261;\n                        float param_33 = _5177;\n                        float param_34 = _5183;\n                        float param_35 = _5276;\n                        float param_36 = _5388;\n                        float _5403 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5403;\n                        int2 param_37 = _5272 + int2(0, 1);\n                        int2 param_38 = _5261;\n                        float param_39 = _5177;\n                        float param_40 = _5183;\n                        float param_41 = _5276;\n                        float param_42 = _5403;\n                        float _5418 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5418;\n                        int2 param_43 = _5272 + int2(1, 1);\n                        int2 param_44 = _5261;\n                        float param_45 = _5177;\n                        float param_46 = _5183;\n                        float param_47 = _5276;\n                        float param_48 = _5418;\n                        float _5433 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5433;\n                    }\n                    if ((_785_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5452 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5261.x, 0), 0));\n                        float _5456;\n                        if (_5275)\n                        {\n                            _5456 = _5452.y;\n                        }\n                        else\n                        {\n                            float _5464;\n                            if (_5164 < 2.5f)\n                            {\n                                _5464 = _5452.z;\n                            }\n                            else\n                            {\n                                _5464 = _5452.w;\n                            }\n                            _5456 = _5464;\n                        }\n                        if (_5456 < 16777214.0f)\n                        {\n                            float param_49 = _5456;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5483 = !traced;\n    bool _5490;\n    if (!_5483)\n    {\n        _5490 = _785_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5490 = _5483;\n    }\n    if (_5490)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5503 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5503;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7202 = _785_fa_ct_a.x < 0.5f;\n    bool _7209;\n    if (!_7202)\n    {\n        _7209 = _2460_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7209 = _7202;\n    }\n    if (_7209)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2460_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7222 = fa_light_texel(param);\n    float _7223 = _7222.y;\n    float len = _7223;\n    if (_7223 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7233 = _785_fa_stereo_px.x > 0.0f;\n    bool _7241;\n    if (_7233)\n    {\n        _7241 = gl_FragCoord.x >= _785_fa_stereo_px.x;\n    }\n    else\n    {\n        _7241 = _7233;\n    }\n    float4 _7242;\n    if (_7241)\n    {\n        _7242 = _785_fa_camera_pos_r;\n    }\n    else\n    {\n        _7242 = _785_fa_camera_pos;\n    }\n    float _7253 = length(world - _7242.xyz);\n    float _7262 = 1.0f - smoothstep(0.5f * _785_fa_ct_b.x, _785_fa_ct_b.x, _7253);\n    if (_7262 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7268 = len;\n    float _7271 = min(_7268, 0.89999997615814208984375f * dist);\n    len = _7271;\n    float _7276 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7253);\n    float _7281 = _7276 + (0.5f * _7271);\n    float3 _7287 = world + (gn * _7276);\n    float _7289 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7350;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7304 = (float(k) + _7289) * 0.083333335816860198974609375f;\n        float3 _7312 = _7287 + (l * (_7304 * len));\n        float4 _7318 = float4(_7312, 1.0f);\n        float _7323 = dot(_785_fa_ct_vpw, _7318);\n        if (_7323 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7341 = float2(dot(_785_fa_ct_vpx, _7318), dot(_785_fa_ct_vpy, _7318)) / _7323.xx;\n        float _7345 = _7341.x * 0.5f;\n        float _7346 = _7345 + 0.5f;\n        if (_785_fa_ct_a.y > 0.5f)\n        {\n            _7350 = (_7341.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7350 = 0.5f - (_7341.y * 0.5f);\n        }\n        bool _7366 = _7346 < 0.0f;\n        bool _7373;\n        if (!_7366)\n        {\n            _7373 = _7346 >= 1.0f;\n        }\n        else\n        {\n            _7373 = _7366;\n        }\n        bool _7380;\n        if (!_7373)\n        {\n            _7380 = _7350 < 0.0f;\n        }\n        else\n        {\n            _7380 = _7373;\n        }\n        bool _7387;\n        if (!_7380)\n        {\n            _7387 = _7350 >= 1.0f;\n        }\n        else\n        {\n            _7387 = _7380;\n        }\n        if (_7387)\n        {\n            break;\n        }\n        float4 _7411 = fa_screen_tex.Load(int3(clamp(int2(float2(_7346, _7350) * _785_fa_ct_a.zw), int2(0, 0), int2(_785_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7411.w < 0.5f)\n        {\n            continue;\n        }\n        float _7429 = (dot(_785_fa_ct_fwd.xyz, _7312) + _785_fa_ct_fwd.w) - _7411.x;\n        if ((_7429 > _7276) && (_7429 < _7281))\n        {\n            occ = max(occ, (1.0f - (_7304 * _7304)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7346, 0.5f - _7345), min(_7350, 1.0f - _7350))));\n        }\n    }\n    return 1.0f - (occ * _7262);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7599 = fa_baked_keep(param);\n    if (_7599 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _13614 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _13614;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7625 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _13616 = _7625.color;\n    float _13617 = _7625.attenuation;\n    float _13618 = _7625.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7629 = shadow_always || fa_light_is_area;\n    bool _7636;\n    if (!_7629)\n    {\n        _7636 = _2460_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7636 = _7629;\n    }\n    bool _7645;\n    if (!_7636)\n    {\n        _7645 = dot(seen, _7625.direction) > 0.0f;\n    }\n    else\n    {\n        _7645 = _7636;\n    }\n    bool _7654;\n    if (!_7645)\n    {\n        _7654 = dot(coat, _7625.direction) > 0.0f;\n    }\n    else\n    {\n        _7654 = _7645;\n    }\n    bool _7661;\n    if (_7654)\n    {\n        _7661 = _7625.type == 0;\n    }\n    else\n    {\n        _7661 = _7654;\n    }\n    if (_7661 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7625.direction;\n        float _7672 = fa_shadow_factor(param_5, param_6);\n        _13618 = _7672;\n        _13616 = (_13616 * _7672) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7689;\n        if (_7654)\n        {\n            _7689 = _7625.type != 0;\n        }\n        else\n        {\n            _7689 = _7654;\n        }\n        bool _7695;\n        if (_7689)\n        {\n            _7695 = _13617 > 0.0f;\n        }\n        else\n        {\n            _7695 = _7689;\n        }\n        if (_7695)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7625.direction;\n            float _7714 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13618 = _7714;\n            _13616 = (_13616 * _7714) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7733;\n    if (_7654)\n    {\n        _7733 = _785_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7733 = _7654;\n    }\n    bool _7739;\n    if (_7733)\n    {\n        _7739 = _13617 > 0.0f;\n    }\n    else\n    {\n        _7739 = _7733;\n    }\n    if (_7739)\n    {\n        float _7746;\n        if (_7625.type == 0)\n        {\n            _7746 = 1000000000.0f;\n        }\n        else\n        {\n            _7746 = _7625._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7625.direction;\n        float param_18 = _7746;\n        float _7764 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13618 *= _7764;\n        _13616 *= _7764;\n    }\n    float _7777 = _13617;\n    float _7778 = _7777 * _7599;\n    _13617 = _7778;\n    float3 _7782 = _13616;\n    float3 _7783 = _7782 * _7599;\n    _13616 = _7783;\n    LightSample _13633 = { _7625.direction, _7783, _7778, _13618, _7625._distance, _7625.type };\n    return _13633;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2460_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2460_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4744 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4747;\n            if (_4744 == 0)\n            {\n                _4747 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4755;\n                if (_4744 == 1)\n                {\n                    _4755 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4763;\n                    if (_4744 == 2)\n                    {\n                        _4763 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4771;\n                        if (_4744 == 3)\n                        {\n                            _4771 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4781 = (_4744 == 4).xxx;\n                            _4771 = float3(_4781.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4781.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4781.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4763 = _4771;\n                    }\n                    _4755 = _4763;\n                }\n                _4747 = _4755;\n            }\n            paint = lerp(_4747, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4803 = int(_2460_fa_shadow_cfg.x + 0.5f);\n    float _4813 = dot(world - _2460_fa_shadow_eye.xyz, _2460_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4816 = _4803 > 0;\n    bool _4825;\n    if (_4816)\n    {\n        int param = _4803 - 1;\n        _4825 = _4813 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4825 = _4816;\n    }\n    if (_4825)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4829 = _4803 > 1;\n        bool _4836;\n        if (_4829)\n        {\n            _4836 = _4813 > _2460_fa_shadow_split.x;\n        }\n        else\n        {\n            _4836 = _4829;\n        }\n        if (_4836)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4840 = _4803 > 2;\n        bool _4847;\n        if (_4840)\n        {\n            _4847 = _4813 > _2460_fa_shadow_split.y;\n        }\n        else\n        {\n            _4847 = _4840;\n        }\n        if (_4847)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4851 = _4803 > 3;\n        bool _4858;\n        if (_4851)\n        {\n            _4858 = _4813 > _2460_fa_shadow_split.z;\n        }\n        else\n        {\n            _4858 = _4851;\n        }\n        if (_4858)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_785_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _11688 = int(fa_pv_info.x + 0.5f);\n    float3 _11692;\n    if (_11688 == 0)\n    {\n        _11692 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _11699;\n        if (_11688 == 1)\n        {\n            _11699 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _11709 = (_11688 == 2).xxx;\n            _11699 = float3(_11709.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _11709.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _11709.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _11692 = _11699;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _11692 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8260 = int2(frag) & int2(3, 3);\n    int _8263 = _8260.x;\n    int _8266 = _8260.y;\n    int _8267 = _8266 & 1;\n    int _8280 = _8266 >> 1;\n    return (float((4 * ((2 * ((_8263 & 1) ^ _8267)) + _8267)) + ((2 * ((_8263 >> 1) ^ _8280)) + _8280)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8303 = _785_fa_retro.z > 0.5f;\n    if (_8303)\n    {\n        float3 param = c;\n        float3 _8308 = fa_linear_to_srgb(param);\n        c = _8308;\n    }\n    float _8313 = exp2(_785_fa_retro.x) - 1.0f;\n    float _8318;\n    if (_785_fa_retro.y > 0.5f)\n    {\n        float _8328;\n        if (gl_FragCoord.x >= _785_fa_stereo_px.x)\n        {\n            _8328 = _785_fa_stereo_px.x;\n        }\n        else\n        {\n            _8328 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8328, 0.0f);\n        _8318 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8318 = 0.5f;\n    }\n    c = floor((c * _8313) + _8318.xxx) / _8313.xxx;\n    if (_8303)\n    {\n        float3 param_2 = c;\n        float3 _8358 = fa_srgb_to_linear(param_2);\n        c = _8358;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13124 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13124 = -_13124;\n    }\n    float2 param = fa_uv;\n    float2 _12604 = fa_retro_uv(param);\n    bool _12611 = _785_fa_stereo_px.x > 0.0f;\n    bool _12619;\n    if (_12611)\n    {\n        _12619 = gl_FragCoord.x >= _785_fa_stereo_px.x;\n    }\n    else\n    {\n        _12619 = _12611;\n    }\n    float4 _12620;\n    if (_12619)\n    {\n        _12620 = _785_fa_camera_pos_r;\n    }\n    else\n    {\n        _12620 = _785_fa_camera_pos;\n    }\n    float3 _12632 = normalize(_12620.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13137 = { fa_world_pos, _13124, fa_world_tangent, _12604, fa_vertex_color, _12632, gl_FrontFacing };\n    SurfaceInput param_2 = _13137;\n    Surface _12640 = fa_standard_surface(param_2);\n    float3 _13163 = _12640.albedo;\n    float _13164 = _12640.alpha;\n    float3 _13165 = _12640.normal;\n    float _13166 = _12640.metallic;\n    float _13167 = _12640.roughness;\n    float _13168 = _12640.occlusion;\n    float3 _13169 = _12640.emission;\n    float _13170 = _12640.clearcoat;\n    float _13171 = _12640.clearcoat_roughness;\n    float3 _13172 = _12640.sheen_color;\n    float _13173 = _12640.sheen_roughness;\n    float _13174 = _12640.anisotropy;\n    float _13175 = _12640.anisotropy_rotation;\n    float _13176 = _12640.specular;\n    float _13177 = _12640.ior;\n    float3 _13178 = _12640.specular_color;\n    float _13179 = _12640.transmission;\n    float _13180 = _12640.thickness;\n    float3 _13181 = _12640.attenuation_color;\n    float _13182 = _12640.attenuation_distance;\n    float _13183 = _12640.hair;\n    float _13184 = _12640.hair_shift;\n    float _13185 = _12640.hair_secondary_shift;\n    float3 _13186 = _12640.hair_secondary_color;\n    float _13187 = _12640.hair_wrap;\n    float2 _13188 = _12640.hair_flow;\n    SurfaceInput _13145 = { fa_world_pos, _13124, fa_world_tangent, _12604, fa_vertex_color, _12632, gl_FrontFacing };\n    SurfaceInput param_3 = _13145;\n    Surface param_4 = _12640;\n    surface(param_3, param_4);\n    _13163 = param_4.albedo;\n    _13164 = param_4.alpha;\n    _13165 = param_4.normal;\n    _13166 = param_4.metallic;\n    _13167 = param_4.roughness;\n    _13168 = param_4.occlusion;\n    _13169 = param_4.emission;\n    _13170 = param_4.clearcoat;\n    _13171 = param_4.clearcoat_roughness;\n    _13172 = param_4.sheen_color;\n    _13173 = param_4.sheen_roughness;\n    _13174 = param_4.anisotropy;\n    _13175 = param_4.anisotropy_rotation;\n    _13176 = param_4.specular;\n    _13177 = param_4.ior;\n    _13178 = param_4.specular_color;\n    _13179 = param_4.transmission;\n    _13180 = param_4.thickness;\n    _13181 = param_4.attenuation_color;\n    _13182 = param_4.attenuation_distance;\n    _13183 = param_4.hair;\n    _13184 = param_4.hair_shift;\n    _13185 = param_4.hair_secondary_shift;\n    _13186 = param_4.hair_secondary_color;\n    _13187 = param_4.hair_wrap;\n    _13188 = param_4.hair_flow;\n    if (_785_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _13294 = { _13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188 };\n        Surface param_6 = _13294;\n        fa_ground_blend(param_5, param_6);\n        _13163 = param_6.albedo;\n        _13164 = param_6.alpha;\n        _13165 = param_6.normal;\n        _13166 = param_6.metallic;\n        _13167 = param_6.roughness;\n        _13168 = param_6.occlusion;\n        _13169 = param_6.emission;\n        _13170 = param_6.clearcoat;\n        _13171 = param_6.clearcoat_roughness;\n        _13172 = param_6.sheen_color;\n        _13173 = param_6.sheen_roughness;\n        _13174 = param_6.anisotropy;\n        _13175 = param_6.anisotropy_rotation;\n        _13176 = param_6.specular;\n        _13177 = param_6.ior;\n        _13178 = param_6.specular_color;\n        _13179 = param_6.transmission;\n        _13180 = param_6.thickness;\n        _13181 = param_6.attenuation_color;\n        _13182 = param_6.attenuation_distance;\n        _13183 = param_6.hair;\n        _13184 = param_6.hair_shift;\n        _13185 = param_6.hair_secondary_shift;\n        _13186 = param_6.hair_secondary_color;\n        _13187 = param_6.hair_wrap;\n        _13188 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _13124;\n    float3 param_9 = _13163;\n    float3 param_10 = _13165;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _13163 = param_9;\n    _13165 = param_10;\n    if (_785_fa_emissive.w < 0.5f)\n    {\n        Surface _13347 = { _13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188 };\n        Surface param_11 = _13347;\n        float3 param_12 = _13124;\n        fa_apply_weather(param_11, param_12);\n        _13163 = param_11.albedo;\n        _13164 = param_11.alpha;\n        _13165 = param_11.normal;\n        _13166 = param_11.metallic;\n        _13167 = param_11.roughness;\n        _13168 = param_11.occlusion;\n        _13169 = param_11.emission;\n        _13170 = param_11.clearcoat;\n        _13171 = param_11.clearcoat_roughness;\n        _13172 = param_11.sheen_color;\n        _13173 = param_11.sheen_roughness;\n        _13174 = param_11.anisotropy;\n        _13175 = param_11.anisotropy_rotation;\n        _13176 = param_11.specular;\n        _13177 = param_11.ior;\n        _13178 = param_11.specular_color;\n        _13179 = param_11.transmission;\n        _13180 = param_11.thickness;\n        _13181 = param_11.attenuation_color;\n        _13182 = param_11.attenuation_distance;\n        _13183 = param_11.hair;\n        _13184 = param_11.hair_shift;\n        _13185 = param_11.hair_secondary_shift;\n        _13186 = param_11.hair_secondary_color;\n        _13187 = param_11.hair_wrap;\n        _13188 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_785_fa_emissive.w > 0.5f)\n    {\n        result = _13163;\n    }\n    else\n    {\n        float3 _12703 = _13165;\n        float3 _12704 = normalize(_12703);\n        bool _12710 = _785_fa_pv.y > 0.5f;\n        bool _12716;\n        if (_12710)\n        {\n            _12716 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _12716 = _12710;\n        }\n        if (_12716)\n        {\n            float3 param_13 = _12704;\n            float3 param_14 = _12632;\n            fa_pv_apply(param_13, param_14);\n        }\n        _13165 = _12704;\n        float3 param_15 = _12704;\n        SurfaceInput _13153 = { fa_world_pos, _13124, fa_world_tangent, _12604, fa_vertex_color, _12632, gl_FrontFacing };\n        SurfaceInput param_16 = _13153;\n        Surface _13400 = { _13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188 };\n        Surface param_17 = _13400;\n        float3 param_18 = fa_indirect_diffuse(param_15);\n        float3 lit = ambient(param_16, param_17, param_18);\n        int _12739 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _12739; ln++)\n        {\n            int param_19 = ln;\n            int _12752 = fa_cl_light(param_19);\n            int param_20 = _12752;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _12752;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _13124;\n            float3 param_24 = _13124;\n            float3 param_25 = _13124;\n            bool param_26 = true;\n            LightSample _12773 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput _13161 = { fa_world_pos, _13124, fa_world_tangent, _12604, fa_vertex_color, _12632, gl_FrontFacing };\n            SurfaceInput param_27 = _13161;\n            Surface _13427 = { _13163, _13164, _13165, _13166, _13167, _13168, _13169, _13170, _13171, _13172, _13173, _13174, _13175, _13176, _13177, _13178, _13179, _13180, _13181, _13182, _13183, _13184, _13185, _13186, _13187, _13188 };\n            Surface param_28 = _13427;\n            LightSample param_29 = _12773;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    float3 _12788 = result;\n    float3 _12789 = _12788 + _13169;\n    result = _12789;\n    float3 param_30 = _12789;\n    float3 param_31 = fa_world_pos;\n    float3 _12795 = fa_shadow_debug(param_30, param_31);\n    result = _12795;\n    float3 param_32 = _12795;\n    result = fa_pv_debug(param_32);\n    bool _12801 = _785_fa_fog.w > 0.0f;\n    bool _12808;\n    if (!_12801)\n    {\n        _12808 = _785_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12808 = _12801;\n    }\n    if (_12808)\n    {\n        bool _12824;\n        if (_12611)\n        {\n            _12824 = gl_FragCoord.x >= _785_fa_stereo_px.x;\n        }\n        else\n        {\n            _12824 = _12611;\n        }\n        float4 _12825;\n        if (_12824)\n        {\n            _12825 = _785_fa_camera_pos_r;\n        }\n        else\n        {\n            _12825 = _785_fa_camera_pos;\n        }\n        float3 _12835 = fa_world_pos - _12825.xyz;\n        float _12841 = dot(_12835, _785_fa_fog_c.xyz);\n        bool _12845 = _785_fa_fog_c.w > 0.5f;\n        float _12846;\n        if (_12845)\n        {\n            _12846 = _12841;\n        }\n        else\n        {\n            _12846 = length(_12835);\n        }\n        float _12858 = _12846 - _785_fa_fog_b.x;\n        if (_12858 > 0.0f)\n        {\n            float _12867 = _785_fa_fog.w * _12858;\n            float tau = _12867 * _12867;\n            if (_785_fa_fog_b.y > 0.0f)\n            {\n                float _12883;\n                if (_12845)\n                {\n                    _12883 = fa_world_pos.y - (_785_fa_fog_c.y * _12841);\n                }\n                else\n                {\n                    bool _12903;\n                    if (_12611)\n                    {\n                        _12903 = gl_FragCoord.x >= _785_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12903 = _12611;\n                    }\n                    float4 _12904;\n                    if (_12903)\n                    {\n                        _12904 = _785_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12904 = _785_fa_camera_pos;\n                    }\n                    _12883 = _12904.y;\n                }\n                float _12923 = lerp(_12883, fa_world_pos.y, clamp(_785_fa_fog_b.x / _12846, 0.0f, 1.0f));\n                float _12927 = fa_world_pos.y - _12923;\n                float _12932 = _12923 - _785_fa_fog_b.z;\n                float _12937 = fa_world_pos.y - _785_fa_fog_b.z;\n                bool _12940 = _12932 <= 0.0f;\n                bool _12941 = !_12940;\n                bool _12947;\n                if (_12941)\n                {\n                    _12947 = _785_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12947 = _12940;\n                }\n                float _12948;\n                if (_12947)\n                {\n                    _12948 = _785_fa_fog_b.y;\n                }\n                else\n                {\n                    _12948 = _785_fa_fog_b.y * exp(-min(_785_fa_fog_b.w * _12932, 80.0f));\n                }\n                bool _12975;\n                if (_12941)\n                {\n                    _12975 = _785_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12975 = _12940;\n                }\n                float _12976;\n                if (_12975)\n                {\n                    _12976 = _785_fa_fog_b.y * _12932;\n                }\n                else\n                {\n                    _12976 = (_785_fa_fog_b.y * (1.0f - exp(-min(_785_fa_fog_b.w * _12932, 80.0f)))) / _785_fa_fog_b.w;\n                }\n                bool _13001 = _12937 <= 0.0f;\n                bool _13008;\n                if (!_13001)\n                {\n                    _13008 = _785_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13008 = _13001;\n                }\n                float _13009;\n                if (_13008)\n                {\n                    _13009 = _785_fa_fog_b.y * _12937;\n                }\n                else\n                {\n                    _13009 = (_785_fa_fog_b.y * (1.0f - exp(-min(_785_fa_fog_b.w * _12937, 80.0f)))) / _785_fa_fog_b.w;\n                }\n                float _13036;\n                if (abs(_12927) < 0.001000000047497451305389404296875f)\n                {\n                    _13036 = _12948;\n                }\n                else\n                {\n                    _13036 = (_13009 - _12976) / _12927;\n                }\n                tau += (_12858 * max(_13036, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_785_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12846 - _785_fa_retro_b.x) / max(_785_fa_retro_b.y - _785_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _785_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _13084 = fa_tr_blend;\n    float _13088 = max(_13084, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _13088;\n    if (_13088 > 0.0f)\n    {\n        float _13094 = 1.0f - fa_tr_blend;\n        result /= _13094.xxx;\n        _13164 *= _13094;\n    }\n    if (_785_fa_retro.x > 0.0f)\n    {\n        float3 param_33 = result;\n        float3 _13111 = fa_retro_depth(param_33);\n        result = _13111;\n    }\n    fa_frag_color = float4(result, _13164);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_785",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2460",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _97_fa_view_proj : packoffset(c0);\n    row_major float4x4 _97_fa_light_vp : packoffset(c4);\n    float4 _97_fa_uv_scale : packoffset(c8);\n    float4 _97_fa_time : packoffset(c9);\n    float4 _97_fa_lm_so : packoffset(c10);\n    float4 _97_fa_retro : packoffset(c11);\n    float4 _97_fa_weather : packoffset(c12);\n    float4 _97_fa_weather2 : packoffset(c13);\n    float4 _97_fa_wind_a : packoffset(c14);\n    float4 _97_fa_wind_b : packoffset(c15);\n    row_major float4x4 _97_fa_view_proj_r : packoffset(c16);\n    float4 _97_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nint fa_morph_header()\n{\n    int param = int(_389_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _398 = fa_morph_header();\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (gl_VertexIndex >= _417)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + gl_VertexIndex) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _804 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _804;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _105 = _97_fa_stereo.x > 0.5f;\n    bool _115;\n    if (_105)\n    {\n        _115 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97_fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97_fa_view_proj;\n    }\n    return _117;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _134 = _97_fa_retro.x > 0.0f;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0f;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97_fa_retro.x * _97_fa_retro.y, _97_fa_retro.x) * 0.5f;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / _158.xx) * _154) + 0.5f.xx) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _182;\n    if (_97_fa_retro.z > 0.5f)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _811 = _623.world_pos;\n    fa_world_pos = _811;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = mul(float4(_811, 1.0f), fa_view_proj_eye());\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_97_fa_stereo.x > 0.5f)\n    {\n        float _670 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _824 = clip;\n        inside = _824.w + (_670 * _824.x);\n        _824.x = (0.5f * _824.x) + ((0.5f * _670) * _824.w);\n        clip = _824;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_360",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_785",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2460",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_376_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _389 = int(_376_fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = asfloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0f) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0f)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0f))\n        {\n            float4 _522 = total.xxxx;\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _772 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _772;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _779 = _596.world_pos;\n    fa_world_pos = _779;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = mul(float4(_779, 1.0f), fa_view_proj_eye());\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _643 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _796 = clip;\n        inside = _796.w + (_643 * _796.x);\n        _796.x = (0.5f * _796.x) + ((0.5f * _643) * _796.w);\n        clip = _796;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_737, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 336,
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_785",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2460",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _405_fa_skin_info : packoffset(c0);\n    float4 _405_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nint fa_morph_header()\n{\n    int param = int(_405_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _657 = fa_morph_header();\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (gl_VertexIndex >= _676)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + gl_VertexIndex) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_405_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _418 = int(_405_fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = asfloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0f) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0f)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0f))\n        {\n            float4 _551 = total.xxxx;\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1076 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1076;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _149 = _113_fa_retro.x > 0.0f;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0f;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / _173.xx) * _169) + 0.5f.xx) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _197;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1083 = _882.world_pos;\n    fa_world_pos = _1083;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = mul(float4(_1083, 1.0f), fa_view_proj_eye());\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_113_fa_stereo.x > 0.5f)\n    {\n        float _929 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1108 = clip;\n        inside = _1108.w + (_929 * _1108.x);\n        _1108.x = (0.5f * _1108.x) + ((0.5f * _929) * _1108.w);\n        clip = _1108;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _966 = int(fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1046, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_109",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_376",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_785",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2460",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _632 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _632;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _639 = _391.world_pos;\n    float4 _401 = float4(_639, 1.0f);\n    fa_world_pos = _639;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_639 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _663_fa_camera_pos : packoffset(c0);\n    float4 _663_fa_ambient : packoffset(c1);\n    float4 _663_fa_base_color : packoffset(c2);\n    float4 _663_fa_emissive : packoffset(c3);\n    float4 _663_fa_model_emissive : packoffset(c4);\n    float4 _663_fa_pbr : packoffset(c5);\n    float4 _663_fa_maps : packoffset(c6);\n    float4 _663_fa_fog : packoffset(c7);\n    float4 _663_fa_fog_b : packoffset(c8);\n    float4 _663_fa_fog_c : packoffset(c9);\n    float4 _663_fa_counts : packoffset(c10);\n    float4 _663_fa_env_sky : packoffset(c11);\n    float4 _663_fa_env_horizon : packoffset(c12);\n    float4 _663_fa_time : packoffset(c13);\n    float4 _663_fa_cl_vpx : packoffset(c14);\n    float4 _663_fa_cl_vpy : packoffset(c15);\n    float4 _663_fa_cl_vpw : packoffset(c16);\n    float4 _663_fa_cl_fwd : packoffset(c17);\n    float4 _663_fa_cl_grid : packoffset(c18);\n    float4 _663_fa_cl_info : packoffset(c19);\n    float4 _663_fa_layers_a : packoffset(c20);\n    float4 _663_fa_layers_b : packoffset(c21);\n    float4 _663_fa_layers_c : packoffset(c22);\n    float4 _663_fa_layers_d : packoffset(c23);\n    float4 _663_fa_ct_a : packoffset(c24);\n    float4 _663_fa_ct_b : packoffset(c25);\n    float4 _663_fa_ct_vpx : packoffset(c26);\n    float4 _663_fa_ct_vpy : packoffset(c27);\n    float4 _663_fa_ct_vpw : packoffset(c28);\n    float4 _663_fa_ct_fwd : packoffset(c29);\n    float4 _663_fa_tr_a : packoffset(c30);\n    float4 _663_fa_tr_b : packoffset(c31);\n    float4 _663_fa_probe_sh[9] : packoffset(c32);\n    float4 _663_fa_atlas : packoffset(c41);\n    float4 _663_fa_rpa_tile : packoffset(c42);\n    float4 _663_fa_rpa_pos : packoffset(c43);\n    float4 _663_fa_rpa_bx : packoffset(c44);\n    float4 _663_fa_rpa_by : packoffset(c45);\n    float4 _663_fa_rpa_bz : packoffset(c46);\n    float4 _663_fa_rpb_tile : packoffset(c47);\n    float4 _663_fa_rpb_pos : packoffset(c48);\n    float4 _663_fa_rpb_bx : packoffset(c49);\n    float4 _663_fa_rpb_by : packoffset(c50);\n    float4 _663_fa_rpb_bz : packoffset(c51);\n    float4 _663_fa_gi : packoffset(c52);\n    float4 _663_fa_gi_px : packoffset(c53);\n    float4 _663_fa_pv : packoffset(c54);\n    float4 _663_fa_retro : packoffset(c55);\n    float4 _663_fa_retro_b : packoffset(c56);\n    float4 _663_fa_layers_e : packoffset(c57);\n    float4 _663_fa_layers_f : packoffset(c58);\n    float4 _663_fa_leaf_a : packoffset(c59);\n    float4 _663_fa_leaf_b : packoffset(c60);\n    float4 _663_fa_weather : packoffset(c61);\n    float4 _663_fa_weather2 : packoffset(c62);\n    float4 _663_fa_vt[5] : packoffset(c63);\n    float4 _663_fa_weather3 : packoffset(c68);\n    float4 _663_fa_weather4 : packoffset(c69);\n    float4 _663_fa_camera_pos_r : packoffset(c70);\n    float4 _663_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _669;\n    if (_663_fa_retro_b.z > 0.5f)\n    {\n        _669 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _669 = uv;\n    }\n    return _669;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _201;\n    if (info.x < 0.0f)\n    {\n        _201 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level >> 1);\n    float4 _220 = fa_vt_texel(param);\n    float2 _225;\n    if ((level & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    float2 _246 = float2(max((int2(info.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _249 = frac(uv);\n    float2 _264 = min(floor((_249 * _246) * 0.0078125f.xx), ceil(_246 * 0.0078125f.xx) - 1.0f.xx);\n    int _280 = (int(_225.x) + (int(_264.y) * int(_225.y))) + int(_264.x);\n    int param_1 = (_213 + 8) + (_280 >> 2);\n    float4 _289 = fa_vt_texel(param_1);\n    int _293 = _280 & 3;\n    float _297;\n    if (_293 == 0)\n    {\n        _297 = _289.x;\n    }\n    else\n    {\n        float _305;\n        if (_293 == 1)\n        {\n            _305 = _289.y;\n        }\n        else\n        {\n            float _313;\n            if (_293 == 2)\n            {\n                _313 = _289.z;\n            }\n            else\n            {\n                _313 = _289.w;\n            }\n            _305 = _313;\n        }\n        _297 = _305;\n    }\n    float _327 = max(_297 - 1.0f, 0.0f);\n    float _332 = floor(_327 * 0.000244140625f);\n    float _337 = _327 - (_332 * 4096.0f);\n    float _342 = floor(_337 * 0.015625f);\n    int _352 = int(_332);\n    float2 _363 = float2(max((int2(info.yz + 0.5f.xx) >> _352.xx), int2(1, 1)));\n    return float4((((float2(_337 - (_342 * 64.0f), _342) * 136.0f) + 4.0f.xx) + clamp((_249 * _363) - (min(float2(int2(_264 + 0.5f.xx) >> max((_352 - level), 0).xx), ceil(_363 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _363 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _423 = dx * info.yz;\n    float2 _428 = dy * info.yz;\n    float _432 = dot(_423, _423);\n    float _436 = dot(_428, _428);\n    float _458 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _468 = clamp((0.5f * log2(max(max(min(_432, _436), max(_432, _436) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _458);\n    float _471 = floor(_468);\n    weight = _468 - _471;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_471);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_471 + 1.0f, _458));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _498 = dx * tap.zw;\n    float2 _503 = dy * tap.zw;\n    float _511 = max(length(_498), length(_503)) * side;\n    float _515;\n    if (_511 > 4.0f)\n    {\n        _515 = 4.0f / _511;\n    }\n    else\n    {\n        _515 = 1.0f;\n    }\n    return float4(_498 * _515, _503 * _515);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _557 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _563 = min(_557, 128.0f.xx - _557);\n    float3 _578 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _588 = (min(_563.x, _563.y) < 2.0f).xxx;\n    return float4(float3(_588.x ? 0.0f.xxx.x : _578.x, _588.y ? 0.0f.xxx.y : _578.y, _588.z ? 0.0f.xxx.z : _578.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _645 = fa_linear_to_srgb(param);\n        c = _645;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _653 = fa_srgb_to_linear(param_1);\n            c = _653;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _696 = ddx(i.uv);\n    float2 _700 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_663_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _663_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _696;\n        float2 param_3 = _700;\n        float param_4 = _663_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _696;\n        float2 param_9 = _700;\n        float4 param_10 = param_5;\n        float param_11 = _663_fa_vt[0].w;\n        float4 _742 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _696;\n        float2 param_13 = _700;\n        float4 param_14 = param_6;\n        float param_15 = _663_fa_vt[0].w;\n        float4 _753 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _742.xy, _742.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _753.xy, _753.zw), param_7.xxxx);\n        if (_663_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _663_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n    }\n    float param_19 = _663_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _812 = fa_tex_fix(param_21, param_22);\n    float4 _1969 = base_t;\n    _1969.x = _812.x;\n    _1969.y = _812.y;\n    _1969.z = _812.z;\n    base_t = _1969;\n    float4 _827 = (_1969 * _663_fa_base_color) * i.vertex_color;\n    float3 _1901 = i.world_normal;\n    float2 _1924 = 0.0f.xx;\n    if (_663_fa_maps.z > 0.5f)\n    {\n        float2 _849 = ddx(i.uv);\n        float2 _853 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_663_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _663_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _849;\n            float2 param_26 = _853;\n            float param_27 = _663_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _849;\n            float2 param_32 = _853;\n            float4 param_33 = param_28;\n            float param_34 = _663_fa_vt[1].w;\n            float4 _892 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _849;\n            float2 param_36 = _853;\n            float4 param_37 = param_29;\n            float param_38 = _663_fa_vt[1].w;\n            float4 _903 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _892.xy, _892.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _903.xy, _903.zw), param_30.xxxx);\n            if (_663_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _663_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n        }\n        float param_42 = _663_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _962 = fa_tex_fix(param_44, param_45);\n        float3 m = (_962 * 2.0f) - 1.0f.xxx;\n        bool _969 = _663_fa_layers_f.w > 0.5f;\n        bool _976;\n        if (_969)\n        {\n            _976 = _663_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _976 = _969;\n        }\n        if (_976)\n        {\n            _1924 = m.xy;\n        }\n        else\n        {\n            float3 _985 = m;\n            float2 _987 = _985.xy * _663_fa_maps.x;\n            float3 _1978 = _985;\n            _1978.x = _987.x;\n            _1978.y = _987.y;\n            m = _1978;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1978;\n            _1901 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1001 = ddx(i.uv);\n    float2 _1005 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_663_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _663_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1001;\n        float2 param_51 = _1005;\n        float param_52 = _663_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1001;\n        float2 param_57 = _1005;\n        float4 param_58 = param_53;\n        float param_59 = _663_fa_vt[2].w;\n        float4 _1044 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1001;\n        float2 param_61 = _1005;\n        float4 param_62 = param_54;\n        float param_63 = _663_fa_vt[2].w;\n        float4 _1055 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1044.xy, _1044.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1055.xy, _1055.zw), param_55.xxxx);\n        if (_663_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _663_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n    }\n    float param_67 = _663_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1113 = fa_tex_fix(param_69, param_70);\n    float4 _1982 = mrt;\n    _1982.x = _1113.x;\n    _1982.y = _1113.y;\n    _1982.z = _1113.z;\n    mrt = _1982;\n    float2 _1139 = ddx(i.uv);\n    float2 _1143 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_663_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _663_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1139;\n        float2 param_74 = _1143;\n        float param_75 = _663_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1139;\n        float2 param_80 = _1143;\n        float4 param_81 = param_76;\n        float param_82 = _663_fa_vt[3].w;\n        float4 _1182 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1139;\n        float2 param_84 = _1143;\n        float4 param_85 = param_77;\n        float param_86 = _663_fa_vt[3].w;\n        float4 _1193 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1182.xy, _1182.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1193.xy, _1193.zw), param_78.xxxx);\n        if (_663_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _663_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n    }\n    float param_90 = _663_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1253 = fa_tex_fix(param_92, param_93);\n    float2 _1265 = ddx(i.uv);\n    float2 _1269 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_663_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _663_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1265;\n        float2 param_97 = _1269;\n        float param_98 = _663_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1265;\n        float2 param_103 = _1269;\n        float4 param_104 = param_99;\n        float param_105 = _663_fa_vt[4].w;\n        float4 _1308 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1265;\n        float2 param_107 = _1269;\n        float4 param_108 = param_100;\n        float param_109 = _663_fa_vt[4].w;\n        float4 _1319 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1308.xy, _1308.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1319.xy, _1319.zw), param_101.xxxx);\n        if (_663_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _663_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n    }\n    if (_663_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _663_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1389 = fa_tex_fix(param_115, param_116);\n    float _1906 = _663_fa_layers_a.x;\n    float _1907 = _663_fa_layers_a.y;\n    float _1910 = _663_fa_layers_a.z;\n    float _1909 = _663_fa_layers_b.w;\n    float _1912 = _663_fa_layers_c.x;\n    if (_663_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_663_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1906 *= _1253.y;\n            _1907 *= _1253.z;\n            _1909 *= occ_t.w;\n        }\n        if (_663_fa_layers_c.z > 1.5f)\n        {\n            _1910 *= mrt.x;\n            _1912 *= mrt.w;\n        }\n    }\n    Surface _1951 = { _827.xyz, _827.w, _1901, clamp(_663_fa_pbr.x * _1113.z, 0.0f, 1.0f), clamp(_663_fa_pbr.y * _1113.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_663_fa_maps.y * (_1253.x - 1.0f)), _663_fa_emissive.xyz + (_663_fa_model_emissive.xyz * _1389), _1906, _1907, _663_fa_layers_b.xyz, _1909, _1910, _663_fa_layers_a.w, _1912, _663_fa_layers_c.y, _663_fa_layers_d.xyz, _663_fa_tr_a.x, _663_fa_tr_a.y, _663_fa_tr_b.xyz, _663_fa_tr_a.z, _663_fa_layers_e.x, _663_fa_layers_e.y, _663_fa_layers_e.z, _663_fa_layers_f.xyz, _663_fa_layers_e.w, _1924 };\n    return _1951;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1772 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1772 = -_1772;\n    }\n    float2 param = fa_uv;\n    float2 _1557 = fa_retro_uv(param);\n    bool _1565 = _663_fa_stereo_px.x > 0.0f;\n    bool _1573;\n    if (_1565)\n    {\n        _1573 = gl_FragCoord.x >= _663_fa_stereo_px.x;\n    }\n    else\n    {\n        _1573 = _1565;\n    }\n    float4 _1574;\n    if (_1573)\n    {\n        _1574 = _663_fa_camera_pos_r;\n    }\n    else\n    {\n        _1574 = _663_fa_camera_pos;\n    }\n    float3 _1587 = normalize(_1574.xyz - fa_world_pos);\n    SurfaceInput _1785 = { fa_world_pos, _1772, fa_world_tangent, _1557, fa_vertex_color, _1587, gl_FrontFacing };\n    SurfaceInput param_1 = _1785;\n    SurfaceInput _1793 = { fa_world_pos, _1772, fa_world_tangent, _1557, fa_vertex_color, _1587, gl_FrontFacing };\n    SurfaceInput param_2 = _1793;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1602 = normalize(param_3.normal);\n    float3 _1617 = normalize(float3(dot(fa_pre_r0, _1602), dot(fa_pre_r1, _1602), dot(fa_pre_r2, _1602)));\n    float _1629 = _1617.z;\n    float2 e = _1617.xy / ((abs(_1617.x) + abs(_1617.y)) + abs(_1629)).xx;\n    if (_1629 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1672 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1679;\n    if (_1672)\n    {\n        _1679 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1679 = _1672;\n    }\n    if (_1679)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 336,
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 5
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _414_fa_skin_info : packoffset(c0);\n    float4 _414_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _851_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _851_fa_vel_prev_vp : packoffset(c4);\n    float4 _851_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nint fa_morph_header()\n{\n    int param = int(_414_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _423 = fa_morph_header();\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (gl_VertexIndex >= _442)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + gl_VertexIndex) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1133 = { mul(float4(position, 1.0f), model).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1133;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _127 = _119_fa_stereo.x > 0.5f;\n    bool _137;\n    if (_127)\n    {\n        _137 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119_fa_view_proj;\n    }\n    return _139;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _155 = _119_fa_retro.x > 0.0f;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0f;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / _179.xx) * _175) + 0.5f.xx) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _203;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (gl_VertexIndex >= _652)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + gl_VertexIndex) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _700.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _736 = int(_414_fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1140 = _870.world_pos;\n    float4 _880 = float4(_1140, 1.0f);\n    fa_world_pos = _1140;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = mul(_880, fa_view_proj_eye());\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_880, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_880, _851_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1140 + mul(_967, fa_prev_model()).xyz) - mul(_967, model).xyz, 1.0f), _851_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_116",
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
            "inst_name": "_824",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n    float4 _108_fa_wind_a : packoffset(c14);\n    float4 _108_fa_wind_b : packoffset(c15);\n    row_major float4x4 _108_fa_view_proj_r : packoffset(c16);\n    float4 _108_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _403_fa_skin_info : packoffset(c0);\n    float4 _403_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _883_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _883_fa_vel_prev_vp : packoffset(c4);\n    float4 _883_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _415 = int(_403_fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = asfloat(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0f) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0f)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0f))\n        {\n            float4 _548 = total.xxxx;\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _108_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1169 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1169;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _115 = _108_fa_stereo.x > 0.5f;\n    bool _125;\n    if (_115)\n    {\n        _125 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108_fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108_fa_view_proj;\n    }\n    return _127;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _143 = _108_fa_retro.x > 0.0f;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0f;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108_fa_retro.x * _108_fa_retro.y, _108_fa_retro.x) * 0.5f;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / _167.xx) * _163) + 0.5f.xx) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _191;\n    if (_108_fa_retro.z > 0.5f)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _633 = int(_403_fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = asfloat(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0f) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0f)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0f))\n        {\n            float4 _765 = total.xxxx;\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1071, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1176 = _902.world_pos;\n    float4 _912 = float4(_1176, 1.0f);\n    fa_world_pos = _1176;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = mul(_912, fa_view_proj_eye());\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_912, _108_fa_light_vp).z;\n    fa_pre_r0 = float3(_108_fa_light_vp[0].x, _108_fa_light_vp[1].x, _108_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108_fa_light_vp[0].y, _108_fa_light_vp[1].y, _108_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108_fa_light_vp[0].z, _108_fa_light_vp[1].z, _108_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_912, _883_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1176 + mul(_1000, fa_prev_model()).xyz) - mul(_1000, model).xyz, 1.0f), _883_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1131, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 336,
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _143_fa_view_proj : packoffset(c0);\n    row_major float4x4 _143_fa_light_vp : packoffset(c4);\n    float4 _143_fa_uv_scale : packoffset(c8);\n    float4 _143_fa_time : packoffset(c9);\n    float4 _143_fa_lm_so : packoffset(c10);\n    float4 _143_fa_retro : packoffset(c11);\n    float4 _143_fa_weather : packoffset(c12);\n    float4 _143_fa_weather2 : packoffset(c13);\n    float4 _143_fa_wind_a : packoffset(c14);\n    float4 _143_fa_wind_b : packoffset(c15);\n    row_major float4x4 _143_fa_view_proj_r : packoffset(c16);\n    float4 _143_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _438_fa_skin_info : packoffset(c0);\n    float4 _438_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1329_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1329_fa_vel_prev_vp : packoffset(c4);\n    float4 _1329_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nint fa_morph_header()\n{\n    int param = int(_438_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _906 = fa_morph_header();\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (gl_VertexIndex >= _925)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + gl_VertexIndex) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _450 = int(_438_fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = asfloat(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0f) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0f)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0f))\n        {\n            float4 _583 = total.xxxx;\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _143_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1635 = { mul(float4(position, 1.0f), model).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1635;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _150 = _143_fa_stereo.x > 0.5f;\n    bool _160;\n    if (_150)\n    {\n        _160 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143_fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143_fa_view_proj;\n    }\n    return _162;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _178 = _143_fa_retro.x > 0.0f;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0f;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143_fa_retro.x * _143_fa_retro.y, _143_fa_retro.x) * 0.5f;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / _202.xx) * _198) + 0.5f.xx) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _226;\n    if (_143_fa_retro.z > 0.5f)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _668 = int(_438_fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = asfloat(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0f) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0f)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0f))\n        {\n            float4 _800 = total.xxxx;\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (gl_VertexIndex >= _1135)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + gl_VertexIndex) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1183.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1219 = int(_438_fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1516, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1642 = _1348.world_pos;\n    float4 _1358 = float4(_1642, 1.0f);\n    fa_world_pos = _1642;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = mul(_1358, fa_view_proj_eye());\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1358, _143_fa_light_vp).z;\n    fa_pre_r0 = float3(_143_fa_light_vp[0].x, _143_fa_light_vp[1].x, _143_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143_fa_light_vp[0].y, _143_fa_light_vp[1].y, _143_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143_fa_light_vp[0].z, _143_fa_light_vp[1].z, _143_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1358, _1329_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1642 + mul(_1445, fa_prev_model()).xyz) - mul(_1445, model).xyz, 1.0f), _1329_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1525 = int(fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1601, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_140",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_410",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1302",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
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
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 8,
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
