{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6369[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _713_fa_camera_pos : packoffset(c0);\n    float4 _713_fa_ambient : packoffset(c1);\n    float4 _713_fa_base_color : packoffset(c2);\n    float4 _713_fa_emissive : packoffset(c3);\n    float4 _713_fa_model_emissive : packoffset(c4);\n    float4 _713_fa_pbr : packoffset(c5);\n    float4 _713_fa_maps : packoffset(c6);\n    float4 _713_fa_fog : packoffset(c7);\n    float4 _713_fa_fog_b : packoffset(c8);\n    float4 _713_fa_fog_c : packoffset(c9);\n    float4 _713_fa_counts : packoffset(c10);\n    float4 _713_fa_env_sky : packoffset(c11);\n    float4 _713_fa_env_horizon : packoffset(c12);\n    float4 _713_fa_time : packoffset(c13);\n    float4 _713_fa_cl_vpx : packoffset(c14);\n    float4 _713_fa_cl_vpy : packoffset(c15);\n    float4 _713_fa_cl_vpw : packoffset(c16);\n    float4 _713_fa_cl_fwd : packoffset(c17);\n    float4 _713_fa_cl_grid : packoffset(c18);\n    float4 _713_fa_cl_info : packoffset(c19);\n    float4 _713_fa_layers_a : packoffset(c20);\n    float4 _713_fa_layers_b : packoffset(c21);\n    float4 _713_fa_layers_c : packoffset(c22);\n    float4 _713_fa_layers_d : packoffset(c23);\n    float4 _713_fa_ct_a : packoffset(c24);\n    float4 _713_fa_ct_b : packoffset(c25);\n    float4 _713_fa_ct_vpx : packoffset(c26);\n    float4 _713_fa_ct_vpy : packoffset(c27);\n    float4 _713_fa_ct_vpw : packoffset(c28);\n    float4 _713_fa_ct_fwd : packoffset(c29);\n    float4 _713_fa_tr_a : packoffset(c30);\n    float4 _713_fa_tr_b : packoffset(c31);\n    float4 _713_fa_probe_sh[9] : packoffset(c32);\n    float4 _713_fa_atlas : packoffset(c41);\n    float4 _713_fa_rpa_tile : packoffset(c42);\n    float4 _713_fa_rpa_pos : packoffset(c43);\n    float4 _713_fa_rpa_bx : packoffset(c44);\n    float4 _713_fa_rpa_by : packoffset(c45);\n    float4 _713_fa_rpa_bz : packoffset(c46);\n    float4 _713_fa_rpb_tile : packoffset(c47);\n    float4 _713_fa_rpb_pos : packoffset(c48);\n    float4 _713_fa_rpb_bx : packoffset(c49);\n    float4 _713_fa_rpb_by : packoffset(c50);\n    float4 _713_fa_rpb_bz : packoffset(c51);\n    float4 _713_fa_gi : packoffset(c52);\n    float4 _713_fa_gi_px : packoffset(c53);\n    float4 _713_fa_retro : packoffset(c54);\n    float4 _713_fa_retro_b : packoffset(c55);\n    float4 _713_fa_layers_e : packoffset(c56);\n    float4 _713_fa_layers_f : packoffset(c57);\n    float4 _713_fa_leaf_a : packoffset(c58);\n    float4 _713_fa_leaf_b : packoffset(c59);\n    float4 _713_fa_weather : packoffset(c60);\n    float4 _713_fa_weather2 : packoffset(c61);\n    float4 _713_fa_vt[5] : packoffset(c62);\n    float4 _713_fa_weather3 : packoffset(c67);\n    float4 _713_fa_weather4 : packoffset(c68);\n    float4 _713_fa_camera_pos_r : packoffset(c69);\n    float4 _713_fa_stereo_px : packoffset(c70);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2392_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2392_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2392_fa_shadow_info[4] : packoffset(c20);\n    float4 _2392_fa_shadow_split : packoffset(c24);\n    float4 _2392_fa_shadow_cfg : packoffset(c25);\n    float4 _2392_fa_shadow_bias : packoffset(c26);\n    float4 _2392_fa_shadow_eye : packoffset(c27);\n    float4 _2392_fa_shadow_fwd : packoffset(c28);\n    float4 _2392_fa_shadow_lcfg : packoffset(c29);\n    float4 _2392_fa_vsm_win[12] : packoffset(c30);\n    float4 _2392_fa_vsm_ax : packoffset(c42);\n    float4 _2392_fa_vsm_ay : packoffset(c43);\n    float4 _2392_fa_vsm_az : packoffset(c44);\n    float4 _2392_fa_vsm_sel : packoffset(c45);\n    float4 _2392_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8070;\n    if (_713_fa_retro_b.z > 0.5f)\n    {\n        _8070 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8070 = uv;\n    }\n    return _8070;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1654 = _713_fa_cl_info.x < 0.0f;\n    bool _1661;\n    if (!_1654)\n    {\n        _1661 = _713_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1661 = _1654;\n    }\n    bool _1669;\n    if (!_1661)\n    {\n        _1669 = _713_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1669 = _1661;\n    }\n    bool _1676;\n    if (!_1669)\n    {\n        _1676 = _713_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1676 = _1669;\n    }\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = _713_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    if (_1683)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1693 = float4(world_pos, 1.0f);\n    float _1699 = dot(_713_fa_cl_vpw, _1693);\n    if (!(_1699 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1721 = float2(dot(_713_fa_cl_vpx, _1693), dot(_713_fa_cl_vpy, _1693)) / _1699.xx;\n    int _1725 = int(_713_fa_cl_grid.x);\n    int _1729 = int(_713_fa_cl_grid.y);\n    int param = (int(_713_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_713_fa_cl_fwd.xyz, world_pos) + _713_fa_cl_fwd.w, _713_fa_cl_grid.w) / _713_fa_cl_grid.w) * _713_fa_cl_grid.z)), 0, int(_713_fa_cl_info.y) - 1) * _1729) + clamp(int(floor(((_1721.y * 0.5f) + 0.5f) * _713_fa_cl_grid.y)), 0, _1729 - 1)) * _1725)) + clamp(int(floor(((_1721.x * 0.5f) + 0.5f) * _713_fa_cl_grid.x)), 0, _1725 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1805 = fa_cluster_texel(param);\n    return int2(int(_1805.x), int(_1805.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7387 = dot(_713_fa_ct_fwd.xyz, world_pos) + _713_fa_ct_fwd.w;\n    float _7390 = fwidth(_7387);\n    bool _7393 = _713_fa_ct_b.y > 0.5f;\n    bool _7400;\n    if (!_7393)\n    {\n        _7400 = _713_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7400 = _7393;\n    }\n    if (_7400)\n    {\n        fa_rt_slope = min(1.5f * _7390, 0.100000001490116119384765625f * _7387);\n    }\n    fa_cl_ndir = int(_713_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7415 = fa_cluster_lookup(param);\n    fa_cl_slot = _7415.x;\n    fa_cl_local = _7415.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _7648;\n    if (info.x < 0.0f)\n    {\n        _7648 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _7648 = info.x;\n    }\n    int _7659 = int(_7648);\n    int param = _7659 + (level >> 1);\n    float4 _7666 = fa_vt_texel(param);\n    float2 _7671;\n    if ((level & 1) == 0)\n    {\n        _7671 = _7666.xy;\n    }\n    else\n    {\n        _7671 = _7666.zw;\n    }\n    float2 _7689 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _7692 = frac(uv);\n    float2 _7706 = min(floor((_7692 * _7689) * 0.0078125f.xx), ceil(_7689 * 0.0078125f.xx) - 1.0f.xx);\n    int _7722 = (int(_7671.x) + (int(_7706.y) * int(_7671.y))) + int(_7706.x);\n    int param_1 = (_7659 + 8) + (_7722 >> 2);\n    float4 _7730 = fa_vt_texel(param_1);\n    int _7733 = _7722 & 3;\n    float _7737;\n    if (_7733 == 0)\n    {\n        _7737 = _7730.x;\n    }\n    else\n    {\n        float _7745;\n        if (_7733 == 1)\n        {\n            _7745 = _7730.y;\n        }\n        else\n        {\n            float _7753;\n            if (_7733 == 2)\n            {\n                _7753 = _7730.z;\n            }\n            else\n            {\n                _7753 = _7730.w;\n            }\n            _7745 = _7753;\n        }\n        _7737 = _7745;\n    }\n    float _7767 = max(_7737 - 1.0f, 0.0f);\n    float _7772 = floor(_7767 * 0.000244140625f);\n    float _7777 = _7767 - (_7772 * 4096.0f);\n    float _7781 = floor(_7777 * 0.015625f);\n    float2 _7797 = max(floor(info.yz * exp2(-_7772)), 1.0f.xx);\n    return float4((((float2(_7777 - (_7781 * 64.0f), _7781) * 136.0f) + 4.0f.xx) + clamp((_7692 * _7797) - (min(floor(_7706 * exp2(float(level) - _7772)), ceil(_7797 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _7797 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _7850 = dx * info.yz;\n    float2 _7855 = dy * info.yz;\n    float _7859 = dot(_7850, _7850);\n    float _7863 = dot(_7855, _7855);\n    float _7884 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _7893 = clamp((0.5f * log2(max(max(min(_7859, _7863), max(_7859, _7863) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _7884);\n    float _7896 = floor(_7893);\n    weight = _7893 - _7896;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7896);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_7896 + 1.0f, _7884));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _7923 = dx * tap.zw;\n    float2 _7928 = dy * tap.zw;\n    float _7936 = max(length(_7923), length(_7928)) * side;\n    float _7940;\n    if (_7936 > 4.0f)\n    {\n        _7940 = 4.0f / _7936;\n    }\n    else\n    {\n        _7940 = 1.0f;\n    }\n    return float4(_7923 * _7940, _7928 * _7940);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _7982 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _7988 = min(_7982, 128.0f.xx - _7982);\n    float3 _8001 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _8009 = (min(_7988.x, _7988.y) < 2.0f).xxx;\n    return float4(float3(_8009.x ? 0.0f.xxx.x : _8001.x, _8009.y ? 0.0f.xxx.y : _8001.y, _8009.z ? 0.0f.xxx.z : _8001.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8054 = fa_linear_to_srgb(param);\n        c = _8054;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8062 = fa_srgb_to_linear(param_1);\n            c = _8062;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _519;\n    if (i.front_facing)\n    {\n        _519 = i.world_normal;\n    }\n    else\n    {\n        _519 = -i.world_normal;\n    }\n    float3 _543 = normalize(i.world_tangent.xyz - (_519 * dot(_519, i.world_tangent.xyz)));\n    float3 _570 = normalize(((_543 * m.x) + ((cross(_519, _543) * i.world_tangent.w) * m.y)) + (_519 * m.z));\n    float3 _573;\n    if (i.front_facing)\n    {\n        _573 = _570;\n    }\n    else\n    {\n        _573 = -_570;\n    }\n    return _573;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _8199 = ddx(i.uv);\n    float2 _8203 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_713_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _713_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8199;\n        float2 param_3 = _8203;\n        float param_4 = _713_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _8199;\n        float2 param_9 = _8203;\n        float4 param_10 = param_5;\n        float param_11 = _713_fa_vt[0].w;\n        float4 _8243 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8199;\n        float2 param_13 = _8203;\n        float4 param_14 = param_6;\n        float param_15 = _713_fa_vt[0].w;\n        float4 _8254 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _8243.xy, _8243.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _8254.xy, _8254.zw), param_7.xxxx);\n        if (_713_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _713_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _713_fa_env_horizon.w);\n    }\n    float param_19 = _713_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8313 = fa_tex_fix(param_21, param_22);\n    float4 _11736 = base_t;\n    _11736.x = _8313.x;\n    _11736.y = _8313.y;\n    _11736.z = _8313.z;\n    base_t = _11736;\n    float4 _8327 = (_11736 * _713_fa_base_color) * i.vertex_color;\n    float3 _11431 = i.world_normal;\n    float2 _11454 = 0.0f.xx;\n    if (_713_fa_maps.z > 0.5f)\n    {\n        float2 _8347 = ddx(i.uv);\n        float2 _8351 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_713_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _713_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8347;\n            float2 param_26 = _8351;\n            float param_27 = _713_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _8347;\n            float2 param_32 = _8351;\n            float4 param_33 = param_28;\n            float param_34 = _713_fa_vt[1].w;\n            float4 _8390 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8347;\n            float2 param_36 = _8351;\n            float4 param_37 = param_29;\n            float param_38 = _713_fa_vt[1].w;\n            float4 _8401 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _8390.xy, _8390.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _8401.xy, _8401.zw), param_30.xxxx);\n            if (_713_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _713_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _713_fa_env_horizon.w);\n        }\n        float param_42 = _713_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8460 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8460 * 2.0f) - 1.0f.xxx;\n        bool _8467 = _713_fa_layers_f.w > 0.5f;\n        bool _8474;\n        if (_8467)\n        {\n            _8474 = _713_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8474 = _8467;\n        }\n        if (_8474)\n        {\n            _11454 = m.xy;\n        }\n        else\n        {\n            float3 _8483 = m;\n            float2 _8485 = _8483.xy * _713_fa_maps.x;\n            float3 _11745 = _8483;\n            _11745.x = _8485.x;\n            _11745.y = _8485.y;\n            m = _11745;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _11745;\n            _11431 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8499 = ddx(i.uv);\n    float2 _8503 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_713_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _713_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8499;\n        float2 param_51 = _8503;\n        float param_52 = _713_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _8499;\n        float2 param_57 = _8503;\n        float4 param_58 = param_53;\n        float param_59 = _713_fa_vt[2].w;\n        float4 _8542 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8499;\n        float2 param_61 = _8503;\n        float4 param_62 = param_54;\n        float param_63 = _713_fa_vt[2].w;\n        float4 _8553 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _8542.xy, _8542.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _8553.xy, _8553.zw), param_55.xxxx);\n        if (_713_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _713_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _713_fa_env_horizon.w);\n    }\n    float param_67 = _713_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8611 = fa_tex_fix(param_69, param_70);\n    float4 _11749 = mrt;\n    _11749.x = _8611.x;\n    _11749.y = _8611.y;\n    _11749.z = _8611.z;\n    mrt = _11749;\n    float2 _8635 = ddx(i.uv);\n    float2 _8639 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_713_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _713_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8635;\n        float2 param_74 = _8639;\n        float param_75 = _713_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _8635;\n        float2 param_80 = _8639;\n        float4 param_81 = param_76;\n        float param_82 = _713_fa_vt[3].w;\n        float4 _8678 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8635;\n        float2 param_84 = _8639;\n        float4 param_85 = param_77;\n        float param_86 = _713_fa_vt[3].w;\n        float4 _8689 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _8678.xy, _8678.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _8689.xy, _8689.zw), param_78.xxxx);\n        if (_713_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _713_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _713_fa_env_horizon.w);\n    }\n    float param_90 = _713_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8748 = fa_tex_fix(param_92, param_93);\n    float2 _8760 = ddx(i.uv);\n    float2 _8764 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_713_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _713_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8760;\n        float2 param_97 = _8764;\n        float param_98 = _713_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _8760;\n        float2 param_103 = _8764;\n        float4 param_104 = param_99;\n        float param_105 = _713_fa_vt[4].w;\n        float4 _8803 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8760;\n        float2 param_107 = _8764;\n        float4 param_108 = param_100;\n        float param_109 = _713_fa_vt[4].w;\n        float4 _8814 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _8803.xy, _8803.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _8814.xy, _8814.zw), param_101.xxxx);\n        if (_713_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _713_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _713_fa_env_horizon.w);\n    }\n    float param_113 = _713_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8878 = fa_tex_fix(param_115, param_116);\n    float _11436 = _713_fa_layers_a.x;\n    float _11437 = _713_fa_layers_a.y;\n    float _11440 = _713_fa_layers_a.z;\n    float _11439 = _713_fa_layers_b.w;\n    float _11442 = _713_fa_layers_c.x;\n    if (_713_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_713_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11436 *= _8748.y;\n            _11437 *= _8748.z;\n            _11439 *= occ_t.w;\n        }\n        if (_713_fa_layers_c.z > 1.5f)\n        {\n            _11440 *= mrt.x;\n            _11442 *= mrt.w;\n        }\n    }\n    Surface _11481 = { _8327.xyz, _8327.w, _11431, clamp(_713_fa_pbr.x * _8611.z, 0.0f, 1.0f), clamp(_713_fa_pbr.y * _8611.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_713_fa_maps.y * (_8748.x - 1.0f)), _713_fa_emissive.xyz + (_713_fa_model_emissive.xyz * _8878), _11436, _11437, _713_fa_layers_b.xyz, _11439, _11440, _713_fa_layers_a.w, _11442, _713_fa_layers_c.y, _713_fa_layers_d.xyz, _713_fa_tr_a.x, _713_fa_tr_a.y, _713_fa_tr_b.xyz, _713_fa_tr_a.z, _713_fa_layers_e.x, _713_fa_layers_e.y, _713_fa_layers_e.z, _713_fa_layers_f.xyz, _713_fa_layers_e.w, _11454 };\n    return _11481;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1885 = rect.zw - rect.xy;\n    float2 _1889 = _1885 * atlas;\n    float2 _1893 = ddx * _1889;\n    float2 _1897 = ddy * _1889;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1885), clamp(0.5f * log2(max(max(dot(_1893, _1893), dot(_1897, _1897)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1930 = _713_fa_counts.y < 0.5f;\n    bool _1937;\n    if (!_1930)\n    {\n        _1937 = _713_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1937 = _1930;\n    }\n    if (_1937)\n    {\n        return;\n    }\n    float3 _1943 = ddx(world_pos);\n    float3 _1946 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1950 = fa_cluster_texel(param);\n    int _1954 = int(_1950.w);\n    if (_1954 < 1)\n    {\n        return;\n    }\n    int _1964 = int(_713_fa_counts.y + 0.5f);\n    int param_1 = _1964;\n    float4 _1968 = fa_light_texel(param_1);\n    float2 _1971 = _1968.yz;\n    int _1975 = int(_1968.w);\n    int param_2 = _1964 + 1;\n    float4 _1980 = fa_light_texel(param_2);\n    float _1981 = _1980.x;\n    int _1987 = int(_713_fa_counts.w + 0.5f) - 1;\n    int _1991 = int(_1950.z);\n    float3 _2256;\n    for (int k = 0; k < _1954; k++)\n    {\n        int _2004 = _1991 + k;\n        int param_3 = _1975 + (_2004 >> 2);\n        int _2021 = (_1964 + 2) + (int(fa_light_texel(param_3)[_2004 & 3]) * 7);\n        int param_4 = _2021 + 6;\n        float4 _2026 = fa_light_texel(param_4);\n        if (((int(_2026.w + 0.5f) >> _1987) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2021;\n        float4 _2041 = fa_light_texel(param_5);\n        int param_6 = _2021 + 1;\n        float4 _2046 = fa_light_texel(param_6);\n        int param_7 = _2021 + 2;\n        float4 _2051 = fa_light_texel(param_7);\n        float3 _2054 = _2041.xyz;\n        float _2059 = dot(_2054, world_pos) + _2041.w;\n        float3 _2061 = _2046.xyz;\n        float _2066 = dot(_2061, world_pos) + _2046.w;\n        float3 _2068 = _2051.xyz;\n        float _2073 = dot(_2068, world_pos) + _2051.w;\n        bool _2078 = abs(_2059) > 0.5f;\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2066) > 0.5f;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        bool _2094;\n        if (!_2086)\n        {\n            _2094 = abs(_2073) > 0.5f;\n        }\n        else\n        {\n            _2094 = _2086;\n        }\n        if (_2094)\n        {\n            continue;\n        }\n        float _2109 = clamp(dot(geo_normal, normalize(_2068)) * _2026.z, 0.0f, 1.0f);\n        if (_2109 <= 0.0f)\n        {\n            continue;\n        }\n        float _2129 = (clamp((0.5f - abs(_2073)) * 10.0f, 0.0f, 1.0f) * _2109) * _2026.x;\n        float2 _2137 = float2(_2059 + 0.5f, 0.5f - _2066);\n        float2 _2147 = float2(dot(_2054, _1943), dot(_2061, _1943));\n        float2 _2157 = float2(dot(_2054, _1946), dot(_2061, _1946));\n        int param_8 = _2021 + 5;\n        float4 _2162 = fa_light_texel(param_8);\n        int param_9 = _2021 + 3;\n        float4 _2167 = fa_light_texel(param_9);\n        int param_10 = _2021 + 4;\n        float4 _2172 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2162.xyz;\n        bool _2182 = _2167.z > _2167.x;\n        if (_2182)\n        {\n            float4 param_11 = _2167;\n            float2 param_12 = _2137;\n            float2 param_13 = _1971;\n            float2 param_14 = _2147;\n            float2 param_15 = _2157;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1981 > 0.5f) && (_1981 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2208 = fa_dc_to_linear(param_16);\n                float4 _11532 = tx;\n                _11532.x = _2208.x;\n                _11532.y = _2208.y;\n                _11532.z = _2208.z;\n                tx = _11532;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2129 * tex_a) * _2162.w, 0.0f, 1.0f).xxx);\n        if (_2172.z > _2172.x)\n        {\n            float4 param_17 = _2172;\n            float2 param_18 = _2137;\n            float2 param_19 = _1971;\n            float2 param_20 = _2147;\n            float2 param_21 = _2157;\n            float4 _2252 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1981 > 1.5f)\n            {\n                float3 param_22 = _2252.xyz;\n                float3 _2262 = fa_dc_to_srgb(param_22);\n                _2256 = _2262;\n            }\n            else\n            {\n                _2256 = _2252.xyz;\n            }\n            float3 _2271 = (_2256 * 2.0f) - 1.0f.xxx;\n            float2 _2276 = _2271.xy * _2026.y;\n            float3 _2298 = (normalize(_2054) * _2276.x) + (normalize(_2061) * _2276.y);\n            float3 _2301 = normalize(normal);\n            normal = normalize(lerp(_2301, normalize((_2301 * max(_2271.z, 0.0500000007450580596923828125f)) + (_2298 - (_2301 * dot(_2301, _2298)))), clamp(_2129 * (_2182 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9209 = ix < org.x;\n    bool _9218;\n    if (!_9209)\n    {\n        _9218 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9218 = _9209;\n    }\n    bool _9226;\n    if (!_9218)\n    {\n        _9226 = iz < org.y;\n    }\n    else\n    {\n        _9226 = _9218;\n    }\n    bool _9235;\n    if (!_9226)\n    {\n        _9235 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9235 = _9226;\n    }\n    if (_9235)\n    {\n        return 0.0f;\n    }\n    int _9245 = ((ix & 31) * 32) + (iz & 31);\n    int _9250 = base + (_9245 >> 2);\n    float4 _9261 = fa_light_tex.Load(int3(int2(_9250 & 1023, _9250 >> 10), 0));\n    int _9264 = _9245 & 3;\n    float _9268;\n    if (_9264 == 0)\n    {\n        _9268 = _9261.x;\n    }\n    else\n    {\n        float _9276;\n        if (_9264 == 1)\n        {\n            _9276 = _9261.y;\n        }\n        else\n        {\n            float _9284;\n            if (_9264 == 2)\n            {\n                _9284 = _9261.z;\n            }\n            else\n            {\n                _9284 = _9261.w;\n            }\n            _9276 = _9284;\n        }\n        _9268 = _9276;\n    }\n    return float(y < (_9268 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_713_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9314 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9319 = _9314.xz - 0.5f.xx;\n    float2 _9322 = floor(_9319);\n    float2 _9326 = _9319 - _9322;\n    int _9330 = int(_9322.x);\n    int _9334 = int(_9322.y);\n    int _9338 = int(_713_fa_weather3.x);\n    int2 _9346 = int2(int(_713_fa_weather3.y), int(_713_fa_weather3.z));\n    int param = _9330;\n    int param_1 = _9334;\n    float _9354 = _9314.y;\n    float param_2 = _9354;\n    int param_3 = _9338;\n    int2 param_4 = _9346;\n    int _9362 = _9330 + 1;\n    int param_5 = _9362;\n    int param_6 = _9334;\n    float param_7 = _9354;\n    int param_8 = _9338;\n    int2 param_9 = _9346;\n    int _9376 = _9334 + 1;\n    int param_10 = _9330;\n    int param_11 = _9376;\n    float param_12 = _9354;\n    int param_13 = _9338;\n    int2 param_14 = _9346;\n    int param_15 = _9362;\n    int param_16 = _9376;\n    float param_17 = _9354;\n    int param_18 = _9338;\n    int2 param_19 = _9346;\n    float _9406 = _9326.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9406), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9406), _9326.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _713_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8996 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9006 = _8996 + dot(_8996, _8996.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9006.x + _9006.y) * _9006.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9020 = floor(p);\n    float2 _9023 = frac(p);\n    float2 _9031 = (_9023 * _9023) * (3.0f.xx - (_9023 * 2.0f));\n    float2 _9036 = mod(_9020, period.xx);\n    float2 _9043 = mod(_9020 + 1.0f.xx, period.xx);\n    float2 param = _9036;\n    float2 param_1 = float2(_9043.x, _9036.y);\n    float _9055 = _9031.x;\n    float2 param_2 = float2(_9036.x, _9043.y);\n    float2 param_3 = _9043;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9055), lerp(fa_hash21(param_2), fa_hash21(param_3), _9055), _9031.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9098 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9098 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9106 = xz * 3.0f;\n    float2 _9112 = mod(floor(_9106), 3840.0f.xx);\n    float2 param = _9112 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9130 = frac(_9106) - 0.5f.xx;\n    float2 param_1 = _9112 + 3.0f.xx;\n    float2 param_2 = _9112 + 29.0f.xx;\n    float2 _9148 = _9130 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9112 + 17.0f.xx;\n    float _9160 = frac((_713_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9163 = length(_9148);\n    float _9168 = _9163 - (_9160 * 0.3499999940395355224609375f);\n    return (_9148 / max(_9163, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9168 * 70.0f) * (((1.0f - _9160) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9168)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9130.x), abs(_9130.y))))) * _9098);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9422 = clamp(_713_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9422;\n    float _9426 = clamp(_713_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9426;\n    float _9430 = clamp(_713_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9430;\n    if (((_9422 <= 0.0f) && (_9426 <= 0.0f)) && (_9430 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9448 = 1.0f - fa_shelter(param);\n    float _9450 = wet;\n    float _9451 = _9450 * _9448;\n    wet = _9451;\n    float _9453 = snow;\n    float _9454 = _9453 * _9448;\n    snow = _9454;\n    float _9456 = pud;\n    float _9457 = _9456 * _9448;\n    pud = _9457;\n    if (((_9451 <= 0.0f) && (_9454 <= 0.0f)) && (_9457 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9472 = s.normal;\n    float _9476 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9472).y);\n    float _9479 = s.metallic;\n    float _9481 = 1.0f - clamp(_9479, 0.0f, 1.0f);\n    float _9485 = 1.0f - _9476;\n    float _9486 = wet * _9485;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9486) * _9481));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9486);\n    float _9509 = (0.300000011920928955078125f * _9486) * _9481;\n    if (_9509 > s.clearcoat)\n    {\n        s.clearcoat = _9509;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9522;\n    if (pud > 0.0f)\n    {\n        _9522 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9522 = 0.0f;\n    }\n    if (_9522 > 0.0f)\n    {\n        float2 _9540 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9540 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9540 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9574 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9522) * _9485;\n        if (_9574 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9574.xxx);\n            float _9589 = clamp(_713_fa_weather2.x, 0.0f, 1.0f);\n            if (_9589 > 0.0f)\n            {\n                float2 param_5 = _9540;\n                float param_6 = _9589;\n                float param_7 = fa_footprint;\n                float2 _9601 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9601.x, 0.0f, _9601.y) * _9574);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9574));\n            s.metallic *= (1.0f - _9574);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9574);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9574);\n            s.clearcoat = max(s.clearcoat, _9574);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_713_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9476 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9485;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9476);\n    s.clearcoat *= _9485;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5513_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5513_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_713_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5454 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5454;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_713_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6106 = (1.0f - _713_fa_rpa_tile.w) - _713_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6111 = _713_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6106 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6111)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _713_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6106;\n            }\n        }\n        else\n        {\n            amb = _713_fa_ambient.xyz * _6106;\n        }\n    }\n    bool _6161 = _713_fa_rpa_tile.w > 0.0f;\n    if (_6161)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _713_fa_rpa_tile.xy;\n            float param_4 = _713_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _713_fa_rpa_tile.w);\n        }\n    }\n    bool _6192 = _713_fa_rpb_tile.w > 0.0f;\n    if (_6192)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _713_fa_rpb_tile.xy;\n            float param_7 = _713_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _713_fa_rpb_tile.w);\n        }\n    }\n    if ((_6111 || _6161) || _6192)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5474 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5477 = _5474.x;\n    float _5479 = _5474.z;\n    float2 e = float2(_5477, _5479);\n    if (_5474.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5479)) * ((_5477 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5477)) * ((_5479 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9690 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9695 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9700 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9705 = fa_light_texel(param_3);\n    bool _9708 = _9705.z < 0.5f;\n    bool _9716;\n    if (!_9708)\n    {\n        _9716 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9716 = _9708;\n    }\n    if (_9716)\n    {\n        return 0.0f.xxx;\n    }\n    float _9723 = max(_9690.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9726 = _9695.xyz;\n    float3 _9730 = _9690.xyz;\n    float3 _9734 = (fa_world_pos - _9730) / _9723.xxx;\n    float3 _9743 = min(_9734 + 0.5f.xxx, (_9726 - 0.5f.xxx) - _9734);\n    float _9752 = min(_9743.x, min(_9743.y, _9743.z));\n    if (!(_9752 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9767 = _9726 - 1.0f.xxx;\n    float3 _9768 = clamp(_9734, 0.0f.xxx, _9767);\n    float3 _9776 = min(floor(_9768), max(_9726 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9780 = _9768 - _9776;\n    float3 _9791 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9723));\n    int _9796 = int(_9700.y + 0.5f);\n    float _9801 = 0.3257350027561187744140625f * n.y;\n    float _9805 = 0.3257350027561187744140625f * n.z;\n    float _9809 = 0.3257350027561187744140625f * n.x;\n    float _9816 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9823 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9832 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9839 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9852 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9859 = 8 + int(_9705.w);\n    float _9886;\n    float _9899;\n    float _9913;\n    for (int k = 0; k < _9859; k++)\n    {\n        float _9872 = float(k & 1);\n        float _9876 = float((k >> 1) & 1);\n        float _9880 = float((k >> 2) & 1);\n        if (_9872 > 0.5f)\n        {\n            _9886 = _9780.x;\n        }\n        else\n        {\n            _9886 = 1.0f - _9780.x;\n        }\n        if (_9876 > 0.5f)\n        {\n            _9899 = _9780.y;\n        }\n        else\n        {\n            _9899 = 1.0f - _9780.y;\n        }\n        if (_9880 > 0.5f)\n        {\n            _9913 = _9780.z;\n        }\n        else\n        {\n            _9913 = 1.0f - _9780.z;\n        }\n        float _9923 = (_9886 * _9899) * _9913;\n        if (!(_9923 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9936 = min(_9776 + float3(_9872, _9876, _9880), _9767);\n        int _9956 = int(((_9700.x + _9936.x) + (_9695.x * (_9936.y + (_9695.y * _9936.z)))) + 0.5f);\n        float2 _9970 = float2(float(_9956 % _9796) * 10.0f, 1024.0f + (float(_9956 / _9796) * 11.0f));\n        float2 param_4 = _9970 + float2(9.5f, 10.5f);\n        float4 _9978 = fa_gi_fetch(param_4);\n        bool _9981 = _9978.y < 0.5f;\n        bool _9990;\n        if (!_9981)\n        {\n            _9990 = _9978.x > _9705.y;\n        }\n        else\n        {\n            _9990 = _9981;\n        }\n        if (_9990)\n        {\n            continue;\n        }\n        float3 _10002 = _9791 - (_9730 + (_9936 * _9723));\n        float _10005 = length(_10002);\n        float3 _10011 = _10002 / max(_10005, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10021 = max(9.9999997473787516355514526367188e-05f, (dot(-_10011, n) + 1.0f) * 0.5f);\n        float w = _9923 * (_10021 * _10021);\n        float3 param_5 = _10011;\n        float2 param_6 = (_9970 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10040 = fa_gi_fetch(param_6);\n        float _10047 = _10005 / max(_9700.z, 9.9999997473787516355514526367188e-05f);\n        float _10050 = _10040.x;\n        if (_10047 > _10050)\n        {\n            float _10063 = max(_10040.y - (_10050 * _10050), 0.0f);\n            float _10068 = _10047 - _10050;\n            float _10077 = _10063 / max(_10063 + (_10068 * _10068), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10077 * _10077) * _10077);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9970 + float2(0.5f, 10.5f);\n        float2 param_8 = _9970 + float2(1.5f, 10.5f);\n        float2 param_9 = _9970 + float2(2.5f, 10.5f);\n        float2 param_10 = _9970 + float2(3.5f, 10.5f);\n        float2 param_11 = _9970 + float2(4.5f, 10.5f);\n        float2 param_12 = _9970 + float2(5.5f, 10.5f);\n        float2 param_13 = _9970 + float2(6.5f, 10.5f);\n        float2 param_14 = _9970 + float2(7.5f, 10.5f);\n        float2 param_15 = _9970 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9801)) + (fa_gi_fetch(param_9).xyz * _9805)) + (fa_gi_fetch(param_10).xyz * _9809)) + (fa_gi_fetch(param_11).xyz * _9816)) + (fa_gi_fetch(param_12).xyz * _9823)) + (fa_gi_fetch(param_13).xyz * _9832)) + (fa_gi_fetch(param_14).xyz * _9839)) + (fa_gi_fetch(param_15).xyz * _9852)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9752 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10202;\n    if (_713_fa_gi.z > 0.5f)\n    {\n        _10202 = _9705.x;\n    }\n    else\n    {\n        _10202 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9700.w * _10202);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _10223 = _713_fa_stereo_px.x > 0.0f;\n    bool _10231;\n    if (_10223)\n    {\n        _10231 = gl_FragCoord.x >= _713_fa_stereo_px.x;\n    }\n    else\n    {\n        _10231 = _10223;\n    }\n    float4 _10232;\n    if (_10231)\n    {\n        _10232 = _713_fa_camera_pos_r;\n    }\n    else\n    {\n        _10232 = _713_fa_camera_pos;\n    }\n    float3 _10244 = normalize(_10232.xyz - fa_world_pos);\n    int _10249 = int(_713_fa_gi.x + 0.5f);\n    int _10254 = int(_713_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10254) && (k < 8); k++)\n    {\n        int param = _10249 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10244;\n        float3 _10279 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10284 = param_3 * left;\n        acc += (_10279 * _10284);\n        left -= _10284;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_713_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10313 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10313;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_713_fa_gi_px.x > 0.5f)\n    {\n        float4 _10354 = float4(fa_world_pos, 1.0f);\n        float2 _10373 = float2(dot(_713_fa_ct_vpx, _10354), dot(_713_fa_ct_vpy, _10354)) / max(dot(_713_fa_ct_vpw, _10354), 9.9999997473787516355514526367188e-05f).xx;\n        float _10382;\n        if (_713_fa_ct_a.y > 0.5f)\n        {\n            _10382 = (_10373.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10382 = 0.5f - (_10373.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10373.x * 0.5f) + 0.5f, _10382) * _713_fa_ct_a.zw), int2(0, 0), int2(_713_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_713_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _713_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_713_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6294 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6302 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6305 = int(_6294);\n    int _6308 = int(_6302);\n    float _6318 = _6302 - float(_6308);\n    int _6373 = (_6305 * 9) + _6308;\n    int _6393 = ((_6305 + 1) * 9) + _6308;\n    return lerp(lerp(_6369[_6373], _6369[_6373 + 1], _6318), lerp(_6369[_6393], _6369[_6393 + 1], _6318), _6294 - float(_6305));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11255 = false;\n    float _11256 = 1.0f;\n    float _11257 = 1.0f;\n    float _11258 = 1.0f;\n    float _11259 = 0.0f;\n    float _11260 = 0.0f;\n    float _11261 = 0.0f;\n    float _11262 = 0.0f;\n    float _11264 = 1.0f;\n    bool _11265 = false;\n    float3 _11266 = 0.0f.xxx;\n    float _11267 = 1.0f;\n    float _11268 = 1.0f;\n    float _11269 = 1.0f;\n    float _11270 = 0.0f;\n    float _11271 = 0.0f;\n    float3 _11272 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11273 = float3(0.0f, 0.0f, 1.0f);\n    float _11274 = 1.0f;\n    float _11275 = 1.0f;\n    bool _11276 = false;\n    float _11277 = 0.0f;\n    float3 _11278 = float3(1.0f, 0.0f, 0.0f);\n    float _11279 = 0.0f;\n    float _11280 = 0.0f;\n    float3 _11281 = 1.0f.xxx;\n    float _11282 = 0.0f;\n    float _6452 = clamp(s.specular, 0.0f, 1.0f);\n    float _6456 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6461 = (_6452 != 1.0f) || (_6456 != 1.5f);\n    bool _6469;\n    if (!_6461)\n    {\n        _6469 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6469 = _6461;\n    }\n    if (_6469)\n    {\n        float _6477 = (_6456 - 1.0f) / (_6456 + 1.0f);\n        f0 = lerp(min((_6477 * _6477).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6452, s.albedo, metallic.xxx);\n        _11256 = lerp(_6452, 1.0f, metallic);\n        _11255 = true;\n    }\n    float _6504 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6504 > 0.0f)\n    {\n        float _6512 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11259 = _6504;\n        _11260 = _6512;\n        float _6519 = _6512 * _6512;\n        _11261 = _6519;\n        _11262 = _6519 * _6519;\n        float _6531 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11264 = _6531;\n        _11257 = 1.0f - (_6504 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6531, 0.0f, 1.0f), 5.0f))));\n        _11255 = true;\n    }\n    float3 _6550 = max(s.sheen_color, 0.0f.xxx);\n    float _6559 = max(_6550.x, max(_6550.y, _6550.z));\n    if (_6559 > 0.0f)\n    {\n        float _6567 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11265 = true;\n        _11266 = _6550;\n        _11267 = _6567;\n        _11268 = _6567 * _6567;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6567;\n        float _6584 = fa_sheen_albedo(param, param_1);\n        _11270 = _6584;\n        _11269 = 1.0f - min(_6559 * _6584, 1.0f);\n        _11255 = true;\n    }\n    _11258 = _11257 * _11269;\n    float _6603 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6603 != 0.0f)\n    {\n        float3 _6618 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6618;\n        if (dot(_6618, _6618) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6630 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6630.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6630.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6630.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6634 = t;\n        float3 _6635 = normalize(_6634);\n        t = _6635;\n        float3 _6660 = normalize((_6635 * cos(s.anisotropy_rotation)) + ((cross(n, _6635) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11272 = _6660;\n        _11273 = cross(n, _6660);\n        float _6670 = roughness * roughness;\n        float _6676 = lerp(_6670, 1.0f, _6603 * _6603);\n        bool _6678 = _6603 > 0.0f;\n        _11274 = _6678 ? _6676 : _6670;\n        _11275 = _6678 ? _6670 : _6676;\n        _11271 = _6603;\n        _11255 = true;\n    }\n    float _6695 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6695 > 0.0f)\n    {\n        float3 _6710 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6710;\n        if (dot(_6710, _6710) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6721 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6721.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6721.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6721.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6725 = t_1;\n        float3 _6726 = normalize(_6725);\n        t_1 = _6726;\n        float3 _6735 = cross(n, _6726) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11278 = normalize((t_1 * s.hair_flow.x) + (_6735 * s.hair_flow.y));\n        }\n        else\n        {\n            _11278 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6735 * sin(s.anisotropy_rotation)));\n        }\n        _11276 = true;\n        _11277 = _6695;\n        _11279 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11280 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11281 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11282 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6695;\n        _11255 = true;\n    }\n    FaLayers _11311 = { _11255, _11256, _11257, _11258, _11259, _11260, _11261, _11262, i.world_normal, _11264, _11265, _11266, _11267, _11268, _11269, _11270, _11271, _11272, _11273, _11274, _11275, _11276, _11277, _11278, _11279, _11280, _11281, _11282 };\n    return _11311;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6258 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6261 = _6258.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6261 * _6261, exp2((-9.27999973297119140625f) * ndv)) * _6261) + _6258.y)) + _6258.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5693 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5700 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5707 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5713 = dot(bx.xyz, d);\n    float _5717 = dot(by.xyz, d);\n    float _5721 = dot(bz.xyz, d);\n    float _5727;\n    if (_5713 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5727 = (1.0f - _5693) / _5713;\n    }\n    else\n    {\n        float _5741;\n        if (_5713 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5741 = ((-1.0f) - _5693) / _5713;\n        }\n        else\n        {\n            _5741 = 1000000015047466219876688855040.0f;\n        }\n        _5727 = _5741;\n    }\n    float tx = _5727;\n    float _5758;\n    if (_5717 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5758 = (1.0f - _5700) / _5717;\n    }\n    else\n    {\n        float _5771;\n        if (_5717 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5771 = ((-1.0f) - _5700) / _5717;\n        }\n        else\n        {\n            _5771 = 1000000015047466219876688855040.0f;\n        }\n        _5758 = _5771;\n    }\n    float ty = _5758;\n    float _5787;\n    if (_5721 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5787 = (1.0f - _5707) / _5721;\n    }\n    else\n    {\n        float _5800;\n        if (_5721 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5800 = ((-1.0f) - _5707) / _5721;\n        }\n        else\n        {\n            _5800 = 1000000015047466219876688855040.0f;\n        }\n        _5787 = _5800;\n    }\n    float _5812 = tx;\n    float _5815 = (_5812 > 0.0f) ? _5812 : 1000000015047466219876688855040.0f;\n    tx = _5815;\n    float _5816 = ty;\n    float _5819 = (_5816 > 0.0f) ? _5816 : 1000000015047466219876688855040.0f;\n    ty = _5819;\n    float _5829 = min(_5815, min(_5819, (_5787 > 0.0f) ? _5787 : 1000000015047466219876688855040.0f));\n    if (_5829 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5845 = (fa_world_pos + (d * _5829)) - posw.xyz;\n    float3 _5850;\n    if (dot(_5845, _5845) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5850 = normalize(_5845);\n    }\n    else\n    {\n        _5850 = d;\n    }\n    return _5850;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5526;\n    if (lv == 0)\n    {\n        _5526 = 0.0f;\n    }\n    else\n    {\n        _5526 = res + 2.0f;\n    }\n    float _5536;\n    if (lv == 0)\n    {\n        _5536 = 0.0f;\n    }\n    else\n    {\n        _5536 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5526, _5536)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5582;\n    if (res > 64.5f)\n    {\n        _5582 = 5.0f;\n    }\n    else\n    {\n        _5582 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5597 = clamp(rough, 0.0f, 1.0f) * (_5582 - 1.0f);\n    int _5604 = int(min(floor(_5597), _5582 - 2.0f));\n    float _5609 = _5597 - float(_5604);\n    float3 param = d;\n    float2 _5613 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5604;\n    float2 param_4 = _5613;\n    float3 _5623 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5609 < 0.00200000009499490261077880859375f)\n    {\n        return _5623;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5604 + 1;\n    float2 param_8 = _5613;\n    return lerp(_5623, fa_probe_level(param_5, param_6, param_7, param_8), _5609.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5876 = (1.0f - _713_fa_rpa_tile.w) - _713_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5880 = _5876 > 0.0005000000237487256526947021484375f;\n    bool _5886;\n    if (_5880)\n    {\n        _5886 = _713_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5886 = _5880;\n    }\n    if (_5886)\n    {\n        float _5892 = rough * rough;\n        float _5921 = 0.60000002384185791015625f * _5892;\n        outc = lerp(lerp(_713_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_713_fa_env_horizon.xyz, _713_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5892)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5921, 0.0500000007450580596923828125f + _5921, d.y).xxx), ((_713_fa_env_sky.xyz + _713_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5892 * 0.60000002384185791015625f).xxx) * _5876;\n    }\n    float4 _5985;\n    float4 _6006;\n    float4 _6020;\n    float4 _6034;\n    float4 _6048;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _713_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5876;\n        bool _5975;\n        if (_5880)\n        {\n            _5975 = _713_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5975 = _5880;\n        }\n        bool run = _5975;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5985 = _713_fa_rpa_tile;\n            }\n            else\n            {\n                _5985 = _713_fa_rpb_tile;\n            }\n            origin = _5985.xy;\n            res = _5985.z;\n            wgt = _5985.w;\n            run = _5985.w > 0.0f;\n            if (t == 1)\n            {\n                _6006 = _713_fa_rpa_pos;\n            }\n            else\n            {\n                _6006 = _713_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6020 = _713_fa_rpa_bx;\n            }\n            else\n            {\n                _6020 = _713_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6034 = _713_fa_rpa_by;\n            }\n            else\n            {\n                _6034 = _713_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6048 = _713_fa_rpa_bz;\n            }\n            else\n            {\n                _6048 = _713_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6006;\n                float4 param_2 = _6020;\n                float4 param_3 = _6034;\n                float4 param_4 = _6048;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6814 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6814, _6814) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6814), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6842;\n            if (L.aniso >= 0.0f)\n            {\n                _6842 = L.b;\n            }\n            else\n            {\n                _6842 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6842, v), _6842), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6873 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6873.x) + (L.f90.xxx * _6873.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6943 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6943.x) + _6943.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6994 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6998 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _7009 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7009;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6994;\n    float param_5 = _6998;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6994.xxx);\n    FaLayers _7026 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7026;\n    float3 param_8 = _7009;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6998;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_713_fa_cl_info.x) + int(_713_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_713_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7320;\n    if (fa_lm.z > 0.5f)\n    {\n        _7320 = 0.0f;\n    }\n    else\n    {\n        _7320 = 1.0f - clamp(_713_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7333 = _713_fa_gi_px.y > 0.5f;\n    if ((_7320 >= 1.0f) && (!_7333))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7348 = fa_light_texel(param_1);\n    bool _7363;\n    if (_7333)\n    {\n        _7363 = (int(_7348.y + 0.5f) & (int(_713_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7363 = _7333;\n    }\n    if (_7363)\n    {\n        return 0.0f;\n    }\n    bool _7368 = _7320 < 1.0f;\n    bool _7374;\n    if (_7368)\n    {\n        _7374 = _7348.w > 0.5f;\n    }\n    else\n    {\n        _7374 = _7368;\n    }\n    return _7374 ? _7320 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _881 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _894 = (c - (ru * hx)) - p;\n        float3 _900 = ru * (2.0f * hx);\n        float _906 = max(dot(_900, _900), 9.9999999392252902907785028219223e-09f);\n        float _910 = dot(_894, _900);\n        float t = clamp((-_910) / _906, 0.0f, 1.0f);\n        if (_881)\n        {\n            float _925 = dot(r, _900);\n            float _931 = _906 - (_925 * _925);\n            if (abs(_931) > (9.9999997473787516355514526367188e-06f * _906))\n            {\n                t = clamp(((dot(r, _894) * _925) - _910) / _931, 0.0f, 1.0f);\n            }\n        }\n        return (p + _894) + (_900 * t);\n    }\n    float3 q = p;\n    float _963 = dot(r, axis);\n    bool _971;\n    if (_881)\n    {\n        _971 = abs(_963) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _971 = _881;\n    }\n    if (_971)\n    {\n        float _981 = dot(c - p, axis) / _963;\n        if (_981 > 0.0f)\n        {\n            q = p + (r * _981);\n        }\n    }\n    float3 _994 = q - c;\n    float2 xy = float2(dot(_994, ru), dot(_994, uu));\n    if (shape > 0.5f)\n    {\n        float _1009 = length(xy);\n        if (_1009 > hx)\n        {\n            xy *= (hx / _1009);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _761_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _761_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _800 = dot(d, right);\n    float _804 = dot(d, up);\n    float _815;\n    if (((_800 * _800) + (_804 * _804)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _815 = atan2(_804, _800) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _815 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_815 - floor(_815)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _585 = abs(d);\n    float _587 = _585.x;\n    float _589 = _585.y;\n    bool _590 = _587 >= _589;\n    bool _598;\n    if (_590)\n    {\n        _598 = _587 >= _585.z;\n    }\n    else\n    {\n        _598 = _590;\n    }\n    int _599;\n    if (_598)\n    {\n        _599 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _613;\n        if (_589 >= _585.z)\n        {\n            _613 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _613 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _599 = _613;\n    }\n    return _599;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1047 = fa_light_base(param);\n    bool _1051 = _713_fa_ambient.w > 4.5f;\n    int param_1 = _1047;\n    float4 _1055 = fa_light_texel(param_1);\n    int param_2 = _1047 + 1;\n    float4 _1060 = fa_light_texel(param_2);\n    float _1063 = _1060.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1075 = _1051 && (_1063 > 2.5f);\n    fa_light_is_area = _1075;\n    bool _1077 = _1063 < 0.5f;\n    float3 l;\n    if (_1077)\n    {\n        l = normalize(_1055.xyz);\n        if (_1051)\n        {\n            int param_3 = _1047 + 6;\n            float4 _1091 = fa_light_texel(param_3);\n            if (_1091.z > 0.5f)\n            {\n                int param_4 = _1047 + 4;\n                float4 _1101 = fa_light_texel(param_4);\n                int param_5 = _1047 + 5;\n                float4 _1106 = fa_light_texel(param_5);\n                float2 param_6 = _1091.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1101.xyz) * _1101.w, (-dot(world_pos, _1106.xyz)) * _1106.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1136 = _1055.xyz;\n        float3 _1138 = _1136 - world_pos;\n        float3 to_light = _1138;\n        float _1141 = length(_1138);\n        float reach = _1141;\n        bool front = true;\n        if (_1075)\n        {\n            int param_8 = _1047 + 7;\n            reach = max(_1141 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1047 + 4;\n            float4 _1165 = fa_light_texel(param_9);\n            int param_10 = _1047 + 5;\n            float4 _1170 = fa_light_texel(param_10);\n            int param_11 = _1047 + 6;\n            float4 _1175 = fa_light_texel(param_11);\n            float _1176 = _1175.w;\n            int param_12 = _1047 + 2;\n            float3 _1183 = normalize(fa_light_texel(param_12).xyz);\n            bool _1185 = _1176 > 1.5f;\n            bool _1193;\n            if (!_1185)\n            {\n                _1193 = dot(_1183, to_light) < 0.0f;\n            }\n            else\n            {\n                _1193 = _1185;\n            }\n            front = _1193;\n            float3 r = 0.0f.xxx;\n            bool _1200 = _713_fa_stereo_px.x > 0.0f;\n            bool _1211;\n            if (_1200)\n            {\n                _1211 = gl_FragCoord.x >= _713_fa_stereo_px.x;\n            }\n            else\n            {\n                _1211 = _1200;\n            }\n            float4 _1212;\n            if (_1211)\n            {\n                _1212 = _713_fa_camera_pos_r;\n            }\n            else\n            {\n                _1212 = _713_fa_camera_pos;\n            }\n            float3 _1225 = _1212.xyz - world_pos;\n            bool _1229 = dot(n, n) > 0.5f;\n            bool _1237;\n            if (_1229)\n            {\n                _1237 = dot(_1225, _1225) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1237 = _1229;\n            }\n            if (_1237)\n            {\n                r = reflect(-normalize(_1225), normalize(n));\n            }\n            float3 param_13 = _1136;\n            float3 param_14 = _1183;\n            float3 param_15 = _1165.xyz;\n            float3 param_16 = _1170.xyz;\n            float param_17 = _1165.w;\n            float param_18 = _1170.w;\n            float param_19 = _1176;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1273 = length(to_light);\n        dist = _1273;\n        l = to_light / max(_1273, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1287 = reach / max(_1055.w, 0.001000000047497451305389404296875f);\n        float _1293 = clamp(1.0f - (_1287 * _1287), 0.0f, 1.0f);\n        float _1295;\n        if (front)\n        {\n            _1295 = _1293 * _1293;\n        }\n        else\n        {\n            _1295 = 0.0f;\n        }\n        atten = _1295;\n        bool _1306 = _1063 < 2.5f;\n        if ((_1063 > 1.5f) && _1306)\n        {\n            int param_22 = _1047 + 2;\n            float4 _1314 = fa_light_texel(param_22);\n            float _1324 = _1314.w;\n            int param_23 = _1047 + 3;\n            float4 _1329 = fa_light_texel(param_23);\n            float _1330 = _1329.x;\n            float cos_inner = _1330;\n            if (_1330 > 1.5f)\n            {\n                cos_inner = lerp(_1324, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1324, cos_inner, dot(-l, normalize(_1314.xyz)));\n        }\n        if (_1051 && (_1063 < 1.5f))\n        {\n            int param_24 = _1047 + 6;\n            float4 _1354 = fa_light_texel(param_24);\n            if (_1354.z > 0.5f)\n            {\n                float3 _1362 = -to_light;\n                int param_25 = _1047 + 4;\n                int param_26 = _1047 + 5;\n                float3 _1376 = fa_light_texel(param_25).xyz;\n                float3 _1380 = fa_light_texel(param_26).xyz;\n                float3 _1389 = float3(dot(_1362, _1376), dot(_1362, _1380), dot(_1362, cross(_1376, _1380)));\n                float3 param_27 = _1389;\n                int _1393 = fa_cube_face(param_27);\n                int param_28 = _1393;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1420 = float2(dot(_1389, cross(param_29, param_30)), dot(_1389, param_30)) / max(dot(_1389, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1424 = _1393 / 3;\n                float2 param_31 = _1354.xy + (float2(float(_1393 - (_1424 * 3)), float(_1424)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1420.x), 0.5f - (0.5f * _1420.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1047 + 7;\n            float4 _1454 = fa_light_texel(param_33);\n            if (_1454.z > 0.5f)\n            {\n                int param_34 = _1047 + 2;\n                int param_35 = _1047 + 4;\n                int param_36 = _1047 + 5;\n                float2 param_37 = _1454.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1051 && _1306)\n            {\n                int param_42 = _1047 + 6;\n                float4 _1501 = fa_light_texel(param_42);\n                int param_43 = _1047 + 7;\n                float4 _1506 = fa_light_texel(param_43);\n                bool _1509 = _1501.z > 0.5f;\n                bool _1516;\n                if (!_1509)\n                {\n                    _1516 = _1506.z > 0.5f;\n                }\n                else\n                {\n                    _1516 = _1509;\n                }\n                if (_1516)\n                {\n                    int param_44 = _1047 + 2;\n                    float4 _1523 = fa_light_texel(param_44);\n                    float3 _1527 = normalize(_1523.xyz);\n                    int param_45 = _1047 + 4;\n                    float4 _1532 = fa_light_texel(param_45);\n                    int param_46 = _1047 + 5;\n                    float4 _1537 = fa_light_texel(param_46);\n                    if (_1509)\n                    {\n                        float3 _1545 = -to_light;\n                        float _1552 = _1523.w;\n                        float _1568 = 0.5f / max(dot(_1545, _1527) * (sqrt(max(1.0f - (_1552 * _1552), 0.0f)) / max(_1552, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1501.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1545, _1532.xyz) * _1568), 0.5f - (dot(_1545, _1537.xyz) * _1568));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1506.z > 0.5f)\n                    {\n                        float2 param_49 = _1506.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1527;\n                        float3 param_52 = _1532.xyz;\n                        float3 param_53 = _1537.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11243 = _1060.xyz * atten;\n    if (_1051)\n    {\n        _11243 *= fa_light_tint;\n    }\n    int _1636;\n    if (_1077)\n    {\n        _1636 = 0;\n    }\n    else\n    {\n        _1636 = ((_1063 > 1.5f) && (_1063 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11254 = { l, _11243, atten, 1.0f, dist, _1636 };\n    return _11254;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4997 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5000 = _4997.w > 0.5f;\n    bool _5010;\n    if (_5000)\n    {\n        _5010 = abs(d - _4997.x) <= tol;\n    }\n    else\n    {\n        _5010 = _5000;\n    }\n    if (_5010)\n    {\n        best = min(best, mod(floor(_4997.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3227 = int(face.y + 0.5f);\n    int _3238 = 32 >> _3227;\n    int _3241 = 32 >> ((want < _3227) ? _3227 : want);\n    int n = _3241;\n    float2 _3253 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3265 = int2(clamp(floor(_3253 * float(_3241)), 0.0f.xx, float(_3241 - 1).xx));\n    int2 page = _3265;\n    int _3283 = (((((_3238 * _3238) - (_3241 * _3241)) * 4) / 3) + (_3265.y * _3241)) + _3265.x;\n    int param = int(face.x + 0.5f) + (_3283 >> 2);\n    float4 _3293 = fa_light_texel(param);\n    int _3296 = _3283 & 3;\n    float _3300;\n    if (_3296 == 0)\n    {\n        _3300 = _3293.x;\n    }\n    else\n    {\n        float _3308;\n        if (_3296 == 1)\n        {\n            _3308 = _3293.y;\n        }\n        else\n        {\n            float _3316;\n            if (_3296 == 2)\n            {\n                _3316 = _3293.z;\n            }\n            else\n            {\n                _3316 = _3293.w;\n            }\n            _3308 = _3316;\n        }\n        _3300 = _3308;\n    }\n    if (_3300 < 0.5f)\n    {\n        return -1;\n    }\n    int _3335 = int(_3300 + 0.5f);\n    int _3339 = (_3335 >> 14) & 15;\n    int _3341 = 32 >> _3339;\n    n = _3341;\n    float _3344 = float(_3341);\n    page = int2(clamp(floor(_3253 * _3344), 0.0f.xx, float(_3341 - 1).xx));\n    int _3356 = (_3335 & 16383) - 1;\n    int _3361 = int(_2392_fa_vsm_az.w + 0.5f);\n    float _3372 = ((2.0f * face.z) * q.z) / (_3344 * 128.0f);\n    float _3377;\n    if (biases.y > 0.0f)\n    {\n        _3377 = biases.y;\n    }\n    else\n    {\n        _3377 = 1.5f * _3372;\n    }\n    float3 _3391 = q + (dq * _3377);\n    float _3399 = _3391.z;\n    int _3419 = _3356 / _3361;\n    float2 _3429 = float2(float(_3356 - (_3419 * _3361)), float(_3419)) * 136.0f;\n    uv = ((_3429 + 4.0f.xx) + clamp(((((_3391.xy / ((2.0f * face.z) * max(_3399, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2392_fa_vsm_atlas.xy;\n    rect = float4((_3429 + 0.5f.xx) / _2392_fa_vsm_atlas.xy, (_3429 + 135.5f.xx) / _2392_fa_vsm_atlas.xy);\n    float _3459;\n    if (biases.x > 0.0f)\n    {\n        _3459 = biases.x;\n    }\n    else\n    {\n        _3459 = 1.5f * _3372;\n    }\n    z = float4(_3399 - (_3459 * (1.0f + (0.5f * biases.z))), _3372, (_3372 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3335 >> 18);\n    return _3339;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2439 = fa_shadow_depth(param, param_1);\n    float _2443;\n    if (conv.x < 0.5f)\n    {\n        _2443 = _2439;\n    }\n    else\n    {\n        _2443 = (conv.y * conv.z) / (conv.z - (_2439 * (conv.z - conv.y)));\n    }\n    return _2443;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2341;\n    if (gl_FragCoord.x >= _713_fa_stereo_px.x)\n    {\n        _2341 = _713_fa_stereo_px.x;\n    }\n    else\n    {\n        _2341 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2341, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2489 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2495 = float2(cos(_2489), sin(_2489));\n    float2 dir = _2495;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2504;\n        if (k < 0.0f)\n        {\n            _2504 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2504 = k;\n        }\n        float _2527 = clamp((_2504 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2545 = sqrt((float(i) + 0.5f) * 0.0625f) * _2527;\n            float2 param_3 = uv + (dir * (_2392_fa_shadow_bias.zw * _2545));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2559 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2559 < (zr - (_2545 * plane)))\n            {\n                sum += _2559;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2587 = sum / cnt;\n        float _2597;\n        if (k < 0.0f)\n        {\n            _2597 = (-k) / max(_2587, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2597 = k;\n        }\n        fa_shadow_want = ((max(zr - _2587, 0.0f) * unit) * _2597) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2495;\n    }\n    float lit = 0.0f;\n    int _2631 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2631; i_1++)\n    {\n        float _2650 = sqrt((float(i_1) + 0.5f) / float(_2631)) * radius;\n        float2 param_7 = uv + (dir * (_2392_fa_shadow_bias.zw * _2650));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2650 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2631);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3493 = _713_fa_pbr.z < 0.5f;\n    bool _3500;\n    if (!_3493)\n    {\n        _3500 = _2392_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3500 = _3493;\n    }\n    if (_3500)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2392_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3513 = fa_light_texel(param);\n    float _3514 = _3513.x;\n    if (_3514 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3523 = int(_3514 + 0.5f);\n    int param_1 = _3523;\n    float4 _3527 = fa_light_texel(param_1);\n    int param_2 = _3523 + 1;\n    float4 _3532 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3535 = _3527.y;\n    if (_3535 > 0.0f)\n    {\n        float _3552 = 1.0f - smoothstep(0.75f * _3535, _3535, length(world - _2392_fa_shadow_eye.xyz));\n        fade = _3552;\n        if (_3552 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3560 = _3527.x;\n    bool _3561 = _3560 > 2.5f;\n    int face = 0;\n    bool _3565 = _3560 > 3.5f;\n    bool _3577;\n    if (!_3565)\n    {\n        bool _3570 = !_3561;\n        bool _3576;\n        if (_3570)\n        {\n            _3576 = _3560 > 1.5f;\n        }\n        else\n        {\n            _3576 = _3570;\n        }\n        _3577 = _3576;\n    }\n    else\n    {\n        _3577 = _3565;\n    }\n    if (_3577)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3591 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3597 = sqrt(1.0f - (_3591 * _3591));\n    int _3602 = int(_3527.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3561)\n    {\n        int param_4 = _3523 + 2;\n        float4 _3621 = fa_light_texel(param_4);\n        int param_5 = (_3523 + 3) + face;\n        float4 _3628 = fa_light_texel(param_5);\n        if (_3628.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3639 = world - lpos;\n        float3 axis;\n        if (_3565)\n        {\n            int param_6 = face;\n            float3 param_7 = _3639;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3597;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3523 + 4;\n            float3 _3669 = fa_light_texel(param_12).xyz;\n            int param_13 = _3523 + 5;\n            float3 _3675 = fa_light_texel(param_13).xyz;\n            int param_14 = _3523 + 6;\n            float3 _3681 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3639, _3669), dot(_3639, _3675), dot(_3639, _3681));\n            float3 _3701 = float3(dot(n, _3669), dot(n, _3675), dot(n, _3681));\n            axis = _3701;\n            dq = _3701 * _3597;\n        }\n        planes = _3621.xy;\n        bool _3711 = q.z < _3621.x;\n        bool _3720;\n        if (!_3711)\n        {\n            _3720 = q.z > planes.y;\n        }\n        else\n        {\n            _3720 = _3711;\n        }\n        bool _3733;\n        if (!_3720)\n        {\n            _3733 = abs(q.x) > (_3621.w * q.z);\n        }\n        else\n        {\n            _3733 = _3720;\n        }\n        bool _3746;\n        if (!_3733)\n        {\n            _3746 = abs(q.y) > (_3621.w * q.z);\n        }\n        else\n        {\n            _3746 = _3733;\n        }\n        if (_3746)\n        {\n            return 1.0f;\n        }\n        float _3753 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3532.xy, min(sqrt(1.0f - (_3753 * _3753)) / max(abs(dot(n, _3639)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3628.xy, _3621.w, 0.0f);\n        int _3826 = clamp(int(floor(log2(max(max((_2392_fa_vsm_sel.x * dot(world - _2392_fa_shadow_eye.xyz, _2392_fa_shadow_fwd.xyz)) + _2392_fa_vsm_sel.y, 0.0f) / max(_3621.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3532.z)), int(_3628.z + 0.5f), 5);\n        own = _3826;\n        bool _3831 = (_3602 == 2) && (_3826 < 5);\n        wide = _3831;\n        tries = _3831 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3840 = (_3523 + 2) + (face * 6);\n        int param_15 = _3840;\n        int param_16 = _3840 + 1;\n        int param_17 = _3840 + 3;\n        float4 _3854 = fa_light_texel(param_17);\n        int param_18 = _3840 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3840 + 5;\n        float4 _3863 = fa_light_texel(param_19);\n        float _3875 = _3863.x * max(dot(_3854, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3892 = clamp(dot(n, _3854.xyz), -1.0f, 1.0f);\n        float _3911 = min(sqrt(1.0f - (_3892 * _3892)) / max(abs(dot(n, world - lpos)) / max(dot(_3854, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3914 = _3532.y;\n        float _3916;\n        if (_3914 > 0.0f)\n        {\n            _3916 = _3914;\n        }\n        else\n        {\n            _3916 = 1.5f * _3875;\n        }\n        float4 _3936 = float4(world + (n * (_3916 * _3597)), 1.0f);\n        float _3940 = dot(_3854, _3936);\n        if (_3940 < _3863.y)\n        {\n            return 1.0f;\n        }\n        float2 _3957 = float2(dot(fa_light_texel(param_15), _3936), dot(fa_light_texel(param_16), _3936)) / _3940.xx;\n        uv = _3957;\n        bool _3962 = _3957.x < rect.x;\n        bool _3971;\n        if (!_3962)\n        {\n            _3971 = uv.x > rect.z;\n        }\n        else\n        {\n            _3971 = _3962;\n        }\n        bool _3980;\n        if (!_3971)\n        {\n            _3980 = uv.y < rect.y;\n        }\n        else\n        {\n            _3980 = _3971;\n        }\n        bool _3989;\n        if (!_3980)\n        {\n            _3989 = uv.y > rect.w;\n        }\n        else\n        {\n            _3989 = _3980;\n        }\n        if (_3989)\n        {\n            return 1.0f;\n        }\n        float _3995 = _3532.x;\n        float _3997;\n        if (_3995 > 0.0f)\n        {\n            _3997 = _3995;\n        }\n        else\n        {\n            _3997 = 1.5f * _3875;\n        }\n        z = float4(_3940 - (_3997 * (1.0f + (0.5f * _3911))), _3875, (_3875 * min(_3911, 3.0f)) * 0.5f, 0.0f);\n        planes = _3863.yz;\n    }\n    float s = -1.0f;\n    int _4037;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4069;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3561)\n        {\n            if (wide)\n            {\n                _4037 = min((own + 2), 5);\n            }\n            else\n            {\n                _4037 = own;\n            }\n            int param_20 = _4037;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4058 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4058;\n            if (_4058 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4069 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4069 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3602;\n        float param_37 = _3527.w;\n        float param_38 = _4069;\n        float _4112 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4112 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4112;\n        if (_3561)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4132;\n    if (s < 0.0f)\n    {\n        _4132 = 1.0f;\n    }\n    else\n    {\n        _4132 = lerp(1.0f, s, fade);\n    }\n    return _4132;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5030 = _713_fa_ct_b.w > 0.5f;\n    bool _5036;\n    if (_5030)\n    {\n        _5036 = _713_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5036 = _5030;\n    }\n    bool _5042;\n    if (_5036)\n    {\n        _5042 = _2392_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5042 = _5036;\n    }\n    if (_5042)\n    {\n        int param = (int(_2392_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5054 = fa_light_texel(param);\n        float _5055 = _5054.z;\n        if (_5055 > 0.5f)\n        {\n            traced = true;\n            float _5068 = dot(_713_fa_ct_fwd.xyz, world) + _713_fa_ct_fwd.w;\n            float _5074 = ((0.00200000009499490261077880859375f * _5068) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5080 = float4(world, 1.0f);\n            float _5085 = dot(_713_fa_ct_vpw, _5080);\n            if (_5085 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5102 = float2(dot(_713_fa_ct_vpx, _5080), dot(_713_fa_ct_vpy, _5080)) / _5085.xx;\n                float _5107 = (_5102.x * 0.5f) + 0.5f;\n                float _5111;\n                if (_713_fa_ct_a.y > 0.5f)\n                {\n                    _5111 = (_5102.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5111 = 0.5f - (_5102.y * 0.5f);\n                }\n                bool _5127 = _5107 >= 0.0f;\n                bool _5133;\n                if (_5127)\n                {\n                    _5133 = _5107 < 1.0f;\n                }\n                else\n                {\n                    _5133 = _5127;\n                }\n                bool _5139;\n                if (_5133)\n                {\n                    _5139 = _5111 >= 0.0f;\n                }\n                else\n                {\n                    _5139 = _5133;\n                }\n                bool _5145;\n                if (_5139)\n                {\n                    _5145 = _5111 < 1.0f;\n                }\n                else\n                {\n                    _5145 = _5139;\n                }\n                if (_5145)\n                {\n                    int2 _5152 = int2(_713_fa_ct_a.zw);\n                    int2 _5163 = clamp(int2(float2(_5107, _5111) * _713_fa_ct_a.zw), int2(0, 0), _5152 - int2(1, 1));\n                    float _5167;\n                    if (_5055 < 1.5f)\n                    {\n                        _5167 = 1.0f;\n                    }\n                    else\n                    {\n                        _5167 = (_5055 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5182 = fa_screen_tex.Load(int3(_5163, 0));\n                    bool _5185 = _5182.w > 0.5f;\n                    bool _5195;\n                    if (_5185)\n                    {\n                        _5195 = abs(_5068 - _5182.x) <= _5074;\n                    }\n                    else\n                    {\n                        _5195 = _5185;\n                    }\n                    if (_5195)\n                    {\n                        best = mod(floor(_5182.z / _5167), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5163 + int2(-1, -1);\n                        int2 param_2 = _5152;\n                        float param_3 = _5068;\n                        float param_4 = _5074;\n                        float param_5 = _5167;\n                        float param_6 = best;\n                        float _5220 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5220;\n                        int2 param_7 = _5163 + int2(0, -1);\n                        int2 param_8 = _5152;\n                        float param_9 = _5068;\n                        float param_10 = _5074;\n                        float param_11 = _5167;\n                        float param_12 = _5220;\n                        float _5235 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5235;\n                        int2 param_13 = _5163 + int2(1, -1);\n                        int2 param_14 = _5152;\n                        float param_15 = _5068;\n                        float param_16 = _5074;\n                        float param_17 = _5167;\n                        float param_18 = _5235;\n                        float _5250 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5250;\n                        int2 param_19 = _5163 + int2(-1, 0);\n                        int2 param_20 = _5152;\n                        float param_21 = _5068;\n                        float param_22 = _5074;\n                        float param_23 = _5167;\n                        float param_24 = _5250;\n                        float _5265 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5265;\n                        int2 param_25 = _5163 + int2(1, 0);\n                        int2 param_26 = _5152;\n                        float param_27 = _5068;\n                        float param_28 = _5074;\n                        float param_29 = _5167;\n                        float param_30 = _5265;\n                        float _5280 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5280;\n                        int2 param_31 = _5163 + int2(-1, 1);\n                        int2 param_32 = _5152;\n                        float param_33 = _5068;\n                        float param_34 = _5074;\n                        float param_35 = _5167;\n                        float param_36 = _5280;\n                        float _5295 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5295;\n                        int2 param_37 = _5163 + int2(0, 1);\n                        int2 param_38 = _5152;\n                        float param_39 = _5068;\n                        float param_40 = _5074;\n                        float param_41 = _5167;\n                        float param_42 = _5295;\n                        float _5310 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5310;\n                        int2 param_43 = _5163 + int2(1, 1);\n                        int2 param_44 = _5152;\n                        float param_45 = _5068;\n                        float param_46 = _5074;\n                        float param_47 = _5167;\n                        float param_48 = _5310;\n                        float _5325 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5325;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5328 = !traced;\n    bool _5335;\n    if (!_5328)\n    {\n        _5335 = _713_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5335 = _5328;\n    }\n    if (_5335)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5348 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5348;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2380;\n    if (i == 0)\n    {\n        _2380 = _2392_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2398;\n        if (i == 1)\n        {\n            _2398 = _2392_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2406;\n            if (i == 2)\n            {\n                _2406 = _2392_fa_shadow_split.z;\n            }\n            else\n            {\n                _2406 = _2392_fa_shadow_split.w;\n            }\n            _2398 = _2406;\n        }\n        _2380 = _2398;\n    }\n    return _2380;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2696 = max(_2392_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2701 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2707 = sqrt(1.0f - (_2701 * _2701));\n    float _2715 = min(_2707 / max(_2701, 0.20000000298023223876953125f), 4.0f);\n    float _2720;\n    if (_2392_fa_shadow_bias.y > 0.0f)\n    {\n        _2720 = _2392_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2720 = 1.5f * _2392_fa_shadow_info[ci].x;\n    }\n    float4 _2745 = mul(float4(world + (n * (_2720 * _2707)), 1.0f), _2392_fa_shadow_mat[ci]);\n    rect = _2392_fa_shadow_rect[ci];\n    uv = _2745.xy;\n    z = 0.0f.xxxx;\n    float _2753 = _2745.x;\n    bool _2756 = _2753 < rect.x;\n    bool _2765;\n    if (!_2756)\n    {\n        _2765 = _2753 > rect.z;\n    }\n    else\n    {\n        _2765 = _2756;\n    }\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2745.y < rect.y;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2745.y > rect.w;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2790;\n    if (!_2783)\n    {\n        _2790 = _2745.z > 1.0f;\n    }\n    else\n    {\n        _2790 = _2783;\n    }\n    if (_2790)\n    {\n        return false;\n    }\n    float _2799;\n    if (_2392_fa_shadow_bias.x > 0.0f)\n    {\n        _2799 = _2392_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2799 = 1.5f * _2392_fa_shadow_info[ci].x;\n    }\n    z = float4(_2745.z - ((_2799 * (1.0f + (0.5f * _2715))) / _2696), _2392_fa_shadow_info[ci].x, _2696, ((_2392_fa_shadow_info[ci].x * min(_2715, 3.0f)) * 0.5f) / _2696);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2392_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2849 = fa_vsm_texel(param);\n    int _2852 = entry & 3;\n    float _2855;\n    if (_2852 == 0)\n    {\n        _2855 = _2849.x;\n    }\n    else\n    {\n        float _2863;\n        if (_2852 == 1)\n        {\n            _2863 = _2849.y;\n        }\n        else\n        {\n            float _2871;\n            if (_2852 == 2)\n            {\n                _2871 = _2849.z;\n            }\n            else\n            {\n                _2871 = _2849.w;\n            }\n            _2863 = _2871;\n        }\n        _2855 = _2863;\n    }\n    return _2855;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2898 = 0.125f * exp2(float(level));\n    float _2904 = exp2(float(got - level));\n    float _2927 = _2898 * _2904;\n    return float4(_2392_fa_vsm_win[got].xy + (floor((page + floor(((_2392_fa_vsm_win[level].xy - _2392_fa_vsm_win[got].xy) / _2898.xx) + 0.5f.xx)) / _2904.xx) * _2927), _2927, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2946 = 0.125f * exp2(float(level));\n    float2 _2955 = floor((at - _2392_fa_vsm_win[level].xy) / _2946.xx);\n    float _2957 = _2955.x;\n    bool _2958 = _2957 < 0.0f;\n    bool _2965;\n    if (!_2958)\n    {\n        _2965 = _2955.y < 0.0f;\n    }\n    else\n    {\n        _2965 = _2958;\n    }\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2957 >= 64.0f;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2955.y >= 64.0f;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2995 = (int2(_2392_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2955)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2995.y * 64) + _2995.x;\n    float _3007 = fa_vsm_entry(param, param_1);\n    if (_3007 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3019 = (int(_3007 + 0.5f) >> 14) & 15;\n    if (_3019 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3019;\n        float2 param_4 = _2955;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3007);\n    }\n    return float4(_2392_fa_vsm_win[level].xy + (_2955 * _2946), _2946, _3007);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3056 = int(found.w + 0.5f);\n    int _3064 = (_3056 & 16383) - 1;\n    int _3070 = int(_2392_fa_vsm_az.w + 0.5f);\n    float _3074 = found.z * 0.0078125f;\n    float _3079;\n    if (_2392_fa_shadow_bias.y > 0.0f)\n    {\n        _3079 = _2392_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3079 = found.z * 0.01171875f;\n    }\n    float _3092 = _3079 * b.z;\n    int _3118 = _3064 / _3070;\n    float2 _3129 = float2(float(_3064 - (_3118 * _3070)), float(_3118)) * 136.0f;\n    uv = ((_3129 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3092)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2392_fa_vsm_atlas.xy;\n    rect = float4((_3129 + 0.5f.xx) / _2392_fa_vsm_atlas.xy, (_3129 + 135.5f.xx) / _2392_fa_vsm_atlas.xy);\n    float _3163 = max(_2392_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3168;\n    if (_2392_fa_shadow_bias.x > 0.0f)\n    {\n        _3168 = _2392_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3168 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3092)) - _2392_fa_vsm_ax.w) * _2392_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3168 * (1.0f + (0.5f * b.w))) / _3163), _3074, _3163, ((_3074 * min(b.w, 3.0f)) * 0.5f) / _3163);\n    fa_vsm_fresh = float(_3056 >> 18);\n    return (_3056 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_713_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4152 = int(_2392_fa_shadow_cfg.x + 0.5f);\n    if (_4152 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4161 = _2392_fa_shadow_lcfg.y > 0.5f;\n    float _4171 = dot(world - _2392_fa_shadow_eye.xyz, _2392_fa_shadow_fwd.xyz);\n    float _4174;\n    if (_4161)\n    {\n        _4174 = _2392_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4152 - 1;\n        _4174 = fa_shadow_split_at(param);\n    }\n    if (_4171 > _4174)\n    {\n        return 1.0f;\n    }\n    int _4196 = int(_2392_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4161)\n    {\n        int _4213 = int(_2392_fa_vsm_sel.w + 0.5f);\n        float _4228 = log2(max(((_2392_fa_vsm_sel.x * _4171) + _2392_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2392_fa_vsm_sel.z;\n        int _4233 = clamp(int(floor(_4228)), 0, _4213);\n        own = _4233;\n        if (((_2392_fa_shadow_cfg.y > 0.0f) && (_4228 > 0.0f)) && (_4233 < _4213))\n        {\n            t = clamp((frac(_4228) - (1.0f - _2392_fa_shadow_cfg.y)) / _2392_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4258 = (_4196 == 2) && (own < _4213);\n        wide = _4258;\n        int _4260;\n        if (_4258)\n        {\n            _4260 = min((own + 2), _4213);\n        }\n        else\n        {\n            _4260 = own;\n        }\n        m = _4260;\n        end = _4213 + 1;\n        tries = _4213 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4276 = _4152 > 1;\n        bool _4283;\n        if (_4276)\n        {\n            _4283 = _4171 > _2392_fa_shadow_split.x;\n        }\n        else\n        {\n            _4283 = _4276;\n        }\n        if (_4283)\n        {\n            m = 1;\n        }\n        bool _4287 = _4152 > 2;\n        bool _4294;\n        if (_4287)\n        {\n            _4294 = _4171 > _2392_fa_shadow_split.y;\n        }\n        else\n        {\n            _4294 = _4287;\n        }\n        if (_4294)\n        {\n            m = 2;\n        }\n        bool _4298 = _4152 > 3;\n        bool _4305;\n        if (_4298)\n        {\n            _4305 = _4171 > _2392_fa_shadow_split.z;\n        }\n        else\n        {\n            _4305 = _4298;\n        }\n        if (_4305)\n        {\n            m = 3;\n        }\n        int _4309 = min(_4152, 4);\n        end = _4309;\n        tries = _4309;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4161)\n    {\n        pa = float4(dot(world, _2392_fa_vsm_ax.xyz), dot(world, _2392_fa_vsm_ay.xyz), dot(n, _2392_fa_vsm_ax.xyz), dot(n, _2392_fa_vsm_ay.xyz));\n        float _4345 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4351 = sqrt(1.0f - (_4345 * _4345));\n        pb = float4(dot(world, _2392_fa_vsm_az.xyz), dot(n, _2392_fa_vsm_az.xyz), _4351, min(_4351 / max(_4345, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4444;\n    int _4515;\n    float _4543;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4161)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4398 = fa_vsm_page_at(param_1, param_2);\n            float _4400 = _4398.w;\n            bool _4401 = _4400 >= 0.0f;\n            has = _4401;\n            none = (_4400 > (-1.5f)) && (!_4401);\n            if (_4401)\n            {\n                float4 param_3 = _4398;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4421 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4421;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4437 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4437;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4444 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4444 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4196;\n            float param_25 = _2392_fa_shadow_cfg.w;\n            float param_26 = _4444;\n            float _4486 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4486;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4515 = end;\n            }\n            else\n            {\n                _4515 = m + 1;\n            }\n            m = _4515;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4161)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2392_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4543 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4543 = _2392_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4562 = _2392_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4543, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4171 - (fa_shadow_split_at(param_29) - _4562)) / _4562, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4161)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4161)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4611 = max(_2392_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2392_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4171 - (_2392_fa_shadow_split.x - _4611)) / _4611, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4632;\n        if ((found + 1) < _4152)\n        {\n            _4632 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4632 = 1.0f;\n        }\n        s = lerp(s, _4632, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4804 = _713_fa_ct_b.y > 0.5f;\n    bool _4810;\n    if (_4804)\n    {\n        _4810 = _713_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4810 = _4804;\n    }\n    if (_4810)\n    {\n        float _4824 = dot(_713_fa_ct_fwd.xyz, fa_world_pos) + _713_fa_ct_fwd.w;\n        float4 _4832 = float4(fa_world_pos, 1.0f);\n        float _4838 = dot(_713_fa_ct_vpw, _4832);\n        if (_4838 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4857 = float2(dot(_713_fa_ct_vpx, _4832), dot(_713_fa_ct_vpy, _4832)) / _4838.xx;\n            float _4862 = (_4857.x * 0.5f) + 0.5f;\n            float _4866;\n            if (_713_fa_ct_a.y > 0.5f)\n            {\n                _4866 = (_4857.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4866 = 0.5f - (_4857.y * 0.5f);\n            }\n            bool _4882 = _4862 >= 0.0f;\n            bool _4888;\n            if (_4882)\n            {\n                _4888 = _4862 < 1.0f;\n            }\n            else\n            {\n                _4888 = _4882;\n            }\n            bool _4894;\n            if (_4888)\n            {\n                _4894 = _4866 >= 0.0f;\n            }\n            else\n            {\n                _4894 = _4888;\n            }\n            bool _4900;\n            if (_4894)\n            {\n                _4900 = _4866 < 1.0f;\n            }\n            else\n            {\n                _4900 = _4894;\n            }\n            if (_4900)\n            {\n                float4 _4925 = fa_screen_tex.Load(int3(clamp(int2(float2(_4862, _4866) * _713_fa_ct_a.zw), int2(0, 0), int2(_713_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4928 = _4925.w > 0.5f;\n                bool _4944;\n                if (_4928)\n                {\n                    _4944 = abs(_4824 - _4925.x) <= (((0.00200000009499490261077880859375f * _4824) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4944 = _4928;\n                }\n                if (_4944)\n                {\n                    rt_hit = true;\n                    rt_vis = _4925.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4951 = !rt_hit;\n    bool _4958;\n    if (!_4951)\n    {\n        _4958 = _713_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4958 = _4951;\n    }\n    if (_4958)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4967 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4967;\n    }\n    if (rt_hit)\n    {\n        float _4974;\n        if (_713_fa_ct_b.z > 0.5f)\n        {\n            _4974 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4974 = rt_vis;\n        }\n        return _4974;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7047 = _713_fa_ct_a.x < 0.5f;\n    bool _7054;\n    if (!_7047)\n    {\n        _7054 = _2392_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7054 = _7047;\n    }\n    if (_7054)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2392_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7067 = fa_light_texel(param);\n    float _7068 = _7067.y;\n    float len = _7068;\n    if (_7068 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7078 = _713_fa_stereo_px.x > 0.0f;\n    bool _7086;\n    if (_7078)\n    {\n        _7086 = gl_FragCoord.x >= _713_fa_stereo_px.x;\n    }\n    else\n    {\n        _7086 = _7078;\n    }\n    float4 _7087;\n    if (_7086)\n    {\n        _7087 = _713_fa_camera_pos_r;\n    }\n    else\n    {\n        _7087 = _713_fa_camera_pos;\n    }\n    float _7098 = length(world - _7087.xyz);\n    float _7107 = 1.0f - smoothstep(0.5f * _713_fa_ct_b.x, _713_fa_ct_b.x, _7098);\n    if (_7107 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7113 = len;\n    float _7116 = min(_7113, 0.89999997615814208984375f * dist);\n    len = _7116;\n    float _7121 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7098);\n    float _7126 = _7121 + (0.5f * _7116);\n    float3 _7132 = world + (gn * _7121);\n    float _7134 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7195;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7149 = (float(k) + _7134) * 0.083333335816860198974609375f;\n        float3 _7157 = _7132 + (l * (_7149 * len));\n        float4 _7163 = float4(_7157, 1.0f);\n        float _7168 = dot(_713_fa_ct_vpw, _7163);\n        if (_7168 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7186 = float2(dot(_713_fa_ct_vpx, _7163), dot(_713_fa_ct_vpy, _7163)) / _7168.xx;\n        float _7190 = _7186.x * 0.5f;\n        float _7191 = _7190 + 0.5f;\n        if (_713_fa_ct_a.y > 0.5f)\n        {\n            _7195 = (_7186.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7195 = 0.5f - (_7186.y * 0.5f);\n        }\n        bool _7211 = _7191 < 0.0f;\n        bool _7218;\n        if (!_7211)\n        {\n            _7218 = _7191 >= 1.0f;\n        }\n        else\n        {\n            _7218 = _7211;\n        }\n        bool _7225;\n        if (!_7218)\n        {\n            _7225 = _7195 < 0.0f;\n        }\n        else\n        {\n            _7225 = _7218;\n        }\n        bool _7232;\n        if (!_7225)\n        {\n            _7232 = _7195 >= 1.0f;\n        }\n        else\n        {\n            _7232 = _7225;\n        }\n        if (_7232)\n        {\n            break;\n        }\n        float4 _7256 = fa_screen_tex.Load(int3(clamp(int2(float2(_7191, _7195) * _713_fa_ct_a.zw), int2(0, 0), int2(_713_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7256.w < 0.5f)\n        {\n            continue;\n        }\n        float _7274 = (dot(_713_fa_ct_fwd.xyz, _7157) + _713_fa_ct_fwd.w) - _7256.x;\n        if ((_7274 > _7121) && (_7274 < _7126))\n        {\n            occ = max(occ, (1.0f - (_7149 * _7149)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7191, 0.5f - _7190), min(_7195, 1.0f - _7195))));\n        }\n    }\n    return 1.0f - (occ * _7107);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7441 = fa_baked_keep(param);\n    if (_7441 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11409 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11409;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7467 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11411 = _7467.color;\n    float _11412 = _7467.attenuation;\n    float _11413 = _7467.shadow;\n    bool _7471 = shadow_always || fa_light_is_area;\n    bool _7478;\n    if (!_7471)\n    {\n        _7478 = _2392_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7478 = _7471;\n    }\n    bool _7487;\n    if (!_7478)\n    {\n        _7487 = dot(seen, _7467.direction) > 0.0f;\n    }\n    else\n    {\n        _7487 = _7478;\n    }\n    bool _7496;\n    if (!_7487)\n    {\n        _7496 = dot(coat, _7467.direction) > 0.0f;\n    }\n    else\n    {\n        _7496 = _7487;\n    }\n    bool _7503;\n    if (_7496)\n    {\n        _7503 = _7467.type == 0;\n    }\n    else\n    {\n        _7503 = _7496;\n    }\n    if (_7503 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7467.direction;\n        float _7514 = fa_shadow_factor(param_5, param_6);\n        _11413 = _7514;\n        _11411 *= _7514;\n    }\n    else\n    {\n        bool _7529;\n        if (_7496)\n        {\n            _7529 = _7467.type != 0;\n        }\n        else\n        {\n            _7529 = _7496;\n        }\n        bool _7535;\n        if (_7529)\n        {\n            _7535 = _11412 > 0.0f;\n        }\n        else\n        {\n            _7535 = _7529;\n        }\n        if (_7535)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7467.direction;\n            float _7554 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11413 = _7554;\n            _11411 *= _7554;\n        }\n    }\n    bool _7568;\n    if (_7496)\n    {\n        _7568 = _713_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7568 = _7496;\n    }\n    bool _7574;\n    if (_7568)\n    {\n        _7574 = _11412 > 0.0f;\n    }\n    else\n    {\n        _7574 = _7568;\n    }\n    if (_7574)\n    {\n        float _7581;\n        if (_7467.type == 0)\n        {\n            _7581 = 1000000000.0f;\n        }\n        else\n        {\n            _7581 = _7467._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7467.direction;\n        float param_18 = _7581;\n        float _7599 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11413 *= _7599;\n        _11411 *= _7599;\n    }\n    float _7612 = _11412;\n    float _7613 = _7612 * _7441;\n    _11412 = _7613;\n    float3 _7617 = _11411;\n    float3 _7618 = _7617 * _7441;\n    _11411 = _7618;\n    LightSample _11428 = { _7467.direction, _7618, _7613, _11413, _7467._distance, _7467.type };\n    return _11428;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2392_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2392_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4676 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4679;\n            if (_4676 == 0)\n            {\n                _4679 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4687;\n                if (_4676 == 1)\n                {\n                    _4687 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4695;\n                    if (_4676 == 2)\n                    {\n                        _4695 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4703;\n                        if (_4676 == 3)\n                        {\n                            _4703 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4713 = (_4676 == 4).xxx;\n                            _4703 = float3(_4713.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4713.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4713.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4695 = _4703;\n                    }\n                    _4687 = _4695;\n                }\n                _4679 = _4687;\n            }\n            paint = lerp(_4679, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4735 = int(_2392_fa_shadow_cfg.x + 0.5f);\n    float _4745 = dot(world - _2392_fa_shadow_eye.xyz, _2392_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4748 = _4735 > 0;\n    bool _4757;\n    if (_4748)\n    {\n        int param = _4735 - 1;\n        _4757 = _4745 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4757 = _4748;\n    }\n    if (_4757)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4761 = _4735 > 1;\n        bool _4768;\n        if (_4761)\n        {\n            _4768 = _4745 > _2392_fa_shadow_split.x;\n        }\n        else\n        {\n            _4768 = _4761;\n        }\n        if (_4768)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4772 = _4735 > 2;\n        bool _4779;\n        if (_4772)\n        {\n            _4779 = _4745 > _2392_fa_shadow_split.y;\n        }\n        else\n        {\n            _4779 = _4772;\n        }\n        if (_4779)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4783 = _4735 > 3;\n        bool _4790;\n        if (_4783)\n        {\n            _4790 = _4745 > _2392_fa_shadow_split.z;\n        }\n        else\n        {\n            _4790 = _4783;\n        }\n        if (_4790)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8086 = int2(frag) & int2(3, 3);\n    int _8089 = _8086.x;\n    int _8092 = _8086.y;\n    int _8093 = _8092 & 1;\n    int _8106 = _8092 >> 1;\n    return (float((4 * ((2 * ((_8089 & 1) ^ _8093)) + _8093)) + ((2 * ((_8089 >> 1) ^ _8106)) + _8106)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8129 = _713_fa_retro.z > 0.5f;\n    if (_8129)\n    {\n        float3 param = c;\n        float3 _8134 = fa_linear_to_srgb(param);\n        c = _8134;\n    }\n    float _8139 = exp2(_713_fa_retro.x) - 1.0f;\n    float _8144;\n    if (_713_fa_retro.y > 0.5f)\n    {\n        float _8154;\n        if (gl_FragCoord.x >= _713_fa_stereo_px.x)\n        {\n            _8154 = _713_fa_stereo_px.x;\n        }\n        else\n        {\n            _8154 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8154, 0.0f);\n        _8144 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8144 = 0.5f;\n    }\n    c = floor((c * _8139) + _8144.xxx) / _8139.xxx;\n    if (_8129)\n    {\n        float3 param_2 = c;\n        float3 _8184 = fa_srgb_to_linear(param_2);\n        c = _8184;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10972 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10972 = -_10972;\n    }\n    float2 param = fa_uv;\n    float2 _10488 = fa_retro_uv(param);\n    bool _10495 = _713_fa_stereo_px.x > 0.0f;\n    bool _10503;\n    if (_10495)\n    {\n        _10503 = gl_FragCoord.x >= _713_fa_stereo_px.x;\n    }\n    else\n    {\n        _10503 = _10495;\n    }\n    float4 _10504;\n    if (_10503)\n    {\n        _10504 = _713_fa_camera_pos_r;\n    }\n    else\n    {\n        _10504 = _713_fa_camera_pos;\n    }\n    float3 _10516 = normalize(_10504.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10985 = { fa_world_pos, _10972, fa_world_tangent, _10488, fa_vertex_color, _10516, gl_FrontFacing };\n    SurfaceInput param_2 = _10985;\n    Surface _10524 = fa_standard_surface(param_2);\n    float3 _11011 = _10524.albedo;\n    float _11012 = _10524.alpha;\n    float3 _11013 = _10524.normal;\n    float _11014 = _10524.metallic;\n    float _11015 = _10524.roughness;\n    float _11016 = _10524.occlusion;\n    float3 _11017 = _10524.emission;\n    float _11018 = _10524.clearcoat;\n    float _11019 = _10524.clearcoat_roughness;\n    float3 _11020 = _10524.sheen_color;\n    float _11021 = _10524.sheen_roughness;\n    float _11022 = _10524.anisotropy;\n    float _11023 = _10524.anisotropy_rotation;\n    float _11024 = _10524.specular;\n    float _11025 = _10524.ior;\n    float3 _11026 = _10524.specular_color;\n    float _11027 = _10524.transmission;\n    float _11028 = _10524.thickness;\n    float3 _11029 = _10524.attenuation_color;\n    float _11030 = _10524.attenuation_distance;\n    float _11031 = _10524.hair;\n    float _11032 = _10524.hair_shift;\n    float _11033 = _10524.hair_secondary_shift;\n    float3 _11034 = _10524.hair_secondary_color;\n    float _11035 = _10524.hair_wrap;\n    float2 _11036 = _10524.hair_flow;\n    SurfaceInput _10993 = { fa_world_pos, _10972, fa_world_tangent, _10488, fa_vertex_color, _10516, gl_FrontFacing };\n    SurfaceInput param_3 = _10993;\n    Surface param_4 = _10524;\n    surface(param_3, param_4);\n    _11011 = param_4.albedo;\n    _11012 = param_4.alpha;\n    _11013 = param_4.normal;\n    _11014 = param_4.metallic;\n    _11015 = param_4.roughness;\n    _11016 = param_4.occlusion;\n    _11017 = param_4.emission;\n    _11018 = param_4.clearcoat;\n    _11019 = param_4.clearcoat_roughness;\n    _11020 = param_4.sheen_color;\n    _11021 = param_4.sheen_roughness;\n    _11022 = param_4.anisotropy;\n    _11023 = param_4.anisotropy_rotation;\n    _11024 = param_4.specular;\n    _11025 = param_4.ior;\n    _11026 = param_4.specular_color;\n    _11027 = param_4.transmission;\n    _11028 = param_4.thickness;\n    _11029 = param_4.attenuation_color;\n    _11030 = param_4.attenuation_distance;\n    _11031 = param_4.hair;\n    _11032 = param_4.hair_shift;\n    _11033 = param_4.hair_secondary_shift;\n    _11034 = param_4.hair_secondary_color;\n    _11035 = param_4.hair_wrap;\n    _11036 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10972;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11011 = param_7;\n    _11013 = param_8;\n    if (_713_fa_emissive.w < 0.5f)\n    {\n        Surface _11142 = { _11011, _11012, _11013, _11014, _11015, _11016, _11017, _11018, _11019, _11020, _11021, _11022, _11023, _11024, _11025, _11026, _11027, _11028, _11029, _11030, _11031, _11032, _11033, _11034, _11035, _11036 };\n        Surface param_9 = _11142;\n        float3 param_10 = _10972;\n        fa_apply_weather(param_9, param_10);\n        _11011 = param_9.albedo;\n        _11012 = param_9.alpha;\n        _11013 = param_9.normal;\n        _11014 = param_9.metallic;\n        _11015 = param_9.roughness;\n        _11016 = param_9.occlusion;\n        _11017 = param_9.emission;\n        _11018 = param_9.clearcoat;\n        _11019 = param_9.clearcoat_roughness;\n        _11020 = param_9.sheen_color;\n        _11021 = param_9.sheen_roughness;\n        _11022 = param_9.anisotropy;\n        _11023 = param_9.anisotropy_rotation;\n        _11024 = param_9.specular;\n        _11025 = param_9.ior;\n        _11026 = param_9.specular_color;\n        _11027 = param_9.transmission;\n        _11028 = param_9.thickness;\n        _11029 = param_9.attenuation_color;\n        _11030 = param_9.attenuation_distance;\n        _11031 = param_9.hair;\n        _11032 = param_9.hair_shift;\n        _11033 = param_9.hair_secondary_shift;\n        _11034 = param_9.hair_secondary_color;\n        _11035 = param_9.hair_wrap;\n        _11036 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_713_fa_emissive.w > 0.5f)\n    {\n        result = _11011;\n    }\n    else\n    {\n        float3 _10575 = _11013;\n        float3 _10576 = normalize(_10575);\n        _11013 = _10576;\n        float3 param_11 = _10576;\n        SurfaceInput _11001 = { fa_world_pos, _10972, fa_world_tangent, _10488, fa_vertex_color, _10516, gl_FrontFacing };\n        SurfaceInput param_12 = _11001;\n        Surface _11195 = { _11011, _11012, _11013, _11014, _11015, _11016, _11017, _11018, _11019, _11020, _11021, _11022, _11023, _11024, _11025, _11026, _11027, _11028, _11029, _11030, _11031, _11032, _11033, _11034, _11035, _11036 };\n        Surface param_13 = _11195;\n        float3 param_14 = fa_indirect_diffuse(param_11);\n        float3 lit = ambient(param_12, param_13, param_14);\n        int _10595 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _10595; ln++)\n        {\n            int param_15 = ln;\n            int _10608 = fa_cl_light(param_15);\n            int param_16 = _10608;\n            if (fa_baked_keep(param_16) <= 0.0f)\n            {\n                continue;\n            }\n            int param_17 = _10608;\n            float3 param_18 = fa_world_pos;\n            float3 param_19 = _10972;\n            float3 param_20 = _10972;\n            float3 param_21 = _10972;\n            bool param_22 = true;\n            LightSample _10629 = fa_light_shadowed(param_17, param_18, param_19, param_20, param_21, param_22);\n            SurfaceInput _11009 = { fa_world_pos, _10972, fa_world_tangent, _10488, fa_vertex_color, _10516, gl_FrontFacing };\n            SurfaceInput param_23 = _11009;\n            Surface _11222 = { _11011, _11012, _11013, _11014, _11015, _11016, _11017, _11018, _11019, _11020, _11021, _11022, _11023, _11024, _11025, _11026, _11027, _11028, _11029, _11030, _11031, _11032, _11033, _11034, _11035, _11036 };\n            Surface param_24 = _11222;\n            LightSample param_25 = _10629;\n            lit += light(param_23, param_24, param_25);\n        }\n        result = lit;\n    }\n    float3 _10644 = result;\n    float3 _10645 = _10644 + _11017;\n    result = _10645;\n    float3 param_26 = _10645;\n    float3 param_27 = fa_world_pos;\n    result = fa_shadow_debug(param_26, param_27);\n    bool _10654 = _713_fa_fog.w > 0.0f;\n    bool _10661;\n    if (!_10654)\n    {\n        _10661 = _713_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10661 = _10654;\n    }\n    if (_10661)\n    {\n        bool _10677;\n        if (_10495)\n        {\n            _10677 = gl_FragCoord.x >= _713_fa_stereo_px.x;\n        }\n        else\n        {\n            _10677 = _10495;\n        }\n        float4 _10678;\n        if (_10677)\n        {\n            _10678 = _713_fa_camera_pos_r;\n        }\n        else\n        {\n            _10678 = _713_fa_camera_pos;\n        }\n        float3 _10688 = fa_world_pos - _10678.xyz;\n        float _10694 = dot(_10688, _713_fa_fog_c.xyz);\n        bool _10698 = _713_fa_fog_c.w > 0.5f;\n        float _10699;\n        if (_10698)\n        {\n            _10699 = _10694;\n        }\n        else\n        {\n            _10699 = length(_10688);\n        }\n        float _10711 = _10699 - _713_fa_fog_b.x;\n        if (_10711 > 0.0f)\n        {\n            float _10720 = _713_fa_fog.w * _10711;\n            float tau = _10720 * _10720;\n            if (_713_fa_fog_b.y > 0.0f)\n            {\n                float _10736;\n                if (_10698)\n                {\n                    _10736 = fa_world_pos.y - (_713_fa_fog_c.y * _10694);\n                }\n                else\n                {\n                    bool _10756;\n                    if (_10495)\n                    {\n                        _10756 = gl_FragCoord.x >= _713_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10756 = _10495;\n                    }\n                    float4 _10757;\n                    if (_10756)\n                    {\n                        _10757 = _713_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10757 = _713_fa_camera_pos;\n                    }\n                    _10736 = _10757.y;\n                }\n                float _10776 = lerp(_10736, fa_world_pos.y, clamp(_713_fa_fog_b.x / _10699, 0.0f, 1.0f));\n                float _10780 = fa_world_pos.y - _10776;\n                float _10785 = _10776 - _713_fa_fog_b.z;\n                float _10790 = fa_world_pos.y - _713_fa_fog_b.z;\n                bool _10793 = _10785 <= 0.0f;\n                bool _10794 = !_10793;\n                bool _10800;\n                if (_10794)\n                {\n                    _10800 = _713_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10800 = _10793;\n                }\n                float _10801;\n                if (_10800)\n                {\n                    _10801 = _713_fa_fog_b.y;\n                }\n                else\n                {\n                    _10801 = _713_fa_fog_b.y * exp(-min(_713_fa_fog_b.w * _10785, 80.0f));\n                }\n                bool _10828;\n                if (_10794)\n                {\n                    _10828 = _713_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10828 = _10793;\n                }\n                float _10829;\n                if (_10828)\n                {\n                    _10829 = _713_fa_fog_b.y * _10785;\n                }\n                else\n                {\n                    _10829 = (_713_fa_fog_b.y * (1.0f - exp(-min(_713_fa_fog_b.w * _10785, 80.0f)))) / _713_fa_fog_b.w;\n                }\n                bool _10854 = _10790 <= 0.0f;\n                bool _10861;\n                if (!_10854)\n                {\n                    _10861 = _713_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10861 = _10854;\n                }\n                float _10862;\n                if (_10861)\n                {\n                    _10862 = _713_fa_fog_b.y * _10790;\n                }\n                else\n                {\n                    _10862 = (_713_fa_fog_b.y * (1.0f - exp(-min(_713_fa_fog_b.w * _10790, 80.0f)))) / _713_fa_fog_b.w;\n                }\n                float _10889;\n                if (abs(_10780) < 0.001000000047497451305389404296875f)\n                {\n                    _10889 = _10801;\n                }\n                else\n                {\n                    _10889 = (_10862 - _10829) / _10780;\n                }\n                tau += (_10711 * max(_10889, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_713_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10699 - _713_fa_retro_b.x) / max(_713_fa_retro_b.y - _713_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _713_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_713_fa_retro.x > 0.0f)\n    {\n        float3 param_28 = result;\n        float3 _10959 = fa_retro_depth(param_28);\n        result = _10959;\n    }\n    fa_frag_color = float4(result, _11012);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_713",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2392",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _783 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _783;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _790 = _602.world_pos;\n    fa_world_pos = _790;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_790, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _803 = clip;\n        inside = _803.w + (_649 * _803.x);\n        _803.x = (0.5f * _803.x) + ((0.5f * _649) * _803.w);\n        clip = _803;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_89",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_335",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_713",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2392",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_713",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2392",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1052 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1052;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1059 = _861.world_pos;\n    fa_world_pos = _1059;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1059, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1084 = clip;\n        inside = _1084.w + (_908 * _1084.x);\n        _1084.x = (0.5f * _1084.x) + ((0.5f * _908) * _1084.w);\n        clip = _1084;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_105",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_713",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2392",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _632 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _632;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _639 = _391.world_pos;\n    float4 _401 = float4(_639, 1.0f);\n    fa_world_pos = _639;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_639 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _649_fa_camera_pos : packoffset(c0);\n    float4 _649_fa_ambient : packoffset(c1);\n    float4 _649_fa_base_color : packoffset(c2);\n    float4 _649_fa_emissive : packoffset(c3);\n    float4 _649_fa_model_emissive : packoffset(c4);\n    float4 _649_fa_pbr : packoffset(c5);\n    float4 _649_fa_maps : packoffset(c6);\n    float4 _649_fa_fog : packoffset(c7);\n    float4 _649_fa_fog_b : packoffset(c8);\n    float4 _649_fa_fog_c : packoffset(c9);\n    float4 _649_fa_counts : packoffset(c10);\n    float4 _649_fa_env_sky : packoffset(c11);\n    float4 _649_fa_env_horizon : packoffset(c12);\n    float4 _649_fa_time : packoffset(c13);\n    float4 _649_fa_cl_vpx : packoffset(c14);\n    float4 _649_fa_cl_vpy : packoffset(c15);\n    float4 _649_fa_cl_vpw : packoffset(c16);\n    float4 _649_fa_cl_fwd : packoffset(c17);\n    float4 _649_fa_cl_grid : packoffset(c18);\n    float4 _649_fa_cl_info : packoffset(c19);\n    float4 _649_fa_layers_a : packoffset(c20);\n    float4 _649_fa_layers_b : packoffset(c21);\n    float4 _649_fa_layers_c : packoffset(c22);\n    float4 _649_fa_layers_d : packoffset(c23);\n    float4 _649_fa_ct_a : packoffset(c24);\n    float4 _649_fa_ct_b : packoffset(c25);\n    float4 _649_fa_ct_vpx : packoffset(c26);\n    float4 _649_fa_ct_vpy : packoffset(c27);\n    float4 _649_fa_ct_vpw : packoffset(c28);\n    float4 _649_fa_ct_fwd : packoffset(c29);\n    float4 _649_fa_tr_a : packoffset(c30);\n    float4 _649_fa_tr_b : packoffset(c31);\n    float4 _649_fa_probe_sh[9] : packoffset(c32);\n    float4 _649_fa_atlas : packoffset(c41);\n    float4 _649_fa_rpa_tile : packoffset(c42);\n    float4 _649_fa_rpa_pos : packoffset(c43);\n    float4 _649_fa_rpa_bx : packoffset(c44);\n    float4 _649_fa_rpa_by : packoffset(c45);\n    float4 _649_fa_rpa_bz : packoffset(c46);\n    float4 _649_fa_rpb_tile : packoffset(c47);\n    float4 _649_fa_rpb_pos : packoffset(c48);\n    float4 _649_fa_rpb_bx : packoffset(c49);\n    float4 _649_fa_rpb_by : packoffset(c50);\n    float4 _649_fa_rpb_bz : packoffset(c51);\n    float4 _649_fa_gi : packoffset(c52);\n    float4 _649_fa_gi_px : packoffset(c53);\n    float4 _649_fa_retro : packoffset(c54);\n    float4 _649_fa_retro_b : packoffset(c55);\n    float4 _649_fa_layers_e : packoffset(c56);\n    float4 _649_fa_layers_f : packoffset(c57);\n    float4 _649_fa_leaf_a : packoffset(c58);\n    float4 _649_fa_leaf_b : packoffset(c59);\n    float4 _649_fa_weather : packoffset(c60);\n    float4 _649_fa_weather2 : packoffset(c61);\n    float4 _649_fa_vt[5] : packoffset(c62);\n    float4 _649_fa_weather3 : packoffset(c67);\n    float4 _649_fa_weather4 : packoffset(c68);\n    float4 _649_fa_camera_pos_r : packoffset(c69);\n    float4 _649_fa_stereo_px : packoffset(c70);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _655;\n    if (_649_fa_retro_b.z > 0.5f)\n    {\n        _655 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _655 = uv;\n    }\n    return _655;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _195;\n    if (info.x < 0.0f)\n    {\n        _195 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _195 = info.x;\n    }\n    int _207 = int(_195);\n    int param = _207 + (level >> 1);\n    float4 _214 = fa_vt_texel(param);\n    float2 _219;\n    if ((level & 1) == 0)\n    {\n        _219 = _214.xy;\n    }\n    else\n    {\n        _219 = _214.zw;\n    }\n    float2 _238 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _241 = frac(uv);\n    float2 _256 = min(floor((_241 * _238) * 0.0078125f.xx), ceil(_238 * 0.0078125f.xx) - 1.0f.xx);\n    int _272 = (int(_219.x) + (int(_256.y) * int(_219.y))) + int(_256.x);\n    int param_1 = (_207 + 8) + (_272 >> 2);\n    float4 _281 = fa_vt_texel(param_1);\n    int _285 = _272 & 3;\n    float _289;\n    if (_285 == 0)\n    {\n        _289 = _281.x;\n    }\n    else\n    {\n        float _297;\n        if (_285 == 1)\n        {\n            _297 = _281.y;\n        }\n        else\n        {\n            float _305;\n            if (_285 == 2)\n            {\n                _305 = _281.z;\n            }\n            else\n            {\n                _305 = _281.w;\n            }\n            _297 = _305;\n        }\n        _289 = _297;\n    }\n    float _319 = max(_289 - 1.0f, 0.0f);\n    float _324 = floor(_319 * 0.000244140625f);\n    float _329 = _319 - (_324 * 4096.0f);\n    float _334 = floor(_329 * 0.015625f);\n    float2 _350 = max(floor(info.yz * exp2(-_324)), 1.0f.xx);\n    return float4((((float2(_329 - (_334 * 64.0f), _334) * 136.0f) + 4.0f.xx) + clamp((_241 * _350) - (min(floor(_256 * exp2(float(level) - _324)), ceil(_350 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _350 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _407 = dx * info.yz;\n    float2 _412 = dy * info.yz;\n    float _416 = dot(_407, _407);\n    float _420 = dot(_412, _412);\n    float _442 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _453 = clamp((0.5f * log2(max(max(min(_416, _420), max(_416, _420) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _442);\n    float _456 = floor(_453);\n    weight = _453 - _456;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_456);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_456 + 1.0f, _442));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _483 = dx * tap.zw;\n    float2 _488 = dy * tap.zw;\n    float _496 = max(length(_483), length(_488)) * side;\n    float _500;\n    if (_496 > 4.0f)\n    {\n        _500 = 4.0f / _496;\n    }\n    else\n    {\n        _500 = 1.0f;\n    }\n    return float4(_483 * _500, _488 * _500);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _542 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _548 = min(_542, 128.0f.xx - _542);\n    float3 _563 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _574 = (min(_548.x, _548.y) < 2.0f).xxx;\n    return float4(float3(_574.x ? 0.0f.xxx.x : _563.x, _574.y ? 0.0f.xxx.y : _563.y, _574.z ? 0.0f.xxx.z : _563.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _631 = fa_linear_to_srgb(param);\n        c = _631;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _639 = fa_srgb_to_linear(param_1);\n            c = _639;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _103;\n    if (i.front_facing)\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    float3 _127 = normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    float3 _155 = normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    float3 _158;\n    if (i.front_facing)\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _682 = ddx(i.uv);\n    float2 _686 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_649_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _649_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _682;\n        float2 param_3 = _686;\n        float param_4 = _649_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _682;\n        float2 param_9 = _686;\n        float4 param_10 = param_5;\n        float param_11 = _649_fa_vt[0].w;\n        float4 _728 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _682;\n        float2 param_13 = _686;\n        float4 param_14 = param_6;\n        float param_15 = _649_fa_vt[0].w;\n        float4 _739 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _728.xy, _728.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _739.xy, _739.zw), param_7.xxxx);\n        if (_649_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _649_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_19 = _649_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _798 = fa_tex_fix(param_21, param_22);\n    float4 _1949 = base_t;\n    _1949.x = _798.x;\n    _1949.y = _798.y;\n    _1949.z = _798.z;\n    base_t = _1949;\n    float4 _813 = (_1949 * _649_fa_base_color) * i.vertex_color;\n    float3 _1881 = i.world_normal;\n    float2 _1904 = 0.0f.xx;\n    if (_649_fa_maps.z > 0.5f)\n    {\n        float2 _835 = ddx(i.uv);\n        float2 _839 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_649_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _649_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _835;\n            float2 param_26 = _839;\n            float param_27 = _649_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _835;\n            float2 param_32 = _839;\n            float4 param_33 = param_28;\n            float param_34 = _649_fa_vt[1].w;\n            float4 _878 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _835;\n            float2 param_36 = _839;\n            float4 param_37 = param_29;\n            float param_38 = _649_fa_vt[1].w;\n            float4 _889 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _878.xy, _878.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _889.xy, _889.zw), param_30.xxxx);\n            if (_649_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _649_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n        }\n        float param_42 = _649_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _948 = fa_tex_fix(param_44, param_45);\n        float3 m = (_948 * 2.0f) - 1.0f.xxx;\n        bool _955 = _649_fa_layers_f.w > 0.5f;\n        bool _962;\n        if (_955)\n        {\n            _962 = _649_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _962 = _955;\n        }\n        if (_962)\n        {\n            _1904 = m.xy;\n        }\n        else\n        {\n            float3 _971 = m;\n            float2 _973 = _971.xy * _649_fa_maps.x;\n            float3 _1958 = _971;\n            _1958.x = _973.x;\n            _1958.y = _973.y;\n            m = _1958;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1958;\n            _1881 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _987 = ddx(i.uv);\n    float2 _991 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_649_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _649_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _987;\n        float2 param_51 = _991;\n        float param_52 = _649_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _987;\n        float2 param_57 = _991;\n        float4 param_58 = param_53;\n        float param_59 = _649_fa_vt[2].w;\n        float4 _1030 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _987;\n        float2 param_61 = _991;\n        float4 param_62 = param_54;\n        float param_63 = _649_fa_vt[2].w;\n        float4 _1041 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1030.xy, _1030.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1041.xy, _1041.zw), param_55.xxxx);\n        if (_649_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _649_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_67 = _649_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1099 = fa_tex_fix(param_69, param_70);\n    float4 _1962 = mrt;\n    _1962.x = _1099.x;\n    _1962.y = _1099.y;\n    _1962.z = _1099.z;\n    mrt = _1962;\n    float2 _1125 = ddx(i.uv);\n    float2 _1129 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_649_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _649_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1125;\n        float2 param_74 = _1129;\n        float param_75 = _649_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1125;\n        float2 param_80 = _1129;\n        float4 param_81 = param_76;\n        float param_82 = _649_fa_vt[3].w;\n        float4 _1168 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1125;\n        float2 param_84 = _1129;\n        float4 param_85 = param_77;\n        float param_86 = _649_fa_vt[3].w;\n        float4 _1179 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1168.xy, _1168.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1179.xy, _1179.zw), param_78.xxxx);\n        if (_649_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _649_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_90 = _649_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1239 = fa_tex_fix(param_92, param_93);\n    float2 _1251 = ddx(i.uv);\n    float2 _1255 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_649_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _649_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1251;\n        float2 param_97 = _1255;\n        float param_98 = _649_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1251;\n        float2 param_103 = _1255;\n        float4 param_104 = param_99;\n        float param_105 = _649_fa_vt[4].w;\n        float4 _1294 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1251;\n        float2 param_107 = _1255;\n        float4 param_108 = param_100;\n        float param_109 = _649_fa_vt[4].w;\n        float4 _1305 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1294.xy, _1294.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1305.xy, _1305.zw), param_101.xxxx);\n        if (_649_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _649_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_113 = _649_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1369 = fa_tex_fix(param_115, param_116);\n    float _1886 = _649_fa_layers_a.x;\n    float _1887 = _649_fa_layers_a.y;\n    float _1890 = _649_fa_layers_a.z;\n    float _1889 = _649_fa_layers_b.w;\n    float _1892 = _649_fa_layers_c.x;\n    if (_649_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_649_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1886 *= _1239.y;\n            _1887 *= _1239.z;\n            _1889 *= occ_t.w;\n        }\n        if (_649_fa_layers_c.z > 1.5f)\n        {\n            _1890 *= mrt.x;\n            _1892 *= mrt.w;\n        }\n    }\n    Surface _1931 = { _813.xyz, _813.w, _1881, clamp(_649_fa_pbr.x * _1099.z, 0.0f, 1.0f), clamp(_649_fa_pbr.y * _1099.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_649_fa_maps.y * (_1239.x - 1.0f)), _649_fa_emissive.xyz + (_649_fa_model_emissive.xyz * _1369), _1886, _1887, _649_fa_layers_b.xyz, _1889, _1890, _649_fa_layers_a.w, _1892, _649_fa_layers_c.y, _649_fa_layers_d.xyz, _649_fa_tr_a.x, _649_fa_tr_a.y, _649_fa_tr_b.xyz, _649_fa_tr_a.z, _649_fa_layers_e.x, _649_fa_layers_e.y, _649_fa_layers_e.z, _649_fa_layers_f.xyz, _649_fa_layers_e.w, _1904 };\n    return _1931;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1752 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1752 = -_1752;\n    }\n    float2 param = fa_uv;\n    float2 _1537 = fa_retro_uv(param);\n    bool _1545 = _649_fa_stereo_px.x > 0.0f;\n    bool _1553;\n    if (_1545)\n    {\n        _1553 = gl_FragCoord.x >= _649_fa_stereo_px.x;\n    }\n    else\n    {\n        _1553 = _1545;\n    }\n    float4 _1554;\n    if (_1553)\n    {\n        _1554 = _649_fa_camera_pos_r;\n    }\n    else\n    {\n        _1554 = _649_fa_camera_pos;\n    }\n    float3 _1567 = normalize(_1554.xyz - fa_world_pos);\n    SurfaceInput _1765 = { fa_world_pos, _1752, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing };\n    SurfaceInput param_1 = _1765;\n    SurfaceInput _1773 = { fa_world_pos, _1752, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing };\n    SurfaceInput param_2 = _1773;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1582 = normalize(param_3.normal);\n    float3 _1597 = normalize(float3(dot(fa_pre_r0, _1582), dot(fa_pre_r1, _1582), dot(fa_pre_r2, _1582)));\n    float _1609 = _1597.z;\n    float2 e = _1597.xy / ((abs(_1597.x) + abs(_1597.y)) + abs(_1609)).xx;\n    if (_1609 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1652 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1659;\n    if (_1652)\n    {\n        _1659 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1106 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1106;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1113 = _843.world_pos;\n    float4 _853 = float4(_1113, 1.0f);\n    fa_world_pos = _1113;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1113 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_112",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1605 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1605;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1612 = _1321.world_pos;\n    float4 _1331 = float4(_1612, 1.0f);\n    fa_world_pos = _1612;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1612 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_136",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_406",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1275",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
