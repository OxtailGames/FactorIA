{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1c73ed6f6adb19679bdf3914e9ccddce43b4517c51932d1154c754f8b234ef93",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6348[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _682_fa_camera_pos : packoffset(c0);\n    float4 _682_fa_ambient : packoffset(c1);\n    float4 _682_fa_base_color : packoffset(c2);\n    float4 _682_fa_emissive : packoffset(c3);\n    float4 _682_fa_model_emissive : packoffset(c4);\n    float4 _682_fa_pbr : packoffset(c5);\n    float4 _682_fa_maps : packoffset(c6);\n    float4 _682_fa_fog : packoffset(c7);\n    float4 _682_fa_fog_b : packoffset(c8);\n    float4 _682_fa_fog_c : packoffset(c9);\n    float4 _682_fa_counts : packoffset(c10);\n    float4 _682_fa_env_sky : packoffset(c11);\n    float4 _682_fa_env_horizon : packoffset(c12);\n    float4 _682_fa_time : packoffset(c13);\n    float4 _682_fa_cl_vpx : packoffset(c14);\n    float4 _682_fa_cl_vpy : packoffset(c15);\n    float4 _682_fa_cl_vpw : packoffset(c16);\n    float4 _682_fa_cl_fwd : packoffset(c17);\n    float4 _682_fa_cl_grid : packoffset(c18);\n    float4 _682_fa_cl_info : packoffset(c19);\n    float4 _682_fa_layers_a : packoffset(c20);\n    float4 _682_fa_layers_b : packoffset(c21);\n    float4 _682_fa_layers_c : packoffset(c22);\n    float4 _682_fa_layers_d : packoffset(c23);\n    float4 _682_fa_ct_a : packoffset(c24);\n    float4 _682_fa_ct_b : packoffset(c25);\n    float4 _682_fa_ct_vpx : packoffset(c26);\n    float4 _682_fa_ct_vpy : packoffset(c27);\n    float4 _682_fa_ct_vpw : packoffset(c28);\n    float4 _682_fa_ct_fwd : packoffset(c29);\n    float4 _682_fa_tr_a : packoffset(c30);\n    float4 _682_fa_tr_b : packoffset(c31);\n    float4 _682_fa_probe_sh[9] : packoffset(c32);\n    float4 _682_fa_atlas : packoffset(c41);\n    float4 _682_fa_rpa_tile : packoffset(c42);\n    float4 _682_fa_rpa_pos : packoffset(c43);\n    float4 _682_fa_rpa_bx : packoffset(c44);\n    float4 _682_fa_rpa_by : packoffset(c45);\n    float4 _682_fa_rpa_bz : packoffset(c46);\n    float4 _682_fa_rpb_tile : packoffset(c47);\n    float4 _682_fa_rpb_pos : packoffset(c48);\n    float4 _682_fa_rpb_bx : packoffset(c49);\n    float4 _682_fa_rpb_by : packoffset(c50);\n    float4 _682_fa_rpb_bz : packoffset(c51);\n    float4 _682_fa_gi : packoffset(c52);\n    float4 _682_fa_gi_px : packoffset(c53);\n    float4 _682_fa_retro : packoffset(c54);\n    float4 _682_fa_retro_b : packoffset(c55);\n    float4 _682_fa_layers_e : packoffset(c56);\n    float4 _682_fa_layers_f : packoffset(c57);\n    float4 _682_fa_leaf_a : packoffset(c58);\n    float4 _682_fa_leaf_b : packoffset(c59);\n    float4 _682_fa_weather : packoffset(c60);\n    float4 _682_fa_weather2 : packoffset(c61);\n    float4 _682_fa_weather3 : packoffset(c62);\n    float4 _682_fa_weather4 : packoffset(c63);\n    float4 _682_fa_camera_pos_r : packoffset(c64);\n    float4 _682_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2371_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2371_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2371_fa_shadow_info[4] : packoffset(c20);\n    float4 _2371_fa_shadow_split : packoffset(c24);\n    float4 _2371_fa_shadow_cfg : packoffset(c25);\n    float4 _2371_fa_shadow_bias : packoffset(c26);\n    float4 _2371_fa_shadow_eye : packoffset(c27);\n    float4 _2371_fa_shadow_fwd : packoffset(c28);\n    float4 _2371_fa_shadow_lcfg : packoffset(c29);\n    float4 _2371_fa_vsm_win[12] : packoffset(c30);\n    float4 _2371_fa_vsm_ax : packoffset(c42);\n    float4 _2371_fa_vsm_ay : packoffset(c43);\n    float4 _2371_fa_vsm_az : packoffset(c44);\n    float4 _2371_fa_vsm_sel : packoffset(c45);\n    float4 _2371_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7625;\n    if (_682_fa_retro_b.z > 0.5f)\n    {\n        _7625 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7625 = uv;\n    }\n    return _7625;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1633 = _682_fa_cl_info.x < 0.0f;\n    bool _1640;\n    if (!_1633)\n    {\n        _1640 = _682_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1640 = _1633;\n    }\n    bool _1648;\n    if (!_1640)\n    {\n        _1648 = _682_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1648 = _1640;\n    }\n    bool _1655;\n    if (!_1648)\n    {\n        _1655 = _682_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1655 = _1648;\n    }\n    bool _1662;\n    if (!_1655)\n    {\n        _1662 = _682_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1662 = _1655;\n    }\n    if (_1662)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1672 = float4(world_pos, 1.0f);\n    float _1678 = dot(_682_fa_cl_vpw, _1672);\n    if (!(_1678 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1700 = float2(dot(_682_fa_cl_vpx, _1672), dot(_682_fa_cl_vpy, _1672)) / _1678.xx;\n    int _1704 = int(_682_fa_cl_grid.x);\n    int _1708 = int(_682_fa_cl_grid.y);\n    int param = (int(_682_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_682_fa_cl_fwd.xyz, world_pos) + _682_fa_cl_fwd.w, _682_fa_cl_grid.w) / _682_fa_cl_grid.w) * _682_fa_cl_grid.z)), 0, int(_682_fa_cl_info.y) - 1) * _1708) + clamp(int(floor(((_1700.y * 0.5f) + 0.5f) * _682_fa_cl_grid.y)), 0, _1708 - 1)) * _1704)) + clamp(int(floor(((_1700.x * 0.5f) + 0.5f) * _682_fa_cl_grid.x)), 0, _1704 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1784 = fa_cluster_texel(param);\n    return int2(int(_1784.x), int(_1784.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7328 = dot(_682_fa_ct_fwd.xyz, world_pos) + _682_fa_ct_fwd.w;\n    float _7331 = fwidth(_7328);\n    bool _7334 = _682_fa_ct_b.y > 0.5f;\n    bool _7341;\n    if (!_7334)\n    {\n        _7341 = _682_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7341 = _7334;\n    }\n    if (_7341)\n    {\n        fa_rt_slope = min(1.5f * _7331, 0.100000001490116119384765625f * _7328);\n    }\n    fa_cl_ndir = int(_682_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7356 = fa_cluster_lookup(param);\n    fa_cl_slot = _7356.x;\n    fa_cl_local = _7356.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7609 = fa_linear_to_srgb(param);\n        c = _7609;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7617 = fa_srgb_to_linear(param_1);\n            c = _7617;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _490;\n    if (i.front_facing)\n    {\n        _490 = i.world_normal;\n    }\n    else\n    {\n        _490 = -i.world_normal;\n    }\n    float3 _514 = normalize(i.world_tangent.xyz - (_490 * dot(_490, i.world_tangent.xyz)));\n    float3 _541 = normalize(((_514 * m.x) + ((cross(_490, _514) * i.world_tangent.w) * m.y)) + (_490 * m.z));\n    float3 _544;\n    if (i.front_facing)\n    {\n        _544 = _541;\n    }\n    else\n    {\n        _544 = -_541;\n    }\n    return _544;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w);\n    float param = _682_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7771 = fa_tex_fix(param_2, param_3);\n    float4 _10794 = base_t;\n    _10794.x = _7771.x;\n    _10794.y = _7771.y;\n    _10794.z = _7771.z;\n    base_t = _10794;\n    float4 _7785 = (_10794 * _682_fa_base_color) * i.vertex_color;\n    float3 _10502 = i.world_normal;\n    float2 _10525 = 0.0f.xx;\n    if (_682_fa_maps.z > 0.5f)\n    {\n        float param_4 = _682_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7820 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7820 * 2.0f) - 1.0f.xxx;\n        bool _7827 = _682_fa_layers_f.w > 0.5f;\n        bool _7834;\n        if (_7827)\n        {\n            _7834 = _682_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        if (_7834)\n        {\n            _10525 = m.xy;\n        }\n        else\n        {\n            float3 _7843 = m;\n            float2 _7845 = _7843.xy * _682_fa_maps.x;\n            float3 _10802 = _7843;\n            _10802.x = _7845.x;\n            _10802.y = _7845.y;\n            m = _10802;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10802;\n            _10502 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w);\n    float param_10 = _682_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7875 = fa_tex_fix(param_12, param_13);\n    float4 _10805 = mrt;\n    _10805.x = _7875.x;\n    _10805.y = _7875.y;\n    _10805.z = _7875.z;\n    mrt = _10805;\n    float4 _7905 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w);\n    float param_14 = _682_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7905.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7916 = fa_tex_fix(param_16, param_17);\n    float param_18 = _682_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7948 = fa_tex_fix(param_20, param_21);\n    float _10507 = _682_fa_layers_a.x;\n    float _10508 = _682_fa_layers_a.y;\n    float _10511 = _682_fa_layers_a.z;\n    float _10510 = _682_fa_layers_b.w;\n    float _10513 = _682_fa_layers_c.x;\n    if (_682_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_682_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10507 *= _7916.y;\n            _10508 *= _7916.z;\n            _10510 *= _7905.w;\n        }\n        if (_682_fa_layers_c.z > 1.5f)\n        {\n            _10511 *= mrt.x;\n            _10513 *= mrt.w;\n        }\n    }\n    Surface _10552 = { _7785.xyz, _7785.w, _10502, clamp(_682_fa_pbr.x * _7875.z, 0.0f, 1.0f), clamp(_682_fa_pbr.y * _7875.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_682_fa_maps.y * (_7916.x - 1.0f)), _682_fa_emissive.xyz + (_682_fa_model_emissive.xyz * _7948), _10507, _10508, _682_fa_layers_b.xyz, _10510, _10511, _682_fa_layers_a.w, _10513, _682_fa_layers_c.y, _682_fa_layers_d.xyz, _682_fa_tr_a.x, _682_fa_tr_a.y, _682_fa_tr_b.xyz, _682_fa_tr_a.z, _682_fa_layers_e.x, _682_fa_layers_e.y, _682_fa_layers_e.z, _682_fa_layers_f.xyz, _682_fa_layers_e.w, _10525 };\n    return _10552;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1864 = rect.zw - rect.xy;\n    float2 _1868 = _1864 * atlas;\n    float2 _1872 = ddx * _1868;\n    float2 _1876 = ddy * _1868;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1864), clamp(0.5f * log2(max(max(dot(_1872, _1872), dot(_1876, _1876)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1909 = _682_fa_counts.y < 0.5f;\n    bool _1916;\n    if (!_1909)\n    {\n        _1916 = _682_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1916 = _1909;\n    }\n    if (_1916)\n    {\n        return;\n    }\n    float3 _1922 = ddx(world_pos);\n    float3 _1925 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1929 = fa_cluster_texel(param);\n    int _1933 = int(_1929.w);\n    if (_1933 < 1)\n    {\n        return;\n    }\n    int _1943 = int(_682_fa_counts.y + 0.5f);\n    int param_1 = _1943;\n    float4 _1947 = fa_light_texel(param_1);\n    float2 _1950 = _1947.yz;\n    int _1954 = int(_1947.w);\n    int param_2 = _1943 + 1;\n    float4 _1959 = fa_light_texel(param_2);\n    float _1960 = _1959.x;\n    int _1966 = int(_682_fa_counts.w + 0.5f) - 1;\n    int _1970 = int(_1929.z);\n    float3 _2235;\n    for (int k = 0; k < _1933; k++)\n    {\n        int _1983 = _1970 + k;\n        int param_3 = _1954 + (_1983 >> 2);\n        int _2000 = (_1943 + 2) + (int(fa_light_texel(param_3)[_1983 & 3]) * 7);\n        int param_4 = _2000 + 6;\n        float4 _2005 = fa_light_texel(param_4);\n        if (((int(_2005.w + 0.5f) >> _1966) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2000;\n        float4 _2020 = fa_light_texel(param_5);\n        int param_6 = _2000 + 1;\n        float4 _2025 = fa_light_texel(param_6);\n        int param_7 = _2000 + 2;\n        float4 _2030 = fa_light_texel(param_7);\n        float3 _2033 = _2020.xyz;\n        float _2038 = dot(_2033, world_pos) + _2020.w;\n        float3 _2040 = _2025.xyz;\n        float _2045 = dot(_2040, world_pos) + _2025.w;\n        float3 _2047 = _2030.xyz;\n        float _2052 = dot(_2047, world_pos) + _2030.w;\n        bool _2057 = abs(_2038) > 0.5f;\n        bool _2065;\n        if (!_2057)\n        {\n            _2065 = abs(_2045) > 0.5f;\n        }\n        else\n        {\n            _2065 = _2057;\n        }\n        bool _2073;\n        if (!_2065)\n        {\n            _2073 = abs(_2052) > 0.5f;\n        }\n        else\n        {\n            _2073 = _2065;\n        }\n        if (_2073)\n        {\n            continue;\n        }\n        float _2088 = clamp(dot(geo_normal, normalize(_2047)) * _2005.z, 0.0f, 1.0f);\n        if (_2088 <= 0.0f)\n        {\n            continue;\n        }\n        float _2108 = (clamp((0.5f - abs(_2052)) * 10.0f, 0.0f, 1.0f) * _2088) * _2005.x;\n        float2 _2116 = float2(_2038 + 0.5f, 0.5f - _2045);\n        float2 _2126 = float2(dot(_2033, _1922), dot(_2040, _1922));\n        float2 _2136 = float2(dot(_2033, _1925), dot(_2040, _1925));\n        int param_8 = _2000 + 5;\n        float4 _2141 = fa_light_texel(param_8);\n        int param_9 = _2000 + 3;\n        float4 _2146 = fa_light_texel(param_9);\n        int param_10 = _2000 + 4;\n        float4 _2151 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2141.xyz;\n        bool _2161 = _2146.z > _2146.x;\n        if (_2161)\n        {\n            float4 param_11 = _2146;\n            float2 param_12 = _2116;\n            float2 param_13 = _1950;\n            float2 param_14 = _2126;\n            float2 param_15 = _2136;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1960 > 0.5f) && (_1960 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2187 = fa_dc_to_linear(param_16);\n                float4 _10603 = tx;\n                _10603.x = _2187.x;\n                _10603.y = _2187.y;\n                _10603.z = _2187.z;\n                tx = _10603;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2108 * tex_a) * _2141.w, 0.0f, 1.0f).xxx);\n        if (_2151.z > _2151.x)\n        {\n            float4 param_17 = _2151;\n            float2 param_18 = _2116;\n            float2 param_19 = _1950;\n            float2 param_20 = _2126;\n            float2 param_21 = _2136;\n            float4 _2231 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1960 > 1.5f)\n            {\n                float3 param_22 = _2231.xyz;\n                float3 _2241 = fa_dc_to_srgb(param_22);\n                _2235 = _2241;\n            }\n            else\n            {\n                _2235 = _2231.xyz;\n            }\n            float3 _2250 = (_2235 * 2.0f) - 1.0f.xxx;\n            float2 _2255 = _2250.xy * _2005.y;\n            float3 _2277 = (normalize(_2033) * _2255.x) + (normalize(_2040) * _2255.y);\n            float3 _2280 = normalize(normal);\n            normal = normalize(lerp(_2280, normalize((_2280 * max(_2250.z, 0.0500000007450580596923828125f)) + (_2277 - (_2280 * dot(_2280, _2277)))), clamp(_2108 * (_2161 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8279 = ix < org.x;\n    bool _8288;\n    if (!_8279)\n    {\n        _8288 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8288 = _8279;\n    }\n    bool _8296;\n    if (!_8288)\n    {\n        _8296 = iz < org.y;\n    }\n    else\n    {\n        _8296 = _8288;\n    }\n    bool _8305;\n    if (!_8296)\n    {\n        _8305 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8305 = _8296;\n    }\n    if (_8305)\n    {\n        return 0.0f;\n    }\n    int _8315 = ((ix & 31) * 32) + (iz & 31);\n    int _8320 = base + (_8315 >> 2);\n    float4 _8331 = fa_light_tex.Load(int3(int2(_8320 & 1023, _8320 >> 10), 0));\n    int _8334 = _8315 & 3;\n    float _8338;\n    if (_8334 == 0)\n    {\n        _8338 = _8331.x;\n    }\n    else\n    {\n        float _8346;\n        if (_8334 == 1)\n        {\n            _8346 = _8331.y;\n        }\n        else\n        {\n            float _8354;\n            if (_8334 == 2)\n            {\n                _8354 = _8331.z;\n            }\n            else\n            {\n                _8354 = _8331.w;\n            }\n            _8346 = _8354;\n        }\n        _8338 = _8346;\n    }\n    return float(y < (_8338 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_682_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8384 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8389 = _8384.xz - 0.5f.xx;\n    float2 _8392 = floor(_8389);\n    float2 _8396 = _8389 - _8392;\n    int _8400 = int(_8392.x);\n    int _8404 = int(_8392.y);\n    int _8408 = int(_682_fa_weather3.x);\n    int2 _8416 = int2(int(_682_fa_weather3.y), int(_682_fa_weather3.z));\n    int param = _8400;\n    int param_1 = _8404;\n    float _8424 = _8384.y;\n    float param_2 = _8424;\n    int param_3 = _8408;\n    int2 param_4 = _8416;\n    int _8432 = _8400 + 1;\n    int param_5 = _8432;\n    int param_6 = _8404;\n    float param_7 = _8424;\n    int param_8 = _8408;\n    int2 param_9 = _8416;\n    int _8446 = _8404 + 1;\n    int param_10 = _8400;\n    int param_11 = _8446;\n    float param_12 = _8424;\n    int param_13 = _8408;\n    int2 param_14 = _8416;\n    int param_15 = _8432;\n    int param_16 = _8446;\n    float param_17 = _8424;\n    int param_18 = _8408;\n    int2 param_19 = _8416;\n    float _8476 = _8396.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8476), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8476), _8396.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _682_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8066 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8076 = _8066 + dot(_8066, _8066.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8076.x + _8076.y) * _8076.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8090 = floor(p);\n    float2 _8093 = frac(p);\n    float2 _8101 = (_8093 * _8093) * (3.0f.xx - (_8093 * 2.0f));\n    float2 _8106 = mod(_8090, period.xx);\n    float2 _8113 = mod(_8090 + 1.0f.xx, period.xx);\n    float2 param = _8106;\n    float2 param_1 = float2(_8113.x, _8106.y);\n    float _8125 = _8101.x;\n    float2 param_2 = float2(_8106.x, _8113.y);\n    float2 param_3 = _8113;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8125), lerp(fa_hash21(param_2), fa_hash21(param_3), _8125), _8101.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8168 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8168 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8176 = xz * 3.0f;\n    float2 _8182 = mod(floor(_8176), 3840.0f.xx);\n    float2 param = _8182 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8200 = frac(_8176) - 0.5f.xx;\n    float2 param_1 = _8182 + 3.0f.xx;\n    float2 param_2 = _8182 + 29.0f.xx;\n    float2 _8218 = _8200 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8182 + 17.0f.xx;\n    float _8230 = frac((_682_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8233 = length(_8218);\n    float _8238 = _8233 - (_8230 * 0.3499999940395355224609375f);\n    return (_8218 / max(_8233, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8238 * 70.0f) * (((1.0f - _8230) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8238)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8200.x), abs(_8200.y))))) * _8168);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8492 = clamp(_682_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8492;\n    float _8496 = clamp(_682_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8496;\n    float _8500 = clamp(_682_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8500;\n    if (((_8492 <= 0.0f) && (_8496 <= 0.0f)) && (_8500 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8518 = 1.0f - fa_shelter(param);\n    float _8520 = wet;\n    float _8521 = _8520 * _8518;\n    wet = _8521;\n    float _8523 = snow;\n    float _8524 = _8523 * _8518;\n    snow = _8524;\n    float _8526 = pud;\n    float _8527 = _8526 * _8518;\n    pud = _8527;\n    if (((_8521 <= 0.0f) && (_8524 <= 0.0f)) && (_8527 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8542 = s.normal;\n    float _8546 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8542).y);\n    float _8549 = s.metallic;\n    float _8551 = 1.0f - clamp(_8549, 0.0f, 1.0f);\n    float _8555 = 1.0f - _8546;\n    float _8556 = wet * _8555;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8556) * _8551));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8556);\n    float _8579 = (0.300000011920928955078125f * _8556) * _8551;\n    if (_8579 > s.clearcoat)\n    {\n        s.clearcoat = _8579;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8592;\n    if (pud > 0.0f)\n    {\n        _8592 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8592 = 0.0f;\n    }\n    if (_8592 > 0.0f)\n    {\n        float2 _8610 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8610 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8610 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8644 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8592) * _8555;\n        if (_8644 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8644.xxx);\n            float _8659 = clamp(_682_fa_weather2.x, 0.0f, 1.0f);\n            if (_8659 > 0.0f)\n            {\n                float2 param_5 = _8610;\n                float param_6 = _8659;\n                float param_7 = fa_footprint;\n                float2 _8671 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8671.x, 0.0f, _8671.y) * _8644);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8644));\n            s.metallic *= (1.0f - _8644);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8644);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8644);\n            s.clearcoat = max(s.clearcoat, _8644);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_682_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8546 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8555;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8546);\n    s.clearcoat *= _8555;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5492_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5492_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_682_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5433 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5433;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_682_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6085 = (1.0f - _682_fa_rpa_tile.w) - _682_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6090 = _682_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6085 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6090)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _682_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6085;\n            }\n        }\n        else\n        {\n            amb = _682_fa_ambient.xyz * _6085;\n        }\n    }\n    bool _6140 = _682_fa_rpa_tile.w > 0.0f;\n    if (_6140)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _682_fa_rpa_tile.xy;\n            float param_4 = _682_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _682_fa_rpa_tile.w);\n        }\n    }\n    bool _6171 = _682_fa_rpb_tile.w > 0.0f;\n    if (_6171)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _682_fa_rpb_tile.xy;\n            float param_7 = _682_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _682_fa_rpb_tile.w);\n        }\n    }\n    if ((_6090 || _6140) || _6171)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5453 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5456 = _5453.x;\n    float _5458 = _5453.z;\n    float2 e = float2(_5456, _5458);\n    if (_5453.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5458)) * ((_5456 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5456)) * ((_5458 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8760 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8765 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8770 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8775 = fa_light_texel(param_3);\n    bool _8778 = _8775.z < 0.5f;\n    bool _8786;\n    if (!_8778)\n    {\n        _8786 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8786 = _8778;\n    }\n    if (_8786)\n    {\n        return 0.0f.xxx;\n    }\n    float _8793 = max(_8760.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8796 = _8765.xyz;\n    float3 _8800 = _8760.xyz;\n    float3 _8804 = (fa_world_pos - _8800) / _8793.xxx;\n    float3 _8813 = min(_8804 + 0.5f.xxx, (_8796 - 0.5f.xxx) - _8804);\n    float _8822 = min(_8813.x, min(_8813.y, _8813.z));\n    if (!(_8822 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8837 = _8796 - 1.0f.xxx;\n    float3 _8838 = clamp(_8804, 0.0f.xxx, _8837);\n    float3 _8846 = min(floor(_8838), max(_8796 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8850 = _8838 - _8846;\n    float3 _8861 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8793));\n    int _8866 = int(_8770.y + 0.5f);\n    float _8871 = 0.3257350027561187744140625f * n.y;\n    float _8875 = 0.3257350027561187744140625f * n.z;\n    float _8879 = 0.3257350027561187744140625f * n.x;\n    float _8886 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8893 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8902 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8909 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8922 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8929 = 8 + int(_8775.w);\n    float _8956;\n    float _8969;\n    float _8983;\n    for (int k = 0; k < _8929; k++)\n    {\n        float _8942 = float(k & 1);\n        float _8946 = float((k >> 1) & 1);\n        float _8950 = float((k >> 2) & 1);\n        if (_8942 > 0.5f)\n        {\n            _8956 = _8850.x;\n        }\n        else\n        {\n            _8956 = 1.0f - _8850.x;\n        }\n        if (_8946 > 0.5f)\n        {\n            _8969 = _8850.y;\n        }\n        else\n        {\n            _8969 = 1.0f - _8850.y;\n        }\n        if (_8950 > 0.5f)\n        {\n            _8983 = _8850.z;\n        }\n        else\n        {\n            _8983 = 1.0f - _8850.z;\n        }\n        float _8993 = (_8956 * _8969) * _8983;\n        if (!(_8993 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9006 = min(_8846 + float3(_8942, _8946, _8950), _8837);\n        int _9026 = int(((_8770.x + _9006.x) + (_8765.x * (_9006.y + (_8765.y * _9006.z)))) + 0.5f);\n        float2 _9040 = float2(float(_9026 % _8866) * 10.0f, 1024.0f + (float(_9026 / _8866) * 11.0f));\n        float2 param_4 = _9040 + float2(9.5f, 10.5f);\n        float4 _9048 = fa_gi_fetch(param_4);\n        bool _9051 = _9048.y < 0.5f;\n        bool _9060;\n        if (!_9051)\n        {\n            _9060 = _9048.x > _8775.y;\n        }\n        else\n        {\n            _9060 = _9051;\n        }\n        if (_9060)\n        {\n            continue;\n        }\n        float3 _9072 = _8861 - (_8800 + (_9006 * _8793));\n        float _9075 = length(_9072);\n        float3 _9081 = _9072 / max(_9075, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9091 = max(9.9999997473787516355514526367188e-05f, (dot(-_9081, n) + 1.0f) * 0.5f);\n        float w = _8993 * (_9091 * _9091);\n        float3 param_5 = _9081;\n        float2 param_6 = (_9040 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9110 = fa_gi_fetch(param_6);\n        float _9117 = _9075 / max(_8770.z, 9.9999997473787516355514526367188e-05f);\n        float _9120 = _9110.x;\n        if (_9117 > _9120)\n        {\n            float _9133 = max(_9110.y - (_9120 * _9120), 0.0f);\n            float _9138 = _9117 - _9120;\n            float _9147 = _9133 / max(_9133 + (_9138 * _9138), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9147 * _9147) * _9147);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9040 + float2(0.5f, 10.5f);\n        float2 param_8 = _9040 + float2(1.5f, 10.5f);\n        float2 param_9 = _9040 + float2(2.5f, 10.5f);\n        float2 param_10 = _9040 + float2(3.5f, 10.5f);\n        float2 param_11 = _9040 + float2(4.5f, 10.5f);\n        float2 param_12 = _9040 + float2(5.5f, 10.5f);\n        float2 param_13 = _9040 + float2(6.5f, 10.5f);\n        float2 param_14 = _9040 + float2(7.5f, 10.5f);\n        float2 param_15 = _9040 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8871)) + (fa_gi_fetch(param_9).xyz * _8875)) + (fa_gi_fetch(param_10).xyz * _8879)) + (fa_gi_fetch(param_11).xyz * _8886)) + (fa_gi_fetch(param_12).xyz * _8893)) + (fa_gi_fetch(param_13).xyz * _8902)) + (fa_gi_fetch(param_14).xyz * _8909)) + (fa_gi_fetch(param_15).xyz * _8922)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8822 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9272;\n    if (_682_fa_gi.z > 0.5f)\n    {\n        _9272 = _8775.x;\n    }\n    else\n    {\n        _9272 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8770.w * _9272);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _9293 = _682_fa_stereo_px.x > 0.0f;\n    bool _9301;\n    if (_9293)\n    {\n        _9301 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n    }\n    else\n    {\n        _9301 = _9293;\n    }\n    float4 _9302;\n    if (_9301)\n    {\n        _9302 = _682_fa_camera_pos_r;\n    }\n    else\n    {\n        _9302 = _682_fa_camera_pos;\n    }\n    float3 _9314 = normalize(_9302.xyz - fa_world_pos);\n    int _9319 = int(_682_fa_gi.x + 0.5f);\n    int _9324 = int(_682_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9324) && (k < 8); k++)\n    {\n        int param = _9319 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9314;\n        float3 _9349 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9354 = param_3 * left;\n        acc += (_9349 * _9354);\n        left -= _9354;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_682_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9383 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9383;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_682_fa_gi_px.x > 0.5f)\n    {\n        float4 _9425 = float4(fa_world_pos, 1.0f);\n        float2 _9444 = float2(dot(_682_fa_ct_vpx, _9425), dot(_682_fa_ct_vpy, _9425)) / max(dot(_682_fa_ct_vpw, _9425), 9.9999997473787516355514526367188e-05f).xx;\n        float _9453;\n        if (_682_fa_ct_a.y > 0.5f)\n        {\n            _9453 = (_9444.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9453 = 0.5f - (_9444.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9444.x * 0.5f) + 0.5f, _9453) * _682_fa_ct_a.zw), int2(0, 0), int2(_682_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_682_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _682_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_682_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6273 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6281 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6284 = int(_6273);\n    int _6287 = int(_6281);\n    float _6297 = _6281 - float(_6287);\n    int _6352 = (_6284 * 9) + _6287;\n    int _6372 = ((_6284 + 1) * 9) + _6287;\n    return lerp(lerp(_6348[_6352], _6348[_6352 + 1], _6297), lerp(_6348[_6372], _6348[_6372 + 1], _6297), _6273 - float(_6284));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _10326 = false;\n    float _10327 = 1.0f;\n    float _10328 = 1.0f;\n    float _10329 = 1.0f;\n    float _10330 = 0.0f;\n    float _10331 = 0.0f;\n    float _10332 = 0.0f;\n    float _10333 = 0.0f;\n    float _10335 = 1.0f;\n    bool _10336 = false;\n    float3 _10337 = 0.0f.xxx;\n    float _10338 = 1.0f;\n    float _10339 = 1.0f;\n    float _10340 = 1.0f;\n    float _10341 = 0.0f;\n    float _10342 = 0.0f;\n    float3 _10343 = float3(1.0f, 0.0f, 0.0f);\n    float3 _10344 = float3(0.0f, 0.0f, 1.0f);\n    float _10345 = 1.0f;\n    float _10346 = 1.0f;\n    bool _10347 = false;\n    float _10348 = 0.0f;\n    float3 _10349 = float3(1.0f, 0.0f, 0.0f);\n    float _10350 = 0.0f;\n    float _10351 = 0.0f;\n    float3 _10352 = 1.0f.xxx;\n    float _10353 = 0.0f;\n    float _6431 = clamp(s.specular, 0.0f, 1.0f);\n    float _6435 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6440 = (_6431 != 1.0f) || (_6435 != 1.5f);\n    bool _6448;\n    if (!_6440)\n    {\n        _6448 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6448 = _6440;\n    }\n    if (_6448)\n    {\n        float _6456 = (_6435 - 1.0f) / (_6435 + 1.0f);\n        f0 = lerp(min((_6456 * _6456).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6431, s.albedo, metallic.xxx);\n        _10327 = lerp(_6431, 1.0f, metallic);\n        _10326 = true;\n    }\n    float _6483 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6483 > 0.0f)\n    {\n        float _6491 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _10330 = _6483;\n        _10331 = _6491;\n        float _6498 = _6491 * _6491;\n        _10332 = _6498;\n        _10333 = _6498 * _6498;\n        float _6510 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _10335 = _6510;\n        _10328 = 1.0f - (_6483 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6510, 0.0f, 1.0f), 5.0f))));\n        _10326 = true;\n    }\n    float3 _6529 = max(s.sheen_color, 0.0f.xxx);\n    float _6538 = max(_6529.x, max(_6529.y, _6529.z));\n    if (_6538 > 0.0f)\n    {\n        float _6546 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _10336 = true;\n        _10337 = _6529;\n        _10338 = _6546;\n        _10339 = _6546 * _6546;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6546;\n        float _6563 = fa_sheen_albedo(param, param_1);\n        _10341 = _6563;\n        _10340 = 1.0f - min(_6538 * _6563, 1.0f);\n        _10326 = true;\n    }\n    _10329 = _10328 * _10340;\n    float _6582 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6582 != 0.0f)\n    {\n        float3 _6597 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6597;\n        if (dot(_6597, _6597) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6609 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6609.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6609.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6609.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6613 = t;\n        float3 _6614 = normalize(_6613);\n        t = _6614;\n        float3 _6639 = normalize((_6614 * cos(s.anisotropy_rotation)) + ((cross(n, _6614) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _10343 = _6639;\n        _10344 = cross(n, _6639);\n        float _6649 = roughness * roughness;\n        float _6655 = lerp(_6649, 1.0f, _6582 * _6582);\n        bool _6657 = _6582 > 0.0f;\n        _10345 = _6657 ? _6655 : _6649;\n        _10346 = _6657 ? _6649 : _6655;\n        _10342 = _6582;\n        _10326 = true;\n    }\n    float _6674 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6674 > 0.0f)\n    {\n        float3 _6689 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6689;\n        if (dot(_6689, _6689) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6700 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6700.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6700.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6700.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6704 = t_1;\n        float3 _6705 = normalize(_6704);\n        t_1 = _6705;\n        float3 _6714 = cross(n, _6705) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _10349 = normalize((t_1 * s.hair_flow.x) + (_6714 * s.hair_flow.y));\n        }\n        else\n        {\n            _10349 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6714 * sin(s.anisotropy_rotation)));\n        }\n        _10347 = true;\n        _10348 = _6674;\n        _10350 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _10351 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _10352 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _10353 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6674;\n        _10326 = true;\n    }\n    FaLayers _10382 = { _10326, _10327, _10328, _10329, _10330, _10331, _10332, _10333, i.world_normal, _10335, _10336, _10337, _10338, _10339, _10340, _10341, _10342, _10343, _10344, _10345, _10346, _10347, _10348, _10349, _10350, _10351, _10352, _10353 };\n    return _10382;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6237 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6240 = _6237.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6240 * _6240, exp2((-9.27999973297119140625f) * ndv)) * _6240) + _6237.y)) + _6237.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5672 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5679 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5686 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5692 = dot(bx.xyz, d);\n    float _5696 = dot(by.xyz, d);\n    float _5700 = dot(bz.xyz, d);\n    float _5706;\n    if (_5692 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5706 = (1.0f - _5672) / _5692;\n    }\n    else\n    {\n        float _5720;\n        if (_5692 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5720 = ((-1.0f) - _5672) / _5692;\n        }\n        else\n        {\n            _5720 = 1000000015047466219876688855040.0f;\n        }\n        _5706 = _5720;\n    }\n    float tx = _5706;\n    float _5737;\n    if (_5696 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5737 = (1.0f - _5679) / _5696;\n    }\n    else\n    {\n        float _5750;\n        if (_5696 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5750 = ((-1.0f) - _5679) / _5696;\n        }\n        else\n        {\n            _5750 = 1000000015047466219876688855040.0f;\n        }\n        _5737 = _5750;\n    }\n    float ty = _5737;\n    float _5766;\n    if (_5700 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5766 = (1.0f - _5686) / _5700;\n    }\n    else\n    {\n        float _5779;\n        if (_5700 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5779 = ((-1.0f) - _5686) / _5700;\n        }\n        else\n        {\n            _5779 = 1000000015047466219876688855040.0f;\n        }\n        _5766 = _5779;\n    }\n    float _5791 = tx;\n    float _5794 = (_5791 > 0.0f) ? _5791 : 1000000015047466219876688855040.0f;\n    tx = _5794;\n    float _5795 = ty;\n    float _5798 = (_5795 > 0.0f) ? _5795 : 1000000015047466219876688855040.0f;\n    ty = _5798;\n    float _5808 = min(_5794, min(_5798, (_5766 > 0.0f) ? _5766 : 1000000015047466219876688855040.0f));\n    if (_5808 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5824 = (fa_world_pos + (d * _5808)) - posw.xyz;\n    float3 _5829;\n    if (dot(_5824, _5824) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5829 = normalize(_5824);\n    }\n    else\n    {\n        _5829 = d;\n    }\n    return _5829;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5505;\n    if (lv == 0)\n    {\n        _5505 = 0.0f;\n    }\n    else\n    {\n        _5505 = res + 2.0f;\n    }\n    float _5515;\n    if (lv == 0)\n    {\n        _5515 = 0.0f;\n    }\n    else\n    {\n        _5515 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5505, _5515)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5561;\n    if (res > 64.5f)\n    {\n        _5561 = 5.0f;\n    }\n    else\n    {\n        _5561 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5576 = clamp(rough, 0.0f, 1.0f) * (_5561 - 1.0f);\n    int _5583 = int(min(floor(_5576), _5561 - 2.0f));\n    float _5588 = _5576 - float(_5583);\n    float3 param = d;\n    float2 _5592 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5583;\n    float2 param_4 = _5592;\n    float3 _5602 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5588 < 0.00200000009499490261077880859375f)\n    {\n        return _5602;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5583 + 1;\n    float2 param_8 = _5592;\n    return lerp(_5602, fa_probe_level(param_5, param_6, param_7, param_8), _5588.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5855 = (1.0f - _682_fa_rpa_tile.w) - _682_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5859 = _5855 > 0.0005000000237487256526947021484375f;\n    bool _5865;\n    if (_5859)\n    {\n        _5865 = _682_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5865 = _5859;\n    }\n    if (_5865)\n    {\n        float _5871 = rough * rough;\n        float _5900 = 0.60000002384185791015625f * _5871;\n        outc = lerp(lerp(_682_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_682_fa_env_horizon.xyz, _682_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5871)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5900, 0.0500000007450580596923828125f + _5900, d.y).xxx), ((_682_fa_env_sky.xyz + _682_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5871 * 0.60000002384185791015625f).xxx) * _5855;\n    }\n    float4 _5964;\n    float4 _5985;\n    float4 _5999;\n    float4 _6013;\n    float4 _6027;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _682_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5855;\n        bool _5954;\n        if (_5859)\n        {\n            _5954 = _682_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5954 = _5859;\n        }\n        bool run = _5954;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5964 = _682_fa_rpa_tile;\n            }\n            else\n            {\n                _5964 = _682_fa_rpb_tile;\n            }\n            origin = _5964.xy;\n            res = _5964.z;\n            wgt = _5964.w;\n            run = _5964.w > 0.0f;\n            if (t == 1)\n            {\n                _5985 = _682_fa_rpa_pos;\n            }\n            else\n            {\n                _5985 = _682_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5999 = _682_fa_rpa_bx;\n            }\n            else\n            {\n                _5999 = _682_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6013 = _682_fa_rpa_by;\n            }\n            else\n            {\n                _6013 = _682_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6027 = _682_fa_rpa_bz;\n            }\n            else\n            {\n                _6027 = _682_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5985;\n                float4 param_2 = _5999;\n                float4 param_3 = _6013;\n                float4 param_4 = _6027;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6793 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6793, _6793) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6793), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6821;\n            if (L.aniso >= 0.0f)\n            {\n                _6821 = L.b;\n            }\n            else\n            {\n                _6821 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6821, v), _6821), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6852 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6852.x) + (L.f90.xxx * _6852.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6922 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6922.x) + _6922.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6973 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6977 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6988 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6988;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6973;\n    float param_5 = _6977;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6973.xxx);\n    FaLayers _7005 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7005;\n    float3 param_8 = _6988;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6977;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_682_fa_cl_info.x) + int(_682_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_682_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7299;\n    if (fa_lm.z > 0.5f)\n    {\n        _7299 = 0.0f;\n    }\n    else\n    {\n        _7299 = 1.0f - clamp(_682_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7309 = _7299 < 1.0f;\n    bool _7315;\n    if (_7309)\n    {\n        int param = li;\n        _7315 = fa_light_baked(param);\n    }\n    else\n    {\n        _7315 = _7309;\n    }\n    return _7315 ? _7299 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _860 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _873 = (c - (ru * hx)) - p;\n        float3 _879 = ru * (2.0f * hx);\n        float _885 = max(dot(_879, _879), 9.9999999392252902907785028219223e-09f);\n        float _889 = dot(_873, _879);\n        float t = clamp((-_889) / _885, 0.0f, 1.0f);\n        if (_860)\n        {\n            float _904 = dot(r, _879);\n            float _910 = _885 - (_904 * _904);\n            if (abs(_910) > (9.9999997473787516355514526367188e-06f * _885))\n            {\n                t = clamp(((dot(r, _873) * _904) - _889) / _910, 0.0f, 1.0f);\n            }\n        }\n        return (p + _873) + (_879 * t);\n    }\n    float3 q = p;\n    float _942 = dot(r, axis);\n    bool _950;\n    if (_860)\n    {\n        _950 = abs(_942) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _950 = _860;\n    }\n    if (_950)\n    {\n        float _960 = dot(c - p, axis) / _942;\n        if (_960 > 0.0f)\n        {\n            q = p + (r * _960);\n        }\n    }\n    float3 _973 = q - c;\n    float2 xy = float2(dot(_973, ru), dot(_973, uu));\n    if (shape > 0.5f)\n    {\n        float _988 = length(xy);\n        if (_988 > hx)\n        {\n            xy *= (hx / _988);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _741_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _741_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _780 = dot(d, right);\n    float _784 = dot(d, up);\n    float _795;\n    if (((_780 * _780) + (_784 * _784)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _795 = atan2(_784, _780) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _795 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_795 - floor(_795)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _556 = abs(d);\n    float _558 = _556.x;\n    float _560 = _556.y;\n    bool _561 = _558 >= _560;\n    bool _569;\n    if (_561)\n    {\n        _569 = _558 >= _556.z;\n    }\n    else\n    {\n        _569 = _561;\n    }\n    int _570;\n    if (_569)\n    {\n        _570 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _584;\n        if (_560 >= _556.z)\n        {\n            _584 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _584 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _570 = _584;\n    }\n    return _570;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1026 = fa_light_base(param);\n    bool _1030 = _682_fa_ambient.w > 4.5f;\n    int param_1 = _1026;\n    float4 _1034 = fa_light_texel(param_1);\n    int param_2 = _1026 + 1;\n    float4 _1039 = fa_light_texel(param_2);\n    float _1042 = _1039.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1054 = _1030 && (_1042 > 2.5f);\n    fa_light_is_area = _1054;\n    bool _1056 = _1042 < 0.5f;\n    float3 l;\n    if (_1056)\n    {\n        l = normalize(_1034.xyz);\n        if (_1030)\n        {\n            int param_3 = _1026 + 6;\n            float4 _1070 = fa_light_texel(param_3);\n            if (_1070.z > 0.5f)\n            {\n                int param_4 = _1026 + 4;\n                float4 _1080 = fa_light_texel(param_4);\n                int param_5 = _1026 + 5;\n                float4 _1085 = fa_light_texel(param_5);\n                float2 param_6 = _1070.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1080.xyz) * _1080.w, (-dot(world_pos, _1085.xyz)) * _1085.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1115 = _1034.xyz;\n        float3 _1117 = _1115 - world_pos;\n        float3 to_light = _1117;\n        float _1120 = length(_1117);\n        float reach = _1120;\n        bool front = true;\n        if (_1054)\n        {\n            int param_8 = _1026 + 7;\n            reach = max(_1120 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1026 + 4;\n            float4 _1144 = fa_light_texel(param_9);\n            int param_10 = _1026 + 5;\n            float4 _1149 = fa_light_texel(param_10);\n            int param_11 = _1026 + 6;\n            float4 _1154 = fa_light_texel(param_11);\n            float _1155 = _1154.w;\n            int param_12 = _1026 + 2;\n            float3 _1162 = normalize(fa_light_texel(param_12).xyz);\n            bool _1164 = _1155 > 1.5f;\n            bool _1172;\n            if (!_1164)\n            {\n                _1172 = dot(_1162, to_light) < 0.0f;\n            }\n            else\n            {\n                _1172 = _1164;\n            }\n            front = _1172;\n            float3 r = 0.0f.xxx;\n            bool _1179 = _682_fa_stereo_px.x > 0.0f;\n            bool _1190;\n            if (_1179)\n            {\n                _1190 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n            }\n            else\n            {\n                _1190 = _1179;\n            }\n            float4 _1191;\n            if (_1190)\n            {\n                _1191 = _682_fa_camera_pos_r;\n            }\n            else\n            {\n                _1191 = _682_fa_camera_pos;\n            }\n            float3 _1204 = _1191.xyz - world_pos;\n            bool _1208 = dot(n, n) > 0.5f;\n            bool _1216;\n            if (_1208)\n            {\n                _1216 = dot(_1204, _1204) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1216 = _1208;\n            }\n            if (_1216)\n            {\n                r = reflect(-normalize(_1204), normalize(n));\n            }\n            float3 param_13 = _1115;\n            float3 param_14 = _1162;\n            float3 param_15 = _1144.xyz;\n            float3 param_16 = _1149.xyz;\n            float param_17 = _1144.w;\n            float param_18 = _1149.w;\n            float param_19 = _1155;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1252 = length(to_light);\n        dist = _1252;\n        l = to_light / max(_1252, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1266 = reach / max(_1034.w, 0.001000000047497451305389404296875f);\n        float _1272 = clamp(1.0f - (_1266 * _1266), 0.0f, 1.0f);\n        float _1274;\n        if (front)\n        {\n            _1274 = _1272 * _1272;\n        }\n        else\n        {\n            _1274 = 0.0f;\n        }\n        atten = _1274;\n        bool _1285 = _1042 < 2.5f;\n        if ((_1042 > 1.5f) && _1285)\n        {\n            int param_22 = _1026 + 2;\n            float4 _1293 = fa_light_texel(param_22);\n            float _1303 = _1293.w;\n            int param_23 = _1026 + 3;\n            float4 _1308 = fa_light_texel(param_23);\n            float _1309 = _1308.x;\n            float cos_inner = _1309;\n            if (_1309 > 1.5f)\n            {\n                cos_inner = lerp(_1303, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1303, cos_inner, dot(-l, normalize(_1293.xyz)));\n        }\n        if (_1030 && (_1042 < 1.5f))\n        {\n            int param_24 = _1026 + 6;\n            float4 _1333 = fa_light_texel(param_24);\n            if (_1333.z > 0.5f)\n            {\n                float3 _1341 = -to_light;\n                int param_25 = _1026 + 4;\n                int param_26 = _1026 + 5;\n                float3 _1355 = fa_light_texel(param_25).xyz;\n                float3 _1359 = fa_light_texel(param_26).xyz;\n                float3 _1368 = float3(dot(_1341, _1355), dot(_1341, _1359), dot(_1341, cross(_1355, _1359)));\n                float3 param_27 = _1368;\n                int _1372 = fa_cube_face(param_27);\n                int param_28 = _1372;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1399 = float2(dot(_1368, cross(param_29, param_30)), dot(_1368, param_30)) / max(dot(_1368, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1403 = _1372 / 3;\n                float2 param_31 = _1333.xy + (float2(float(_1372 - (_1403 * 3)), float(_1403)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1399.x), 0.5f - (0.5f * _1399.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1026 + 7;\n            float4 _1433 = fa_light_texel(param_33);\n            if (_1433.z > 0.5f)\n            {\n                int param_34 = _1026 + 2;\n                int param_35 = _1026 + 4;\n                int param_36 = _1026 + 5;\n                float2 param_37 = _1433.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1030 && _1285)\n            {\n                int param_42 = _1026 + 6;\n                float4 _1480 = fa_light_texel(param_42);\n                int param_43 = _1026 + 7;\n                float4 _1485 = fa_light_texel(param_43);\n                bool _1488 = _1480.z > 0.5f;\n                bool _1495;\n                if (!_1488)\n                {\n                    _1495 = _1485.z > 0.5f;\n                }\n                else\n                {\n                    _1495 = _1488;\n                }\n                if (_1495)\n                {\n                    int param_44 = _1026 + 2;\n                    float4 _1502 = fa_light_texel(param_44);\n                    float3 _1506 = normalize(_1502.xyz);\n                    int param_45 = _1026 + 4;\n                    float4 _1511 = fa_light_texel(param_45);\n                    int param_46 = _1026 + 5;\n                    float4 _1516 = fa_light_texel(param_46);\n                    if (_1488)\n                    {\n                        float3 _1524 = -to_light;\n                        float _1531 = _1502.w;\n                        float _1547 = 0.5f / max(dot(_1524, _1506) * (sqrt(max(1.0f - (_1531 * _1531), 0.0f)) / max(_1531, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1480.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1524, _1511.xyz) * _1547), 0.5f - (dot(_1524, _1516.xyz) * _1547));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1485.z > 0.5f)\n                    {\n                        float2 param_49 = _1485.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1506;\n                        float3 param_52 = _1511.xyz;\n                        float3 param_53 = _1516.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10314 = _1039.xyz * atten;\n    if (_1030)\n    {\n        _10314 *= fa_light_tint;\n    }\n    int _1615;\n    if (_1056)\n    {\n        _1615 = 0;\n    }\n    else\n    {\n        _1615 = ((_1042 > 1.5f) && (_1042 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10325 = { l, _10314, atten, 1.0f, dist, _1615 };\n    return _10325;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4976 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4979 = _4976.w > 0.5f;\n    bool _4989;\n    if (_4979)\n    {\n        _4989 = abs(d - _4976.x) <= tol;\n    }\n    else\n    {\n        _4989 = _4979;\n    }\n    if (_4989)\n    {\n        best = min(best, mod(floor(_4976.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3206 = int(face.y + 0.5f);\n    int _3217 = 32 >> _3206;\n    int _3220 = 32 >> ((want < _3206) ? _3206 : want);\n    int n = _3220;\n    float2 _3232 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3244 = int2(clamp(floor(_3232 * float(_3220)), 0.0f.xx, float(_3220 - 1).xx));\n    int2 page = _3244;\n    int _3262 = (((((_3217 * _3217) - (_3220 * _3220)) * 4) / 3) + (_3244.y * _3220)) + _3244.x;\n    int param = int(face.x + 0.5f) + (_3262 >> 2);\n    float4 _3272 = fa_light_texel(param);\n    int _3275 = _3262 & 3;\n    float _3279;\n    if (_3275 == 0)\n    {\n        _3279 = _3272.x;\n    }\n    else\n    {\n        float _3287;\n        if (_3275 == 1)\n        {\n            _3287 = _3272.y;\n        }\n        else\n        {\n            float _3295;\n            if (_3275 == 2)\n            {\n                _3295 = _3272.z;\n            }\n            else\n            {\n                _3295 = _3272.w;\n            }\n            _3287 = _3295;\n        }\n        _3279 = _3287;\n    }\n    if (_3279 < 0.5f)\n    {\n        return -1;\n    }\n    int _3314 = int(_3279 + 0.5f);\n    int _3318 = (_3314 >> 14) & 15;\n    int _3320 = 32 >> _3318;\n    n = _3320;\n    float _3323 = float(_3320);\n    page = int2(clamp(floor(_3232 * _3323), 0.0f.xx, float(_3320 - 1).xx));\n    int _3335 = (_3314 & 16383) - 1;\n    int _3340 = int(_2371_fa_vsm_az.w + 0.5f);\n    float _3351 = ((2.0f * face.z) * q.z) / (_3323 * 128.0f);\n    float _3356;\n    if (biases.y > 0.0f)\n    {\n        _3356 = biases.y;\n    }\n    else\n    {\n        _3356 = 1.5f * _3351;\n    }\n    float3 _3370 = q + (dq * _3356);\n    float _3378 = _3370.z;\n    int _3398 = _3335 / _3340;\n    float2 _3408 = float2(float(_3335 - (_3398 * _3340)), float(_3398)) * 136.0f;\n    uv = ((_3408 + 4.0f.xx) + clamp(((((_3370.xy / ((2.0f * face.z) * max(_3378, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2371_fa_vsm_atlas.xy;\n    rect = float4((_3408 + 0.5f.xx) / _2371_fa_vsm_atlas.xy, (_3408 + 135.5f.xx) / _2371_fa_vsm_atlas.xy);\n    float _3438;\n    if (biases.x > 0.0f)\n    {\n        _3438 = biases.x;\n    }\n    else\n    {\n        _3438 = 1.5f * _3351;\n    }\n    z = float4(_3378 - (_3438 * (1.0f + (0.5f * biases.z))), _3351, (_3351 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3314 >> 18);\n    return _3318;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2418 = fa_shadow_depth(param, param_1);\n    float _2422;\n    if (conv.x < 0.5f)\n    {\n        _2422 = _2418;\n    }\n    else\n    {\n        _2422 = (conv.y * conv.z) / (conv.z - (_2418 * (conv.z - conv.y)));\n    }\n    return _2422;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2320;\n    if (gl_FragCoord.x >= _682_fa_stereo_px.x)\n    {\n        _2320 = _682_fa_stereo_px.x;\n    }\n    else\n    {\n        _2320 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2320, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2468 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2474 = float2(cos(_2468), sin(_2468));\n    float2 dir = _2474;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2483;\n        if (k < 0.0f)\n        {\n            _2483 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2483 = k;\n        }\n        float _2506 = clamp((_2483 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2524 = sqrt((float(i) + 0.5f) * 0.0625f) * _2506;\n            float2 param_3 = uv + (dir * (_2371_fa_shadow_bias.zw * _2524));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2538 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2538 < (zr - (_2524 * plane)))\n            {\n                sum += _2538;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2566 = sum / cnt;\n        float _2576;\n        if (k < 0.0f)\n        {\n            _2576 = (-k) / max(_2566, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2576 = k;\n        }\n        fa_shadow_want = ((max(zr - _2566, 0.0f) * unit) * _2576) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2474;\n    }\n    float lit = 0.0f;\n    int _2610 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2610; i_1++)\n    {\n        float _2629 = sqrt((float(i_1) + 0.5f) / float(_2610)) * radius;\n        float2 param_7 = uv + (dir * (_2371_fa_shadow_bias.zw * _2629));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2629 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2610);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3472 = _682_fa_pbr.z < 0.5f;\n    bool _3479;\n    if (!_3472)\n    {\n        _3479 = _2371_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3479 = _3472;\n    }\n    if (_3479)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2371_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3492 = fa_light_texel(param);\n    float _3493 = _3492.x;\n    if (_3493 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3502 = int(_3493 + 0.5f);\n    int param_1 = _3502;\n    float4 _3506 = fa_light_texel(param_1);\n    int param_2 = _3502 + 1;\n    float4 _3511 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3514 = _3506.y;\n    if (_3514 > 0.0f)\n    {\n        float _3531 = 1.0f - smoothstep(0.75f * _3514, _3514, length(world - _2371_fa_shadow_eye.xyz));\n        fade = _3531;\n        if (_3531 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3539 = _3506.x;\n    bool _3540 = _3539 > 2.5f;\n    int face = 0;\n    bool _3544 = _3539 > 3.5f;\n    bool _3556;\n    if (!_3544)\n    {\n        bool _3549 = !_3540;\n        bool _3555;\n        if (_3549)\n        {\n            _3555 = _3539 > 1.5f;\n        }\n        else\n        {\n            _3555 = _3549;\n        }\n        _3556 = _3555;\n    }\n    else\n    {\n        _3556 = _3544;\n    }\n    if (_3556)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3570 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3576 = sqrt(1.0f - (_3570 * _3570));\n    int _3581 = int(_3506.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3540)\n    {\n        int param_4 = _3502 + 2;\n        float4 _3600 = fa_light_texel(param_4);\n        int param_5 = (_3502 + 3) + face;\n        float4 _3607 = fa_light_texel(param_5);\n        if (_3607.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3618 = world - lpos;\n        float3 axis;\n        if (_3544)\n        {\n            int param_6 = face;\n            float3 param_7 = _3618;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3576;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3502 + 4;\n            float3 _3648 = fa_light_texel(param_12).xyz;\n            int param_13 = _3502 + 5;\n            float3 _3654 = fa_light_texel(param_13).xyz;\n            int param_14 = _3502 + 6;\n            float3 _3660 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3618, _3648), dot(_3618, _3654), dot(_3618, _3660));\n            float3 _3680 = float3(dot(n, _3648), dot(n, _3654), dot(n, _3660));\n            axis = _3680;\n            dq = _3680 * _3576;\n        }\n        planes = _3600.xy;\n        bool _3690 = q.z < _3600.x;\n        bool _3699;\n        if (!_3690)\n        {\n            _3699 = q.z > planes.y;\n        }\n        else\n        {\n            _3699 = _3690;\n        }\n        bool _3712;\n        if (!_3699)\n        {\n            _3712 = abs(q.x) > (_3600.w * q.z);\n        }\n        else\n        {\n            _3712 = _3699;\n        }\n        bool _3725;\n        if (!_3712)\n        {\n            _3725 = abs(q.y) > (_3600.w * q.z);\n        }\n        else\n        {\n            _3725 = _3712;\n        }\n        if (_3725)\n        {\n            return 1.0f;\n        }\n        float _3732 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3511.xy, min(sqrt(1.0f - (_3732 * _3732)) / max(abs(dot(n, _3618)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3607.xy, _3600.w, 0.0f);\n        int _3805 = clamp(int(floor(log2(max(max((_2371_fa_vsm_sel.x * dot(world - _2371_fa_shadow_eye.xyz, _2371_fa_shadow_fwd.xyz)) + _2371_fa_vsm_sel.y, 0.0f) / max(_3600.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3511.z)), int(_3607.z + 0.5f), 5);\n        own = _3805;\n        bool _3810 = (_3581 == 2) && (_3805 < 5);\n        wide = _3810;\n        tries = _3810 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3819 = (_3502 + 2) + (face * 6);\n        int param_15 = _3819;\n        int param_16 = _3819 + 1;\n        int param_17 = _3819 + 3;\n        float4 _3833 = fa_light_texel(param_17);\n        int param_18 = _3819 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3819 + 5;\n        float4 _3842 = fa_light_texel(param_19);\n        float _3854 = _3842.x * max(dot(_3833, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3871 = clamp(dot(n, _3833.xyz), -1.0f, 1.0f);\n        float _3890 = min(sqrt(1.0f - (_3871 * _3871)) / max(abs(dot(n, world - lpos)) / max(dot(_3833, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3893 = _3511.y;\n        float _3895;\n        if (_3893 > 0.0f)\n        {\n            _3895 = _3893;\n        }\n        else\n        {\n            _3895 = 1.5f * _3854;\n        }\n        float4 _3915 = float4(world + (n * (_3895 * _3576)), 1.0f);\n        float _3919 = dot(_3833, _3915);\n        if (_3919 < _3842.y)\n        {\n            return 1.0f;\n        }\n        float2 _3936 = float2(dot(fa_light_texel(param_15), _3915), dot(fa_light_texel(param_16), _3915)) / _3919.xx;\n        uv = _3936;\n        bool _3941 = _3936.x < rect.x;\n        bool _3950;\n        if (!_3941)\n        {\n            _3950 = uv.x > rect.z;\n        }\n        else\n        {\n            _3950 = _3941;\n        }\n        bool _3959;\n        if (!_3950)\n        {\n            _3959 = uv.y < rect.y;\n        }\n        else\n        {\n            _3959 = _3950;\n        }\n        bool _3968;\n        if (!_3959)\n        {\n            _3968 = uv.y > rect.w;\n        }\n        else\n        {\n            _3968 = _3959;\n        }\n        if (_3968)\n        {\n            return 1.0f;\n        }\n        float _3974 = _3511.x;\n        float _3976;\n        if (_3974 > 0.0f)\n        {\n            _3976 = _3974;\n        }\n        else\n        {\n            _3976 = 1.5f * _3854;\n        }\n        z = float4(_3919 - (_3976 * (1.0f + (0.5f * _3890))), _3854, (_3854 * min(_3890, 3.0f)) * 0.5f, 0.0f);\n        planes = _3842.yz;\n    }\n    float s = -1.0f;\n    int _4016;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4048;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3540)\n        {\n            if (wide)\n            {\n                _4016 = min((own + 2), 5);\n            }\n            else\n            {\n                _4016 = own;\n            }\n            int param_20 = _4016;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4037 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4037;\n            if (_4037 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4048 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4048 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3581;\n        float param_37 = _3506.w;\n        float param_38 = _4048;\n        float _4091 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4091 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4091;\n        if (_3540)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4111;\n    if (s < 0.0f)\n    {\n        _4111 = 1.0f;\n    }\n    else\n    {\n        _4111 = lerp(1.0f, s, fade);\n    }\n    return _4111;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5009 = _682_fa_ct_b.w > 0.5f;\n    bool _5015;\n    if (_5009)\n    {\n        _5015 = _682_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5015 = _5009;\n    }\n    bool _5021;\n    if (_5015)\n    {\n        _5021 = _2371_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5021 = _5015;\n    }\n    if (_5021)\n    {\n        int param = (int(_2371_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5033 = fa_light_texel(param);\n        float _5034 = _5033.z;\n        if (_5034 > 0.5f)\n        {\n            traced = true;\n            float _5047 = dot(_682_fa_ct_fwd.xyz, world) + _682_fa_ct_fwd.w;\n            float _5053 = ((0.00200000009499490261077880859375f * _5047) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5059 = float4(world, 1.0f);\n            float _5064 = dot(_682_fa_ct_vpw, _5059);\n            if (_5064 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5081 = float2(dot(_682_fa_ct_vpx, _5059), dot(_682_fa_ct_vpy, _5059)) / _5064.xx;\n                float _5086 = (_5081.x * 0.5f) + 0.5f;\n                float _5090;\n                if (_682_fa_ct_a.y > 0.5f)\n                {\n                    _5090 = (_5081.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5090 = 0.5f - (_5081.y * 0.5f);\n                }\n                bool _5106 = _5086 >= 0.0f;\n                bool _5112;\n                if (_5106)\n                {\n                    _5112 = _5086 < 1.0f;\n                }\n                else\n                {\n                    _5112 = _5106;\n                }\n                bool _5118;\n                if (_5112)\n                {\n                    _5118 = _5090 >= 0.0f;\n                }\n                else\n                {\n                    _5118 = _5112;\n                }\n                bool _5124;\n                if (_5118)\n                {\n                    _5124 = _5090 < 1.0f;\n                }\n                else\n                {\n                    _5124 = _5118;\n                }\n                if (_5124)\n                {\n                    int2 _5131 = int2(_682_fa_ct_a.zw);\n                    int2 _5142 = clamp(int2(float2(_5086, _5090) * _682_fa_ct_a.zw), int2(0, 0), _5131 - int2(1, 1));\n                    float _5146;\n                    if (_5034 < 1.5f)\n                    {\n                        _5146 = 1.0f;\n                    }\n                    else\n                    {\n                        _5146 = (_5034 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5161 = fa_screen_tex.Load(int3(_5142, 0));\n                    bool _5164 = _5161.w > 0.5f;\n                    bool _5174;\n                    if (_5164)\n                    {\n                        _5174 = abs(_5047 - _5161.x) <= _5053;\n                    }\n                    else\n                    {\n                        _5174 = _5164;\n                    }\n                    if (_5174)\n                    {\n                        best = mod(floor(_5161.z / _5146), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5142 + int2(-1, -1);\n                        int2 param_2 = _5131;\n                        float param_3 = _5047;\n                        float param_4 = _5053;\n                        float param_5 = _5146;\n                        float param_6 = best;\n                        float _5199 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5199;\n                        int2 param_7 = _5142 + int2(0, -1);\n                        int2 param_8 = _5131;\n                        float param_9 = _5047;\n                        float param_10 = _5053;\n                        float param_11 = _5146;\n                        float param_12 = _5199;\n                        float _5214 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5214;\n                        int2 param_13 = _5142 + int2(1, -1);\n                        int2 param_14 = _5131;\n                        float param_15 = _5047;\n                        float param_16 = _5053;\n                        float param_17 = _5146;\n                        float param_18 = _5214;\n                        float _5229 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5229;\n                        int2 param_19 = _5142 + int2(-1, 0);\n                        int2 param_20 = _5131;\n                        float param_21 = _5047;\n                        float param_22 = _5053;\n                        float param_23 = _5146;\n                        float param_24 = _5229;\n                        float _5244 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5244;\n                        int2 param_25 = _5142 + int2(1, 0);\n                        int2 param_26 = _5131;\n                        float param_27 = _5047;\n                        float param_28 = _5053;\n                        float param_29 = _5146;\n                        float param_30 = _5244;\n                        float _5259 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5259;\n                        int2 param_31 = _5142 + int2(-1, 1);\n                        int2 param_32 = _5131;\n                        float param_33 = _5047;\n                        float param_34 = _5053;\n                        float param_35 = _5146;\n                        float param_36 = _5259;\n                        float _5274 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5274;\n                        int2 param_37 = _5142 + int2(0, 1);\n                        int2 param_38 = _5131;\n                        float param_39 = _5047;\n                        float param_40 = _5053;\n                        float param_41 = _5146;\n                        float param_42 = _5274;\n                        float _5289 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5289;\n                        int2 param_43 = _5142 + int2(1, 1);\n                        int2 param_44 = _5131;\n                        float param_45 = _5047;\n                        float param_46 = _5053;\n                        float param_47 = _5146;\n                        float param_48 = _5289;\n                        float _5304 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5304;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5307 = !traced;\n    bool _5314;\n    if (!_5307)\n    {\n        _5314 = _682_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5314 = _5307;\n    }\n    if (_5314)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5327 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5327;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2359;\n    if (i == 0)\n    {\n        _2359 = _2371_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2377;\n        if (i == 1)\n        {\n            _2377 = _2371_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2385;\n            if (i == 2)\n            {\n                _2385 = _2371_fa_shadow_split.z;\n            }\n            else\n            {\n                _2385 = _2371_fa_shadow_split.w;\n            }\n            _2377 = _2385;\n        }\n        _2359 = _2377;\n    }\n    return _2359;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2675 = max(_2371_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2680 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2686 = sqrt(1.0f - (_2680 * _2680));\n    float _2694 = min(_2686 / max(_2680, 0.20000000298023223876953125f), 4.0f);\n    float _2699;\n    if (_2371_fa_shadow_bias.y > 0.0f)\n    {\n        _2699 = _2371_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2699 = 1.5f * _2371_fa_shadow_info[ci].x;\n    }\n    float4 _2724 = mul(float4(world + (n * (_2699 * _2686)), 1.0f), _2371_fa_shadow_mat[ci]);\n    rect = _2371_fa_shadow_rect[ci];\n    uv = _2724.xy;\n    z = 0.0f.xxxx;\n    float _2732 = _2724.x;\n    bool _2735 = _2732 < rect.x;\n    bool _2744;\n    if (!_2735)\n    {\n        _2744 = _2732 > rect.z;\n    }\n    else\n    {\n        _2744 = _2735;\n    }\n    bool _2753;\n    if (!_2744)\n    {\n        _2753 = _2724.y < rect.y;\n    }\n    else\n    {\n        _2753 = _2744;\n    }\n    bool _2762;\n    if (!_2753)\n    {\n        _2762 = _2724.y > rect.w;\n    }\n    else\n    {\n        _2762 = _2753;\n    }\n    bool _2769;\n    if (!_2762)\n    {\n        _2769 = _2724.z > 1.0f;\n    }\n    else\n    {\n        _2769 = _2762;\n    }\n    if (_2769)\n    {\n        return false;\n    }\n    float _2778;\n    if (_2371_fa_shadow_bias.x > 0.0f)\n    {\n        _2778 = _2371_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2778 = 1.5f * _2371_fa_shadow_info[ci].x;\n    }\n    z = float4(_2724.z - ((_2778 * (1.0f + (0.5f * _2694))) / _2675), _2371_fa_shadow_info[ci].x, _2675, ((_2371_fa_shadow_info[ci].x * min(_2694, 3.0f)) * 0.5f) / _2675);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2371_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2828 = fa_vsm_texel(param);\n    int _2831 = entry & 3;\n    float _2834;\n    if (_2831 == 0)\n    {\n        _2834 = _2828.x;\n    }\n    else\n    {\n        float _2842;\n        if (_2831 == 1)\n        {\n            _2842 = _2828.y;\n        }\n        else\n        {\n            float _2850;\n            if (_2831 == 2)\n            {\n                _2850 = _2828.z;\n            }\n            else\n            {\n                _2850 = _2828.w;\n            }\n            _2842 = _2850;\n        }\n        _2834 = _2842;\n    }\n    return _2834;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2877 = 0.125f * exp2(float(level));\n    float _2883 = exp2(float(got - level));\n    float _2906 = _2877 * _2883;\n    return float4(_2371_fa_vsm_win[got].xy + (floor((page + floor(((_2371_fa_vsm_win[level].xy - _2371_fa_vsm_win[got].xy) / _2877.xx) + 0.5f.xx)) / _2883.xx) * _2906), _2906, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2925 = 0.125f * exp2(float(level));\n    float2 _2934 = floor((at - _2371_fa_vsm_win[level].xy) / _2925.xx);\n    float _2936 = _2934.x;\n    bool _2937 = _2936 < 0.0f;\n    bool _2944;\n    if (!_2937)\n    {\n        _2944 = _2934.y < 0.0f;\n    }\n    else\n    {\n        _2944 = _2937;\n    }\n    bool _2951;\n    if (!_2944)\n    {\n        _2951 = _2936 >= 64.0f;\n    }\n    else\n    {\n        _2951 = _2944;\n    }\n    bool _2958;\n    if (!_2951)\n    {\n        _2958 = _2934.y >= 64.0f;\n    }\n    else\n    {\n        _2958 = _2951;\n    }\n    if (_2958)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2974 = (int2(_2371_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2934)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2974.y * 64) + _2974.x;\n    float _2986 = fa_vsm_entry(param, param_1);\n    if (_2986 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2998 = (int(_2986 + 0.5f) >> 14) & 15;\n    if (_2998 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2998;\n        float2 param_4 = _2934;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2986);\n    }\n    return float4(_2371_fa_vsm_win[level].xy + (_2934 * _2925), _2925, _2986);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3035 = int(found.w + 0.5f);\n    int _3043 = (_3035 & 16383) - 1;\n    int _3049 = int(_2371_fa_vsm_az.w + 0.5f);\n    float _3053 = found.z * 0.0078125f;\n    float _3058;\n    if (_2371_fa_shadow_bias.y > 0.0f)\n    {\n        _3058 = _2371_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3058 = found.z * 0.01171875f;\n    }\n    float _3071 = _3058 * b.z;\n    int _3097 = _3043 / _3049;\n    float2 _3108 = float2(float(_3043 - (_3097 * _3049)), float(_3097)) * 136.0f;\n    uv = ((_3108 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3071)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2371_fa_vsm_atlas.xy;\n    rect = float4((_3108 + 0.5f.xx) / _2371_fa_vsm_atlas.xy, (_3108 + 135.5f.xx) / _2371_fa_vsm_atlas.xy);\n    float _3142 = max(_2371_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3147;\n    if (_2371_fa_shadow_bias.x > 0.0f)\n    {\n        _3147 = _2371_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3147 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3071)) - _2371_fa_vsm_ax.w) * _2371_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3147 * (1.0f + (0.5f * b.w))) / _3142), _3053, _3142, ((_3053 * min(b.w, 3.0f)) * 0.5f) / _3142);\n    fa_vsm_fresh = float(_3035 >> 18);\n    return (_3035 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_682_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4131 = int(_2371_fa_shadow_cfg.x + 0.5f);\n    if (_4131 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4140 = _2371_fa_shadow_lcfg.y > 0.5f;\n    float _4150 = dot(world - _2371_fa_shadow_eye.xyz, _2371_fa_shadow_fwd.xyz);\n    float _4153;\n    if (_4140)\n    {\n        _4153 = _2371_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4131 - 1;\n        _4153 = fa_shadow_split_at(param);\n    }\n    if (_4150 > _4153)\n    {\n        return 1.0f;\n    }\n    int _4175 = int(_2371_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4140)\n    {\n        int _4192 = int(_2371_fa_vsm_sel.w + 0.5f);\n        float _4207 = log2(max(((_2371_fa_vsm_sel.x * _4150) + _2371_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2371_fa_vsm_sel.z;\n        int _4212 = clamp(int(floor(_4207)), 0, _4192);\n        own = _4212;\n        if (((_2371_fa_shadow_cfg.y > 0.0f) && (_4207 > 0.0f)) && (_4212 < _4192))\n        {\n            t = clamp((frac(_4207) - (1.0f - _2371_fa_shadow_cfg.y)) / _2371_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4237 = (_4175 == 2) && (own < _4192);\n        wide = _4237;\n        int _4239;\n        if (_4237)\n        {\n            _4239 = min((own + 2), _4192);\n        }\n        else\n        {\n            _4239 = own;\n        }\n        m = _4239;\n        end = _4192 + 1;\n        tries = _4192 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4255 = _4131 > 1;\n        bool _4262;\n        if (_4255)\n        {\n            _4262 = _4150 > _2371_fa_shadow_split.x;\n        }\n        else\n        {\n            _4262 = _4255;\n        }\n        if (_4262)\n        {\n            m = 1;\n        }\n        bool _4266 = _4131 > 2;\n        bool _4273;\n        if (_4266)\n        {\n            _4273 = _4150 > _2371_fa_shadow_split.y;\n        }\n        else\n        {\n            _4273 = _4266;\n        }\n        if (_4273)\n        {\n            m = 2;\n        }\n        bool _4277 = _4131 > 3;\n        bool _4284;\n        if (_4277)\n        {\n            _4284 = _4150 > _2371_fa_shadow_split.z;\n        }\n        else\n        {\n            _4284 = _4277;\n        }\n        if (_4284)\n        {\n            m = 3;\n        }\n        int _4288 = min(_4131, 4);\n        end = _4288;\n        tries = _4288;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4140)\n    {\n        pa = float4(dot(world, _2371_fa_vsm_ax.xyz), dot(world, _2371_fa_vsm_ay.xyz), dot(n, _2371_fa_vsm_ax.xyz), dot(n, _2371_fa_vsm_ay.xyz));\n        float _4324 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4330 = sqrt(1.0f - (_4324 * _4324));\n        pb = float4(dot(world, _2371_fa_vsm_az.xyz), dot(n, _2371_fa_vsm_az.xyz), _4330, min(_4330 / max(_4324, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4423;\n    int _4494;\n    float _4522;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4140)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4377 = fa_vsm_page_at(param_1, param_2);\n            float _4379 = _4377.w;\n            bool _4380 = _4379 >= 0.0f;\n            has = _4380;\n            none = (_4379 > (-1.5f)) && (!_4380);\n            if (_4380)\n            {\n                float4 param_3 = _4377;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4400 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4400;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4416 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4416;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4423 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4423 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4175;\n            float param_25 = _2371_fa_shadow_cfg.w;\n            float param_26 = _4423;\n            float _4465 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4465;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4494 = end;\n            }\n            else\n            {\n                _4494 = m + 1;\n            }\n            m = _4494;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4140)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2371_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4522 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4522 = _2371_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4541 = _2371_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4522, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4150 - (fa_shadow_split_at(param_29) - _4541)) / _4541, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4140)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4140)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4590 = max(_2371_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2371_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4150 - (_2371_fa_shadow_split.x - _4590)) / _4590, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4611;\n        if ((found + 1) < _4131)\n        {\n            _4611 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4611 = 1.0f;\n        }\n        s = lerp(s, _4611, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4783 = _682_fa_ct_b.y > 0.5f;\n    bool _4789;\n    if (_4783)\n    {\n        _4789 = _682_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4789 = _4783;\n    }\n    if (_4789)\n    {\n        float _4803 = dot(_682_fa_ct_fwd.xyz, fa_world_pos) + _682_fa_ct_fwd.w;\n        float4 _4811 = float4(fa_world_pos, 1.0f);\n        float _4817 = dot(_682_fa_ct_vpw, _4811);\n        if (_4817 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4836 = float2(dot(_682_fa_ct_vpx, _4811), dot(_682_fa_ct_vpy, _4811)) / _4817.xx;\n            float _4841 = (_4836.x * 0.5f) + 0.5f;\n            float _4845;\n            if (_682_fa_ct_a.y > 0.5f)\n            {\n                _4845 = (_4836.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4845 = 0.5f - (_4836.y * 0.5f);\n            }\n            bool _4861 = _4841 >= 0.0f;\n            bool _4867;\n            if (_4861)\n            {\n                _4867 = _4841 < 1.0f;\n            }\n            else\n            {\n                _4867 = _4861;\n            }\n            bool _4873;\n            if (_4867)\n            {\n                _4873 = _4845 >= 0.0f;\n            }\n            else\n            {\n                _4873 = _4867;\n            }\n            bool _4879;\n            if (_4873)\n            {\n                _4879 = _4845 < 1.0f;\n            }\n            else\n            {\n                _4879 = _4873;\n            }\n            if (_4879)\n            {\n                float4 _4904 = fa_screen_tex.Load(int3(clamp(int2(float2(_4841, _4845) * _682_fa_ct_a.zw), int2(0, 0), int2(_682_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4907 = _4904.w > 0.5f;\n                bool _4923;\n                if (_4907)\n                {\n                    _4923 = abs(_4803 - _4904.x) <= (((0.00200000009499490261077880859375f * _4803) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4923 = _4907;\n                }\n                if (_4923)\n                {\n                    rt_hit = true;\n                    rt_vis = _4904.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4930 = !rt_hit;\n    bool _4937;\n    if (!_4930)\n    {\n        _4937 = _682_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4937 = _4930;\n    }\n    if (_4937)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4946 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4946;\n    }\n    if (rt_hit)\n    {\n        float _4953;\n        if (_682_fa_ct_b.z > 0.5f)\n        {\n            _4953 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4953 = rt_vis;\n        }\n        return _4953;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7026 = _682_fa_ct_a.x < 0.5f;\n    bool _7033;\n    if (!_7026)\n    {\n        _7033 = _2371_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7033 = _7026;\n    }\n    if (_7033)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2371_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7046 = fa_light_texel(param);\n    float _7047 = _7046.y;\n    float len = _7047;\n    if (_7047 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7057 = _682_fa_stereo_px.x > 0.0f;\n    bool _7065;\n    if (_7057)\n    {\n        _7065 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n    }\n    else\n    {\n        _7065 = _7057;\n    }\n    float4 _7066;\n    if (_7065)\n    {\n        _7066 = _682_fa_camera_pos_r;\n    }\n    else\n    {\n        _7066 = _682_fa_camera_pos;\n    }\n    float _7077 = length(world - _7066.xyz);\n    float _7086 = 1.0f - smoothstep(0.5f * _682_fa_ct_b.x, _682_fa_ct_b.x, _7077);\n    if (_7086 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7092 = len;\n    float _7095 = min(_7092, 0.89999997615814208984375f * dist);\n    len = _7095;\n    float _7100 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7077);\n    float _7105 = _7100 + (0.5f * _7095);\n    float3 _7111 = world + (gn * _7100);\n    float _7113 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7174;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7128 = (float(k) + _7113) * 0.083333335816860198974609375f;\n        float3 _7136 = _7111 + (l * (_7128 * len));\n        float4 _7142 = float4(_7136, 1.0f);\n        float _7147 = dot(_682_fa_ct_vpw, _7142);\n        if (_7147 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7165 = float2(dot(_682_fa_ct_vpx, _7142), dot(_682_fa_ct_vpy, _7142)) / _7147.xx;\n        float _7169 = _7165.x * 0.5f;\n        float _7170 = _7169 + 0.5f;\n        if (_682_fa_ct_a.y > 0.5f)\n        {\n            _7174 = (_7165.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7174 = 0.5f - (_7165.y * 0.5f);\n        }\n        bool _7190 = _7170 < 0.0f;\n        bool _7197;\n        if (!_7190)\n        {\n            _7197 = _7170 >= 1.0f;\n        }\n        else\n        {\n            _7197 = _7190;\n        }\n        bool _7204;\n        if (!_7197)\n        {\n            _7204 = _7174 < 0.0f;\n        }\n        else\n        {\n            _7204 = _7197;\n        }\n        bool _7211;\n        if (!_7204)\n        {\n            _7211 = _7174 >= 1.0f;\n        }\n        else\n        {\n            _7211 = _7204;\n        }\n        if (_7211)\n        {\n            break;\n        }\n        float4 _7235 = fa_screen_tex.Load(int3(clamp(int2(float2(_7170, _7174) * _682_fa_ct_a.zw), int2(0, 0), int2(_682_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7235.w < 0.5f)\n        {\n            continue;\n        }\n        float _7253 = (dot(_682_fa_ct_fwd.xyz, _7136) + _682_fa_ct_fwd.w) - _7235.x;\n        if ((_7253 > _7100) && (_7253 < _7105))\n        {\n            occ = max(occ, (1.0f - (_7128 * _7128)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7170, 0.5f - _7169), min(_7174, 1.0f - _7174))));\n        }\n    }\n    return 1.0f - (occ * _7086);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7382 = fa_baked_keep(param);\n    if (_7382 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10480 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10480;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7408 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10482 = _7408.color;\n    float _10483 = _7408.attenuation;\n    float _10484 = _7408.shadow;\n    bool _7412 = shadow_always || fa_light_is_area;\n    bool _7419;\n    if (!_7412)\n    {\n        _7419 = _2371_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7419 = _7412;\n    }\n    bool _7428;\n    if (!_7419)\n    {\n        _7428 = dot(seen, _7408.direction) > 0.0f;\n    }\n    else\n    {\n        _7428 = _7419;\n    }\n    bool _7437;\n    if (!_7428)\n    {\n        _7437 = dot(coat, _7408.direction) > 0.0f;\n    }\n    else\n    {\n        _7437 = _7428;\n    }\n    bool _7444;\n    if (_7437)\n    {\n        _7444 = _7408.type == 0;\n    }\n    else\n    {\n        _7444 = _7437;\n    }\n    if (_7444 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7408.direction;\n        float _7455 = fa_shadow_factor(param_5, param_6);\n        _10484 = _7455;\n        _10482 *= _7455;\n    }\n    else\n    {\n        bool _7470;\n        if (_7437)\n        {\n            _7470 = _7408.type != 0;\n        }\n        else\n        {\n            _7470 = _7437;\n        }\n        bool _7476;\n        if (_7470)\n        {\n            _7476 = _10483 > 0.0f;\n        }\n        else\n        {\n            _7476 = _7470;\n        }\n        if (_7476)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7408.direction;\n            float _7495 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10484 = _7495;\n            _10482 *= _7495;\n        }\n    }\n    bool _7509;\n    if (_7437)\n    {\n        _7509 = _682_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7509 = _7437;\n    }\n    bool _7515;\n    if (_7509)\n    {\n        _7515 = _10483 > 0.0f;\n    }\n    else\n    {\n        _7515 = _7509;\n    }\n    if (_7515)\n    {\n        float _7522;\n        if (_7408.type == 0)\n        {\n            _7522 = 1000000000.0f;\n        }\n        else\n        {\n            _7522 = _7408._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7408.direction;\n        float param_18 = _7522;\n        float _7540 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10484 *= _7540;\n        _10482 *= _7540;\n    }\n    float _7553 = _10483;\n    float _7554 = _7553 * _7382;\n    _10483 = _7554;\n    float3 _7558 = _10482;\n    float3 _7559 = _7558 * _7382;\n    _10482 = _7559;\n    LightSample _10499 = { _7408.direction, _7559, _7554, _10484, _7408._distance, _7408.type };\n    return _10499;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2371_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2371_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4655 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4658;\n            if (_4655 == 0)\n            {\n                _4658 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4666;\n                if (_4655 == 1)\n                {\n                    _4666 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4674;\n                    if (_4655 == 2)\n                    {\n                        _4674 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4682;\n                        if (_4655 == 3)\n                        {\n                            _4682 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4692 = (_4655 == 4).xxx;\n                            _4682 = float3(_4692.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4692.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4692.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4674 = _4682;\n                    }\n                    _4666 = _4674;\n                }\n                _4658 = _4666;\n            }\n            paint = lerp(_4658, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4714 = int(_2371_fa_shadow_cfg.x + 0.5f);\n    float _4724 = dot(world - _2371_fa_shadow_eye.xyz, _2371_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4727 = _4714 > 0;\n    bool _4736;\n    if (_4727)\n    {\n        int param = _4714 - 1;\n        _4736 = _4724 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4736 = _4727;\n    }\n    if (_4736)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4740 = _4714 > 1;\n        bool _4747;\n        if (_4740)\n        {\n            _4747 = _4724 > _2371_fa_shadow_split.x;\n        }\n        else\n        {\n            _4747 = _4740;\n        }\n        if (_4747)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4751 = _4714 > 2;\n        bool _4758;\n        if (_4751)\n        {\n            _4758 = _4724 > _2371_fa_shadow_split.y;\n        }\n        else\n        {\n            _4758 = _4751;\n        }\n        if (_4758)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4762 = _4714 > 3;\n        bool _4769;\n        if (_4762)\n        {\n            _4769 = _4724 > _2371_fa_shadow_split.z;\n        }\n        else\n        {\n            _4769 = _4762;\n        }\n        if (_4769)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7641 = int2(frag) & int2(3, 3);\n    int _7644 = _7641.x;\n    int _7647 = _7641.y;\n    int _7648 = _7647 & 1;\n    int _7661 = _7647 >> 1;\n    return (float((4 * ((2 * ((_7644 & 1) ^ _7648)) + _7648)) + ((2 * ((_7644 >> 1) ^ _7661)) + _7661)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7684 = _682_fa_retro.z > 0.5f;\n    if (_7684)\n    {\n        float3 param = c;\n        float3 _7689 = fa_linear_to_srgb(param);\n        c = _7689;\n    }\n    float _7694 = exp2(_682_fa_retro.x) - 1.0f;\n    float _7699;\n    if (_682_fa_retro.y > 0.5f)\n    {\n        float _7709;\n        if (gl_FragCoord.x >= _682_fa_stereo_px.x)\n        {\n            _7709 = _682_fa_stereo_px.x;\n        }\n        else\n        {\n            _7709 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7709, 0.0f);\n        _7699 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7699 = 0.5f;\n    }\n    c = floor((c * _7694) + _7699.xxx) / _7694.xxx;\n    if (_7684)\n    {\n        float3 param_2 = c;\n        float3 _7739 = fa_srgb_to_linear(param_2);\n        c = _7739;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10043 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10043 = -_10043;\n    }\n    float2 param = fa_uv;\n    float2 _9559 = fa_retro_uv(param);\n    bool _9566 = _682_fa_stereo_px.x > 0.0f;\n    bool _9574;\n    if (_9566)\n    {\n        _9574 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n    }\n    else\n    {\n        _9574 = _9566;\n    }\n    float4 _9575;\n    if (_9574)\n    {\n        _9575 = _682_fa_camera_pos_r;\n    }\n    else\n    {\n        _9575 = _682_fa_camera_pos;\n    }\n    float3 _9587 = normalize(_9575.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10056 = { fa_world_pos, _10043, fa_world_tangent, _9559, fa_vertex_color, _9587, gl_FrontFacing };\n    SurfaceInput param_2 = _10056;\n    Surface _9595 = fa_standard_surface(param_2);\n    float3 _10082 = _9595.albedo;\n    float _10083 = _9595.alpha;\n    float3 _10084 = _9595.normal;\n    float _10085 = _9595.metallic;\n    float _10086 = _9595.roughness;\n    float _10087 = _9595.occlusion;\n    float3 _10088 = _9595.emission;\n    float _10089 = _9595.clearcoat;\n    float _10090 = _9595.clearcoat_roughness;\n    float3 _10091 = _9595.sheen_color;\n    float _10092 = _9595.sheen_roughness;\n    float _10093 = _9595.anisotropy;\n    float _10094 = _9595.anisotropy_rotation;\n    float _10095 = _9595.specular;\n    float _10096 = _9595.ior;\n    float3 _10097 = _9595.specular_color;\n    float _10098 = _9595.transmission;\n    float _10099 = _9595.thickness;\n    float3 _10100 = _9595.attenuation_color;\n    float _10101 = _9595.attenuation_distance;\n    float _10102 = _9595.hair;\n    float _10103 = _9595.hair_shift;\n    float _10104 = _9595.hair_secondary_shift;\n    float3 _10105 = _9595.hair_secondary_color;\n    float _10106 = _9595.hair_wrap;\n    float2 _10107 = _9595.hair_flow;\n    SurfaceInput _10064 = { fa_world_pos, _10043, fa_world_tangent, _9559, fa_vertex_color, _9587, gl_FrontFacing };\n    SurfaceInput param_3 = _10064;\n    Surface param_4 = _9595;\n    surface(param_3, param_4);\n    _10082 = param_4.albedo;\n    _10083 = param_4.alpha;\n    _10084 = param_4.normal;\n    _10085 = param_4.metallic;\n    _10086 = param_4.roughness;\n    _10087 = param_4.occlusion;\n    _10088 = param_4.emission;\n    _10089 = param_4.clearcoat;\n    _10090 = param_4.clearcoat_roughness;\n    _10091 = param_4.sheen_color;\n    _10092 = param_4.sheen_roughness;\n    _10093 = param_4.anisotropy;\n    _10094 = param_4.anisotropy_rotation;\n    _10095 = param_4.specular;\n    _10096 = param_4.ior;\n    _10097 = param_4.specular_color;\n    _10098 = param_4.transmission;\n    _10099 = param_4.thickness;\n    _10100 = param_4.attenuation_color;\n    _10101 = param_4.attenuation_distance;\n    _10102 = param_4.hair;\n    _10103 = param_4.hair_shift;\n    _10104 = param_4.hair_secondary_shift;\n    _10105 = param_4.hair_secondary_color;\n    _10106 = param_4.hair_wrap;\n    _10107 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10043;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10082 = param_7;\n    _10084 = param_8;\n    if (_682_fa_emissive.w < 0.5f)\n    {\n        Surface _10213 = { _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107 };\n        Surface param_9 = _10213;\n        float3 param_10 = _10043;\n        fa_apply_weather(param_9, param_10);\n        _10082 = param_9.albedo;\n        _10083 = param_9.alpha;\n        _10084 = param_9.normal;\n        _10085 = param_9.metallic;\n        _10086 = param_9.roughness;\n        _10087 = param_9.occlusion;\n        _10088 = param_9.emission;\n        _10089 = param_9.clearcoat;\n        _10090 = param_9.clearcoat_roughness;\n        _10091 = param_9.sheen_color;\n        _10092 = param_9.sheen_roughness;\n        _10093 = param_9.anisotropy;\n        _10094 = param_9.anisotropy_rotation;\n        _10095 = param_9.specular;\n        _10096 = param_9.ior;\n        _10097 = param_9.specular_color;\n        _10098 = param_9.transmission;\n        _10099 = param_9.thickness;\n        _10100 = param_9.attenuation_color;\n        _10101 = param_9.attenuation_distance;\n        _10102 = param_9.hair;\n        _10103 = param_9.hair_shift;\n        _10104 = param_9.hair_secondary_shift;\n        _10105 = param_9.hair_secondary_color;\n        _10106 = param_9.hair_wrap;\n        _10107 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_682_fa_emissive.w > 0.5f)\n    {\n        result = _10082;\n    }\n    else\n    {\n        float3 _9646 = _10084;\n        float3 _9647 = normalize(_9646);\n        _10084 = _9647;\n        float3 param_11 = _9647;\n        SurfaceInput _10072 = { fa_world_pos, _10043, fa_world_tangent, _9559, fa_vertex_color, _9587, gl_FrontFacing };\n        SurfaceInput param_12 = _10072;\n        Surface _10266 = { _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107 };\n        Surface param_13 = _10266;\n        float3 param_14 = fa_indirect_diffuse(param_11);\n        float3 lit = ambient(param_12, param_13, param_14);\n        int _9666 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9666; ln++)\n        {\n            int param_15 = ln;\n            int _9679 = fa_cl_light(param_15);\n            int param_16 = _9679;\n            if (fa_baked_keep(param_16) <= 0.0f)\n            {\n                continue;\n            }\n            int param_17 = _9679;\n            float3 param_18 = fa_world_pos;\n            float3 param_19 = _10043;\n            float3 param_20 = _10043;\n            float3 param_21 = _10043;\n            bool param_22 = true;\n            LightSample _9700 = fa_light_shadowed(param_17, param_18, param_19, param_20, param_21, param_22);\n            SurfaceInput _10080 = { fa_world_pos, _10043, fa_world_tangent, _9559, fa_vertex_color, _9587, gl_FrontFacing };\n            SurfaceInput param_23 = _10080;\n            Surface _10293 = { _10082, _10083, _10084, _10085, _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107 };\n            Surface param_24 = _10293;\n            LightSample param_25 = _9700;\n            lit += light(param_23, param_24, param_25);\n        }\n        result = lit;\n    }\n    float3 _9715 = result;\n    float3 _9716 = _9715 + _10088;\n    result = _9716;\n    float3 param_26 = _9716;\n    float3 param_27 = fa_world_pos;\n    result = fa_shadow_debug(param_26, param_27);\n    bool _9725 = _682_fa_fog.w > 0.0f;\n    bool _9732;\n    if (!_9725)\n    {\n        _9732 = _682_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9732 = _9725;\n    }\n    if (_9732)\n    {\n        bool _9748;\n        if (_9566)\n        {\n            _9748 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n        }\n        else\n        {\n            _9748 = _9566;\n        }\n        float4 _9749;\n        if (_9748)\n        {\n            _9749 = _682_fa_camera_pos_r;\n        }\n        else\n        {\n            _9749 = _682_fa_camera_pos;\n        }\n        float3 _9759 = fa_world_pos - _9749.xyz;\n        float _9765 = dot(_9759, _682_fa_fog_c.xyz);\n        bool _9769 = _682_fa_fog_c.w > 0.5f;\n        float _9770;\n        if (_9769)\n        {\n            _9770 = _9765;\n        }\n        else\n        {\n            _9770 = length(_9759);\n        }\n        float _9782 = _9770 - _682_fa_fog_b.x;\n        if (_9782 > 0.0f)\n        {\n            float _9791 = _682_fa_fog.w * _9782;\n            float tau = _9791 * _9791;\n            if (_682_fa_fog_b.y > 0.0f)\n            {\n                float _9807;\n                if (_9769)\n                {\n                    _9807 = fa_world_pos.y - (_682_fa_fog_c.y * _9765);\n                }\n                else\n                {\n                    bool _9827;\n                    if (_9566)\n                    {\n                        _9827 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9827 = _9566;\n                    }\n                    float4 _9828;\n                    if (_9827)\n                    {\n                        _9828 = _682_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9828 = _682_fa_camera_pos;\n                    }\n                    _9807 = _9828.y;\n                }\n                float _9847 = lerp(_9807, fa_world_pos.y, clamp(_682_fa_fog_b.x / _9770, 0.0f, 1.0f));\n                float _9851 = fa_world_pos.y - _9847;\n                float _9856 = _9847 - _682_fa_fog_b.z;\n                float _9861 = fa_world_pos.y - _682_fa_fog_b.z;\n                bool _9864 = _9856 <= 0.0f;\n                bool _9865 = !_9864;\n                bool _9871;\n                if (_9865)\n                {\n                    _9871 = _682_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9871 = _9864;\n                }\n                float _9872;\n                if (_9871)\n                {\n                    _9872 = _682_fa_fog_b.y;\n                }\n                else\n                {\n                    _9872 = _682_fa_fog_b.y * exp(-min(_682_fa_fog_b.w * _9856, 80.0f));\n                }\n                bool _9899;\n                if (_9865)\n                {\n                    _9899 = _682_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9899 = _9864;\n                }\n                float _9900;\n                if (_9899)\n                {\n                    _9900 = _682_fa_fog_b.y * _9856;\n                }\n                else\n                {\n                    _9900 = (_682_fa_fog_b.y * (1.0f - exp(-min(_682_fa_fog_b.w * _9856, 80.0f)))) / _682_fa_fog_b.w;\n                }\n                bool _9925 = _9861 <= 0.0f;\n                bool _9932;\n                if (!_9925)\n                {\n                    _9932 = _682_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9932 = _9925;\n                }\n                float _9933;\n                if (_9932)\n                {\n                    _9933 = _682_fa_fog_b.y * _9861;\n                }\n                else\n                {\n                    _9933 = (_682_fa_fog_b.y * (1.0f - exp(-min(_682_fa_fog_b.w * _9861, 80.0f)))) / _682_fa_fog_b.w;\n                }\n                float _9960;\n                if (abs(_9851) < 0.001000000047497451305389404296875f)\n                {\n                    _9960 = _9872;\n                }\n                else\n                {\n                    _9960 = (_9933 - _9900) / _9851;\n                }\n                tau += (_9782 * max(_9960, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_682_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9770 - _682_fa_retro_b.x) / max(_682_fa_retro_b.y - _682_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _682_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_682_fa_retro.x > 0.0f)\n    {\n        float3 param_28 = result;\n        float3 _10030 = fa_retro_depth(param_28);\n        result = _10030;\n    }\n    fa_frag_color = float4(result, _10083);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_682",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2371",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_682",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2371",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_682",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2371",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_682",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2371",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _199_fa_camera_pos : packoffset(c0);\n    float4 _199_fa_ambient : packoffset(c1);\n    float4 _199_fa_base_color : packoffset(c2);\n    float4 _199_fa_emissive : packoffset(c3);\n    float4 _199_fa_model_emissive : packoffset(c4);\n    float4 _199_fa_pbr : packoffset(c5);\n    float4 _199_fa_maps : packoffset(c6);\n    float4 _199_fa_fog : packoffset(c7);\n    float4 _199_fa_fog_b : packoffset(c8);\n    float4 _199_fa_fog_c : packoffset(c9);\n    float4 _199_fa_counts : packoffset(c10);\n    float4 _199_fa_env_sky : packoffset(c11);\n    float4 _199_fa_env_horizon : packoffset(c12);\n    float4 _199_fa_time : packoffset(c13);\n    float4 _199_fa_cl_vpx : packoffset(c14);\n    float4 _199_fa_cl_vpy : packoffset(c15);\n    float4 _199_fa_cl_vpw : packoffset(c16);\n    float4 _199_fa_cl_fwd : packoffset(c17);\n    float4 _199_fa_cl_grid : packoffset(c18);\n    float4 _199_fa_cl_info : packoffset(c19);\n    float4 _199_fa_layers_a : packoffset(c20);\n    float4 _199_fa_layers_b : packoffset(c21);\n    float4 _199_fa_layers_c : packoffset(c22);\n    float4 _199_fa_layers_d : packoffset(c23);\n    float4 _199_fa_ct_a : packoffset(c24);\n    float4 _199_fa_ct_b : packoffset(c25);\n    float4 _199_fa_ct_vpx : packoffset(c26);\n    float4 _199_fa_ct_vpy : packoffset(c27);\n    float4 _199_fa_ct_vpw : packoffset(c28);\n    float4 _199_fa_ct_fwd : packoffset(c29);\n    float4 _199_fa_tr_a : packoffset(c30);\n    float4 _199_fa_tr_b : packoffset(c31);\n    float4 _199_fa_probe_sh[9] : packoffset(c32);\n    float4 _199_fa_atlas : packoffset(c41);\n    float4 _199_fa_rpa_tile : packoffset(c42);\n    float4 _199_fa_rpa_pos : packoffset(c43);\n    float4 _199_fa_rpa_bx : packoffset(c44);\n    float4 _199_fa_rpa_by : packoffset(c45);\n    float4 _199_fa_rpa_bz : packoffset(c46);\n    float4 _199_fa_rpb_tile : packoffset(c47);\n    float4 _199_fa_rpb_pos : packoffset(c48);\n    float4 _199_fa_rpb_bx : packoffset(c49);\n    float4 _199_fa_rpb_by : packoffset(c50);\n    float4 _199_fa_rpb_bz : packoffset(c51);\n    float4 _199_fa_gi : packoffset(c52);\n    float4 _199_fa_gi_px : packoffset(c53);\n    float4 _199_fa_retro : packoffset(c54);\n    float4 _199_fa_retro_b : packoffset(c55);\n    float4 _199_fa_layers_e : packoffset(c56);\n    float4 _199_fa_layers_f : packoffset(c57);\n    float4 _199_fa_leaf_a : packoffset(c58);\n    float4 _199_fa_leaf_b : packoffset(c59);\n    float4 _199_fa_weather : packoffset(c60);\n    float4 _199_fa_weather2 : packoffset(c61);\n    float4 _199_fa_weather3 : packoffset(c62);\n    float4 _199_fa_weather4 : packoffset(c63);\n    float4 _199_fa_camera_pos_r : packoffset(c64);\n    float4 _199_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _205;\n    if (_199_fa_retro_b.z > 0.5f)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param = _199_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1020 = base_t;\n    _1020.x = _258.x;\n    _1020.y = _258.y;\n    _1020.z = _258.z;\n    base_t = _1020;\n    float4 _274 = (_1020 * _199_fa_base_color) * i.vertex_color;\n    float3 _963 = i.world_normal;\n    float2 _986 = 0.0f.xx;\n    if (_199_fa_maps.z > 0.5f)\n    {\n        float param_4 = _199_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0f) - 1.0f.xxx;\n        bool _321 = _199_fa_layers_f.w > 0.5f;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _986 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199_fa_maps.x;\n            float3 _1028 = _337;\n            _1028.x = _339.x;\n            _1028.y = _339.y;\n            m = _1028;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1028;\n            _963 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_10 = _199_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1031 = mrt;\n    _1031.x = _370.x;\n    _1031.y = _370.y;\n    _1031.z = _370.z;\n    mrt = _1031;\n    float4 _402 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_14 = _199_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _968 = _199_fa_layers_a.x;\n    float _969 = _199_fa_layers_a.y;\n    float _972 = _199_fa_layers_a.z;\n    float _971 = _199_fa_layers_b.w;\n    float _974 = _199_fa_layers_c.x;\n    if (_199_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_199_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _968 *= _414.y;\n            _969 *= _414.z;\n            _971 *= _402.w;\n        }\n        if (_199_fa_layers_c.z > 1.5f)\n        {\n            _972 *= mrt.x;\n            _974 *= mrt.w;\n        }\n    }\n    Surface _1013 = { _274.xyz, _274.w, _963, clamp(_199_fa_pbr.x * _370.z, 0.0f, 1.0f), clamp(_199_fa_pbr.y * _370.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_199_fa_maps.y * (_414.x - 1.0f)), _199_fa_emissive.xyz + (_199_fa_model_emissive.xyz * _446), _968, _969, _199_fa_layers_b.xyz, _971, _972, _199_fa_layers_a.w, _974, _199_fa_layers_c.y, _199_fa_layers_d.xyz, _199_fa_tr_a.x, _199_fa_tr_a.y, _199_fa_tr_b.xyz, _199_fa_tr_a.z, _199_fa_layers_e.x, _199_fa_layers_e.y, _199_fa_layers_e.z, _199_fa_layers_f.xyz, _199_fa_layers_e.w, _986 };\n    return _1013;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _834 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _834 = -_834;\n    }\n    float2 param = fa_uv;\n    float2 _616 = fa_retro_uv(param);\n    bool _624 = _199_fa_stereo_px.x > 0.0f;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199_fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199_fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199_fa_camera_pos;\n    }\n    float3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput _847 = { fa_world_pos, _834, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_1 = _847;\n    SurfaceInput _855 = { fa_world_pos, _834, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_2 = _855;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _661 = normalize(param_3.normal);\n    float3 _676 = normalize(float3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / ((abs(_676.x) + abs(_676.y)) + abs(_688)).xx;\n    if (_688 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1056,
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
            "size": 1056,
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
            "size": 1056,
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
            "size": 1056,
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
