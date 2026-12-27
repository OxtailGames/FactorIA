{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "960053890b56f28079771aa7899e13dbaa378394e4a1287cc883eda2dca290db",
  "slang": "hlsl5",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6507[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _843_fa_camera_pos : packoffset(c0);\n    float4 _843_fa_ambient : packoffset(c1);\n    float4 _843_fa_base_color : packoffset(c2);\n    float4 _843_fa_emissive : packoffset(c3);\n    float4 _843_fa_model_emissive : packoffset(c4);\n    float4 _843_fa_pbr : packoffset(c5);\n    float4 _843_fa_maps : packoffset(c6);\n    float4 _843_fa_fog : packoffset(c7);\n    float4 _843_fa_fog_b : packoffset(c8);\n    float4 _843_fa_fog_c : packoffset(c9);\n    float4 _843_fa_counts : packoffset(c10);\n    float4 _843_fa_env_sky : packoffset(c11);\n    float4 _843_fa_env_horizon : packoffset(c12);\n    float4 _843_fa_time : packoffset(c13);\n    float4 _843_fa_cl_vpx : packoffset(c14);\n    float4 _843_fa_cl_vpy : packoffset(c15);\n    float4 _843_fa_cl_vpw : packoffset(c16);\n    float4 _843_fa_cl_fwd : packoffset(c17);\n    float4 _843_fa_cl_grid : packoffset(c18);\n    float4 _843_fa_cl_info : packoffset(c19);\n    float4 _843_fa_layers_a : packoffset(c20);\n    float4 _843_fa_layers_b : packoffset(c21);\n    float4 _843_fa_layers_c : packoffset(c22);\n    float4 _843_fa_layers_d : packoffset(c23);\n    float4 _843_fa_ct_a : packoffset(c24);\n    float4 _843_fa_ct_b : packoffset(c25);\n    float4 _843_fa_ct_vpx : packoffset(c26);\n    float4 _843_fa_ct_vpy : packoffset(c27);\n    float4 _843_fa_ct_vpw : packoffset(c28);\n    float4 _843_fa_ct_fwd : packoffset(c29);\n    float4 _843_fa_tr_a : packoffset(c30);\n    float4 _843_fa_tr_b : packoffset(c31);\n    float4 _843_fa_probe_sh[9] : packoffset(c32);\n    float4 _843_fa_atlas : packoffset(c41);\n    float4 _843_fa_rpa_tile : packoffset(c42);\n    float4 _843_fa_rpa_pos : packoffset(c43);\n    float4 _843_fa_rpa_bx : packoffset(c44);\n    float4 _843_fa_rpa_by : packoffset(c45);\n    float4 _843_fa_rpa_bz : packoffset(c46);\n    float4 _843_fa_rpb_tile : packoffset(c47);\n    float4 _843_fa_rpb_pos : packoffset(c48);\n    float4 _843_fa_rpb_bx : packoffset(c49);\n    float4 _843_fa_rpb_by : packoffset(c50);\n    float4 _843_fa_rpb_bz : packoffset(c51);\n    float4 _843_fa_gi : packoffset(c52);\n    float4 _843_fa_gi_px : packoffset(c53);\n    float4 _843_fa_retro : packoffset(c54);\n    float4 _843_fa_retro_b : packoffset(c55);\n    float4 _843_fa_layers_e : packoffset(c56);\n    float4 _843_fa_layers_f : packoffset(c57);\n    float4 _843_fa_leaf_a : packoffset(c58);\n    float4 _843_fa_leaf_b : packoffset(c59);\n    float4 _843_fa_weather : packoffset(c60);\n    float4 _843_fa_weather2 : packoffset(c61);\n    float4 _843_fa_weather3 : packoffset(c62);\n    float4 _843_fa_weather4 : packoffset(c63);\n    float4 _843_fa_camera_pos_r : packoffset(c64);\n    float4 _843_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2542_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2542_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2542_fa_shadow_info[4] : packoffset(c20);\n    float4 _2542_fa_shadow_split : packoffset(c24);\n    float4 _2542_fa_shadow_cfg : packoffset(c25);\n    float4 _2542_fa_shadow_bias : packoffset(c26);\n    float4 _2542_fa_shadow_eye : packoffset(c27);\n    float4 _2542_fa_shadow_fwd : packoffset(c28);\n    float4 _2542_fa_shadow_lcfg : packoffset(c29);\n    float4 _2542_fa_vsm_win[12] : packoffset(c30);\n    float4 _2542_fa_vsm_ax : packoffset(c42);\n    float4 _2542_fa_vsm_ay : packoffset(c43);\n    float4 _2542_fa_vsm_az : packoffset(c44);\n    float4 _2542_fa_vsm_sel : packoffset(c45);\n    float4 _2542_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _9639_glow : packoffset(c0);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9702;\n    if (_843_fa_retro_b.z > 0.5f)\n    {\n        _9702 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9702 = uv;\n    }\n    return _9702;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1804 = _843_fa_cl_info.x < 0.0f;\n    bool _1811;\n    if (!_1804)\n    {\n        _1811 = _843_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1811 = _1804;\n    }\n    bool _1819;\n    if (!_1811)\n    {\n        _1819 = _843_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1819 = _1811;\n    }\n    bool _1826;\n    if (!_1819)\n    {\n        _1826 = _843_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1826 = _1819;\n    }\n    bool _1833;\n    if (!_1826)\n    {\n        _1833 = _843_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1833 = _1826;\n    }\n    if (_1833)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1843 = float4(world_pos, 1.0f);\n    float _1849 = dot(_843_fa_cl_vpw, _1843);\n    if (!(_1849 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1871 = float2(dot(_843_fa_cl_vpx, _1843), dot(_843_fa_cl_vpy, _1843)) / _1849.xx;\n    int _1875 = int(_843_fa_cl_grid.x);\n    int _1879 = int(_843_fa_cl_grid.y);\n    int param = (int(_843_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_843_fa_cl_fwd.xyz, world_pos) + _843_fa_cl_fwd.w, _843_fa_cl_grid.w) / _843_fa_cl_grid.w) * _843_fa_cl_grid.z)), 0, int(_843_fa_cl_info.y) - 1) * _1879) + clamp(int(floor(((_1871.y * 0.5f) + 0.5f) * _843_fa_cl_grid.y)), 0, _1879 - 1)) * _1875)) + clamp(int(floor(((_1871.x * 0.5f) + 0.5f) * _843_fa_cl_grid.x)), 0, _1875 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1955 = fa_cluster_texel(param);\n    return int2(int(_1955.x), int(_1955.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8449 = dot(_843_fa_ct_fwd.xyz, world_pos) + _843_fa_ct_fwd.w;\n    float _8452 = fwidth(_8449);\n    bool _8455 = _843_fa_ct_b.y > 0.5f;\n    bool _8462;\n    if (!_8455)\n    {\n        _8462 = _843_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8462 = _8455;\n    }\n    if (_8462)\n    {\n        fa_rt_slope = min(1.5f * _8452, 0.100000001490116119384765625f * _8449);\n    }\n    fa_cl_ndir = int(_843_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8477 = fa_cluster_lookup(param);\n    fa_cl_slot = _8477.x;\n    fa_cl_local = _8477.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9686 = fa_linear_to_srgb(param);\n        c = _9686;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9694 = fa_srgb_to_linear(param_1);\n            c = _9694;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _651;\n    if (i.front_facing)\n    {\n        _651 = i.world_normal;\n    }\n    else\n    {\n        _651 = -i.world_normal;\n    }\n    float3 _675 = normalize(i.world_tangent.xyz - (_651 * dot(_651, i.world_tangent.xyz)));\n    float3 _702 = normalize(((_675 * m.x) + ((cross(_651, _675) * i.world_tangent.w) * m.y)) + (_651 * m.z));\n    float3 _705;\n    if (i.front_facing)\n    {\n        _705 = _702;\n    }\n    else\n    {\n        _705 = -_702;\n    }\n    return _705;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w);\n    float param = _843_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9848 = fa_tex_fix(param_2, param_3);\n    float4 _13315 = base_t;\n    _13315.x = _9848.x;\n    _13315.y = _9848.y;\n    _13315.z = _9848.z;\n    base_t = _13315;\n    float4 _9862 = (_13315 * _843_fa_base_color) * i.vertex_color;\n    float3 _12988 = i.world_normal;\n    float2 _13011 = 0.0f.xx;\n    if (_843_fa_maps.z > 0.5f)\n    {\n        float param_4 = _843_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9897 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9897 * 2.0f) - 1.0f.xxx;\n        bool _9904 = _843_fa_layers_f.w > 0.5f;\n        bool _9911;\n        if (_9904)\n        {\n            _9911 = _843_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _9911 = _9904;\n        }\n        if (_9911)\n        {\n            _13011 = m.xy;\n        }\n        else\n        {\n            float3 _9920 = m;\n            float2 _9922 = _9920.xy * _843_fa_maps.x;\n            float3 _13323 = _9920;\n            _13323.x = _9922.x;\n            _13323.y = _9922.y;\n            m = _13323;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13323;\n            _12988 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w);\n    float param_10 = _843_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _9952 = fa_tex_fix(param_12, param_13);\n    float4 _13326 = mrt;\n    _13326.x = _9952.x;\n    _13326.y = _9952.y;\n    _13326.z = _9952.z;\n    mrt = _13326;\n    float4 _9982 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w);\n    float param_14 = _843_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _9982.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _9993 = fa_tex_fix(param_16, param_17);\n    float param_18 = _843_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _843_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10025 = fa_tex_fix(param_20, param_21);\n    float _12993 = _843_fa_layers_a.x;\n    float _12994 = _843_fa_layers_a.y;\n    float _12997 = _843_fa_layers_a.z;\n    float _12996 = _843_fa_layers_b.w;\n    float _12999 = _843_fa_layers_c.x;\n    if (_843_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_843_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12993 *= _9993.y;\n            _12994 *= _9993.z;\n            _12996 *= _9982.w;\n        }\n        if (_843_fa_layers_c.z > 1.5f)\n        {\n            _12997 *= mrt.x;\n            _12999 *= mrt.w;\n        }\n    }\n    Surface _13038 = { _9862.xyz, _9862.w, _12988, clamp(_843_fa_pbr.x * _9952.z, 0.0f, 1.0f), clamp(_843_fa_pbr.y * _9952.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_843_fa_maps.y * (_9993.x - 1.0f)), _843_fa_emissive.xyz + (_843_fa_model_emissive.xyz * _10025), _12993, _12994, _843_fa_layers_b.xyz, _12996, _12997, _843_fa_layers_a.w, _12999, _843_fa_layers_c.y, _843_fa_layers_d.xyz, _843_fa_tr_a.x, _843_fa_tr_a.y, _843_fa_tr_b.xyz, _843_fa_tr_a.z, _843_fa_layers_e.x, _843_fa_layers_e.y, _843_fa_layers_e.z, _843_fa_layers_f.xyz, _843_fa_layers_e.w, _13011 };\n    return _13038;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_9639_glow.xyz * _9639_glow.w);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2035 = rect.zw - rect.xy;\n    float2 _2039 = _2035 * atlas;\n    float2 _2043 = ddx * _2039;\n    float2 _2047 = ddy * _2039;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2035), clamp(0.5f * log2(max(max(dot(_2043, _2043), dot(_2047, _2047)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2080 = _843_fa_counts.y < 0.5f;\n    bool _2087;\n    if (!_2080)\n    {\n        _2087 = _843_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2087 = _2080;\n    }\n    if (_2087)\n    {\n        return;\n    }\n    float3 _2093 = ddx(world_pos);\n    float3 _2096 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2100 = fa_cluster_texel(param);\n    int _2104 = int(_2100.w);\n    if (_2104 < 1)\n    {\n        return;\n    }\n    int _2114 = int(_843_fa_counts.y + 0.5f);\n    int param_1 = _2114;\n    float4 _2118 = fa_light_texel(param_1);\n    float2 _2121 = _2118.yz;\n    int _2125 = int(_2118.w);\n    int param_2 = _2114 + 1;\n    float4 _2130 = fa_light_texel(param_2);\n    float _2131 = _2130.x;\n    int _2137 = int(_843_fa_counts.w + 0.5f) - 1;\n    int _2141 = int(_2100.z);\n    float3 _2406;\n    for (int k = 0; k < _2104; k++)\n    {\n        int _2154 = _2141 + k;\n        int param_3 = _2125 + (_2154 >> 2);\n        int _2171 = (_2114 + 2) + (int(fa_light_texel(param_3)[_2154 & 3]) * 7);\n        int param_4 = _2171 + 6;\n        float4 _2176 = fa_light_texel(param_4);\n        if (((int(_2176.w + 0.5f) >> _2137) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2171;\n        float4 _2191 = fa_light_texel(param_5);\n        int param_6 = _2171 + 1;\n        float4 _2196 = fa_light_texel(param_6);\n        int param_7 = _2171 + 2;\n        float4 _2201 = fa_light_texel(param_7);\n        float3 _2204 = _2191.xyz;\n        float _2209 = dot(_2204, world_pos) + _2191.w;\n        float3 _2211 = _2196.xyz;\n        float _2216 = dot(_2211, world_pos) + _2196.w;\n        float3 _2218 = _2201.xyz;\n        float _2223 = dot(_2218, world_pos) + _2201.w;\n        bool _2228 = abs(_2209) > 0.5f;\n        bool _2236;\n        if (!_2228)\n        {\n            _2236 = abs(_2216) > 0.5f;\n        }\n        else\n        {\n            _2236 = _2228;\n        }\n        bool _2244;\n        if (!_2236)\n        {\n            _2244 = abs(_2223) > 0.5f;\n        }\n        else\n        {\n            _2244 = _2236;\n        }\n        if (_2244)\n        {\n            continue;\n        }\n        float _2259 = clamp(dot(geo_normal, normalize(_2218)) * _2176.z, 0.0f, 1.0f);\n        if (_2259 <= 0.0f)\n        {\n            continue;\n        }\n        float _2279 = (clamp((0.5f - abs(_2223)) * 10.0f, 0.0f, 1.0f) * _2259) * _2176.x;\n        float2 _2287 = float2(_2209 + 0.5f, 0.5f - _2216);\n        float2 _2297 = float2(dot(_2204, _2093), dot(_2211, _2093));\n        float2 _2307 = float2(dot(_2204, _2096), dot(_2211, _2096));\n        int param_8 = _2171 + 5;\n        float4 _2312 = fa_light_texel(param_8);\n        int param_9 = _2171 + 3;\n        float4 _2317 = fa_light_texel(param_9);\n        int param_10 = _2171 + 4;\n        float4 _2322 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2312.xyz;\n        bool _2332 = _2317.z > _2317.x;\n        if (_2332)\n        {\n            float4 param_11 = _2317;\n            float2 param_12 = _2287;\n            float2 param_13 = _2121;\n            float2 param_14 = _2297;\n            float2 param_15 = _2307;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2131 > 0.5f) && (_2131 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2358 = fa_dc_to_linear(param_16);\n                float4 _13089 = tx;\n                _13089.x = _2358.x;\n                _13089.y = _2358.y;\n                _13089.z = _2358.z;\n                tx = _13089;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2279 * tex_a) * _2312.w, 0.0f, 1.0f).xxx);\n        if (_2322.z > _2322.x)\n        {\n            float4 param_17 = _2322;\n            float2 param_18 = _2287;\n            float2 param_19 = _2121;\n            float2 param_20 = _2297;\n            float2 param_21 = _2307;\n            float4 _2402 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2131 > 1.5f)\n            {\n                float3 param_22 = _2402.xyz;\n                float3 _2412 = fa_dc_to_srgb(param_22);\n                _2406 = _2412;\n            }\n            else\n            {\n                _2406 = _2402.xyz;\n            }\n            float3 _2421 = (_2406 * 2.0f) - 1.0f.xxx;\n            float2 _2426 = _2421.xy * _2176.y;\n            float3 _2448 = (normalize(_2204) * _2426.x) + (normalize(_2211) * _2426.y);\n            float3 _2451 = normalize(normal);\n            normal = normalize(lerp(_2451, normalize((_2451 * max(_2421.z, 0.0500000007450580596923828125f)) + (_2448 - (_2451 * dot(_2451, _2448)))), clamp(_2279 * (_2332 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10354 = ix < org.x;\n    bool _10363;\n    if (!_10354)\n    {\n        _10363 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10363 = _10354;\n    }\n    bool _10371;\n    if (!_10363)\n    {\n        _10371 = iz < org.y;\n    }\n    else\n    {\n        _10371 = _10363;\n    }\n    bool _10380;\n    if (!_10371)\n    {\n        _10380 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10380 = _10371;\n    }\n    if (_10380)\n    {\n        return 0.0f;\n    }\n    int _10390 = ((ix & 31) * 32) + (iz & 31);\n    int _10395 = base + (_10390 >> 2);\n    float4 _10406 = fa_light_tex.Load(int3(int2(_10395 & 1023, _10395 >> 10), 0));\n    int _10409 = _10390 & 3;\n    float _10413;\n    if (_10409 == 0)\n    {\n        _10413 = _10406.x;\n    }\n    else\n    {\n        float _10421;\n        if (_10409 == 1)\n        {\n            _10421 = _10406.y;\n        }\n        else\n        {\n            float _10429;\n            if (_10409 == 2)\n            {\n                _10429 = _10406.z;\n            }\n            else\n            {\n                _10429 = _10406.w;\n            }\n            _10421 = _10429;\n        }\n        _10413 = _10421;\n    }\n    return float(y < (_10413 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_843_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10459 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10464 = _10459.xz - 0.5f.xx;\n    float2 _10467 = floor(_10464);\n    float2 _10471 = _10464 - _10467;\n    int _10475 = int(_10467.x);\n    int _10479 = int(_10467.y);\n    int _10483 = int(_843_fa_weather3.x);\n    int2 _10491 = int2(int(_843_fa_weather3.y), int(_843_fa_weather3.z));\n    int param = _10475;\n    int param_1 = _10479;\n    float _10499 = _10459.y;\n    float param_2 = _10499;\n    int param_3 = _10483;\n    int2 param_4 = _10491;\n    int _10507 = _10475 + 1;\n    int param_5 = _10507;\n    int param_6 = _10479;\n    float param_7 = _10499;\n    int param_8 = _10483;\n    int2 param_9 = _10491;\n    int _10521 = _10479 + 1;\n    int param_10 = _10475;\n    int param_11 = _10521;\n    float param_12 = _10499;\n    int param_13 = _10483;\n    int2 param_14 = _10491;\n    int param_15 = _10507;\n    int param_16 = _10521;\n    float param_17 = _10499;\n    int param_18 = _10483;\n    int2 param_19 = _10491;\n    float _10551 = _10471.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10551), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10551), _10471.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _843_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10141 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10151 = _10141 + dot(_10141, _10141.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10151.x + _10151.y) * _10151.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10165 = floor(p);\n    float2 _10168 = frac(p);\n    float2 _10176 = (_10168 * _10168) * (3.0f.xx - (_10168 * 2.0f));\n    float2 _10181 = mod(_10165, period.xx);\n    float2 _10188 = mod(_10165 + 1.0f.xx, period.xx);\n    float2 param = _10181;\n    float2 param_1 = float2(_10188.x, _10181.y);\n    float _10200 = _10176.x;\n    float2 param_2 = float2(_10181.x, _10188.y);\n    float2 param_3 = _10188;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10200), lerp(fa_hash21(param_2), fa_hash21(param_3), _10200), _10176.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10243 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10243 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10251 = xz * 3.0f;\n    float2 _10257 = mod(floor(_10251), 3840.0f.xx);\n    float2 param = _10257 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10275 = frac(_10251) - 0.5f.xx;\n    float2 param_1 = _10257 + 3.0f.xx;\n    float2 param_2 = _10257 + 29.0f.xx;\n    float2 _10293 = _10275 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10257 + 17.0f.xx;\n    float _10305 = frac((_843_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10308 = length(_10293);\n    float _10313 = _10308 - (_10305 * 0.3499999940395355224609375f);\n    return (_10293 / max(_10308, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10313 * 70.0f) * (((1.0f - _10305) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10313)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10275.x), abs(_10275.y))))) * _10243);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10567 = clamp(_843_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10567;\n    float _10571 = clamp(_843_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10571;\n    float _10575 = clamp(_843_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10575;\n    if (((_10567 <= 0.0f) && (_10571 <= 0.0f)) && (_10575 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10593 = 1.0f - fa_shelter(param);\n    float _10595 = wet;\n    float _10596 = _10595 * _10593;\n    wet = _10596;\n    float _10598 = snow;\n    float _10599 = _10598 * _10593;\n    snow = _10599;\n    float _10601 = pud;\n    float _10602 = _10601 * _10593;\n    pud = _10602;\n    if (((_10596 <= 0.0f) && (_10599 <= 0.0f)) && (_10602 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10617 = s.normal;\n    float _10621 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10617).y);\n    float _10624 = s.metallic;\n    float _10626 = 1.0f - clamp(_10624, 0.0f, 1.0f);\n    float _10630 = 1.0f - _10621;\n    float _10631 = wet * _10630;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10631) * _10626));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10631);\n    float _10654 = (0.300000011920928955078125f * _10631) * _10626;\n    if (_10654 > s.clearcoat)\n    {\n        s.clearcoat = _10654;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10667;\n    if (pud > 0.0f)\n    {\n        _10667 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10667 = 0.0f;\n    }\n    if (_10667 > 0.0f)\n    {\n        float2 _10685 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10685 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10685 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10718 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10667) * _10630;\n        if (_10718 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10718.xxx);\n            float _10733 = clamp(_843_fa_weather2.x, 0.0f, 1.0f);\n            if (_10733 > 0.0f)\n            {\n                float2 param_5 = _10685;\n                float param_6 = _10733;\n                float param_7 = fa_footprint;\n                float2 _10745 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10745.x, 0.0f, _10745.y) * _10718);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10718));\n            s.metallic *= (1.0f - _10718);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10718);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10718);\n            s.clearcoat = max(s.clearcoat, _10718);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_843_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10621 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10630;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10621);\n    s.clearcoat *= _10630;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6432 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6440 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6443 = int(_6432);\n    int _6446 = int(_6440);\n    float _6456 = _6440 - float(_6446);\n    int _6511 = (_6443 * 9) + _6446;\n    int _6531 = ((_6443 + 1) * 9) + _6446;\n    return lerp(lerp(_6507[_6511], _6507[_6511 + 1], _6456), lerp(_6507[_6531], _6507[_6531 + 1], _6456), _6432 - float(_6443));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _12897 = false;\n    float _12898 = 1.0f;\n    float _12899 = 1.0f;\n    float _12900 = 1.0f;\n    float _12901 = 0.0f;\n    float _12902 = 0.0f;\n    float _12903 = 0.0f;\n    float _12904 = 0.0f;\n    float _12906 = 1.0f;\n    bool _12907 = false;\n    float3 _12908 = 0.0f.xxx;\n    float _12909 = 1.0f;\n    float _12910 = 1.0f;\n    float _12911 = 1.0f;\n    float _12912 = 0.0f;\n    float _12913 = 0.0f;\n    float3 _12914 = float3(1.0f, 0.0f, 0.0f);\n    float3 _12915 = float3(0.0f, 0.0f, 1.0f);\n    float _12916 = 1.0f;\n    float _12917 = 1.0f;\n    bool _12918 = false;\n    float _12919 = 0.0f;\n    float3 _12920 = float3(1.0f, 0.0f, 0.0f);\n    float _12921 = 0.0f;\n    float _12922 = 0.0f;\n    float3 _12923 = 1.0f.xxx;\n    float _12924 = 0.0f;\n    float _6590 = clamp(s.specular, 0.0f, 1.0f);\n    float _6594 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6599 = (_6590 != 1.0f) || (_6594 != 1.5f);\n    bool _6607;\n    if (!_6599)\n    {\n        _6607 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6607 = _6599;\n    }\n    if (_6607)\n    {\n        float _6615 = (_6594 - 1.0f) / (_6594 + 1.0f);\n        f0 = lerp(min((_6615 * _6615).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6590, s.albedo, metallic.xxx);\n        _12898 = lerp(_6590, 1.0f, metallic);\n        _12897 = true;\n    }\n    float _6642 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6642 > 0.0f)\n    {\n        float _6650 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _12901 = _6642;\n        _12902 = _6650;\n        float _6657 = _6650 * _6650;\n        _12903 = _6657;\n        _12904 = _6657 * _6657;\n        float _6669 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _12906 = _6669;\n        _12899 = 1.0f - (_6642 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6669, 0.0f, 1.0f), 5.0f))));\n        _12897 = true;\n    }\n    float3 _6688 = max(s.sheen_color, 0.0f.xxx);\n    float _6697 = max(_6688.x, max(_6688.y, _6688.z));\n    if (_6697 > 0.0f)\n    {\n        float _6705 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _12907 = true;\n        _12908 = _6688;\n        _12909 = _6705;\n        _12910 = _6705 * _6705;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6705;\n        float _6722 = fa_sheen_albedo(param, param_1);\n        _12912 = _6722;\n        _12911 = 1.0f - min(_6697 * _6722, 1.0f);\n        _12897 = true;\n    }\n    _12900 = _12899 * _12911;\n    float _6741 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6741 != 0.0f)\n    {\n        float3 _6756 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6756;\n        if (dot(_6756, _6756) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6768 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6768.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6768.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6768.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6772 = t;\n        float3 _6773 = normalize(_6772);\n        t = _6773;\n        float3 _6798 = normalize((_6773 * cos(s.anisotropy_rotation)) + ((cross(n, _6773) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _12914 = _6798;\n        _12915 = cross(n, _6798);\n        float _6808 = roughness * roughness;\n        float _6814 = lerp(_6808, 1.0f, _6741 * _6741);\n        bool _6816 = _6741 > 0.0f;\n        _12916 = _6816 ? _6814 : _6808;\n        _12917 = _6816 ? _6808 : _6814;\n        _12913 = _6741;\n        _12897 = true;\n    }\n    float _6833 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6833 > 0.0f)\n    {\n        float3 _6848 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6848;\n        if (dot(_6848, _6848) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6859 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6859.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6859.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6859.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6863 = t_1;\n        float3 _6864 = normalize(_6863);\n        t_1 = _6864;\n        float3 _6873 = cross(n, _6864) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _12920 = normalize((t_1 * s.hair_flow.x) + (_6873 * s.hair_flow.y));\n        }\n        else\n        {\n            _12920 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6873 * sin(s.anisotropy_rotation)));\n        }\n        _12918 = true;\n        _12919 = _6833;\n        _12921 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _12922 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _12923 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _12924 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6833;\n        _12897 = true;\n    }\n    FaLayers _12953 = { _12897, _12898, _12899, _12900, _12901, _12902, _12903, _12904, i.world_normal, _12906, _12907, _12908, _12909, _12910, _12911, _12912, _12913, _12914, _12915, _12916, _12917, _12918, _12919, _12920, _12921, _12922, _12923, _12924 };\n    return _12953;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5651_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5651_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_843_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5592 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5592;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_843_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6244 = (1.0f - _843_fa_rpa_tile.w) - _843_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6249 = _843_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6244 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6249)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _843_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6244;\n            }\n        }\n        else\n        {\n            amb = _843_fa_ambient.xyz * _6244;\n        }\n    }\n    bool _6299 = _843_fa_rpa_tile.w > 0.0f;\n    if (_6299)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _843_fa_rpa_tile.xy;\n            float param_4 = _843_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _843_fa_rpa_tile.w);\n        }\n    }\n    bool _6330 = _843_fa_rpb_tile.w > 0.0f;\n    if (_6330)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _843_fa_rpb_tile.xy;\n            float param_7 = _843_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _843_fa_rpb_tile.w);\n        }\n    }\n    if ((_6249 || _6299) || _6330)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5612 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5615 = _5612.x;\n    float _5617 = _5612.z;\n    float2 e = float2(_5615, _5617);\n    if (_5612.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5617)) * ((_5615 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5615)) * ((_5617 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10833 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10838 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10843 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10848 = fa_light_texel(param_3);\n    bool _10851 = _10848.z < 0.5f;\n    bool _10859;\n    if (!_10851)\n    {\n        _10859 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10859 = _10851;\n    }\n    if (_10859)\n    {\n        return 0.0f.xxx;\n    }\n    float _10866 = max(_10833.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10869 = _10838.xyz;\n    float3 _10873 = _10833.xyz;\n    float3 _10877 = (fa_world_pos - _10873) / _10866.xxx;\n    float3 _10886 = min(_10877 + 0.5f.xxx, (_10869 - 0.5f.xxx) - _10877);\n    float _10895 = min(_10886.x, min(_10886.y, _10886.z));\n    if (!(_10895 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10910 = _10869 - 1.0f.xxx;\n    float3 _10911 = clamp(_10877, 0.0f.xxx, _10910);\n    float3 _10919 = min(floor(_10911), max(_10869 - 2.0f.xxx, 0.0f.xxx));\n    float3 _10923 = _10911 - _10919;\n    float3 _10934 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10866));\n    int _10939 = int(_10843.y + 0.5f);\n    float _10944 = 0.3257350027561187744140625f * n.y;\n    float _10948 = 0.3257350027561187744140625f * n.z;\n    float _10952 = 0.3257350027561187744140625f * n.x;\n    float _10959 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10966 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10975 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10982 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10995 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11002 = 8 + int(_10848.w);\n    float _11029;\n    float _11042;\n    float _11056;\n    for (int k = 0; k < _11002; k++)\n    {\n        float _11015 = float(k & 1);\n        float _11019 = float((k >> 1) & 1);\n        float _11023 = float((k >> 2) & 1);\n        if (_11015 > 0.5f)\n        {\n            _11029 = _10923.x;\n        }\n        else\n        {\n            _11029 = 1.0f - _10923.x;\n        }\n        if (_11019 > 0.5f)\n        {\n            _11042 = _10923.y;\n        }\n        else\n        {\n            _11042 = 1.0f - _10923.y;\n        }\n        if (_11023 > 0.5f)\n        {\n            _11056 = _10923.z;\n        }\n        else\n        {\n            _11056 = 1.0f - _10923.z;\n        }\n        float _11066 = (_11029 * _11042) * _11056;\n        if (!(_11066 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11079 = min(_10919 + float3(_11015, _11019, _11023), _10910);\n        int _11099 = int(((_10843.x + _11079.x) + (_10838.x * (_11079.y + (_10838.y * _11079.z)))) + 0.5f);\n        float2 _11113 = float2(float(_11099 % _10939) * 10.0f, 1024.0f + (float(_11099 / _10939) * 11.0f));\n        float2 param_4 = _11113 + float2(9.5f, 10.5f);\n        float4 _11121 = fa_gi_fetch(param_4);\n        bool _11124 = _11121.y < 0.5f;\n        bool _11133;\n        if (!_11124)\n        {\n            _11133 = _11121.x > _10848.y;\n        }\n        else\n        {\n            _11133 = _11124;\n        }\n        if (_11133)\n        {\n            continue;\n        }\n        float3 _11145 = _10934 - (_10873 + (_11079 * _10866));\n        float _11148 = length(_11145);\n        float3 _11154 = _11145 / max(_11148, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11164 = max(9.9999997473787516355514526367188e-05f, (dot(-_11154, n) + 1.0f) * 0.5f);\n        float w = _11066 * (_11164 * _11164);\n        float3 param_5 = _11154;\n        float2 param_6 = (_11113 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11183 = fa_gi_fetch(param_6);\n        float _11190 = _11148 / max(_10843.z, 9.9999997473787516355514526367188e-05f);\n        float _11193 = _11183.x;\n        if (_11190 > _11193)\n        {\n            float _11206 = max(_11183.y - (_11193 * _11193), 0.0f);\n            float _11211 = _11190 - _11193;\n            float _11220 = _11206 / max(_11206 + (_11211 * _11211), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11220 * _11220) * _11220);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11113 + float2(0.5f, 10.5f);\n        float2 param_8 = _11113 + float2(1.5f, 10.5f);\n        float2 param_9 = _11113 + float2(2.5f, 10.5f);\n        float2 param_10 = _11113 + float2(3.5f, 10.5f);\n        float2 param_11 = _11113 + float2(4.5f, 10.5f);\n        float2 param_12 = _11113 + float2(5.5f, 10.5f);\n        float2 param_13 = _11113 + float2(6.5f, 10.5f);\n        float2 param_14 = _11113 + float2(7.5f, 10.5f);\n        float2 param_15 = _11113 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _10944)) + (fa_gi_fetch(param_9).xyz * _10948)) + (fa_gi_fetch(param_10).xyz * _10952)) + (fa_gi_fetch(param_11).xyz * _10959)) + (fa_gi_fetch(param_12).xyz * _10966)) + (fa_gi_fetch(param_13).xyz * _10975)) + (fa_gi_fetch(param_14).xyz * _10982)) + (fa_gi_fetch(param_15).xyz * _10995)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10895 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11344;\n    if (_843_fa_gi.z > 0.5f)\n    {\n        _11344 = _10848.x;\n    }\n    else\n    {\n        _11344 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10843.w * _11344);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _11365 = _843_fa_stereo_px.x > 0.0f;\n    bool _11373;\n    if (_11365)\n    {\n        _11373 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n    }\n    else\n    {\n        _11373 = _11365;\n    }\n    float4 _11374;\n    if (_11373)\n    {\n        _11374 = _843_fa_camera_pos_r;\n    }\n    else\n    {\n        _11374 = _843_fa_camera_pos;\n    }\n    float3 _11386 = normalize(_11374.xyz - fa_world_pos);\n    int _11391 = int(_843_fa_gi.x + 0.5f);\n    int _11396 = int(_843_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11396) && (k < 8); k++)\n    {\n        int param = _11391 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11386;\n        float3 _11421 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11426 = param_3 * left;\n        acc += (_11421 * _11426);\n        left -= _11426;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_843_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11455 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11455;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_843_fa_gi_px.x > 0.5f)\n    {\n        float4 _11497 = float4(fa_world_pos, 1.0f);\n        float2 _11516 = float2(dot(_843_fa_ct_vpx, _11497), dot(_843_fa_ct_vpy, _11497)) / max(dot(_843_fa_ct_vpw, _11497), 9.9999997473787516355514526367188e-05f).xx;\n        float _11525;\n        if (_843_fa_ct_a.y > 0.5f)\n        {\n            _11525 = (_11516.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _11525 = 0.5f - (_11516.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_11516.x * 0.5f) + 0.5f, _11525) * _843_fa_ct_a.zw), int2(0, 0), int2(_843_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_843_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _843_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_843_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_843_fa_cl_info.x) + int(_843_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_843_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8420;\n    if (fa_lm.z > 0.5f)\n    {\n        _8420 = 0.0f;\n    }\n    else\n    {\n        _8420 = 1.0f - clamp(_843_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _8430 = _8420 < 1.0f;\n    bool _8436;\n    if (_8430)\n    {\n        int param = li;\n        _8436 = fa_light_baked(param);\n    }\n    else\n    {\n        _8436 = _8430;\n    }\n    return _8436 ? _8420 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8650 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8656;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8656 = normalize(_8650);\n    }\n    else\n    {\n        _8656 = normalize(_8650 - world_pos);\n    }\n    float3 _8671;\n    if (dot(gn, _8656) < 0.0f)\n    {\n        _8671 = -gn;\n    }\n    else\n    {\n        _8671 = gn;\n    }\n    return _8671;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _911_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _911_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1030 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1043 = (c - (ru * hx)) - p;\n        float3 _1049 = ru * (2.0f * hx);\n        float _1055 = max(dot(_1049, _1049), 9.9999999392252902907785028219223e-09f);\n        float _1059 = dot(_1043, _1049);\n        float t = clamp((-_1059) / _1055, 0.0f, 1.0f);\n        if (_1030)\n        {\n            float _1074 = dot(r, _1049);\n            float _1080 = _1055 - (_1074 * _1074);\n            if (abs(_1080) > (9.9999997473787516355514526367188e-06f * _1055))\n            {\n                t = clamp(((dot(r, _1043) * _1074) - _1059) / _1080, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1043) + (_1049 * t);\n    }\n    float3 q = p;\n    float _1112 = dot(r, axis);\n    bool _1120;\n    if (_1030)\n    {\n        _1120 = abs(_1112) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1120 = _1030;\n    }\n    if (_1120)\n    {\n        float _1130 = dot(c - p, axis) / _1112;\n        if (_1130 > 0.0f)\n        {\n            q = p + (r * _1130);\n        }\n    }\n    float3 _1143 = q - c;\n    float2 xy = float2(dot(_1143, ru), dot(_1143, uu));\n    if (shape > 0.5f)\n    {\n        float _1158 = length(xy);\n        if (_1158 > hx)\n        {\n            xy *= (hx / _1158);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _717 = abs(d);\n    float _719 = _717.x;\n    float _721 = _717.y;\n    bool _722 = _719 >= _721;\n    bool _730;\n    if (_722)\n    {\n        _730 = _719 >= _717.z;\n    }\n    else\n    {\n        _730 = _722;\n    }\n    int _731;\n    if (_730)\n    {\n        _731 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _745;\n        if (_721 >= _717.z)\n        {\n            _745 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _745 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _731 = _745;\n    }\n    return _731;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _950 = dot(d, right);\n    float _954 = dot(d, up);\n    float _965;\n    if (((_950 * _950) + (_954 * _954)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _965 = atan2(_954, _950) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _965 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_965 - floor(_965)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1196 = fa_light_base(param);\n    bool _1200 = _843_fa_ambient.w > 4.5f;\n    int param_1 = _1196;\n    float4 _1204 = fa_light_texel(param_1);\n    int param_2 = _1196 + 1;\n    float4 _1209 = fa_light_texel(param_2);\n    float _1212 = _1209.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1224 = _1200 && (_1212 > 2.5f);\n    fa_light_is_area = _1224;\n    bool _1226 = _1212 < 0.5f;\n    float3 l;\n    if (_1226)\n    {\n        l = normalize(_1204.xyz);\n        if (_1200)\n        {\n            int param_3 = _1196 + 6;\n            float4 _1240 = fa_light_texel(param_3);\n            if (_1240.z > 0.5f)\n            {\n                int param_4 = _1196 + 4;\n                float4 _1250 = fa_light_texel(param_4);\n                int param_5 = _1196 + 5;\n                float4 _1255 = fa_light_texel(param_5);\n                float2 param_6 = _1240.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1250.xyz) * _1250.w, (-dot(world_pos, _1255.xyz)) * _1255.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1285 = _1204.xyz;\n        float3 _1287 = _1285 - world_pos;\n        float3 to_light = _1287;\n        float _1290 = length(_1287);\n        float reach = _1290;\n        bool front = true;\n        if (_1224)\n        {\n            int param_8 = _1196 + 7;\n            reach = max(_1290 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1196 + 4;\n            float4 _1314 = fa_light_texel(param_9);\n            int param_10 = _1196 + 5;\n            float4 _1319 = fa_light_texel(param_10);\n            int param_11 = _1196 + 6;\n            float4 _1324 = fa_light_texel(param_11);\n            float _1325 = _1324.w;\n            int param_12 = _1196 + 2;\n            float3 _1332 = normalize(fa_light_texel(param_12).xyz);\n            bool _1334 = _1325 > 1.5f;\n            bool _1342;\n            if (!_1334)\n            {\n                _1342 = dot(_1332, to_light) < 0.0f;\n            }\n            else\n            {\n                _1342 = _1334;\n            }\n            front = _1342;\n            float3 r = 0.0f.xxx;\n            bool _1349 = _843_fa_stereo_px.x > 0.0f;\n            bool _1360;\n            if (_1349)\n            {\n                _1360 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n            }\n            else\n            {\n                _1360 = _1349;\n            }\n            float4 _1361;\n            if (_1360)\n            {\n                _1361 = _843_fa_camera_pos_r;\n            }\n            else\n            {\n                _1361 = _843_fa_camera_pos;\n            }\n            float3 _1374 = _1361.xyz - world_pos;\n            bool _1378 = dot(n, n) > 0.5f;\n            bool _1386;\n            if (_1378)\n            {\n                _1386 = dot(_1374, _1374) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1386 = _1378;\n            }\n            if (_1386)\n            {\n                r = reflect(-normalize(_1374), normalize(n));\n            }\n            float3 param_13 = _1285;\n            float3 param_14 = _1332;\n            float3 param_15 = _1314.xyz;\n            float3 param_16 = _1319.xyz;\n            float param_17 = _1314.w;\n            float param_18 = _1319.w;\n            float param_19 = _1325;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1422 = length(to_light);\n        dist = _1422;\n        l = to_light / max(_1422, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1436 = reach / max(_1204.w, 0.001000000047497451305389404296875f);\n        float _1442 = clamp(1.0f - (_1436 * _1436), 0.0f, 1.0f);\n        float _1444;\n        if (front)\n        {\n            _1444 = _1442 * _1442;\n        }\n        else\n        {\n            _1444 = 0.0f;\n        }\n        atten = _1444;\n        bool _1455 = _1212 < 2.5f;\n        if ((_1212 > 1.5f) && _1455)\n        {\n            int param_22 = _1196 + 2;\n            float4 _1463 = fa_light_texel(param_22);\n            float _1473 = _1463.w;\n            int param_23 = _1196 + 3;\n            float4 _1478 = fa_light_texel(param_23);\n            float _1479 = _1478.x;\n            float cos_inner = _1479;\n            if (_1479 > 1.5f)\n            {\n                cos_inner = lerp(_1473, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1473, cos_inner, dot(-l, normalize(_1463.xyz)));\n        }\n        if (_1200 && (_1212 < 1.5f))\n        {\n            int param_24 = _1196 + 6;\n            float4 _1503 = fa_light_texel(param_24);\n            if (_1503.z > 0.5f)\n            {\n                float3 _1511 = -to_light;\n                int param_25 = _1196 + 4;\n                int param_26 = _1196 + 5;\n                float3 _1525 = fa_light_texel(param_25).xyz;\n                float3 _1529 = fa_light_texel(param_26).xyz;\n                float3 _1538 = float3(dot(_1511, _1525), dot(_1511, _1529), dot(_1511, cross(_1525, _1529)));\n                float3 param_27 = _1538;\n                int _1542 = fa_cube_face(param_27);\n                int param_28 = _1542;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1569 = float2(dot(_1538, cross(param_29, param_30)), dot(_1538, param_30)) / max(dot(_1538, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1573 = _1542 / 3;\n                float2 param_31 = _1503.xy + (float2(float(_1542 - (_1573 * 3)), float(_1573)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1569.x), 0.5f - (0.5f * _1569.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1196 + 7;\n            float4 _1603 = fa_light_texel(param_33);\n            if (_1603.z > 0.5f)\n            {\n                int param_34 = _1196 + 2;\n                int param_35 = _1196 + 4;\n                int param_36 = _1196 + 5;\n                float2 param_37 = _1603.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1200 && _1455)\n            {\n                int param_42 = _1196 + 6;\n                float4 _1650 = fa_light_texel(param_42);\n                int param_43 = _1196 + 7;\n                float4 _1655 = fa_light_texel(param_43);\n                bool _1658 = _1650.z > 0.5f;\n                bool _1665;\n                if (!_1658)\n                {\n                    _1665 = _1655.z > 0.5f;\n                }\n                else\n                {\n                    _1665 = _1658;\n                }\n                if (_1665)\n                {\n                    int param_44 = _1196 + 2;\n                    float4 _1672 = fa_light_texel(param_44);\n                    float3 _1676 = normalize(_1672.xyz);\n                    int param_45 = _1196 + 4;\n                    float4 _1681 = fa_light_texel(param_45);\n                    int param_46 = _1196 + 5;\n                    float4 _1686 = fa_light_texel(param_46);\n                    if (_1658)\n                    {\n                        float3 _1694 = -to_light;\n                        float _1701 = _1672.w;\n                        float _1717 = 0.5f / max(dot(_1694, _1676) * (sqrt(max(1.0f - (_1701 * _1701), 0.0f)) / max(_1701, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1650.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1694, _1681.xyz) * _1717), 0.5f - (dot(_1694, _1686.xyz) * _1717));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1655.z > 0.5f)\n                    {\n                        float2 param_49 = _1655.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1676;\n                        float3 param_52 = _1681.xyz;\n                        float3 param_53 = _1686.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12885 = _1209.xyz * atten;\n    if (_1200)\n    {\n        _12885 *= fa_light_tint;\n    }\n    int _1786;\n    if (_1226)\n    {\n        _1786 = 0;\n    }\n    else\n    {\n        _1786 = ((_1212 > 1.5f) && (_1212 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12896 = { l, _12885, atten, 1.0f, dist, _1786 };\n    return _12896;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2530;\n    if (i == 0)\n    {\n        _2530 = _2542_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2548;\n        if (i == 1)\n        {\n            _2548 = _2542_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2556;\n            if (i == 2)\n            {\n                _2556 = _2542_fa_shadow_split.z;\n            }\n            else\n            {\n                _2556 = _2542_fa_shadow_split.w;\n            }\n            _2548 = _2556;\n        }\n        _2530 = _2548;\n    }\n    return _2530;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2542_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2993 = fa_vsm_texel(param);\n    int _2996 = entry & 3;\n    float _2999;\n    if (_2996 == 0)\n    {\n        _2999 = _2993.x;\n    }\n    else\n    {\n        float _3007;\n        if (_2996 == 1)\n        {\n            _3007 = _2993.y;\n        }\n        else\n        {\n            float _3015;\n            if (_2996 == 2)\n            {\n                _3015 = _2993.z;\n            }\n            else\n            {\n                _3015 = _2993.w;\n            }\n            _3007 = _3015;\n        }\n        _2999 = _3007;\n    }\n    return _2999;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3042 = 0.125f * exp2(float(level));\n    float _3048 = exp2(float(got - level));\n    float _3071 = _3042 * _3048;\n    return float4(_2542_fa_vsm_win[got].xy + (floor((page + floor(((_2542_fa_vsm_win[level].xy - _2542_fa_vsm_win[got].xy) / _3042.xx) + 0.5f.xx)) / _3048.xx) * _3071), _3071, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3090 = 0.125f * exp2(float(level));\n    float2 _3099 = floor((at - _2542_fa_vsm_win[level].xy) / _3090.xx);\n    float _3101 = _3099.x;\n    bool _3102 = _3101 < 0.0f;\n    bool _3109;\n    if (!_3102)\n    {\n        _3109 = _3099.y < 0.0f;\n    }\n    else\n    {\n        _3109 = _3102;\n    }\n    bool _3116;\n    if (!_3109)\n    {\n        _3116 = _3101 >= 64.0f;\n    }\n    else\n    {\n        _3116 = _3109;\n    }\n    bool _3123;\n    if (!_3116)\n    {\n        _3123 = _3099.y >= 64.0f;\n    }\n    else\n    {\n        _3123 = _3116;\n    }\n    if (_3123)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3139 = (int2(_2542_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3099)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3139.y * 64) + _3139.x;\n    float _3151 = fa_vsm_entry(param, param_1);\n    if (_3151 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3163 = (int(_3151 + 0.5f) >> 14) & 15;\n    if (_3163 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3163;\n        float2 param_4 = _3099;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3151);\n    }\n    return float4(_2542_fa_vsm_win[level].xy + (_3099 * _3090), _3090, _3151);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3200 = int(found.w + 0.5f);\n    int _3208 = (_3200 & 16383) - 1;\n    int _3214 = int(_2542_fa_vsm_az.w + 0.5f);\n    float _3218 = found.z * 0.0078125f;\n    float _3223;\n    if (_2542_fa_shadow_bias.y > 0.0f)\n    {\n        _3223 = _2542_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3223 = found.z * 0.01171875f;\n    }\n    float _3236 = _3223 * b.z;\n    int _3262 = _3208 / _3214;\n    float2 _3273 = float2(float(_3208 - (_3262 * _3214)), float(_3262)) * 136.0f;\n    uv = ((_3273 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3236)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2542_fa_vsm_atlas.xy;\n    rect = float4((_3273 + 0.5f.xx) / _2542_fa_vsm_atlas.xy, (_3273 + 135.5f.xx) / _2542_fa_vsm_atlas.xy);\n    float _3307 = max(_2542_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3312;\n    if (_2542_fa_shadow_bias.x > 0.0f)\n    {\n        _3312 = _2542_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3312 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3236)) - _2542_fa_vsm_ax.w) * _2542_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3312 * (1.0f + (0.5f * b.w))) / _3307), _3218, _3307, ((_3218 * min(b.w, 3.0f)) * 0.5f) / _3307);\n    fa_vsm_fresh = float(_3200 >> 18);\n    return (_3200 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2840 = max(_2542_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2845 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2851 = sqrt(1.0f - (_2845 * _2845));\n    float _2859 = min(_2851 / max(_2845, 0.20000000298023223876953125f), 4.0f);\n    float _2864;\n    if (_2542_fa_shadow_bias.y > 0.0f)\n    {\n        _2864 = _2542_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2864 = 1.5f * _2542_fa_shadow_info[ci].x;\n    }\n    float4 _2889 = mul(float4(world + (n * (_2864 * _2851)), 1.0f), _2542_fa_shadow_mat[ci]);\n    rect = _2542_fa_shadow_rect[ci];\n    uv = _2889.xy;\n    z = 0.0f.xxxx;\n    float _2897 = _2889.x;\n    bool _2900 = _2897 < rect.x;\n    bool _2909;\n    if (!_2900)\n    {\n        _2909 = _2897 > rect.z;\n    }\n    else\n    {\n        _2909 = _2900;\n    }\n    bool _2918;\n    if (!_2909)\n    {\n        _2918 = _2889.y < rect.y;\n    }\n    else\n    {\n        _2918 = _2909;\n    }\n    bool _2927;\n    if (!_2918)\n    {\n        _2927 = _2889.y > rect.w;\n    }\n    else\n    {\n        _2927 = _2918;\n    }\n    bool _2934;\n    if (!_2927)\n    {\n        _2934 = _2889.z > 1.0f;\n    }\n    else\n    {\n        _2934 = _2927;\n    }\n    if (_2934)\n    {\n        return false;\n    }\n    float _2943;\n    if (_2542_fa_shadow_bias.x > 0.0f)\n    {\n        _2943 = _2542_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2943 = 1.5f * _2542_fa_shadow_info[ci].x;\n    }\n    z = float4(_2889.z - ((_2943 * (1.0f + (0.5f * _2859))) / _2840), _2542_fa_shadow_info[ci].x, _2840, ((_2542_fa_shadow_info[ci].x * min(_2859, 3.0f)) * 0.5f) / _2840);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2589 = fa_shadow_depth(param, param_1);\n    float _2593;\n    if (conv.x < 0.5f)\n    {\n        _2593 = _2589;\n    }\n    else\n    {\n        _2593 = (conv.y * conv.z) / (conv.z - (_2589 * (conv.z - conv.y)));\n    }\n    return _2593;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2491;\n    if (gl_FragCoord.x >= _843_fa_stereo_px.x)\n    {\n        _2491 = _843_fa_stereo_px.x;\n    }\n    else\n    {\n        _2491 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2491, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2639 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2645 = float2(cos(_2639), sin(_2639));\n    float2 dir = _2645;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2654;\n        if (k < 0.0f)\n        {\n            _2654 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2654 = k;\n        }\n        float _2677 = clamp((_2654 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2695 = sqrt((float(i) + 0.5f) * 0.0625f) * _2677;\n            float2 param_3 = uv + (dir * (_2542_fa_shadow_bias.zw * _2695));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2709 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2709 < (zr - (_2695 * plane)))\n            {\n                sum += _2709;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2737 = sum / cnt;\n        float _2747;\n        if (k < 0.0f)\n        {\n            _2747 = (-k) / max(_2737, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2747 = k;\n        }\n        fa_shadow_want = ((max(zr - _2737, 0.0f) * unit) * _2747) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2645;\n    }\n    float lit = 0.0f;\n    int _2775 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2775; i_1++)\n    {\n        float _2794 = sqrt((float(i_1) + 0.5f) / float(_2775)) * radius;\n        float2 param_7 = uv + (dir * (_2542_fa_shadow_bias.zw * _2794));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2794 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2775);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_843_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4292 = int(_2542_fa_shadow_cfg.x + 0.5f);\n    if (_4292 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4301 = _2542_fa_shadow_lcfg.y > 0.5f;\n    float _4311 = dot(world - _2542_fa_shadow_eye.xyz, _2542_fa_shadow_fwd.xyz);\n    float _4314;\n    if (_4301)\n    {\n        _4314 = _2542_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4292 - 1;\n        _4314 = fa_shadow_split_at(param);\n    }\n    if (_4311 > _4314)\n    {\n        return 1.0f;\n    }\n    int _4336 = int(_2542_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4301)\n    {\n        int _4353 = int(_2542_fa_vsm_sel.w + 0.5f);\n        float _4368 = log2(max(((_2542_fa_vsm_sel.x * _4311) + _2542_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2542_fa_vsm_sel.z;\n        int _4373 = clamp(int(floor(_4368)), 0, _4353);\n        own = _4373;\n        if (((_2542_fa_shadow_cfg.y > 0.0f) && (_4368 > 0.0f)) && (_4373 < _4353))\n        {\n            t = clamp((frac(_4368) - (1.0f - _2542_fa_shadow_cfg.y)) / _2542_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4398 = (_4336 == 2) && (own < _4353);\n        wide = _4398;\n        int _4400;\n        if (_4398)\n        {\n            _4400 = min((own + 2), _4353);\n        }\n        else\n        {\n            _4400 = own;\n        }\n        m = _4400;\n        end = _4353 + 1;\n        tries = _4353 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4416 = _4292 > 1;\n        bool _4423;\n        if (_4416)\n        {\n            _4423 = _4311 > _2542_fa_shadow_split.x;\n        }\n        else\n        {\n            _4423 = _4416;\n        }\n        if (_4423)\n        {\n            m = 1;\n        }\n        bool _4427 = _4292 > 2;\n        bool _4434;\n        if (_4427)\n        {\n            _4434 = _4311 > _2542_fa_shadow_split.y;\n        }\n        else\n        {\n            _4434 = _4427;\n        }\n        if (_4434)\n        {\n            m = 2;\n        }\n        bool _4438 = _4292 > 3;\n        bool _4445;\n        if (_4438)\n        {\n            _4445 = _4311 > _2542_fa_shadow_split.z;\n        }\n        else\n        {\n            _4445 = _4438;\n        }\n        if (_4445)\n        {\n            m = 3;\n        }\n        int _4449 = min(_4292, 4);\n        end = _4449;\n        tries = _4449;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4301)\n    {\n        pa = float4(dot(world, _2542_fa_vsm_ax.xyz), dot(world, _2542_fa_vsm_ay.xyz), dot(n, _2542_fa_vsm_ax.xyz), dot(n, _2542_fa_vsm_ay.xyz));\n        float _4485 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4491 = sqrt(1.0f - (_4485 * _4485));\n        pb = float4(dot(world, _2542_fa_vsm_az.xyz), dot(n, _2542_fa_vsm_az.xyz), _4491, min(_4491 / max(_4485, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _4653;\n    float _4681;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4301)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4538 = fa_vsm_page_at(param_1, param_2);\n            float _4540 = _4538.w;\n            bool _4541 = _4540 >= 0.0f;\n            has = _4541;\n            none = (_4540 > (-1.5f)) && (!_4541);\n            if (_4541)\n            {\n                float4 param_3 = _4538;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4561 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4561;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4577 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4577;\n        }\n        float v = -1.0f;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4336;\n            float param_25 = _2542_fa_shadow_cfg.w;\n            float _4611 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _4611;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _4620 = (v >= 0.0f) && (v < 1.0f);\n            bool _4631;\n            if (_4620)\n            {\n                _4631 = (fa_shadow_want * exp2(float(m - own))) > 3.5f;\n            }\n            else\n            {\n                _4631 = _4620;\n            }\n            if (!_4631)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4653 = end;\n            }\n            else\n            {\n                _4653 = m + 1;\n            }\n            m = _4653;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4301)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2542_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _4681 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _4681 = _2542_fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _4700 = _2542_fa_shadow_cfg.y * max(fa_shadow_split_at(param_27) - _4681, 9.9999997473787516355514526367188e-05f);\n                int param_28 = m;\n                t = clamp((_4311 - (fa_shadow_split_at(param_28) - _4700)) / _4700, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4301)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4301)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4749 = max(_2542_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2542_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4311 - (_2542_fa_shadow_split.x - _4749)) / _4749, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4770;\n        if ((found + 1) < _4292)\n        {\n            _4770 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4770 = 1.0f;\n        }\n        s = lerp(s, _4770, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4942 = _843_fa_ct_b.y > 0.5f;\n    bool _4948;\n    if (_4942)\n    {\n        _4948 = _843_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4948 = _4942;\n    }\n    if (_4948)\n    {\n        float _4962 = dot(_843_fa_ct_fwd.xyz, fa_world_pos) + _843_fa_ct_fwd.w;\n        float4 _4970 = float4(fa_world_pos, 1.0f);\n        float _4976 = dot(_843_fa_ct_vpw, _4970);\n        if (_4976 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4995 = float2(dot(_843_fa_ct_vpx, _4970), dot(_843_fa_ct_vpy, _4970)) / _4976.xx;\n            float _5000 = (_4995.x * 0.5f) + 0.5f;\n            float _5004;\n            if (_843_fa_ct_a.y > 0.5f)\n            {\n                _5004 = (_4995.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5004 = 0.5f - (_4995.y * 0.5f);\n            }\n            bool _5020 = _5000 >= 0.0f;\n            bool _5026;\n            if (_5020)\n            {\n                _5026 = _5000 < 1.0f;\n            }\n            else\n            {\n                _5026 = _5020;\n            }\n            bool _5032;\n            if (_5026)\n            {\n                _5032 = _5004 >= 0.0f;\n            }\n            else\n            {\n                _5032 = _5026;\n            }\n            bool _5038;\n            if (_5032)\n            {\n                _5038 = _5004 < 1.0f;\n            }\n            else\n            {\n                _5038 = _5032;\n            }\n            if (_5038)\n            {\n                float4 _5063 = fa_screen_tex.Load(int3(clamp(int2(float2(_5000, _5004) * _843_fa_ct_a.zw), int2(0, 0), int2(_843_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5066 = _5063.w > 0.5f;\n                bool _5082;\n                if (_5066)\n                {\n                    _5082 = abs(_4962 - _5063.x) <= (((0.00200000009499490261077880859375f * _4962) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5082 = _5066;\n                }\n                if (_5082)\n                {\n                    rt_hit = true;\n                    rt_vis = _5063.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5089 = !rt_hit;\n    bool _5096;\n    if (!_5089)\n    {\n        _5096 = _843_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5096 = _5089;\n    }\n    if (_5096)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5105 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5105;\n    }\n    if (rt_hit)\n    {\n        float _5112;\n        if (_843_fa_ct_b.z > 0.5f)\n        {\n            _5112 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5112 = rt_vis;\n        }\n        return _5112;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5135 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5138 = _5135.w > 0.5f;\n    bool _5148;\n    if (_5138)\n    {\n        _5148 = abs(d - _5135.x) <= tol;\n    }\n    else\n    {\n        _5148 = _5138;\n    }\n    if (_5148)\n    {\n        best = min(best, mod(floor(_5135.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3371 = int(face.y + 0.5f);\n    int _3382 = 32 >> _3371;\n    int _3385 = 32 >> ((want < _3371) ? _3371 : want);\n    int n = _3385;\n    float2 _3397 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3409 = int2(clamp(floor(_3397 * float(_3385)), 0.0f.xx, float(_3385 - 1).xx));\n    int2 page = _3409;\n    int _3427 = (((((_3382 * _3382) - (_3385 * _3385)) * 4) / 3) + (_3409.y * _3385)) + _3409.x;\n    int param = int(face.x + 0.5f) + (_3427 >> 2);\n    float4 _3437 = fa_light_texel(param);\n    int _3440 = _3427 & 3;\n    float _3444;\n    if (_3440 == 0)\n    {\n        _3444 = _3437.x;\n    }\n    else\n    {\n        float _3452;\n        if (_3440 == 1)\n        {\n            _3452 = _3437.y;\n        }\n        else\n        {\n            float _3460;\n            if (_3440 == 2)\n            {\n                _3460 = _3437.z;\n            }\n            else\n            {\n                _3460 = _3437.w;\n            }\n            _3452 = _3460;\n        }\n        _3444 = _3452;\n    }\n    if (_3444 < 0.5f)\n    {\n        return -1;\n    }\n    int _3479 = int(_3444 + 0.5f);\n    int _3483 = (_3479 >> 14) & 15;\n    int _3485 = 32 >> _3483;\n    n = _3485;\n    float _3488 = float(_3485);\n    page = int2(clamp(floor(_3397 * _3488), 0.0f.xx, float(_3485 - 1).xx));\n    int _3500 = (_3479 & 16383) - 1;\n    int _3505 = int(_2542_fa_vsm_az.w + 0.5f);\n    float _3516 = ((2.0f * face.z) * q.z) / (_3488 * 128.0f);\n    float _3521;\n    if (biases.y > 0.0f)\n    {\n        _3521 = biases.y;\n    }\n    else\n    {\n        _3521 = 1.5f * _3516;\n    }\n    float3 _3535 = q + (dq * _3521);\n    float _3543 = _3535.z;\n    int _3563 = _3500 / _3505;\n    float2 _3573 = float2(float(_3500 - (_3563 * _3505)), float(_3563)) * 136.0f;\n    uv = ((_3573 + 4.0f.xx) + clamp(((((_3535.xy / ((2.0f * face.z) * max(_3543, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2542_fa_vsm_atlas.xy;\n    rect = float4((_3573 + 0.5f.xx) / _2542_fa_vsm_atlas.xy, (_3573 + 135.5f.xx) / _2542_fa_vsm_atlas.xy);\n    float _3603;\n    if (biases.x > 0.0f)\n    {\n        _3603 = biases.x;\n    }\n    else\n    {\n        _3603 = 1.5f * _3516;\n    }\n    z = float4(_3543 - (_3603 * (1.0f + (0.5f * biases.z))), _3516, (_3516 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3479 >> 18);\n    return _3483;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3637 = _843_fa_pbr.z < 0.5f;\n    bool _3644;\n    if (!_3637)\n    {\n        _3644 = _2542_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3644 = _3637;\n    }\n    if (_3644)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2542_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3657 = fa_light_texel(param);\n    float _3658 = _3657.x;\n    if (_3658 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3667 = int(_3658 + 0.5f);\n    int param_1 = _3667;\n    float4 _3671 = fa_light_texel(param_1);\n    int param_2 = _3667 + 1;\n    float4 _3676 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3679 = _3671.y;\n    if (_3679 > 0.0f)\n    {\n        float _3696 = 1.0f - smoothstep(0.75f * _3679, _3679, length(world - _2542_fa_shadow_eye.xyz));\n        fade = _3696;\n        if (_3696 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3704 = _3671.x;\n    bool _3705 = _3704 > 2.5f;\n    int face = 0;\n    bool _3709 = _3704 > 3.5f;\n    bool _3721;\n    if (!_3709)\n    {\n        bool _3714 = !_3705;\n        bool _3720;\n        if (_3714)\n        {\n            _3720 = _3704 > 1.5f;\n        }\n        else\n        {\n            _3720 = _3714;\n        }\n        _3721 = _3720;\n    }\n    else\n    {\n        _3721 = _3709;\n    }\n    if (_3721)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3735 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3741 = sqrt(1.0f - (_3735 * _3735));\n    int _3746 = int(_3671.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3705)\n    {\n        int param_4 = _3667 + 2;\n        float4 _3765 = fa_light_texel(param_4);\n        int param_5 = (_3667 + 3) + face;\n        float4 _3772 = fa_light_texel(param_5);\n        if (_3772.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3783 = world - lpos;\n        float3 axis;\n        if (_3709)\n        {\n            int param_6 = face;\n            float3 param_7 = _3783;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3741;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3667 + 4;\n            float3 _3813 = fa_light_texel(param_12).xyz;\n            int param_13 = _3667 + 5;\n            float3 _3819 = fa_light_texel(param_13).xyz;\n            int param_14 = _3667 + 6;\n            float3 _3825 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3783, _3813), dot(_3783, _3819), dot(_3783, _3825));\n            float3 _3845 = float3(dot(n, _3813), dot(n, _3819), dot(n, _3825));\n            axis = _3845;\n            dq = _3845 * _3741;\n        }\n        planes = _3765.xy;\n        bool _3855 = q.z < _3765.x;\n        bool _3864;\n        if (!_3855)\n        {\n            _3864 = q.z > planes.y;\n        }\n        else\n        {\n            _3864 = _3855;\n        }\n        bool _3877;\n        if (!_3864)\n        {\n            _3877 = abs(q.x) > (_3765.w * q.z);\n        }\n        else\n        {\n            _3877 = _3864;\n        }\n        bool _3890;\n        if (!_3877)\n        {\n            _3890 = abs(q.y) > (_3765.w * q.z);\n        }\n        else\n        {\n            _3890 = _3877;\n        }\n        if (_3890)\n        {\n            return 1.0f;\n        }\n        float _3897 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3676.xy, min(sqrt(1.0f - (_3897 * _3897)) / max(abs(dot(n, _3783)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3772.xy, _3765.w, 0.0f);\n        int _3970 = clamp(int(floor(log2(max(max((_2542_fa_vsm_sel.x * dot(world - _2542_fa_shadow_eye.xyz, _2542_fa_shadow_fwd.xyz)) + _2542_fa_vsm_sel.y, 0.0f) / max(_3765.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3676.z)), int(_3772.z + 0.5f), 5);\n        own = _3970;\n        bool _3975 = (_3746 == 2) && (_3970 < 5);\n        wide = _3975;\n        tries = _3975 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3984 = (_3667 + 2) + (face * 6);\n        int param_15 = _3984;\n        int param_16 = _3984 + 1;\n        int param_17 = _3984 + 3;\n        float4 _3998 = fa_light_texel(param_17);\n        int param_18 = _3984 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3984 + 5;\n        float4 _4007 = fa_light_texel(param_19);\n        float _4019 = _4007.x * max(dot(_3998, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4036 = clamp(dot(n, _3998.xyz), -1.0f, 1.0f);\n        float _4055 = min(sqrt(1.0f - (_4036 * _4036)) / max(abs(dot(n, world - lpos)) / max(dot(_3998, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4058 = _3676.y;\n        float _4060;\n        if (_4058 > 0.0f)\n        {\n            _4060 = _4058;\n        }\n        else\n        {\n            _4060 = 1.5f * _4019;\n        }\n        float4 _4080 = float4(world + (n * (_4060 * _3741)), 1.0f);\n        float _4084 = dot(_3998, _4080);\n        if (_4084 < _4007.y)\n        {\n            return 1.0f;\n        }\n        float2 _4101 = float2(dot(fa_light_texel(param_15), _4080), dot(fa_light_texel(param_16), _4080)) / _4084.xx;\n        uv = _4101;\n        bool _4106 = _4101.x < rect.x;\n        bool _4115;\n        if (!_4106)\n        {\n            _4115 = uv.x > rect.z;\n        }\n        else\n        {\n            _4115 = _4106;\n        }\n        bool _4124;\n        if (!_4115)\n        {\n            _4124 = uv.y < rect.y;\n        }\n        else\n        {\n            _4124 = _4115;\n        }\n        bool _4133;\n        if (!_4124)\n        {\n            _4133 = uv.y > rect.w;\n        }\n        else\n        {\n            _4133 = _4124;\n        }\n        if (_4133)\n        {\n            return 1.0f;\n        }\n        float _4139 = _3676.x;\n        float _4141;\n        if (_4139 > 0.0f)\n        {\n            _4141 = _4139;\n        }\n        else\n        {\n            _4141 = 1.5f * _4019;\n        }\n        z = float4(_4084 - (_4141 * (1.0f + (0.5f * _4055))), _4019, (_4019 * min(_4055, 3.0f)) * 0.5f, 0.0f);\n        planes = _4007.yz;\n    }\n    float s = -1.0f;\n    int _4181;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3705)\n        {\n            if (wide)\n            {\n                _4181 = min((own + 2), 5);\n            }\n            else\n            {\n                _4181 = own;\n            }\n            int param_20 = _4181;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4202 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4202;\n            if (_4202 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3746;\n        float param_37 = _3671.w;\n        float _4241 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n        if (wide)\n        {\n            wide = false;\n            bool _4246 = _4241 < 1.0f;\n            bool _4257;\n            if (_4246)\n            {\n                _4257 = (fa_shadow_want * exp2(float(got - own))) > 3.5f;\n            }\n            else\n            {\n                _4257 = _4246;\n            }\n            if (!_4257)\n            {\n                continue;\n            }\n        }\n        s = _4241;\n        if (_3705)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4272;\n    if (s < 0.0f)\n    {\n        _4272 = 1.0f;\n    }\n    else\n    {\n        _4272 = lerp(1.0f, s, fade);\n    }\n    return _4272;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5168 = _843_fa_ct_b.w > 0.5f;\n    bool _5174;\n    if (_5168)\n    {\n        _5174 = _843_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5174 = _5168;\n    }\n    bool _5180;\n    if (_5174)\n    {\n        _5180 = _2542_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5180 = _5174;\n    }\n    if (_5180)\n    {\n        int param = (int(_2542_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5192 = fa_light_texel(param);\n        float _5193 = _5192.z;\n        if (_5193 > 0.5f)\n        {\n            traced = true;\n            float _5206 = dot(_843_fa_ct_fwd.xyz, world) + _843_fa_ct_fwd.w;\n            float _5212 = ((0.00200000009499490261077880859375f * _5206) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5218 = float4(world, 1.0f);\n            float _5223 = dot(_843_fa_ct_vpw, _5218);\n            if (_5223 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5240 = float2(dot(_843_fa_ct_vpx, _5218), dot(_843_fa_ct_vpy, _5218)) / _5223.xx;\n                float _5245 = (_5240.x * 0.5f) + 0.5f;\n                float _5249;\n                if (_843_fa_ct_a.y > 0.5f)\n                {\n                    _5249 = (_5240.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5249 = 0.5f - (_5240.y * 0.5f);\n                }\n                bool _5265 = _5245 >= 0.0f;\n                bool _5271;\n                if (_5265)\n                {\n                    _5271 = _5245 < 1.0f;\n                }\n                else\n                {\n                    _5271 = _5265;\n                }\n                bool _5277;\n                if (_5271)\n                {\n                    _5277 = _5249 >= 0.0f;\n                }\n                else\n                {\n                    _5277 = _5271;\n                }\n                bool _5283;\n                if (_5277)\n                {\n                    _5283 = _5249 < 1.0f;\n                }\n                else\n                {\n                    _5283 = _5277;\n                }\n                if (_5283)\n                {\n                    int2 _5290 = int2(_843_fa_ct_a.zw);\n                    int2 _5301 = clamp(int2(float2(_5245, _5249) * _843_fa_ct_a.zw), int2(0, 0), _5290 - int2(1, 1));\n                    float _5305;\n                    if (_5193 < 1.5f)\n                    {\n                        _5305 = 1.0f;\n                    }\n                    else\n                    {\n                        _5305 = (_5193 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5320 = fa_screen_tex.Load(int3(_5301, 0));\n                    bool _5323 = _5320.w > 0.5f;\n                    bool _5333;\n                    if (_5323)\n                    {\n                        _5333 = abs(_5206 - _5320.x) <= _5212;\n                    }\n                    else\n                    {\n                        _5333 = _5323;\n                    }\n                    if (_5333)\n                    {\n                        best = mod(floor(_5320.z / _5305), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5301 + int2(-1, -1);\n                        int2 param_2 = _5290;\n                        float param_3 = _5206;\n                        float param_4 = _5212;\n                        float param_5 = _5305;\n                        float param_6 = best;\n                        float _5358 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5358;\n                        int2 param_7 = _5301 + int2(0, -1);\n                        int2 param_8 = _5290;\n                        float param_9 = _5206;\n                        float param_10 = _5212;\n                        float param_11 = _5305;\n                        float param_12 = _5358;\n                        float _5373 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5373;\n                        int2 param_13 = _5301 + int2(1, -1);\n                        int2 param_14 = _5290;\n                        float param_15 = _5206;\n                        float param_16 = _5212;\n                        float param_17 = _5305;\n                        float param_18 = _5373;\n                        float _5388 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5388;\n                        int2 param_19 = _5301 + int2(-1, 0);\n                        int2 param_20 = _5290;\n                        float param_21 = _5206;\n                        float param_22 = _5212;\n                        float param_23 = _5305;\n                        float param_24 = _5388;\n                        float _5403 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5403;\n                        int2 param_25 = _5301 + int2(1, 0);\n                        int2 param_26 = _5290;\n                        float param_27 = _5206;\n                        float param_28 = _5212;\n                        float param_29 = _5305;\n                        float param_30 = _5403;\n                        float _5418 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5418;\n                        int2 param_31 = _5301 + int2(-1, 1);\n                        int2 param_32 = _5290;\n                        float param_33 = _5206;\n                        float param_34 = _5212;\n                        float param_35 = _5305;\n                        float param_36 = _5418;\n                        float _5433 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5433;\n                        int2 param_37 = _5301 + int2(0, 1);\n                        int2 param_38 = _5290;\n                        float param_39 = _5206;\n                        float param_40 = _5212;\n                        float param_41 = _5305;\n                        float param_42 = _5433;\n                        float _5448 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5448;\n                        int2 param_43 = _5301 + int2(1, 1);\n                        int2 param_44 = _5290;\n                        float param_45 = _5206;\n                        float param_46 = _5212;\n                        float param_47 = _5305;\n                        float param_48 = _5448;\n                        float _5463 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5463;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5466 = !traced;\n    bool _5473;\n    if (!_5466)\n    {\n        _5473 = _843_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5473 = _5466;\n    }\n    if (_5473)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5486 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5486;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7618 = _843_fa_ct_a.x < 0.5f;\n    bool _7625;\n    if (!_7618)\n    {\n        _7625 = _2542_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7625 = _7618;\n    }\n    if (_7625)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2542_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7638 = fa_light_texel(param);\n    float _7639 = _7638.y;\n    float len = _7639;\n    if (_7639 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7649 = _843_fa_stereo_px.x > 0.0f;\n    bool _7657;\n    if (_7649)\n    {\n        _7657 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n    }\n    else\n    {\n        _7657 = _7649;\n    }\n    float4 _7658;\n    if (_7657)\n    {\n        _7658 = _843_fa_camera_pos_r;\n    }\n    else\n    {\n        _7658 = _843_fa_camera_pos;\n    }\n    float _7669 = length(world - _7658.xyz);\n    float _7678 = 1.0f - smoothstep(0.5f * _843_fa_ct_b.x, _843_fa_ct_b.x, _7669);\n    if (_7678 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7684 = len;\n    float _7687 = min(_7684, 0.89999997615814208984375f * dist);\n    len = _7687;\n    float _7692 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7669);\n    float _7697 = _7692 + (0.5f * _7687);\n    float3 _7703 = world + (gn * _7692);\n    float _7705 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7766;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7720 = (float(k) + _7705) * 0.083333335816860198974609375f;\n        float3 _7728 = _7703 + (l * (_7720 * len));\n        float4 _7734 = float4(_7728, 1.0f);\n        float _7739 = dot(_843_fa_ct_vpw, _7734);\n        if (_7739 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7757 = float2(dot(_843_fa_ct_vpx, _7734), dot(_843_fa_ct_vpy, _7734)) / _7739.xx;\n        float _7761 = _7757.x * 0.5f;\n        float _7762 = _7761 + 0.5f;\n        if (_843_fa_ct_a.y > 0.5f)\n        {\n            _7766 = (_7757.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7766 = 0.5f - (_7757.y * 0.5f);\n        }\n        bool _7782 = _7762 < 0.0f;\n        bool _7789;\n        if (!_7782)\n        {\n            _7789 = _7762 >= 1.0f;\n        }\n        else\n        {\n            _7789 = _7782;\n        }\n        bool _7796;\n        if (!_7789)\n        {\n            _7796 = _7766 < 0.0f;\n        }\n        else\n        {\n            _7796 = _7789;\n        }\n        bool _7803;\n        if (!_7796)\n        {\n            _7803 = _7766 >= 1.0f;\n        }\n        else\n        {\n            _7803 = _7796;\n        }\n        if (_7803)\n        {\n            break;\n        }\n        float4 _7827 = fa_screen_tex.Load(int3(clamp(int2(float2(_7762, _7766) * _843_fa_ct_a.zw), int2(0, 0), int2(_843_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7827.w < 0.5f)\n        {\n            continue;\n        }\n        float _7845 = (dot(_843_fa_ct_fwd.xyz, _7728) + _843_fa_ct_fwd.w) - _7827.x;\n        if ((_7845 > _7692) && (_7845 < _7697))\n        {\n            occ = max(occ, (1.0f - (_7720 * _7720)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7762, 0.5f - _7761), min(_7766, 1.0f - _7766))));\n        }\n    }\n    return 1.0f - (occ * _7678);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _8503 = fa_baked_keep(param);\n    if (_8503 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12966 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12966;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8529 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12968 = _8529.color;\n    float _12969 = _8529.attenuation;\n    float _12970 = _8529.shadow;\n    bool _8532 = _8529.type == 0;\n    if (_8532 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8529.direction;\n        float _8543 = fa_shadow_factor(param_5, param_6);\n        _12970 = _8543;\n        _12968 *= _8543;\n    }\n    else\n    {\n        bool _8554 = _8529.type != 0;\n        bool _8560;\n        if (_8554)\n        {\n            _8560 = _12969 > 0.0f;\n        }\n        else\n        {\n            _8560 = _8554;\n        }\n        if (_8560)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8529.direction;\n            float _8579 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12970 = _8579;\n            _12968 *= _8579;\n        }\n    }\n    bool _8589 = _843_fa_ct_a.x > 0.5f;\n    bool _8595;\n    if (_8589)\n    {\n        _8595 = _12969 > 0.0f;\n    }\n    else\n    {\n        _8595 = _8589;\n    }\n    if (_8595)\n    {\n        float _8602;\n        if (_8532)\n        {\n            _8602 = 1000000000.0f;\n        }\n        else\n        {\n            _8602 = _8529._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8529.direction;\n        float param_18 = _8602;\n        float _8620 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12970 *= _8620;\n        _12968 *= _8620;\n    }\n    float _8633 = _12969;\n    float _8634 = _8633 * _8503;\n    _12969 = _8634;\n    float3 _8638 = _12968;\n    float3 _8639 = _8638 * _8503;\n    _12968 = _8639;\n    LightSample _12985 = { _8529.direction, _8639, _8634, _12970, _8529._distance, _8529.type };\n    return _12985;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8710 = v - (n * dot(v, n));\n    float3 t = _8710;\n    float _8714 = dot(_8710, _8710);\n    float l2 = _8714;\n    if (_8714 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8724;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8724 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8724 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8724;\n        l2 = dot(_8724, _8724);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9111;\n    if ((j == 0) || (j == 7))\n    {\n        _9111 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9121;\n        if ((j == 3) || (j == 4))\n        {\n            _9121 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9121 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9111 = _9121;\n    }\n    float _9142;\n    if ((j == 1) || (j == 2))\n    {\n        _9142 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9151;\n        if ((j == 5) || (j == 6))\n        {\n            _9151 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9151 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9142 = _9151;\n    }\n    return (pc + (ex * _9111)) + (ey * _9142);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8759 = dot(a, a);\n    float _8763 = dot(b, b);\n    if ((_8759 < 1.0000000195414813782625560981111e-24f) || (_8763 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8777 = a * rsqrt(_8759);\n    float3 _8782 = b * rsqrt(_8763);\n    float _8786 = dot(_8777, _8782);\n    float _8789 = abs(_8786);\n    float g = (((((((((((0.0416471660137176513671875f * _8789) - 0.1924748718738555908203125f) * _8789) + 0.4179156124591827392578125f) * _8789) - 0.616057217121124267578125f) * _8789) + 0.777722418308258056640625f) * _8789) - 0.999542415142059326171875f) * _8789) + 1.570791721343994140625f;\n    if (_8786 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8786 * _8786), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8777, _8782) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8846 = a.z > 0.0f;\n    bool _8850 = b.z > 0.0f;\n    if (_8846 && _8850)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8846 != _8850)\n        {\n            float3 _8885 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8885.z = 0.0f;\n            if (_8846)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8885;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8885;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8885;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8885;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _8934 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _8960 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _8986 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9012 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _8934;\n    float3 param_1 = _8960;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _8960;\n    float3 param_7 = _8986;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _8986;\n    float3 param_13 = _9012;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9012;\n    float3 param_19 = _8934;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9180 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9198;\n    for (int k = 0; k < (2 * _9180); k++)\n    {\n        bool _9195 = k >= _9180;\n        if (_9195)\n        {\n            _9198 = k - _9180;\n        }\n        else\n        {\n            _9198 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9180 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9244 = 2 * _9198;\n            int param_4 = _9244 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9244 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9244 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9281 = _9195.xxxx;\n        float4 param_16 = float4(_9281.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9281.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9281.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9281.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9292 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9195)\n        {\n            float2 _13292 = sum;\n            _13292.y = _13292.y + _9292;\n            sum = _13292;\n        }\n        else\n        {\n            float2 _13295 = sum;\n            _13295.x = _13295.x + _9292;\n            sum = _13295;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9316 = fa_light_base(param);\n    int param_1 = _9316;\n    int param_2 = _9316 + 1;\n    int param_3 = _9316 + 2;\n    int param_4 = _9316 + 4;\n    float4 _9338 = fa_light_texel(param_4);\n    int param_5 = _9316 + 5;\n    float4 _9343 = fa_light_texel(param_5);\n    int param_6 = _9316 + 6;\n    float4 _9348 = fa_light_texel(param_6);\n    float _9349 = _9348.w;\n    float3 _9354 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9356 = _9349 < 1.5f;\n    bool _9363;\n    if (_9356)\n    {\n        _9363 = dot(normalize(fa_light_texel(param_3).xyz), _9354) >= 0.0f;\n    }\n    else\n    {\n        _9363 = _9356;\n    }\n    if (_9363)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9372 = (_9349 > 0.5f) && _9356;\n    float _9376 = _9372 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9379 = _9338.xyz;\n    float _9381 = _9338.w;\n    float3 _9387 = _9343.xyz;\n    float _9389 = _9343.w;\n    float3 up = _9387 * (_9389 * _9376);\n    float _9395;\n    if (_9372)\n    {\n        _9395 = (3.1415927410125732421875f * _9381) * _9381;\n    }\n    else\n    {\n        _9395 = (4.0f * _9381) * _9389;\n    }\n    if (_9349 > 1.5f)\n    {\n        float3 _9421 = cross(_9379, -_9354);\n        float3 perp = _9421;\n        float _9425 = dot(_9421, _9421);\n        float3 _9428;\n        if (_9425 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9428 = perp * rsqrt(_9425);\n        }\n        else\n        {\n            _9428 = _9387;\n        }\n        perp = _9428;\n        up = _9428 * _9389;\n    }\n    float _9449 = max(_9395, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9459 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9459;\n    float3 param_10 = n;\n    float3 param_11 = _9354;\n    float3 param_12 = _9459;\n    float3 param_13 = n;\n    float3 param_14 = _9379 * (_9381 * _9376);\n    float3 param_15 = _9459;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9490 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9490;\n    float2 param_21 = _9490 + float2(64.0f, 0.0f);\n    float4 _9500 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9349;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9512 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9512.x) + (((f0 * _9500.x) + ((f90.xxx - f0) * _9500.y)) * _9512.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9354, _9354)) + _9449) / _9449) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7229 = 1.0f / alpha;\n    return ((2.0f + _7229) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7229)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7264 = max(dot(L.nc, l), 0.0f);\n    float _7270 = max(dot(L.nc, h), 0.0f);\n    float _7279 = ((_7270 * _7270) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7279) * _7279)) * (0.5f / max(lerp((2.0f * _7264) * L.coat_ndv, _7264 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7264)) * _7264;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9549;\n    if (L.sheen_on)\n    {\n        _9549 = L.sheen_scale;\n    }\n    else\n    {\n        _9549 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9549);\n    float3 _9562 = normalize(l + v);\n    int param = li;\n    float3 _9573 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9582 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9562), 0.0f);\n        float param_3 = _9582;\n        float param_4 = ndv;\n        result += ((L.sheen * _9573) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9582)) * _9582) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9562;\n        float param_8 = max(dot(v, _9562), 0.0f);\n        result += (_9573 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7132 = tdh / at;\n    float _7136 = bdh / ab;\n    float _7148 = ((_7132 * _7132) + (_7136 * _7136)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7148) * _7148);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7332 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7336 = max(_7332 * 0.25f, 1.0f);\n    float _7358 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7362 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7358) * pow(sqrt(max(1.0f - (_7358 * _7358), 0.0f)), _7332)) * (_7332 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7362) * pow(sqrt(max(1.0f - (_7362 * _7362), 0.0f)), _7336)) * (_7336 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7409 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7422 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7488 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7488) * _7488);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7422 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7409);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7422;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7422 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7409, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7409));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6396 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6399 = _6396.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6399 * _6399, exp2((-9.27999973297119140625f) * ndv)) * _6399) + _6396.y)) + _6396.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5831 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5838 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5845 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5851 = dot(bx.xyz, d);\n    float _5855 = dot(by.xyz, d);\n    float _5859 = dot(bz.xyz, d);\n    float _5865;\n    if (_5851 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5865 = (1.0f - _5831) / _5851;\n    }\n    else\n    {\n        float _5879;\n        if (_5851 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5879 = ((-1.0f) - _5831) / _5851;\n        }\n        else\n        {\n            _5879 = 1000000015047466219876688855040.0f;\n        }\n        _5865 = _5879;\n    }\n    float tx = _5865;\n    float _5896;\n    if (_5855 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5896 = (1.0f - _5838) / _5855;\n    }\n    else\n    {\n        float _5909;\n        if (_5855 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5909 = ((-1.0f) - _5838) / _5855;\n        }\n        else\n        {\n            _5909 = 1000000015047466219876688855040.0f;\n        }\n        _5896 = _5909;\n    }\n    float ty = _5896;\n    float _5925;\n    if (_5859 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5925 = (1.0f - _5845) / _5859;\n    }\n    else\n    {\n        float _5938;\n        if (_5859 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5938 = ((-1.0f) - _5845) / _5859;\n        }\n        else\n        {\n            _5938 = 1000000015047466219876688855040.0f;\n        }\n        _5925 = _5938;\n    }\n    float _5950 = tx;\n    float _5953 = (_5950 > 0.0f) ? _5950 : 1000000015047466219876688855040.0f;\n    tx = _5953;\n    float _5954 = ty;\n    float _5957 = (_5954 > 0.0f) ? _5954 : 1000000015047466219876688855040.0f;\n    ty = _5957;\n    float _5967 = min(_5953, min(_5957, (_5925 > 0.0f) ? _5925 : 1000000015047466219876688855040.0f));\n    if (_5967 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5983 = (fa_world_pos + (d * _5967)) - posw.xyz;\n    float3 _5988;\n    if (dot(_5983, _5983) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5988 = normalize(_5983);\n    }\n    else\n    {\n        _5988 = d;\n    }\n    return _5988;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5664;\n    if (lv == 0)\n    {\n        _5664 = 0.0f;\n    }\n    else\n    {\n        _5664 = res + 2.0f;\n    }\n    float _5674;\n    if (lv == 0)\n    {\n        _5674 = 0.0f;\n    }\n    else\n    {\n        _5674 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5664, _5674)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5720;\n    if (res > 64.5f)\n    {\n        _5720 = 5.0f;\n    }\n    else\n    {\n        _5720 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5735 = clamp(rough, 0.0f, 1.0f) * (_5720 - 1.0f);\n    int _5742 = int(min(floor(_5735), _5720 - 2.0f));\n    float _5747 = _5735 - float(_5742);\n    float3 param = d;\n    float2 _5751 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5742;\n    float2 param_4 = _5751;\n    float3 _5761 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5747 < 0.00200000009499490261077880859375f)\n    {\n        return _5761;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5742 + 1;\n    float2 param_8 = _5751;\n    return lerp(_5761, fa_probe_level(param_5, param_6, param_7, param_8), _5747.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6014 = (1.0f - _843_fa_rpa_tile.w) - _843_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6018 = _6014 > 0.0005000000237487256526947021484375f;\n    bool _6024;\n    if (_6018)\n    {\n        _6024 = _843_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6024 = _6018;\n    }\n    if (_6024)\n    {\n        float _6030 = rough * rough;\n        float _6059 = 0.60000002384185791015625f * _6030;\n        outc = lerp(lerp(_843_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_843_fa_env_horizon.xyz, _843_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6030)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6059, 0.0500000007450580596923828125f + _6059, d.y).xxx), ((_843_fa_env_sky.xyz + _843_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6030 * 0.60000002384185791015625f).xxx) * _6014;\n    }\n    float4 _6123;\n    float4 _6144;\n    float4 _6158;\n    float4 _6172;\n    float4 _6186;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _843_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6014;\n        bool _6113;\n        if (_6018)\n        {\n            _6113 = _843_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6113 = _6018;\n        }\n        bool run = _6113;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6123 = _843_fa_rpa_tile;\n            }\n            else\n            {\n                _6123 = _843_fa_rpb_tile;\n            }\n            origin = _6123.xy;\n            res = _6123.z;\n            wgt = _6123.w;\n            run = _6123.w > 0.0f;\n            if (t == 1)\n            {\n                _6144 = _843_fa_rpa_pos;\n            }\n            else\n            {\n                _6144 = _843_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6158 = _843_fa_rpa_bx;\n            }\n            else\n            {\n                _6158 = _843_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6172 = _843_fa_rpa_by;\n            }\n            else\n            {\n                _6172 = _843_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6186 = _843_fa_rpa_bz;\n            }\n            else\n            {\n                _6186 = _843_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6144;\n                float4 param_2 = _6158;\n                float4 param_3 = _6172;\n                float4 param_4 = _6186;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6952 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6952, _6952) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6952), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6980;\n            if (L.aniso >= 0.0f)\n            {\n                _6980 = L.b;\n            }\n            else\n            {\n                _6980 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6980, v), _6980), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7011 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7011.x) + (L.f90.xxx * _7011.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7081 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7081.x) + _7081.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_843_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_843_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7948 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7952 = fa_xm_origin(param_1);\n    float2 _7958 = (uv * _7948) - 0.5f.xx;\n    float2 _7961 = frac(_7958);\n    float2 _7964 = floor(_7958);\n    float2 param_2 = _7948;\n    float2 param_3 = _7952;\n    float2 param_4 = _7964;\n    float2 param_5 = _7948;\n    float2 param_6 = _7952;\n    float2 param_7 = _7964 + float2(1.0f, 0.0f);\n    float2 param_8 = _7948;\n    float2 param_9 = _7952;\n    float2 param_10 = _7964 + float2(0.0f, 1.0f);\n    float2 param_11 = _7948;\n    float2 param_12 = _7952;\n    float2 param_13 = _7964 + 1.0f.xx;\n    float3 _8006 = _7961.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8006), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8006), _7961.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8025 = max(_843_fa_tr_b.w - 1.0f, 0.0f);\n    float _8029 = clamp(lod, 0.0f, _8025);\n    int _8033 = int(floor(_8029));\n    int param = _8033;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8043 = float(_8033);\n    float _8044 = _8029 - _8043;\n    bool _8046 = _8044 > 0.001000000047497451305389404296875f;\n    bool _8053;\n    if (_8046)\n    {\n        _8053 = _8043 < _8025;\n    }\n    else\n    {\n        _8053 = _8046;\n    }\n    if (_8053)\n    {\n        int param_2 = _8033 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8044.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8079 = fa_env_brdf(param, param_1);\n    float3 _8103 = ((1.0f.xxx - clamp((f0 * _8079.x) + (f90.xxx * _8079.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8103;\n    float _8109 = max(s.thickness, 0.0f);\n    bool _8114 = _8109 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8114)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8109);\n    }\n    bool _8139 = _843_fa_tr_a.w > 1.5f;\n    bool _8145;\n    if (_8139)\n    {\n        _8145 = _843_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8145 = _8139;\n    }\n    bool _8152;\n    if (!_8145)\n    {\n        _8152 = _843_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8152 = _8145;\n    }\n    if (_8152)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8167 = float4(fa_world_pos, 1.0f);\n    float _8172 = dot(_843_fa_ct_vpw, _8167);\n    float2 uv0 = 0.5f.xx;\n    if (_8172 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8190 = float2(dot(_843_fa_ct_vpx, _8167), dot(_843_fa_ct_vpy, _8167)) / _8172.xx;\n        float _8198;\n        if (_843_fa_ct_a.y > 0.5f)\n        {\n            _8198 = (_8190.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8198 = 0.5f - (_8190.y * 0.5f);\n        }\n        uv0 = float2((_8190.x * 0.5f) + 0.5f, _8198);\n    }\n    if (_843_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8219 = fa_xm_size(param_2);\n        float2 _8227 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8219);\n        if (fa_screen_tex.Load(int3(int2(_8227), 0)).w > 0.5f)\n        {\n            int _8247 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8270 = abs(dx) > _8247;\n                    bool _8278;\n                    if (!_8270)\n                    {\n                        _8278 = abs(dy) > _8247;\n                    }\n                    else\n                    {\n                        _8278 = _8270;\n                    }\n                    if (_8278)\n                    {\n                        continue;\n                    }\n                    float4 _8299 = fa_screen_tex.Load(int3(int2(clamp(_8227 + float2(float(dx), float(dy)), 0.0f.xx, _8219 - 1.0f.xx)), 0));\n                    if (_8299.w > 0.5f)\n                    {\n                        acc += _8299.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8103 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8114)\n    {\n        float4 _8347 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8109), 1.0f);\n        float _8352 = dot(_843_fa_ct_vpw, _8347);\n        uv = 0.5f.xx;\n        if (_8352 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8369 = float2(dot(_843_fa_ct_vpx, _8347), dot(_843_fa_ct_vpy, _8347)) / _8352.xx;\n            float _8377;\n            if (_843_fa_ct_a.y > 0.5f)\n            {\n                _8377 = (_8369.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8377 = 0.5f - (_8369.y * 0.5f);\n            }\n            uv = float2((_8369.x * 0.5f) + 0.5f, _8377);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_843_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2542_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2542_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4814 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4817;\n            if (_4814 == 0)\n            {\n                _4817 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4825;\n                if (_4814 == 1)\n                {\n                    _4825 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4833;\n                    if (_4814 == 2)\n                    {\n                        _4833 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4841;\n                        if (_4814 == 3)\n                        {\n                            _4841 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4851 = (_4814 == 4).xxx;\n                            _4841 = float3(_4851.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4851.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4851.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4833 = _4841;\n                    }\n                    _4825 = _4833;\n                }\n                _4817 = _4825;\n            }\n            paint = lerp(_4817, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4873 = int(_2542_fa_shadow_cfg.x + 0.5f);\n    float _4883 = dot(world - _2542_fa_shadow_eye.xyz, _2542_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4886 = _4873 > 0;\n    bool _4895;\n    if (_4886)\n    {\n        int param = _4873 - 1;\n        _4895 = _4883 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4895 = _4886;\n    }\n    if (_4895)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4899 = _4873 > 1;\n        bool _4906;\n        if (_4899)\n        {\n            _4906 = _4883 > _2542_fa_shadow_split.x;\n        }\n        else\n        {\n            _4906 = _4899;\n        }\n        if (_4906)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4910 = _4873 > 2;\n        bool _4917;\n        if (_4910)\n        {\n            _4917 = _4883 > _2542_fa_shadow_split.y;\n        }\n        else\n        {\n            _4917 = _4910;\n        }\n        if (_4917)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4921 = _4873 > 3;\n        bool _4928;\n        if (_4921)\n        {\n            _4928 = _4883 > _2542_fa_shadow_split.z;\n        }\n        else\n        {\n            _4928 = _4921;\n        }\n        if (_4928)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9718 = int2(frag) & int2(3, 3);\n    int _9721 = _9718.x;\n    int _9724 = _9718.y;\n    int _9725 = _9724 & 1;\n    int _9738 = _9724 >> 1;\n    return (float((4 * ((2 * ((_9721 & 1) ^ _9725)) + _9725)) + ((2 * ((_9721 >> 1) ^ _9738)) + _9738)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9761 = _843_fa_retro.z > 0.5f;\n    if (_9761)\n    {\n        float3 param = c;\n        float3 _9766 = fa_linear_to_srgb(param);\n        c = _9766;\n    }\n    float _9771 = exp2(_843_fa_retro.x) - 1.0f;\n    float _9776;\n    if (_843_fa_retro.y > 0.5f)\n    {\n        float _9786;\n        if (gl_FragCoord.x >= _843_fa_stereo_px.x)\n        {\n            _9786 = _843_fa_stereo_px.x;\n        }\n        else\n        {\n            _9786 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9786, 0.0f);\n        _9776 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9776 = 0.5f;\n    }\n    c = floor((c * _9771) + _9776.xxx) / _9771.xxx;\n    if (_9761)\n    {\n        float3 param_2 = c;\n        float3 _9816 = fa_srgb_to_linear(param_2);\n        c = _9816;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12489 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12489 = -_12489;\n    }\n    float2 param = fa_uv;\n    float2 _11631 = fa_retro_uv(param);\n    bool _11638 = _843_fa_stereo_px.x > 0.0f;\n    bool _11646;\n    if (_11638)\n    {\n        _11646 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n    }\n    else\n    {\n        _11646 = _11638;\n    }\n    float4 _11647;\n    if (_11646)\n    {\n        _11647 = _843_fa_camera_pos_r;\n    }\n    else\n    {\n        _11647 = _843_fa_camera_pos;\n    }\n    float3 _11659 = normalize(_11647.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12502 = { fa_world_pos, _12489, fa_world_tangent, _11631, fa_vertex_color, _11659, gl_FrontFacing };\n    SurfaceInput param_2 = _12502;\n    Surface _11667 = fa_standard_surface(param_2);\n    float3 _12520 = _11667.albedo;\n    float _12521 = _11667.alpha;\n    float3 _12522 = _11667.normal;\n    float _12523 = _11667.metallic;\n    float _12524 = _11667.roughness;\n    float _12525 = _11667.occlusion;\n    float3 _12526 = _11667.emission;\n    float _12527 = _11667.clearcoat;\n    float _12528 = _11667.clearcoat_roughness;\n    float3 _12529 = _11667.sheen_color;\n    float _12530 = _11667.sheen_roughness;\n    float _12531 = _11667.anisotropy;\n    float _12532 = _11667.anisotropy_rotation;\n    float _12533 = _11667.specular;\n    float _12534 = _11667.ior;\n    float3 _12535 = _11667.specular_color;\n    float _12536 = _11667.transmission;\n    float _12537 = _11667.thickness;\n    float3 _12538 = _11667.attenuation_color;\n    float _12539 = _11667.attenuation_distance;\n    float _12540 = _11667.hair;\n    float _12541 = _11667.hair_shift;\n    float _12542 = _11667.hair_secondary_shift;\n    float3 _12543 = _11667.hair_secondary_color;\n    float _12544 = _11667.hair_wrap;\n    float2 _12545 = _11667.hair_flow;\n    SurfaceInput _12510 = { fa_world_pos, _12489, fa_world_tangent, _11631, fa_vertex_color, _11659, gl_FrontFacing };\n    SurfaceInput param_3 = _12510;\n    Surface param_4 = _11667;\n    surface(param_3, param_4);\n    _12520 = param_4.albedo;\n    _12521 = param_4.alpha;\n    _12522 = param_4.normal;\n    _12523 = param_4.metallic;\n    _12524 = param_4.roughness;\n    _12525 = param_4.occlusion;\n    _12526 = param_4.emission;\n    _12527 = param_4.clearcoat;\n    _12528 = param_4.clearcoat_roughness;\n    _12529 = param_4.sheen_color;\n    _12530 = param_4.sheen_roughness;\n    _12531 = param_4.anisotropy;\n    _12532 = param_4.anisotropy_rotation;\n    _12533 = param_4.specular;\n    _12534 = param_4.ior;\n    _12535 = param_4.specular_color;\n    _12536 = param_4.transmission;\n    _12537 = param_4.thickness;\n    _12538 = param_4.attenuation_color;\n    _12539 = param_4.attenuation_distance;\n    _12540 = param_4.hair;\n    _12541 = param_4.hair_shift;\n    _12542 = param_4.hair_secondary_shift;\n    _12543 = param_4.hair_secondary_color;\n    _12544 = param_4.hair_wrap;\n    _12545 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _12489;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12520 = param_7;\n    _12522 = param_8;\n    if (_843_fa_emissive.w < 0.5f)\n    {\n        Surface _12651 = { _12520, _12521, _12522, _12523, _12524, _12525, _12526, _12527, _12528, _12529, _12530, _12531, _12532, _12533, _12534, _12535, _12536, _12537, _12538, _12539, _12540, _12541, _12542, _12543, _12544, _12545 };\n        Surface param_9 = _12651;\n        float3 param_10 = _12489;\n        fa_apply_weather(param_9, param_10);\n        _12520 = param_9.albedo;\n        _12521 = param_9.alpha;\n        _12522 = param_9.normal;\n        _12523 = param_9.metallic;\n        _12524 = param_9.roughness;\n        _12525 = param_9.occlusion;\n        _12526 = param_9.emission;\n        _12527 = param_9.clearcoat;\n        _12528 = param_9.clearcoat_roughness;\n        _12529 = param_9.sheen_color;\n        _12530 = param_9.sheen_roughness;\n        _12531 = param_9.anisotropy;\n        _12532 = param_9.anisotropy_rotation;\n        _12533 = param_9.specular;\n        _12534 = param_9.ior;\n        _12535 = param_9.specular_color;\n        _12536 = param_9.transmission;\n        _12537 = param_9.thickness;\n        _12538 = param_9.attenuation_color;\n        _12539 = param_9.attenuation_distance;\n        _12540 = param_9.hair;\n        _12541 = param_9.hair_shift;\n        _12542 = param_9.hair_secondary_shift;\n        _12543 = param_9.hair_secondary_color;\n        _12544 = param_9.hair_wrap;\n        _12545 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_843_fa_emissive.w > 0.5f)\n    {\n        result = _12520;\n    }\n    else\n    {\n        float3 _11719 = normalize(_12522);\n        float _11726 = clamp(_12523, 0.0f, 1.0f);\n        float _11730 = clamp(_12524, 0.0500000007450580596923828125f, 1.0f);\n        float _11734 = _11730 * _11730;\n        float _11738 = _11734 * _11734;\n        float _11743 = max(dot(_11719, _11659), 9.9999997473787516355514526367188e-05f);\n        float _11749 = 1.0f - _11726;\n        float _11750 = clamp(_12536, 0.0f, 1.0f) * _11749;\n        float3 _11759 = (_12520 * _11749) * (1.0f - _11750);\n        float3 _11766 = lerp(0.039999999105930328369140625f.xxx, _12520, _11726.xxx);\n        float3 f0 = _11766;\n        SurfaceInput _12518 = { fa_world_pos, _12489, fa_world_tangent, _11631, fa_vertex_color, _11659, gl_FrontFacing };\n        SurfaceInput param_11 = _12518;\n        Surface _12704 = { _12520, _12521, _12522, _12523, _12524, _12525, _12526, _12527, _12528, _12529, _12530, _12531, _12532, _12533, _12534, _12535, _12536, _12537, _12538, _12539, _12540, _12541, _12542, _12543, _12544, _12545 };\n        Surface param_12 = _12704;\n        float3 param_13 = _11719;\n        float3 param_14 = _11659;\n        float param_15 = _11726;\n        float param_16 = _11730;\n        float3 param_17 = _11766;\n        FaLayers _11782 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _11719;\n        float3 lit = (fa_indirect_diffuse(param_18) * _11759) * _12525;\n        if (_11782.on)\n        {\n            lit *= _11782.base_scale;\n        }\n        int _11804 = fa_cl_ndir + fa_cl_local;\n        float _11892;\n        for (int ln = 0; ln < _11804; ln++)\n        {\n            int param_19 = ln;\n            int _11817 = fa_cl_light(param_19);\n            int param_20 = _11817;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _12489;\n            bool _11830 = _843_fa_leaf_a.x > 0.0f;\n            bool _11837;\n            if (_11830)\n            {\n                int param_21 = _11817;\n                _11837 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _11837 = _11830;\n            }\n            if (_11837)\n            {\n                int param_22 = _11817;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _12489;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11817;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _11856 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11863 = dot(_11719, _11856.direction);\n            float _11864 = max(_11863, 0.0f);\n            float _11870 = _11856.attenuation * _11856.shadow;\n            float3 _11875 = normalize(_11856.direction + _11659);\n            float _11880 = max(dot(_11719, _11875), 0.0f);\n            float _11885 = max(dot(_11659, _11875), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_11782.on)\n                {\n                    _11892 = _11782.f90;\n                }\n                else\n                {\n                    _11892 = 1.0f;\n                }\n                int param_28 = _11817;\n                float3 param_29 = fa_world_pos;\n                float3 param_30 = _11719;\n                float3 param_31 = _11659;\n                float3 param_32 = _11759;\n                float3 param_33 = f0;\n                float param_34 = _11892;\n                float param_35 = _11730;\n                float param_36 = _11743;\n                float param_37 = _11870;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_11782.on)\n                {\n                    FaLayers param_38 = _11782;\n                    float3 param_39 = area;\n                    int param_40 = _11817;\n                    float3 param_41 = _11719;\n                    float3 param_42 = _11659;\n                    float3 param_43 = _11856.direction;\n                    float param_44 = _11743;\n                    float param_45 = _11870;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11782.on)\n                {\n                    FaLayers param_46 = _11782;\n                    float3 param_47 = _11759;\n                    float3 param_48 = f0;\n                    float3 param_49 = _11719;\n                    float3 param_50 = _11659;\n                    float3 param_51 = _11856.direction;\n                    float3 param_52 = _11875;\n                    float param_53 = _11864;\n                    float param_54 = _11743;\n                    float param_55 = _11880;\n                    float param_56 = _11885;\n                    float param_57 = _11734;\n                    float param_58 = _11738;\n                    int param_59 = _11817;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11870));\n                }\n                else\n                {\n                    float _11994 = ((_11880 * _11880) * (_11738 - 1.0f)) + 1.0f;\n                    int param_60 = _11817;\n                    lit += (((_11759 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _11885, 5.0f))) * (((_11738 / ((3.1415927410125732421875f * _11994) * _11994)) * (0.5f / max(lerp((2.0f * _11864) * _11743, _11864 + _11743, _11734), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _11864))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11864 * _11870));\n                }\n            }\n            if (_11830 && (!fa_light_is_area))\n            {\n                float _12062 = clamp(-_11863, 0.0f, 1.0f);\n                if (_12062 > 0.0f)\n                {\n                    int param_61 = _11817;\n                    lit += (((_11759 * _843_fa_leaf_b.xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11870 * _12062) * pow(clamp(dot(_11659, -_11856.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _843_fa_leaf_a.y)) * _843_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _11782;\n        float3 param_63 = _11719;\n        float3 param_64 = _11659;\n        float3 param_65 = f0;\n        float param_66 = _11730;\n        float param_67 = _12525;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_11750 > 0.0f)\n        {\n            float _12123;\n            if (_11782.on)\n            {\n                _12123 = _11782.f90;\n            }\n            else\n            {\n                _12123 = 1.0f;\n            }\n            float _12131;\n            if (_11782.on)\n            {\n                _12131 = _11782.base_scale;\n            }\n            else\n            {\n                _12131 = 1.0f;\n            }\n            Surface _12731 = { _12520, _12521, _12522, _12523, _12524, _12525, _12526, _12527, _12528, _12529, _12530, _12531, _12532, _12533, _12534, _12535, _12536, _12537, _12538, _12539, _12540, _12541, _12542, _12543, _12544, _12545 };\n            Surface param_68 = _12731;\n            float3 param_69 = _11719;\n            float3 param_70 = _11659;\n            float param_71 = _11730;\n            float3 param_72 = f0;\n            float param_73 = _12123;\n            float param_74 = _12131;\n            float param_75 = _11750;\n            float param_76 = fa_tr_blend;\n            float3 _12155 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _12155;\n        }\n        result = lit;\n    }\n    float3 _12162 = result;\n    float3 _12163 = _12162 + _12526;\n    result = _12163;\n    float3 param_77 = _12163;\n    float3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _12172 = _843_fa_fog.w > 0.0f;\n    bool _12179;\n    if (!_12172)\n    {\n        _12179 = _843_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12179 = _12172;\n    }\n    if (_12179)\n    {\n        bool _12195;\n        if (_11638)\n        {\n            _12195 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n        }\n        else\n        {\n            _12195 = _11638;\n        }\n        float4 _12196;\n        if (_12195)\n        {\n            _12196 = _843_fa_camera_pos_r;\n        }\n        else\n        {\n            _12196 = _843_fa_camera_pos;\n        }\n        float3 _12206 = fa_world_pos - _12196.xyz;\n        float _12212 = dot(_12206, _843_fa_fog_c.xyz);\n        bool _12216 = _843_fa_fog_c.w > 0.5f;\n        float _12217;\n        if (_12216)\n        {\n            _12217 = _12212;\n        }\n        else\n        {\n            _12217 = length(_12206);\n        }\n        float _12229 = _12217 - _843_fa_fog_b.x;\n        if (_12229 > 0.0f)\n        {\n            float _12238 = _843_fa_fog.w * _12229;\n            float tau = _12238 * _12238;\n            if (_843_fa_fog_b.y > 0.0f)\n            {\n                float _12254;\n                if (_12216)\n                {\n                    _12254 = fa_world_pos.y - (_843_fa_fog_c.y * _12212);\n                }\n                else\n                {\n                    bool _12274;\n                    if (_11638)\n                    {\n                        _12274 = gl_FragCoord.x >= _843_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12274 = _11638;\n                    }\n                    float4 _12275;\n                    if (_12274)\n                    {\n                        _12275 = _843_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12275 = _843_fa_camera_pos;\n                    }\n                    _12254 = _12275.y;\n                }\n                float _12294 = lerp(_12254, fa_world_pos.y, clamp(_843_fa_fog_b.x / _12217, 0.0f, 1.0f));\n                float _12298 = fa_world_pos.y - _12294;\n                float _12303 = _12294 - _843_fa_fog_b.z;\n                float _12308 = fa_world_pos.y - _843_fa_fog_b.z;\n                bool _12311 = _12303 <= 0.0f;\n                bool _12312 = !_12311;\n                bool _12318;\n                if (_12312)\n                {\n                    _12318 = _843_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12318 = _12311;\n                }\n                float _12319;\n                if (_12318)\n                {\n                    _12319 = _843_fa_fog_b.y;\n                }\n                else\n                {\n                    _12319 = _843_fa_fog_b.y * exp(-min(_843_fa_fog_b.w * _12303, 80.0f));\n                }\n                bool _12346;\n                if (_12312)\n                {\n                    _12346 = _843_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12346 = _12311;\n                }\n                float _12347;\n                if (_12346)\n                {\n                    _12347 = _843_fa_fog_b.y * _12303;\n                }\n                else\n                {\n                    _12347 = (_843_fa_fog_b.y * (1.0f - exp(-min(_843_fa_fog_b.w * _12303, 80.0f)))) / _843_fa_fog_b.w;\n                }\n                bool _12372 = _12308 <= 0.0f;\n                bool _12379;\n                if (!_12372)\n                {\n                    _12379 = _843_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12379 = _12372;\n                }\n                float _12380;\n                if (_12379)\n                {\n                    _12380 = _843_fa_fog_b.y * _12308;\n                }\n                else\n                {\n                    _12380 = (_843_fa_fog_b.y * (1.0f - exp(-min(_843_fa_fog_b.w * _12308, 80.0f)))) / _843_fa_fog_b.w;\n                }\n                float _12407;\n                if (abs(_12298) < 0.001000000047497451305389404296875f)\n                {\n                    _12407 = _12319;\n                }\n                else\n                {\n                    _12407 = (_12380 - _12347) / _12298;\n                }\n                tau += (_12229 * max(_12407, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_843_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12217 - _843_fa_retro_b.x) / max(_843_fa_retro_b.y - _843_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _843_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _12460 = 1.0f - fa_tr_blend;\n        result /= _12460.xxx;\n        _12521 *= _12460;\n    }\n    if (_843_fa_retro.x > 0.0f)\n    {\n        float3 param_79 = result;\n        float3 _12477 = fa_retro_depth(param_79);\n        result = _12477;\n    }\n    fa_frag_color = float4(result, _12521);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_843",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2542",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9639",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _786 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _786;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _793 = _602.world_pos;\n    fa_world_pos = _793;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_793, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _806 = clip;\n        inside = _806.w + (_649 * _806.x);\n        _806.x = (0.5f * _806.x) + ((0.5f * _649) * _806.w);\n        clip = _806;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_843",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2542",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9639",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_376_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _389 = int(_376_fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = asfloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0f) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0f)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0f))\n        {\n            float4 _522 = total.xxxx;\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _775 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _775;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _782 = _596.world_pos;\n    fa_world_pos = _782;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = mul(float4(_782, 1.0f), fa_view_proj_eye());\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _643 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _799 = clip;\n        inside = _799.w + (_643 * _799.x);\n        _799.x = (0.5f * _799.x) + ((0.5f * _643) * _799.w);\n        clip = _799;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_737, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_843",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2542",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9639",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1055 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1055;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1062 = _861.world_pos;\n    fa_world_pos = _1062;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1062, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1087 = clip;\n        inside = _1087.w + (_908 * _1087.x);\n        _1087.x = (0.5f * _1087.x) + ((0.5f * _908) * _1087.w);\n        clip = _1087;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_843",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2542",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9639",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _635 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _635;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0f);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_642 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _135_glow : packoffset(c0);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _215_fa_camera_pos : packoffset(c0);\n    float4 _215_fa_ambient : packoffset(c1);\n    float4 _215_fa_base_color : packoffset(c2);\n    float4 _215_fa_emissive : packoffset(c3);\n    float4 _215_fa_model_emissive : packoffset(c4);\n    float4 _215_fa_pbr : packoffset(c5);\n    float4 _215_fa_maps : packoffset(c6);\n    float4 _215_fa_fog : packoffset(c7);\n    float4 _215_fa_fog_b : packoffset(c8);\n    float4 _215_fa_fog_c : packoffset(c9);\n    float4 _215_fa_counts : packoffset(c10);\n    float4 _215_fa_env_sky : packoffset(c11);\n    float4 _215_fa_env_horizon : packoffset(c12);\n    float4 _215_fa_time : packoffset(c13);\n    float4 _215_fa_cl_vpx : packoffset(c14);\n    float4 _215_fa_cl_vpy : packoffset(c15);\n    float4 _215_fa_cl_vpw : packoffset(c16);\n    float4 _215_fa_cl_fwd : packoffset(c17);\n    float4 _215_fa_cl_grid : packoffset(c18);\n    float4 _215_fa_cl_info : packoffset(c19);\n    float4 _215_fa_layers_a : packoffset(c20);\n    float4 _215_fa_layers_b : packoffset(c21);\n    float4 _215_fa_layers_c : packoffset(c22);\n    float4 _215_fa_layers_d : packoffset(c23);\n    float4 _215_fa_ct_a : packoffset(c24);\n    float4 _215_fa_ct_b : packoffset(c25);\n    float4 _215_fa_ct_vpx : packoffset(c26);\n    float4 _215_fa_ct_vpy : packoffset(c27);\n    float4 _215_fa_ct_vpw : packoffset(c28);\n    float4 _215_fa_ct_fwd : packoffset(c29);\n    float4 _215_fa_tr_a : packoffset(c30);\n    float4 _215_fa_tr_b : packoffset(c31);\n    float4 _215_fa_probe_sh[9] : packoffset(c32);\n    float4 _215_fa_atlas : packoffset(c41);\n    float4 _215_fa_rpa_tile : packoffset(c42);\n    float4 _215_fa_rpa_pos : packoffset(c43);\n    float4 _215_fa_rpa_bx : packoffset(c44);\n    float4 _215_fa_rpa_by : packoffset(c45);\n    float4 _215_fa_rpa_bz : packoffset(c46);\n    float4 _215_fa_rpb_tile : packoffset(c47);\n    float4 _215_fa_rpb_pos : packoffset(c48);\n    float4 _215_fa_rpb_bx : packoffset(c49);\n    float4 _215_fa_rpb_by : packoffset(c50);\n    float4 _215_fa_rpb_bz : packoffset(c51);\n    float4 _215_fa_gi : packoffset(c52);\n    float4 _215_fa_gi_px : packoffset(c53);\n    float4 _215_fa_retro : packoffset(c54);\n    float4 _215_fa_retro_b : packoffset(c55);\n    float4 _215_fa_layers_e : packoffset(c56);\n    float4 _215_fa_layers_f : packoffset(c57);\n    float4 _215_fa_leaf_a : packoffset(c58);\n    float4 _215_fa_leaf_b : packoffset(c59);\n    float4 _215_fa_weather : packoffset(c60);\n    float4 _215_fa_weather2 : packoffset(c61);\n    float4 _215_fa_weather3 : packoffset(c62);\n    float4 _215_fa_weather4 : packoffset(c63);\n    float4 _215_fa_camera_pos_r : packoffset(c64);\n    float4 _215_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _220;\n    if (_215_fa_retro_b.z > 0.5f)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _198 = fa_linear_to_srgb(param);\n        c = _198;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _207 = fa_srgb_to_linear(param_1);\n            c = _207;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w);\n    float param = _215_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _273 = fa_tex_fix(param_2, param_3);\n    float4 _983 = base_t;\n    _983.x = _273.x;\n    _983.y = _273.y;\n    _983.z = _273.z;\n    base_t = _983;\n    float4 _288 = (_983 * _215_fa_base_color) * i.vertex_color;\n    float3 _926 = i.world_normal;\n    float2 _949 = 0.0f.xx;\n    if (_215_fa_maps.z > 0.5f)\n    {\n        float param_4 = _215_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _326 = fa_tex_fix(param_6, param_7);\n        float3 m = (_326 * 2.0f) - 1.0f.xxx;\n        bool _334 = _215_fa_layers_f.w > 0.5f;\n        bool _341;\n        if (_334)\n        {\n            _341 = _215_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _341 = _334;\n        }\n        if (_341)\n        {\n            _949 = m.xy;\n        }\n        else\n        {\n            float3 _350 = m;\n            float2 _352 = _350.xy * _215_fa_maps.x;\n            float3 _991 = _350;\n            _991.x = _352.x;\n            _991.y = _352.y;\n            m = _991;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _991;\n            _926 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w);\n    float param_10 = _215_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _383 = fa_tex_fix(param_12, param_13);\n    float4 _994 = mrt;\n    _994.x = _383.x;\n    _994.y = _383.y;\n    _994.z = _383.z;\n    mrt = _994;\n    float4 _415 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w);\n    float param_14 = _215_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _415.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _427 = fa_tex_fix(param_16, param_17);\n    float param_18 = _215_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _459 = fa_tex_fix(param_20, param_21);\n    float _931 = _215_fa_layers_a.x;\n    float _932 = _215_fa_layers_a.y;\n    float _935 = _215_fa_layers_a.z;\n    float _934 = _215_fa_layers_b.w;\n    float _937 = _215_fa_layers_c.x;\n    if (_215_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_215_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _931 *= _427.y;\n            _932 *= _427.z;\n            _934 *= _415.w;\n        }\n        if (_215_fa_layers_c.z > 1.5f)\n        {\n            _935 *= mrt.x;\n            _937 *= mrt.w;\n        }\n    }\n    Surface _976 = { _288.xyz, _288.w, _926, clamp(_215_fa_pbr.x * _383.z, 0.0f, 1.0f), clamp(_215_fa_pbr.y * _383.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_215_fa_maps.y * (_427.x - 1.0f)), _215_fa_emissive.xyz + (_215_fa_model_emissive.xyz * _459), _931, _932, _215_fa_layers_b.xyz, _934, _935, _215_fa_layers_a.w, _937, _215_fa_layers_c.y, _215_fa_layers_d.xyz, _215_fa_tr_a.x, _215_fa_tr_a.y, _215_fa_tr_b.xyz, _215_fa_tr_a.z, _215_fa_layers_e.x, _215_fa_layers_e.y, _215_fa_layers_e.z, _215_fa_layers_f.xyz, _215_fa_layers_e.w, _949 };\n    return _976;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_135_glow.xyz * _135_glow.w);\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _797 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _797 = -_797;\n    }\n    float2 param = fa_uv;\n    float2 _629 = fa_retro_uv(param);\n    bool _637 = _215_fa_stereo_px.x > 0.0f;\n    bool _645;\n    if (_637)\n    {\n        _645 = gl_FragCoord.x >= _215_fa_stereo_px.x;\n    }\n    else\n    {\n        _645 = _637;\n    }\n    float4 _646;\n    if (_645)\n    {\n        _646 = _215_fa_camera_pos_r;\n    }\n    else\n    {\n        _646 = _215_fa_camera_pos;\n    }\n    float3 _659 = normalize(_646.xyz - fa_world_pos);\n    SurfaceInput _810 = { fa_world_pos, _797, fa_world_tangent, _629, fa_vertex_color, _659, gl_FrontFacing };\n    SurfaceInput param_1 = _810;\n    SurfaceInput _818 = { fa_world_pos, _797, fa_world_tangent, _629, fa_vertex_color, _659, gl_FrontFacing };\n    SurfaceInput param_2 = _818;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _674 = normalize(param_3.normal);\n    float3 _689 = normalize(float3(dot(fa_pre_r0, _674), dot(fa_pre_r1, _674), dot(fa_pre_r2, _674)));\n    float _701 = _689.z;\n    float2 e = _689.xy / ((abs(_689.x) + abs(_689.y)) + abs(_701)).xx;\n    if (_701 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _744 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _751;\n    if (_744)\n    {\n        _751 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _751 = _744;\n    }\n    if (_751)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1109 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1109;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1116 = _843.world_pos;\n    float4 _853 = float4(_1116, 1.0f);\n    fa_world_pos = _1116;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1116 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n    float4 _108_fa_wind_a : packoffset(c14);\n    float4 _108_fa_wind_b : packoffset(c15);\n    row_major float4x4 _108_fa_view_proj_r : packoffset(c16);\n    float4 _108_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _403_fa_skin_info : packoffset(c0);\n    float4 _403_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _883_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _883_fa_vel_prev_vp : packoffset(c4);\n    float4 _883_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _415 = int(_403_fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = asfloat(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0f) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0f)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0f))\n        {\n            float4 _548 = total.xxxx;\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _108_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1172 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1172;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _115 = _108_fa_stereo.x > 0.5f;\n    bool _125;\n    if (_115)\n    {\n        _125 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108_fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108_fa_view_proj;\n    }\n    return _127;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _143 = _108_fa_retro.x > 0.0f;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0f;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108_fa_retro.x * _108_fa_retro.y, _108_fa_retro.x) * 0.5f;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / _167.xx) * _163) + 0.5f.xx) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _191;\n    if (_108_fa_retro.z > 0.5f)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _633 = int(_403_fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = asfloat(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0f) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0f)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0f))\n        {\n            float4 _765 = total.xxxx;\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1071, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1179 = _902.world_pos;\n    float4 _912 = float4(_1179, 1.0f);\n    fa_world_pos = _1179;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = mul(_912, fa_view_proj_eye());\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_912, _108_fa_light_vp).z;\n    fa_pre_r0 = float3(_108_fa_light_vp[0].x, _108_fa_light_vp[1].x, _108_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108_fa_light_vp[0].y, _108_fa_light_vp[1].y, _108_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108_fa_light_vp[0].z, _108_fa_light_vp[1].z, _108_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_912, _883_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1179 + mul(_1000, fa_prev_model()).xyz) - mul(_1000, model).xyz, 1.0f), _883_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1131, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1608 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1608;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1615 = _1321.world_pos;\n    float4 _1331 = float4(_1615, 1.0f);\n    fa_world_pos = _1615;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1615 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
