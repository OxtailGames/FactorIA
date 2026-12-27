{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "0f567010bf1eee8f2b26a8cc121ea7781e4cc99581d4f792f4e3a0a3ddcd7bc1",
  "slang": "hlsl5",
  "params": [
    "alphaCutoff"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6938[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _763_fa_camera_pos : packoffset(c0);\n    float4 _763_fa_ambient : packoffset(c1);\n    float4 _763_fa_base_color : packoffset(c2);\n    float4 _763_fa_emissive : packoffset(c3);\n    float4 _763_fa_model_emissive : packoffset(c4);\n    float4 _763_fa_pbr : packoffset(c5);\n    float4 _763_fa_maps : packoffset(c6);\n    float4 _763_fa_fog : packoffset(c7);\n    float4 _763_fa_fog_b : packoffset(c8);\n    float4 _763_fa_fog_c : packoffset(c9);\n    float4 _763_fa_counts : packoffset(c10);\n    float4 _763_fa_env_sky : packoffset(c11);\n    float4 _763_fa_env_horizon : packoffset(c12);\n    float4 _763_fa_time : packoffset(c13);\n    float4 _763_fa_cl_vpx : packoffset(c14);\n    float4 _763_fa_cl_vpy : packoffset(c15);\n    float4 _763_fa_cl_vpw : packoffset(c16);\n    float4 _763_fa_cl_fwd : packoffset(c17);\n    float4 _763_fa_cl_grid : packoffset(c18);\n    float4 _763_fa_cl_info : packoffset(c19);\n    float4 _763_fa_layers_a : packoffset(c20);\n    float4 _763_fa_layers_b : packoffset(c21);\n    float4 _763_fa_layers_c : packoffset(c22);\n    float4 _763_fa_layers_d : packoffset(c23);\n    float4 _763_fa_ct_a : packoffset(c24);\n    float4 _763_fa_ct_b : packoffset(c25);\n    float4 _763_fa_ct_vpx : packoffset(c26);\n    float4 _763_fa_ct_vpy : packoffset(c27);\n    float4 _763_fa_ct_vpw : packoffset(c28);\n    float4 _763_fa_ct_fwd : packoffset(c29);\n    float4 _763_fa_tr_a : packoffset(c30);\n    float4 _763_fa_tr_b : packoffset(c31);\n    float4 _763_fa_probe_sh[9] : packoffset(c32);\n    float4 _763_fa_atlas : packoffset(c41);\n    float4 _763_fa_rpa_tile : packoffset(c42);\n    float4 _763_fa_rpa_pos : packoffset(c43);\n    float4 _763_fa_rpa_bx : packoffset(c44);\n    float4 _763_fa_rpa_by : packoffset(c45);\n    float4 _763_fa_rpa_bz : packoffset(c46);\n    float4 _763_fa_rpb_tile : packoffset(c47);\n    float4 _763_fa_rpb_pos : packoffset(c48);\n    float4 _763_fa_rpb_bx : packoffset(c49);\n    float4 _763_fa_rpb_by : packoffset(c50);\n    float4 _763_fa_rpb_bz : packoffset(c51);\n    float4 _763_fa_gi : packoffset(c52);\n    float4 _763_fa_gi_px : packoffset(c53);\n    float4 _763_fa_retro : packoffset(c54);\n    float4 _763_fa_retro_b : packoffset(c55);\n    float4 _763_fa_layers_e : packoffset(c56);\n    float4 _763_fa_layers_f : packoffset(c57);\n    float4 _763_fa_leaf_a : packoffset(c58);\n    float4 _763_fa_leaf_b : packoffset(c59);\n    float4 _763_fa_weather : packoffset(c60);\n    float4 _763_fa_weather2 : packoffset(c61);\n    float4 _763_fa_weather3 : packoffset(c62);\n    float4 _763_fa_weather4 : packoffset(c63);\n    float4 _763_fa_camera_pos_r : packoffset(c64);\n    float4 _763_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2626_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2626_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2626_fa_shadow_info[4] : packoffset(c20);\n    float4 _2626_fa_shadow_split : packoffset(c24);\n    float4 _2626_fa_shadow_cfg : packoffset(c25);\n    float4 _2626_fa_shadow_bias : packoffset(c26);\n    float4 _2626_fa_shadow_eye : packoffset(c27);\n    float4 _2626_fa_shadow_fwd : packoffset(c28);\n    float4 _2626_fa_shadow_lcfg : packoffset(c29);\n    float4 _2626_fa_vsm_win[12] : packoffset(c30);\n    float4 _2626_fa_vsm_ax : packoffset(c42);\n    float4 _2626_fa_vsm_ay : packoffset(c43);\n    float4 _2626_fa_vsm_az : packoffset(c44);\n    float4 _2626_fa_vsm_sel : packoffset(c45);\n    float4 _2626_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _10156_alphaCutoff : packoffset(c0);\n    float _10156_fa_pad0 : packoffset(c0.y);\n    float _10156_fa_pad1 : packoffset(c0.z);\n    float _10156_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10218;\n    if (_763_fa_retro_b.z > 0.5f)\n    {\n        _10218 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10218 = uv;\n    }\n    return _10218;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1892 = _763_fa_cl_info.x < 0.0f;\n    bool _1899;\n    if (!_1892)\n    {\n        _1899 = _763_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1899 = _1892;\n    }\n    bool _1907;\n    if (!_1899)\n    {\n        _1907 = _763_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1907 = _1899;\n    }\n    bool _1914;\n    if (!_1907)\n    {\n        _1914 = _763_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1914 = _1907;\n    }\n    bool _1921;\n    if (!_1914)\n    {\n        _1921 = _763_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1921 = _1914;\n    }\n    if (_1921)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1931 = float4(world_pos, 1.0f);\n    float _1937 = dot(_763_fa_cl_vpw, _1931);\n    if (!(_1937 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1959 = float2(dot(_763_fa_cl_vpx, _1931), dot(_763_fa_cl_vpy, _1931)) / _1937.xx;\n    int _1963 = int(_763_fa_cl_grid.x);\n    int _1967 = int(_763_fa_cl_grid.y);\n    int param = (int(_763_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_763_fa_cl_fwd.xyz, world_pos) + _763_fa_cl_fwd.w, _763_fa_cl_grid.w) / _763_fa_cl_grid.w) * _763_fa_cl_grid.z)), 0, int(_763_fa_cl_info.y) - 1) * _1967) + clamp(int(floor(((_1959.y * 0.5f) + 0.5f) * _763_fa_cl_grid.y)), 0, _1967 - 1)) * _1963)) + clamp(int(floor(((_1959.x * 0.5f) + 0.5f) * _763_fa_cl_grid.x)), 0, _1963 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2043 = fa_cluster_texel(param);\n    return int2(int(_2043.x), int(_2043.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8917 = dot(_763_fa_ct_fwd.xyz, world_pos) + _763_fa_ct_fwd.w;\n    float _8920 = fwidth(_8917);\n    bool _8923 = _763_fa_ct_b.y > 0.5f;\n    bool _8930;\n    if (!_8923)\n    {\n        _8930 = _763_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8930 = _8923;\n    }\n    if (_8930)\n    {\n        fa_rt_slope = min(1.5f * _8920, 0.100000001490116119384765625f * _8917);\n    }\n    fa_cl_ndir = int(_763_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8945 = fa_cluster_lookup(param);\n    fa_cl_slot = _8945.x;\n    fa_cl_local = _8945.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10202 = fa_linear_to_srgb(param);\n        c = _10202;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10210 = fa_srgb_to_linear(param_1);\n            c = _10210;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _687;\n    if (i.front_facing)\n    {\n        _687 = i.world_normal;\n    }\n    else\n    {\n        _687 = -i.world_normal;\n    }\n    float3 _711 = normalize(i.world_tangent.xyz - (_687 * dot(_687, i.world_tangent.xyz)));\n    float3 _738 = normalize(((_711 * m.x) + ((cross(_687, _711) * i.world_tangent.w) * m.y)) + (_687 * m.z));\n    float3 _741;\n    if (i.front_facing)\n    {\n        _741 = _738;\n    }\n    else\n    {\n        _741 = -_738;\n    }\n    return _741;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _763_fa_env_horizon.w);\n    float param = _763_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10364 = fa_tex_fix(param_2, param_3);\n    float4 _13921 = base_t;\n    _13921.x = _10364.x;\n    _13921.y = _10364.y;\n    _13921.z = _10364.z;\n    base_t = _13921;\n    float4 _10378 = (_13921 * _763_fa_base_color) * i.vertex_color;\n    float3 _13585 = i.world_normal;\n    float2 _13608 = 0.0f.xx;\n    if (_763_fa_maps.z > 0.5f)\n    {\n        float param_4 = _763_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _763_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10413 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10413 * 2.0f) - 1.0f.xxx;\n        bool _10420 = _763_fa_layers_f.w > 0.5f;\n        bool _10427;\n        if (_10420)\n        {\n            _10427 = _763_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10427 = _10420;\n        }\n        if (_10427)\n        {\n            _13608 = m.xy;\n        }\n        else\n        {\n            float3 _10436 = m;\n            float2 _10438 = _10436.xy * _763_fa_maps.x;\n            float3 _13929 = _10436;\n            _13929.x = _10438.x;\n            _13929.y = _10438.y;\n            m = _13929;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13929;\n            _13585 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _763_fa_env_horizon.w);\n    float param_10 = _763_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10468 = fa_tex_fix(param_12, param_13);\n    float4 _13932 = mrt;\n    _13932.x = _10468.x;\n    _13932.y = _10468.y;\n    _13932.z = _10468.z;\n    mrt = _13932;\n    float4 _10498 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _763_fa_env_horizon.w);\n    float param_14 = _763_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10498.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10509 = fa_tex_fix(param_16, param_17);\n    float param_18 = _763_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _763_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10541 = fa_tex_fix(param_20, param_21);\n    float _13590 = _763_fa_layers_a.x;\n    float _13591 = _763_fa_layers_a.y;\n    float _13594 = _763_fa_layers_a.z;\n    float _13593 = _763_fa_layers_b.w;\n    float _13596 = _763_fa_layers_c.x;\n    if (_763_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_763_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _13590 *= _10509.y;\n            _13591 *= _10509.z;\n            _13593 *= _10498.w;\n        }\n        if (_763_fa_layers_c.z > 1.5f)\n        {\n            _13594 *= mrt.x;\n            _13596 *= mrt.w;\n        }\n    }\n    Surface _13635 = { _10378.xyz, _10378.w, _13585, clamp(_763_fa_pbr.x * _10468.z, 0.0f, 1.0f), clamp(_763_fa_pbr.y * _10468.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_763_fa_maps.y * (_10509.x - 1.0f)), _763_fa_emissive.xyz + (_763_fa_model_emissive.xyz * _10541), _13590, _13591, _763_fa_layers_b.xyz, _13593, _13594, _763_fa_layers_a.w, _13596, _763_fa_layers_c.y, _763_fa_layers_d.xyz, _763_fa_tr_a.x, _763_fa_tr_a.y, _763_fa_tr_b.xyz, _763_fa_tr_a.z, _763_fa_layers_e.x, _763_fa_layers_e.y, _763_fa_layers_e.z, _763_fa_layers_f.xyz, _763_fa_layers_e.w, _13608 };\n    return _13635;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2123 = rect.zw - rect.xy;\n    float2 _2127 = _2123 * atlas;\n    float2 _2131 = ddx * _2127;\n    float2 _2135 = ddy * _2127;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2123), clamp(0.5f * log2(max(max(dot(_2131, _2131), dot(_2135, _2135)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2168 = _763_fa_counts.y < 0.5f;\n    bool _2175;\n    if (!_2168)\n    {\n        _2175 = _763_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2175 = _2168;\n    }\n    if (_2175)\n    {\n        return;\n    }\n    float3 _2181 = ddx(world_pos);\n    float3 _2184 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2188 = fa_cluster_texel(param);\n    int _2192 = int(_2188.w);\n    if (_2192 < 1)\n    {\n        return;\n    }\n    int _2202 = int(_763_fa_counts.y + 0.5f);\n    int param_1 = _2202;\n    float4 _2206 = fa_light_texel(param_1);\n    float2 _2209 = _2206.yz;\n    int _2213 = int(_2206.w);\n    int param_2 = _2202 + 1;\n    float4 _2218 = fa_light_texel(param_2);\n    float _2219 = _2218.x;\n    int _2225 = int(_763_fa_counts.w + 0.5f) - 1;\n    int _2229 = int(_2188.z);\n    float3 _2494;\n    for (int k = 0; k < _2192; k++)\n    {\n        int _2242 = _2229 + k;\n        int param_3 = _2213 + (_2242 >> 2);\n        int _2259 = (_2202 + 2) + (int(fa_light_texel(param_3)[_2242 & 3]) * 7);\n        int param_4 = _2259 + 6;\n        float4 _2264 = fa_light_texel(param_4);\n        if (((int(_2264.w + 0.5f) >> _2225) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2259;\n        float4 _2279 = fa_light_texel(param_5);\n        int param_6 = _2259 + 1;\n        float4 _2284 = fa_light_texel(param_6);\n        int param_7 = _2259 + 2;\n        float4 _2289 = fa_light_texel(param_7);\n        float3 _2292 = _2279.xyz;\n        float _2297 = dot(_2292, world_pos) + _2279.w;\n        float3 _2299 = _2284.xyz;\n        float _2304 = dot(_2299, world_pos) + _2284.w;\n        float3 _2306 = _2289.xyz;\n        float _2311 = dot(_2306, world_pos) + _2289.w;\n        bool _2316 = abs(_2297) > 0.5f;\n        bool _2324;\n        if (!_2316)\n        {\n            _2324 = abs(_2304) > 0.5f;\n        }\n        else\n        {\n            _2324 = _2316;\n        }\n        bool _2332;\n        if (!_2324)\n        {\n            _2332 = abs(_2311) > 0.5f;\n        }\n        else\n        {\n            _2332 = _2324;\n        }\n        if (_2332)\n        {\n            continue;\n        }\n        float _2347 = clamp(dot(geo_normal, normalize(_2306)) * _2264.z, 0.0f, 1.0f);\n        if (_2347 <= 0.0f)\n        {\n            continue;\n        }\n        float _2367 = (clamp((0.5f - abs(_2311)) * 10.0f, 0.0f, 1.0f) * _2347) * _2264.x;\n        float2 _2375 = float2(_2297 + 0.5f, 0.5f - _2304);\n        float2 _2385 = float2(dot(_2292, _2181), dot(_2299, _2181));\n        float2 _2395 = float2(dot(_2292, _2184), dot(_2299, _2184));\n        int param_8 = _2259 + 5;\n        float4 _2400 = fa_light_texel(param_8);\n        int param_9 = _2259 + 3;\n        float4 _2405 = fa_light_texel(param_9);\n        int param_10 = _2259 + 4;\n        float4 _2410 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2400.xyz;\n        bool _2420 = _2405.z > _2405.x;\n        if (_2420)\n        {\n            float4 param_11 = _2405;\n            float2 param_12 = _2375;\n            float2 param_13 = _2209;\n            float2 param_14 = _2385;\n            float2 param_15 = _2395;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2219 > 0.5f) && (_2219 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2446 = fa_dc_to_linear(param_16);\n                float4 _13686 = tx;\n                _13686.x = _2446.x;\n                _13686.y = _2446.y;\n                _13686.z = _2446.z;\n                tx = _13686;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2367 * tex_a) * _2400.w, 0.0f, 1.0f).xxx);\n        if (_2410.z > _2410.x)\n        {\n            float4 param_17 = _2410;\n            float2 param_18 = _2375;\n            float2 param_19 = _2209;\n            float2 param_20 = _2385;\n            float2 param_21 = _2395;\n            float4 _2490 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2219 > 1.5f)\n            {\n                float3 param_22 = _2490.xyz;\n                float3 _2500 = fa_dc_to_srgb(param_22);\n                _2494 = _2500;\n            }\n            else\n            {\n                _2494 = _2490.xyz;\n            }\n            float3 _2509 = (_2494 * 2.0f) - 1.0f.xxx;\n            float2 _2514 = _2509.xy * _2264.y;\n            float3 _2536 = (normalize(_2292) * _2514.x) + (normalize(_2299) * _2514.y);\n            float3 _2539 = normalize(normal);\n            normal = normalize(lerp(_2539, normalize((_2539 * max(_2509.z, 0.0500000007450580596923828125f)) + (_2536 - (_2539 * dot(_2539, _2536)))), clamp(_2367 * (_2420 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10870 = ix < org.x;\n    bool _10879;\n    if (!_10870)\n    {\n        _10879 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10879 = _10870;\n    }\n    bool _10887;\n    if (!_10879)\n    {\n        _10887 = iz < org.y;\n    }\n    else\n    {\n        _10887 = _10879;\n    }\n    bool _10896;\n    if (!_10887)\n    {\n        _10896 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10896 = _10887;\n    }\n    if (_10896)\n    {\n        return 0.0f;\n    }\n    int _10906 = ((ix & 31) * 32) + (iz & 31);\n    int _10911 = base + (_10906 >> 2);\n    float4 _10922 = fa_light_tex.Load(int3(int2(_10911 & 1023, _10911 >> 10), 0));\n    int _10925 = _10906 & 3;\n    float _10929;\n    if (_10925 == 0)\n    {\n        _10929 = _10922.x;\n    }\n    else\n    {\n        float _10937;\n        if (_10925 == 1)\n        {\n            _10937 = _10922.y;\n        }\n        else\n        {\n            float _10945;\n            if (_10925 == 2)\n            {\n                _10945 = _10922.z;\n            }\n            else\n            {\n                _10945 = _10922.w;\n            }\n            _10937 = _10945;\n        }\n        _10929 = _10937;\n    }\n    return float(y < (_10929 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_763_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10975 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10980 = _10975.xz - 0.5f.xx;\n    float2 _10983 = floor(_10980);\n    float2 _10987 = _10980 - _10983;\n    int _10991 = int(_10983.x);\n    int _10995 = int(_10983.y);\n    int _10999 = int(_763_fa_weather3.x);\n    int2 _11007 = int2(int(_763_fa_weather3.y), int(_763_fa_weather3.z));\n    int param = _10991;\n    int param_1 = _10995;\n    float _11015 = _10975.y;\n    float param_2 = _11015;\n    int param_3 = _10999;\n    int2 param_4 = _11007;\n    int _11023 = _10991 + 1;\n    int param_5 = _11023;\n    int param_6 = _10995;\n    float param_7 = _11015;\n    int param_8 = _10999;\n    int2 param_9 = _11007;\n    int _11037 = _10995 + 1;\n    int param_10 = _10991;\n    int param_11 = _11037;\n    float param_12 = _11015;\n    int param_13 = _10999;\n    int2 param_14 = _11007;\n    int param_15 = _11023;\n    int param_16 = _11037;\n    float param_17 = _11015;\n    int param_18 = _10999;\n    int2 param_19 = _11007;\n    float _11067 = _10987.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11067), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11067), _10987.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _763_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10657 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10667 = _10657 + dot(_10657, _10657.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10667.x + _10667.y) * _10667.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10681 = floor(p);\n    float2 _10684 = frac(p);\n    float2 _10692 = (_10684 * _10684) * (3.0f.xx - (_10684 * 2.0f));\n    float2 _10697 = mod(_10681, period.xx);\n    float2 _10704 = mod(_10681 + 1.0f.xx, period.xx);\n    float2 param = _10697;\n    float2 param_1 = float2(_10704.x, _10697.y);\n    float _10716 = _10692.x;\n    float2 param_2 = float2(_10697.x, _10704.y);\n    float2 param_3 = _10704;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10716), lerp(fa_hash21(param_2), fa_hash21(param_3), _10716), _10692.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10759 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10759 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10767 = xz * 3.0f;\n    float2 _10773 = mod(floor(_10767), 3840.0f.xx);\n    float2 param = _10773 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10791 = frac(_10767) - 0.5f.xx;\n    float2 param_1 = _10773 + 3.0f.xx;\n    float2 param_2 = _10773 + 29.0f.xx;\n    float2 _10809 = _10791 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10773 + 17.0f.xx;\n    float _10821 = frac((_763_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10824 = length(_10809);\n    float _10829 = _10824 - (_10821 * 0.3499999940395355224609375f);\n    return (_10809 / max(_10824, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10829 * 70.0f) * (((1.0f - _10821) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10829)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10791.x), abs(_10791.y))))) * _10759);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _11083 = clamp(_763_fa_weather.x, 0.0f, 1.0f);\n    float wet = _11083;\n    float _11087 = clamp(_763_fa_weather.y, 0.0f, 1.0f);\n    float snow = _11087;\n    float _11091 = clamp(_763_fa_weather.w, 0.0f, 1.0f);\n    float pud = _11091;\n    if (((_11083 <= 0.0f) && (_11087 <= 0.0f)) && (_11091 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11109 = 1.0f - fa_shelter(param);\n    float _11111 = wet;\n    float _11112 = _11111 * _11109;\n    wet = _11112;\n    float _11114 = snow;\n    float _11115 = _11114 * _11109;\n    snow = _11115;\n    float _11117 = pud;\n    float _11118 = _11117 * _11109;\n    pud = _11118;\n    if (((_11112 <= 0.0f) && (_11115 <= 0.0f)) && (_11118 <= 0.0f))\n    {\n        return;\n    }\n    float3 _11133 = s.normal;\n    float _11137 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_11133).y);\n    float _11140 = s.metallic;\n    float _11142 = 1.0f - clamp(_11140, 0.0f, 1.0f);\n    float _11146 = 1.0f - _11137;\n    float _11147 = wet * _11146;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _11147) * _11142));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _11147);\n    float _11170 = (0.300000011920928955078125f * _11147) * _11142;\n    if (_11170 > s.clearcoat)\n    {\n        s.clearcoat = _11170;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _11183;\n    if (pud > 0.0f)\n    {\n        _11183 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _11183 = 0.0f;\n    }\n    if (_11183 > 0.0f)\n    {\n        float2 _11201 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _11201 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_11201 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _11234 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _11183) * _11146;\n        if (_11234 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _11234.xxx);\n            float _11249 = clamp(_763_fa_weather2.x, 0.0f, 1.0f);\n            if (_11249 > 0.0f)\n            {\n                float2 param_5 = _11201;\n                float param_6 = _11249;\n                float param_7 = fa_footprint;\n                float2 _11261 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_11261.x, 0.0f, _11261.y) * _11234);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _11234));\n            s.metallic *= (1.0f - _11234);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _11234);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _11234);\n            s.clearcoat = max(s.clearcoat, _11234);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_763_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_11137 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _11146;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _11137);\n    s.clearcoat *= _11146;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _10156_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _769;\n    if (gl_FragCoord.x >= _763_fa_stereo_px.x)\n    {\n        _769 = _763_fa_stereo_px.x;\n    }\n    else\n    {\n        _769 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_769, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_763_fa_gi.w != 0.0f)\n    {\n        float _797 = fa_dither_noise();\n        bool _800;\n        if (_763_fa_gi.w > 0.0f)\n        {\n            _800 = _797 >= _763_fa_gi.w;\n        }\n        else\n        {\n            _800 = _797 < (-_763_fa_gi.w);\n        }\n        if (_800)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6864 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6872 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6875 = int(_6864);\n    int _6878 = int(_6872);\n    float _6888 = _6872 - float(_6878);\n    int _6942 = (_6875 * 9) + _6878;\n    int _6962 = ((_6875 + 1) * 9) + _6878;\n    return lerp(lerp(_6938[_6942], _6938[_6942 + 1], _6888), lerp(_6938[_6962], _6938[_6962 + 1], _6888), _6864 - float(_6875));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13494 = false;\n    float _13495 = 1.0f;\n    float _13496 = 1.0f;\n    float _13497 = 1.0f;\n    float _13498 = 0.0f;\n    float _13499 = 0.0f;\n    float _13500 = 0.0f;\n    float _13501 = 0.0f;\n    float _13503 = 1.0f;\n    bool _13504 = false;\n    float3 _13505 = 0.0f.xxx;\n    float _13506 = 1.0f;\n    float _13507 = 1.0f;\n    float _13508 = 1.0f;\n    float _13509 = 0.0f;\n    float _13510 = 0.0f;\n    float3 _13511 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13512 = float3(0.0f, 0.0f, 1.0f);\n    float _13513 = 1.0f;\n    float _13514 = 1.0f;\n    bool _13515 = false;\n    float _13516 = 0.0f;\n    float3 _13517 = float3(1.0f, 0.0f, 0.0f);\n    float _13518 = 0.0f;\n    float _13519 = 0.0f;\n    float3 _13520 = 1.0f.xxx;\n    float _13521 = 0.0f;\n    float _7021 = clamp(s.specular, 0.0f, 1.0f);\n    float _7025 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7030 = (_7021 != 1.0f) || (_7025 != 1.5f);\n    bool _7038;\n    if (!_7030)\n    {\n        _7038 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7038 = _7030;\n    }\n    if (_7038)\n    {\n        float _7046 = (_7025 - 1.0f) / (_7025 + 1.0f);\n        f0 = lerp(min((_7046 * _7046).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7021, s.albedo, metallic.xxx);\n        _13495 = lerp(_7021, 1.0f, metallic);\n        _13494 = true;\n    }\n    float _7073 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7073 > 0.0f)\n    {\n        float _7081 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13498 = _7073;\n        _13499 = _7081;\n        float _7088 = _7081 * _7081;\n        _13500 = _7088;\n        _13501 = _7088 * _7088;\n        float _7100 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13503 = _7100;\n        _13496 = 1.0f - (_7073 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7100, 0.0f, 1.0f), 5.0f))));\n        _13494 = true;\n    }\n    float3 _7119 = max(s.sheen_color, 0.0f.xxx);\n    float _7128 = max(_7119.x, max(_7119.y, _7119.z));\n    if (_7128 > 0.0f)\n    {\n        float _7136 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13504 = true;\n        _13505 = _7119;\n        _13506 = _7136;\n        _13507 = _7136 * _7136;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7136;\n        float _7153 = fa_sheen_albedo(param, param_1);\n        _13509 = _7153;\n        _13508 = 1.0f - min(_7128 * _7153, 1.0f);\n        _13494 = true;\n    }\n    _13497 = _13496 * _13508;\n    float _7172 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7172 != 0.0f)\n    {\n        float3 _7187 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7187;\n        if (dot(_7187, _7187) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7199 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7199.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7199.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7199.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7203 = t;\n        float3 _7204 = normalize(_7203);\n        t = _7204;\n        float3 _7229 = normalize((_7204 * cos(s.anisotropy_rotation)) + ((cross(n, _7204) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13511 = _7229;\n        _13512 = cross(n, _7229);\n        float _7239 = roughness * roughness;\n        float _7245 = lerp(_7239, 1.0f, _7172 * _7172);\n        bool _7247 = _7172 > 0.0f;\n        _13513 = _7247 ? _7245 : _7239;\n        _13514 = _7247 ? _7239 : _7245;\n        _13510 = _7172;\n        _13494 = true;\n    }\n    float _7264 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7264 > 0.0f)\n    {\n        float3 _7279 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7279;\n        if (dot(_7279, _7279) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7290 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7290.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7290.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7290.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7294 = t_1;\n        float3 _7295 = normalize(_7294);\n        t_1 = _7295;\n        float3 _7304 = cross(n, _7295) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13517 = normalize((t_1 * s.hair_flow.x) + (_7304 * s.hair_flow.y));\n        }\n        else\n        {\n            _13517 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7304 * sin(s.anisotropy_rotation)));\n        }\n        _13515 = true;\n        _13516 = _7264;\n        _13518 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13519 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13520 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13521 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7264;\n        _13494 = true;\n    }\n    FaLayers _13550 = { _13494, _13495, _13496, _13497, _13498, _13499, _13500, _13501, i.world_normal, _13503, _13504, _13505, _13506, _13507, _13508, _13509, _13510, _13511, _13512, _13513, _13514, _13515, _13516, _13517, _13518, _13519, _13520, _13521 };\n    return _13550;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6083_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6083_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_763_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6024 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6024;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_763_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6676 = (1.0f - _763_fa_rpa_tile.w) - _763_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6681 = _763_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6676 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6681)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _763_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6676;\n            }\n        }\n        else\n        {\n            amb = _763_fa_ambient.xyz * _6676;\n        }\n    }\n    bool _6731 = _763_fa_rpa_tile.w > 0.0f;\n    if (_6731)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _763_fa_rpa_tile.xy;\n            float param_4 = _763_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _763_fa_rpa_tile.w);\n        }\n    }\n    bool _6762 = _763_fa_rpb_tile.w > 0.0f;\n    if (_6762)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _763_fa_rpb_tile.xy;\n            float param_7 = _763_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _763_fa_rpb_tile.w);\n        }\n    }\n    if ((_6681 || _6731) || _6762)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6044 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6047 = _6044.x;\n    float _6049 = _6044.z;\n    float2 e = float2(_6047, _6049);\n    if (_6044.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6049)) * ((_6047 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6047)) * ((_6049 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _11349 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _11354 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _11359 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _11364 = fa_light_texel(param_3);\n    bool _11367 = _11364.z < 0.5f;\n    bool _11375;\n    if (!_11367)\n    {\n        _11375 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _11375 = _11367;\n    }\n    if (_11375)\n    {\n        return 0.0f.xxx;\n    }\n    float _11382 = max(_11349.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11385 = _11354.xyz;\n    float3 _11389 = _11349.xyz;\n    float3 _11393 = (fa_world_pos - _11389) / _11382.xxx;\n    float3 _11402 = min(_11393 + 0.5f.xxx, (_11385 - 0.5f.xxx) - _11393);\n    float _11411 = min(_11402.x, min(_11402.y, _11402.z));\n    if (!(_11411 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11426 = _11385 - 1.0f.xxx;\n    float3 _11427 = clamp(_11393, 0.0f.xxx, _11426);\n    float3 _11435 = min(floor(_11427), max(_11385 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11439 = _11427 - _11435;\n    float3 _11450 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _11382));\n    int _11455 = int(_11359.y + 0.5f);\n    float _11460 = 0.3257350027561187744140625f * n.y;\n    float _11464 = 0.3257350027561187744140625f * n.z;\n    float _11468 = 0.3257350027561187744140625f * n.x;\n    float _11475 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11482 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11491 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11498 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11511 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11518 = 8 + int(_11364.w);\n    float _11545;\n    float _11558;\n    float _11572;\n    for (int k = 0; k < _11518; k++)\n    {\n        float _11531 = float(k & 1);\n        float _11535 = float((k >> 1) & 1);\n        float _11539 = float((k >> 2) & 1);\n        if (_11531 > 0.5f)\n        {\n            _11545 = _11439.x;\n        }\n        else\n        {\n            _11545 = 1.0f - _11439.x;\n        }\n        if (_11535 > 0.5f)\n        {\n            _11558 = _11439.y;\n        }\n        else\n        {\n            _11558 = 1.0f - _11439.y;\n        }\n        if (_11539 > 0.5f)\n        {\n            _11572 = _11439.z;\n        }\n        else\n        {\n            _11572 = 1.0f - _11439.z;\n        }\n        float _11582 = (_11545 * _11558) * _11572;\n        if (!(_11582 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11595 = min(_11435 + float3(_11531, _11535, _11539), _11426);\n        int _11615 = int(((_11359.x + _11595.x) + (_11354.x * (_11595.y + (_11354.y * _11595.z)))) + 0.5f);\n        float2 _11629 = float2(float(_11615 % _11455) * 10.0f, 1024.0f + (float(_11615 / _11455) * 11.0f));\n        float2 param_4 = _11629 + float2(9.5f, 10.5f);\n        float4 _11637 = fa_gi_fetch(param_4);\n        bool _11640 = _11637.y < 0.5f;\n        bool _11649;\n        if (!_11640)\n        {\n            _11649 = _11637.x > _11364.y;\n        }\n        else\n        {\n            _11649 = _11640;\n        }\n        if (_11649)\n        {\n            continue;\n        }\n        float3 _11661 = _11450 - (_11389 + (_11595 * _11382));\n        float _11664 = length(_11661);\n        float3 _11670 = _11661 / max(_11664, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11680 = max(9.9999997473787516355514526367188e-05f, (dot(-_11670, n) + 1.0f) * 0.5f);\n        float w = _11582 * (_11680 * _11680);\n        float3 param_5 = _11670;\n        float2 param_6 = (_11629 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11699 = fa_gi_fetch(param_6);\n        float _11706 = _11664 / max(_11359.z, 9.9999997473787516355514526367188e-05f);\n        float _11709 = _11699.x;\n        if (_11706 > _11709)\n        {\n            float _11722 = max(_11699.y - (_11709 * _11709), 0.0f);\n            float _11727 = _11706 - _11709;\n            float _11736 = _11722 / max(_11722 + (_11727 * _11727), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11736 * _11736) * _11736);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11629 + float2(0.5f, 10.5f);\n        float2 param_8 = _11629 + float2(1.5f, 10.5f);\n        float2 param_9 = _11629 + float2(2.5f, 10.5f);\n        float2 param_10 = _11629 + float2(3.5f, 10.5f);\n        float2 param_11 = _11629 + float2(4.5f, 10.5f);\n        float2 param_12 = _11629 + float2(5.5f, 10.5f);\n        float2 param_13 = _11629 + float2(6.5f, 10.5f);\n        float2 param_14 = _11629 + float2(7.5f, 10.5f);\n        float2 param_15 = _11629 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11460)) + (fa_gi_fetch(param_9).xyz * _11464)) + (fa_gi_fetch(param_10).xyz * _11468)) + (fa_gi_fetch(param_11).xyz * _11475)) + (fa_gi_fetch(param_12).xyz * _11482)) + (fa_gi_fetch(param_13).xyz * _11491)) + (fa_gi_fetch(param_14).xyz * _11498)) + (fa_gi_fetch(param_15).xyz * _11511)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11411 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11859;\n    if (_763_fa_gi.z > 0.5f)\n    {\n        _11859 = _11364.x;\n    }\n    else\n    {\n        _11859 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_11359.w * _11859);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _11880 = _763_fa_stereo_px.x > 0.0f;\n    bool _11888;\n    if (_11880)\n    {\n        _11888 = gl_FragCoord.x >= _763_fa_stereo_px.x;\n    }\n    else\n    {\n        _11888 = _11880;\n    }\n    float4 _11889;\n    if (_11888)\n    {\n        _11889 = _763_fa_camera_pos_r;\n    }\n    else\n    {\n        _11889 = _763_fa_camera_pos;\n    }\n    float3 _11901 = normalize(_11889.xyz - fa_world_pos);\n    int _11906 = int(_763_fa_gi.x + 0.5f);\n    int _11911 = int(_763_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11911) && (k < 8); k++)\n    {\n        int param = _11906 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11901;\n        float3 _11936 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11941 = param_3 * left;\n        acc += (_11936 * _11941);\n        left -= _11941;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_763_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11970 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11970;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_763_fa_gi_px.x > 0.5f)\n    {\n        float4 _12011 = float4(fa_world_pos, 1.0f);\n        float2 _12030 = float2(dot(_763_fa_ct_vpx, _12011), dot(_763_fa_ct_vpy, _12011)) / max(dot(_763_fa_ct_vpw, _12011), 9.9999997473787516355514526367188e-05f).xx;\n        float _12039;\n        if (_763_fa_ct_a.y > 0.5f)\n        {\n            _12039 = (_12030.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12039 = 0.5f - (_12030.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_12030.x * 0.5f) + 0.5f, _12039) * _763_fa_ct_a.zw), int2(0, 0), int2(_763_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_763_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _763_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_763_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_763_fa_cl_info.x) + int(_763_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_763_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8850;\n    if (fa_lm.z > 0.5f)\n    {\n        _8850 = 0.0f;\n    }\n    else\n    {\n        _8850 = 1.0f - clamp(_763_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _8863 = _763_fa_gi_px.y > 0.5f;\n    if ((_8850 >= 1.0f) && (!_8863))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8878 = fa_light_texel(param_1);\n    bool _8893;\n    if (_8863)\n    {\n        _8893 = (int(_8878.y + 0.5f) & (int(_763_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _8893 = _8863;\n    }\n    if (_8893)\n    {\n        return 0.0f;\n    }\n    bool _8898 = _8850 < 1.0f;\n    bool _8904;\n    if (_8898)\n    {\n        _8904 = _8878.w > 0.5f;\n    }\n    else\n    {\n        _8904 = _8898;\n    }\n    return _8904 ? _8850 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9166 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9172;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9172 = normalize(_9166);\n    }\n    else\n    {\n        _9172 = normalize(_9166 - world_pos);\n    }\n    float3 _9187;\n    if (dot(gn, _9172) < 0.0f)\n    {\n        _9187 = -gn;\n    }\n    else\n    {\n        _9187 = gn;\n    }\n    return _9187;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1005_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1005_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1124 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1137 = (c - (ru * hx)) - p;\n        float3 _1143 = ru * (2.0f * hx);\n        float _1149 = max(dot(_1143, _1143), 9.9999999392252902907785028219223e-09f);\n        float _1153 = dot(_1137, _1143);\n        float t = clamp((-_1153) / _1149, 0.0f, 1.0f);\n        if (_1124)\n        {\n            float _1168 = dot(r, _1143);\n            float _1174 = _1149 - (_1168 * _1168);\n            if (abs(_1174) > (9.9999997473787516355514526367188e-06f * _1149))\n            {\n                t = clamp(((dot(r, _1137) * _1168) - _1153) / _1174, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1137) + (_1143 * t);\n    }\n    float3 q = p;\n    float _1206 = dot(r, axis);\n    bool _1214;\n    if (_1124)\n    {\n        _1214 = abs(_1206) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1214 = _1124;\n    }\n    if (_1214)\n    {\n        float _1224 = dot(c - p, axis) / _1206;\n        if (_1224 > 0.0f)\n        {\n            q = p + (r * _1224);\n        }\n    }\n    float3 _1237 = q - c;\n    float2 xy = float2(dot(_1237, ru), dot(_1237, uu));\n    if (shape > 0.5f)\n    {\n        float _1252 = length(xy);\n        if (_1252 > hx)\n        {\n            xy *= (hx / _1252);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _817 = abs(d);\n    float _819 = _817.x;\n    float _821 = _817.y;\n    bool _822 = _819 >= _821;\n    bool _830;\n    if (_822)\n    {\n        _830 = _819 >= _817.z;\n    }\n    else\n    {\n        _830 = _822;\n    }\n    int _831;\n    if (_830)\n    {\n        _831 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _844;\n        if (_821 >= _817.z)\n        {\n            _844 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _844 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _831 = _844;\n    }\n    return _831;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1043 = dot(d, right);\n    float _1047 = dot(d, up);\n    float _1058;\n    if (((_1043 * _1043) + (_1047 * _1047)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1058 = atan2(_1047, _1043) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1058 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1058 - floor(_1058)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1290 = fa_light_base(param);\n    bool _1294 = _763_fa_ambient.w > 4.5f;\n    int param_1 = _1290;\n    float4 _1298 = fa_light_texel(param_1);\n    int param_2 = _1290 + 1;\n    float4 _1303 = fa_light_texel(param_2);\n    float _1306 = _1303.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1316 = _1294 && (_1306 > 2.5f);\n    fa_light_is_area = _1316;\n    bool _1318 = _1306 < 0.5f;\n    float3 l;\n    if (_1318)\n    {\n        l = normalize(_1298.xyz);\n        if (_1294)\n        {\n            int param_3 = _1290 + 6;\n            float4 _1332 = fa_light_texel(param_3);\n            if (_1332.z > 0.5f)\n            {\n                int param_4 = _1290 + 4;\n                float4 _1342 = fa_light_texel(param_4);\n                int param_5 = _1290 + 5;\n                float4 _1347 = fa_light_texel(param_5);\n                float2 param_6 = _1332.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1342.xyz) * _1342.w, (-dot(world_pos, _1347.xyz)) * _1347.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1377 = _1298.xyz;\n        float3 _1379 = _1377 - world_pos;\n        float3 to_light = _1379;\n        float _1382 = length(_1379);\n        float reach = _1382;\n        bool front = true;\n        if (_1316)\n        {\n            int param_8 = _1290 + 7;\n            reach = max(_1382 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1290 + 4;\n            float4 _1406 = fa_light_texel(param_9);\n            int param_10 = _1290 + 5;\n            float4 _1411 = fa_light_texel(param_10);\n            int param_11 = _1290 + 6;\n            float4 _1416 = fa_light_texel(param_11);\n            float _1417 = _1416.w;\n            int param_12 = _1290 + 2;\n            float3 _1424 = normalize(fa_light_texel(param_12).xyz);\n            bool _1426 = _1417 > 1.5f;\n            bool _1434;\n            if (!_1426)\n            {\n                _1434 = dot(_1424, to_light) < 0.0f;\n            }\n            else\n            {\n                _1434 = _1426;\n            }\n            front = _1434;\n            float3 r = 0.0f.xxx;\n            bool _1440 = _763_fa_stereo_px.x > 0.0f;\n            bool _1448;\n            if (_1440)\n            {\n                _1448 = gl_FragCoord.x >= _763_fa_stereo_px.x;\n            }\n            else\n            {\n                _1448 = _1440;\n            }\n            float4 _1449;\n            if (_1448)\n            {\n                _1449 = _763_fa_camera_pos_r;\n            }\n            else\n            {\n                _1449 = _763_fa_camera_pos;\n            }\n            float3 _1462 = _1449.xyz - world_pos;\n            bool _1466 = dot(n, n) > 0.5f;\n            bool _1474;\n            if (_1466)\n            {\n                _1474 = dot(_1462, _1462) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1474 = _1466;\n            }\n            if (_1474)\n            {\n                r = reflect(-normalize(_1462), normalize(n));\n            }\n            float3 param_13 = _1377;\n            float3 param_14 = _1424;\n            float3 param_15 = _1406.xyz;\n            float3 param_16 = _1411.xyz;\n            float param_17 = _1406.w;\n            float param_18 = _1411.w;\n            float param_19 = _1417;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1510 = length(to_light);\n        dist = _1510;\n        l = to_light / max(_1510, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1524 = reach / max(_1298.w, 0.001000000047497451305389404296875f);\n        float _1530 = clamp(1.0f - (_1524 * _1524), 0.0f, 1.0f);\n        float _1532;\n        if (front)\n        {\n            _1532 = _1530 * _1530;\n        }\n        else\n        {\n            _1532 = 0.0f;\n        }\n        atten = _1532;\n        bool _1543 = _1306 < 2.5f;\n        if ((_1306 > 1.5f) && _1543)\n        {\n            int param_22 = _1290 + 2;\n            float4 _1551 = fa_light_texel(param_22);\n            float _1561 = _1551.w;\n            int param_23 = _1290 + 3;\n            float4 _1566 = fa_light_texel(param_23);\n            float _1567 = _1566.x;\n            float cos_inner = _1567;\n            if (_1567 > 1.5f)\n            {\n                cos_inner = lerp(_1561, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1561, cos_inner, dot(-l, normalize(_1551.xyz)));\n        }\n        if (_1294 && (_1306 < 1.5f))\n        {\n            int param_24 = _1290 + 6;\n            float4 _1591 = fa_light_texel(param_24);\n            if (_1591.z > 0.5f)\n            {\n                float3 _1599 = -to_light;\n                int param_25 = _1290 + 4;\n                int param_26 = _1290 + 5;\n                float3 _1613 = fa_light_texel(param_25).xyz;\n                float3 _1617 = fa_light_texel(param_26).xyz;\n                float3 _1626 = float3(dot(_1599, _1613), dot(_1599, _1617), dot(_1599, cross(_1613, _1617)));\n                float3 param_27 = _1626;\n                int _1630 = fa_cube_face(param_27);\n                int param_28 = _1630;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1657 = float2(dot(_1626, cross(param_29, param_30)), dot(_1626, param_30)) / max(dot(_1626, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1661 = _1630 / 3;\n                float2 param_31 = _1591.xy + (float2(float(_1630 - (_1661 * 3)), float(_1661)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1657.x), 0.5f - (0.5f * _1657.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1290 + 7;\n            float4 _1691 = fa_light_texel(param_33);\n            if (_1691.z > 0.5f)\n            {\n                int param_34 = _1290 + 2;\n                int param_35 = _1290 + 4;\n                int param_36 = _1290 + 5;\n                float2 param_37 = _1691.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1294 && _1543)\n            {\n                int param_42 = _1290 + 6;\n                float4 _1738 = fa_light_texel(param_42);\n                int param_43 = _1290 + 7;\n                float4 _1743 = fa_light_texel(param_43);\n                bool _1746 = _1738.z > 0.5f;\n                bool _1753;\n                if (!_1746)\n                {\n                    _1753 = _1743.z > 0.5f;\n                }\n                else\n                {\n                    _1753 = _1746;\n                }\n                if (_1753)\n                {\n                    int param_44 = _1290 + 2;\n                    float4 _1760 = fa_light_texel(param_44);\n                    float3 _1764 = normalize(_1760.xyz);\n                    int param_45 = _1290 + 4;\n                    float4 _1769 = fa_light_texel(param_45);\n                    int param_46 = _1290 + 5;\n                    float4 _1774 = fa_light_texel(param_46);\n                    if (_1746)\n                    {\n                        float3 _1782 = -to_light;\n                        float _1789 = _1760.w;\n                        float _1805 = 0.5f / max(dot(_1782, _1764) * (sqrt(max(1.0f - (_1789 * _1789), 0.0f)) / max(_1789, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1738.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1782, _1769.xyz) * _1805), 0.5f - (dot(_1782, _1774.xyz) * _1805));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1743.z > 0.5f)\n                    {\n                        float2 param_49 = _1743.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1764;\n                        float3 param_52 = _1769.xyz;\n                        float3 param_53 = _1774.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13482 = _1303.xyz * atten;\n    if (_1294)\n    {\n        _13482 *= fa_light_tint;\n    }\n    int _1874;\n    if (_1318)\n    {\n        _1874 = 0;\n    }\n    else\n    {\n        _1874 = ((_1306 > 1.5f) && (_1306 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13493 = { l, _13482, atten, 1.0f, dist, _1874 };\n    return _13493;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2614;\n    if (i == 0)\n    {\n        _2614 = _2626_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2632;\n        if (i == 1)\n        {\n            _2632 = _2626_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2640;\n            if (i == 2)\n            {\n                _2640 = _2626_fa_shadow_split.z;\n            }\n            else\n            {\n                _2640 = _2626_fa_shadow_split.w;\n            }\n            _2632 = _2640;\n        }\n        _2614 = _2632;\n    }\n    return _2614;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2626_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3082 = fa_vsm_texel(param);\n    int _3085 = entry & 3;\n    float _3088;\n    if (_3085 == 0)\n    {\n        _3088 = _3082.x;\n    }\n    else\n    {\n        float _3096;\n        if (_3085 == 1)\n        {\n            _3096 = _3082.y;\n        }\n        else\n        {\n            float _3104;\n            if (_3085 == 2)\n            {\n                _3104 = _3082.z;\n            }\n            else\n            {\n                _3104 = _3082.w;\n            }\n            _3096 = _3104;\n        }\n        _3088 = _3096;\n    }\n    return _3088;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3131 = 0.125f * exp2(float(level));\n    float _3137 = exp2(float(got - level));\n    float _3160 = _3131 * _3137;\n    return float4(_2626_fa_vsm_win[got].xy + (floor((page + floor(((_2626_fa_vsm_win[level].xy - _2626_fa_vsm_win[got].xy) / _3131.xx) + 0.5f.xx)) / _3137.xx) * _3160), _3160, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3179 = 0.125f * exp2(float(level));\n    float2 _3188 = floor((at - _2626_fa_vsm_win[level].xy) / _3179.xx);\n    float _3190 = _3188.x;\n    bool _3191 = _3190 < 0.0f;\n    bool _3198;\n    if (!_3191)\n    {\n        _3198 = _3188.y < 0.0f;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    bool _3205;\n    if (!_3198)\n    {\n        _3205 = _3190 >= 64.0f;\n    }\n    else\n    {\n        _3205 = _3198;\n    }\n    bool _3212;\n    if (!_3205)\n    {\n        _3212 = _3188.y >= 64.0f;\n    }\n    else\n    {\n        _3212 = _3205;\n    }\n    if (_3212)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3228 = (int2(_2626_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3188)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3228.y * 64) + _3228.x;\n    float _3240 = fa_vsm_entry(param, param_1);\n    if (_3240 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3252 = (int(_3240 + 0.5f) >> 14) & 15;\n    if (_3252 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3252;\n        float2 param_4 = _3188;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3240);\n    }\n    return float4(_2626_fa_vsm_win[level].xy + (_3188 * _3179), _3179, _3240);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3289 = int(found.w + 0.5f);\n    int _3297 = (_3289 & 16383) - 1;\n    int _3303 = int(_2626_fa_vsm_az.w + 0.5f);\n    float _3307 = found.z * 0.0078125f;\n    float _3312;\n    if (_2626_fa_shadow_bias.y > 0.0f)\n    {\n        _3312 = _2626_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3312 = found.z * 0.01171875f;\n    }\n    float _3325 = _3312 * b.z;\n    int _3351 = _3297 / _3303;\n    float2 _3362 = float2(float(_3297 - (_3351 * _3303)), float(_3351)) * 136.0f;\n    uv = ((_3362 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3325)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2626_fa_vsm_atlas.xy;\n    rect = float4((_3362 + 0.5f.xx) / _2626_fa_vsm_atlas.xy, (_3362 + 135.5f.xx) / _2626_fa_vsm_atlas.xy);\n    float _3396 = max(_2626_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3401;\n    if (_2626_fa_shadow_bias.x > 0.0f)\n    {\n        _3401 = _2626_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3401 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3325)) - _2626_fa_vsm_ax.w) * _2626_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3401 * (1.0f + (0.5f * b.w))) / _3396), _3307, _3396, ((_3307 * min(b.w, 3.0f)) * 0.5f) / _3396);\n    fa_vsm_fresh = float(_3289 >> 18);\n    return (_3289 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2929 = max(_2626_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2934 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2940 = sqrt(1.0f - (_2934 * _2934));\n    float _2948 = min(_2940 / max(_2934, 0.20000000298023223876953125f), 4.0f);\n    float _2953;\n    if (_2626_fa_shadow_bias.y > 0.0f)\n    {\n        _2953 = _2626_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2953 = 1.5f * _2626_fa_shadow_info[ci].x;\n    }\n    float4 _2978 = mul(float4(world + (n * (_2953 * _2940)), 1.0f), _2626_fa_shadow_mat[ci]);\n    rect = _2626_fa_shadow_rect[ci];\n    uv = _2978.xy;\n    z = 0.0f.xxxx;\n    float _2986 = _2978.x;\n    bool _2989 = _2986 < rect.x;\n    bool _2998;\n    if (!_2989)\n    {\n        _2998 = _2986 > rect.z;\n    }\n    else\n    {\n        _2998 = _2989;\n    }\n    bool _3007;\n    if (!_2998)\n    {\n        _3007 = _2978.y < rect.y;\n    }\n    else\n    {\n        _3007 = _2998;\n    }\n    bool _3016;\n    if (!_3007)\n    {\n        _3016 = _2978.y > rect.w;\n    }\n    else\n    {\n        _3016 = _3007;\n    }\n    bool _3023;\n    if (!_3016)\n    {\n        _3023 = _2978.z > 1.0f;\n    }\n    else\n    {\n        _3023 = _3016;\n    }\n    if (_3023)\n    {\n        return false;\n    }\n    float _3032;\n    if (_2626_fa_shadow_bias.x > 0.0f)\n    {\n        _3032 = _2626_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3032 = 1.5f * _2626_fa_shadow_info[ci].x;\n    }\n    z = float4(_2978.z - ((_3032 * (1.0f + (0.5f * _2948))) / _2929), _2626_fa_shadow_info[ci].x, _2929, ((_2626_fa_shadow_info[ci].x * min(_2948, 3.0f)) * 0.5f) / _2929);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2673 = fa_shadow_depth(param, param_1);\n    float _2677;\n    if (conv.x < 0.5f)\n    {\n        _2677 = _2673;\n    }\n    else\n    {\n        _2677 = (conv.y * conv.z) / (conv.z - (_2673 * (conv.z - conv.y)));\n    }\n    return _2677;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2578;\n    if (gl_FragCoord.x >= _763_fa_stereo_px.x)\n    {\n        _2578 = _763_fa_stereo_px.x;\n    }\n    else\n    {\n        _2578 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2578, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2723 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2729 = float2(cos(_2723), sin(_2723));\n    float2 dir = _2729;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2738;\n        if (k < 0.0f)\n        {\n            _2738 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2738 = k;\n        }\n        float _2760 = clamp((_2738 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2778 = sqrt((float(i) + 0.5f) * 0.0625f) * _2760;\n            float2 param_3 = uv + (dir * (_2626_fa_shadow_bias.zw * _2778));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2792 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2792 < (zr - (_2778 * plane)))\n            {\n                sum += _2792;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2820 = sum / cnt;\n        float _2830;\n        if (k < 0.0f)\n        {\n            _2830 = (-k) / max(_2820, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2830 = k;\n        }\n        fa_shadow_want = ((max(zr - _2820, 0.0f) * unit) * _2830) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2729;\n    }\n    float lit = 0.0f;\n    int _2864 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2864; i_1++)\n    {\n        float _2883 = sqrt((float(i_1) + 0.5f) / float(_2864)) * radius;\n        float2 param_7 = uv + (dir * (_2626_fa_shadow_bias.zw * _2883));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2883 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2864);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_763_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4385 = int(_2626_fa_shadow_cfg.x + 0.5f);\n    if (_4385 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4394 = _2626_fa_shadow_lcfg.y > 0.5f;\n    float _4404 = dot(world - _2626_fa_shadow_eye.xyz, _2626_fa_shadow_fwd.xyz);\n    float _4407;\n    if (_4394)\n    {\n        _4407 = _2626_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4385 - 1;\n        _4407 = fa_shadow_split_at(param);\n    }\n    if (_4404 > _4407)\n    {\n        return 1.0f;\n    }\n    int _4429 = int(_2626_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4394)\n    {\n        int _4446 = int(_2626_fa_vsm_sel.w + 0.5f);\n        float _4461 = log2(max(((_2626_fa_vsm_sel.x * _4404) + _2626_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2626_fa_vsm_sel.z;\n        int _4466 = clamp(int(floor(_4461)), 0, _4446);\n        own = _4466;\n        if (((_2626_fa_shadow_cfg.y > 0.0f) && (_4461 > 0.0f)) && (_4466 < _4446))\n        {\n            t = clamp((frac(_4461) - (1.0f - _2626_fa_shadow_cfg.y)) / _2626_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4491 = (_4429 == 2) && (own < _4446);\n        wide = _4491;\n        int _4493;\n        if (_4491)\n        {\n            _4493 = min((own + 2), _4446);\n        }\n        else\n        {\n            _4493 = own;\n        }\n        m = _4493;\n        end = _4446 + 1;\n        tries = _4446 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4509 = _4385 > 1;\n        bool _4516;\n        if (_4509)\n        {\n            _4516 = _4404 > _2626_fa_shadow_split.x;\n        }\n        else\n        {\n            _4516 = _4509;\n        }\n        if (_4516)\n        {\n            m = 1;\n        }\n        bool _4520 = _4385 > 2;\n        bool _4527;\n        if (_4520)\n        {\n            _4527 = _4404 > _2626_fa_shadow_split.y;\n        }\n        else\n        {\n            _4527 = _4520;\n        }\n        if (_4527)\n        {\n            m = 2;\n        }\n        bool _4531 = _4385 > 3;\n        bool _4538;\n        if (_4531)\n        {\n            _4538 = _4404 > _2626_fa_shadow_split.z;\n        }\n        else\n        {\n            _4538 = _4531;\n        }\n        if (_4538)\n        {\n            m = 3;\n        }\n        int _4542 = min(_4385, 4);\n        end = _4542;\n        tries = _4542;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4394)\n    {\n        pa = float4(dot(world, _2626_fa_vsm_ax.xyz), dot(world, _2626_fa_vsm_ay.xyz), dot(n, _2626_fa_vsm_ax.xyz), dot(n, _2626_fa_vsm_ay.xyz));\n        float _4578 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4584 = sqrt(1.0f - (_4578 * _4578));\n        pb = float4(dot(world, _2626_fa_vsm_az.xyz), dot(n, _2626_fa_vsm_az.xyz), _4584, min(_4584 / max(_4578, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4677;\n    int _4748;\n    float _4776;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4394)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4631 = fa_vsm_page_at(param_1, param_2);\n            float _4633 = _4631.w;\n            bool _4634 = _4633 >= 0.0f;\n            has = _4634;\n            none = (_4633 > (-1.5f)) && (!_4634);\n            if (_4634)\n            {\n                float4 param_3 = _4631;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4654 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4654;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4670 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4670;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4677 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4677 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4429;\n            float param_25 = _2626_fa_shadow_cfg.w;\n            float param_26 = _4677;\n            float _4719 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4719;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4748 = end;\n            }\n            else\n            {\n                _4748 = m + 1;\n            }\n            m = _4748;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4394)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2626_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4776 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4776 = _2626_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4795 = _2626_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4776, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4404 - (fa_shadow_split_at(param_29) - _4795)) / _4795, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4394)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4394)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4844 = max(_2626_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2626_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4404 - (_2626_fa_shadow_split.x - _4844)) / _4844, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4865;\n        if ((found + 1) < _4385)\n        {\n            _4865 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4865 = 1.0f;\n        }\n        s = lerp(s, _4865, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5039 = _763_fa_ct_b.y > 0.5f;\n    bool _5045;\n    if (_5039)\n    {\n        _5045 = _763_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5045 = _5039;\n    }\n    if (_5045)\n    {\n        float _5059 = dot(_763_fa_ct_fwd.xyz, fa_world_pos) + _763_fa_ct_fwd.w;\n        float4 _5067 = float4(fa_world_pos, 1.0f);\n        float _5073 = dot(_763_fa_ct_vpw, _5067);\n        if (_5073 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5092 = float2(dot(_763_fa_ct_vpx, _5067), dot(_763_fa_ct_vpy, _5067)) / _5073.xx;\n            float _5097 = (_5092.x * 0.5f) + 0.5f;\n            float _5101;\n            if (_763_fa_ct_a.y > 0.5f)\n            {\n                _5101 = (_5092.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5101 = 0.5f - (_5092.y * 0.5f);\n            }\n            bool _5117 = _5097 >= 0.0f;\n            bool _5123;\n            if (_5117)\n            {\n                _5123 = _5097 < 1.0f;\n            }\n            else\n            {\n                _5123 = _5117;\n            }\n            bool _5129;\n            if (_5123)\n            {\n                _5129 = _5101 >= 0.0f;\n            }\n            else\n            {\n                _5129 = _5123;\n            }\n            bool _5135;\n            if (_5129)\n            {\n                _5135 = _5101 < 1.0f;\n            }\n            else\n            {\n                _5135 = _5129;\n            }\n            if (_5135)\n            {\n                float4 _5159 = fa_screen_tex.Load(int3(clamp(int2(float2(_5097, _5101) * _763_fa_ct_a.zw), int2(0, 0), int2(_763_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5162 = _5159.w > 0.5f;\n                bool _5178;\n                if (_5162)\n                {\n                    _5178 = abs(_5059 - _5159.x) <= (((0.00200000009499490261077880859375f * _5059) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5178 = _5162;\n                }\n                if (_5178)\n                {\n                    rt_hit = true;\n                    rt_vis = _5159.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5187 = _763_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5187)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5200 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5200;\n    }\n    if (rt_hit)\n    {\n        float _5205;\n        if (_5187)\n        {\n            _5205 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5205 = rt_vis;\n        }\n        return _5205;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5223 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5230 = fa_screen_tex.Load(int3(_5223, 0));\n    bool _5233 = _5230.w > 0.5f;\n    bool _5243;\n    if (_5233)\n    {\n        _5243 = abs(d - _5230.x) <= tol;\n    }\n    else\n    {\n        _5243 = _5233;\n    }\n    if (_5243)\n    {\n        best = min(best, mod(floor(_5230.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5223;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3460 = int(face.y + 0.5f);\n    int _3471 = 32 >> _3460;\n    int _3474 = 32 >> ((want < _3460) ? _3460 : want);\n    int n = _3474;\n    float2 _3486 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3498 = int2(clamp(floor(_3486 * float(_3474)), 0.0f.xx, float(_3474 - 1).xx));\n    int2 page = _3498;\n    int _3516 = (((((_3471 * _3471) - (_3474 * _3474)) * 4) / 3) + (_3498.y * _3474)) + _3498.x;\n    int param = int(face.x + 0.5f) + (_3516 >> 2);\n    float4 _3526 = fa_light_texel(param);\n    int _3529 = _3516 & 3;\n    float _3533;\n    if (_3529 == 0)\n    {\n        _3533 = _3526.x;\n    }\n    else\n    {\n        float _3541;\n        if (_3529 == 1)\n        {\n            _3541 = _3526.y;\n        }\n        else\n        {\n            float _3549;\n            if (_3529 == 2)\n            {\n                _3549 = _3526.z;\n            }\n            else\n            {\n                _3549 = _3526.w;\n            }\n            _3541 = _3549;\n        }\n        _3533 = _3541;\n    }\n    if (_3533 < 0.5f)\n    {\n        return -1;\n    }\n    int _3568 = int(_3533 + 0.5f);\n    int _3572 = (_3568 >> 14) & 15;\n    int _3574 = 32 >> _3572;\n    n = _3574;\n    float _3577 = float(_3574);\n    page = int2(clamp(floor(_3486 * _3577), 0.0f.xx, float(_3574 - 1).xx));\n    int _3589 = (_3568 & 16383) - 1;\n    int _3594 = int(_2626_fa_vsm_az.w + 0.5f);\n    float _3605 = ((2.0f * face.z) * q.z) / (_3577 * 128.0f);\n    float _3610;\n    if (biases.y > 0.0f)\n    {\n        _3610 = biases.y;\n    }\n    else\n    {\n        _3610 = 1.5f * _3605;\n    }\n    float3 _3624 = q + (dq * _3610);\n    float _3632 = _3624.z;\n    int _3652 = _3589 / _3594;\n    float2 _3662 = float2(float(_3589 - (_3652 * _3594)), float(_3652)) * 136.0f;\n    uv = ((_3662 + 4.0f.xx) + clamp(((((_3624.xy / ((2.0f * face.z) * max(_3632, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2626_fa_vsm_atlas.xy;\n    rect = float4((_3662 + 0.5f.xx) / _2626_fa_vsm_atlas.xy, (_3662 + 135.5f.xx) / _2626_fa_vsm_atlas.xy);\n    float _3692;\n    if (biases.x > 0.0f)\n    {\n        _3692 = biases.x;\n    }\n    else\n    {\n        _3692 = 1.5f * _3605;\n    }\n    z = float4(_3632 - (_3692 * (1.0f + (0.5f * biases.z))), _3605, (_3605 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3568 >> 18);\n    return _3572;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3726 = _763_fa_pbr.z < 0.5f;\n    bool _3733;\n    if (!_3726)\n    {\n        _3733 = _2626_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3733 = _3726;\n    }\n    if (_3733)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2626_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3746 = fa_light_texel(param);\n    float _3747 = _3746.x;\n    if (_3747 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3756 = int(_3747 + 0.5f);\n    int param_1 = _3756;\n    float4 _3760 = fa_light_texel(param_1);\n    int param_2 = _3756 + 1;\n    float4 _3765 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3768 = _3760.y;\n    if (_3768 > 0.0f)\n    {\n        float _3785 = 1.0f - smoothstep(0.75f * _3768, _3768, length(world - _2626_fa_shadow_eye.xyz));\n        fade = _3785;\n        if (_3785 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3793 = _3760.x;\n    bool _3794 = _3793 > 2.5f;\n    int face = 0;\n    bool _3798 = _3793 > 3.5f;\n    bool _3810;\n    if (!_3798)\n    {\n        bool _3803 = !_3794;\n        bool _3809;\n        if (_3803)\n        {\n            _3809 = _3793 > 1.5f;\n        }\n        else\n        {\n            _3809 = _3803;\n        }\n        _3810 = _3809;\n    }\n    else\n    {\n        _3810 = _3798;\n    }\n    if (_3810)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3824 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3830 = sqrt(1.0f - (_3824 * _3824));\n    int _3835 = int(_3760.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3794)\n    {\n        int param_4 = _3756 + 2;\n        float4 _3854 = fa_light_texel(param_4);\n        int param_5 = (_3756 + 3) + face;\n        float4 _3861 = fa_light_texel(param_5);\n        if (_3861.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3872 = world - lpos;\n        float3 axis;\n        if (_3798)\n        {\n            int param_6 = face;\n            float3 param_7 = _3872;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3830;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3756 + 4;\n            float3 _3902 = fa_light_texel(param_12).xyz;\n            int param_13 = _3756 + 5;\n            float3 _3908 = fa_light_texel(param_13).xyz;\n            int param_14 = _3756 + 6;\n            float3 _3914 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3872, _3902), dot(_3872, _3908), dot(_3872, _3914));\n            float3 _3934 = float3(dot(n, _3902), dot(n, _3908), dot(n, _3914));\n            axis = _3934;\n            dq = _3934 * _3830;\n        }\n        planes = _3854.xy;\n        bool _3944 = q.z < _3854.x;\n        bool _3953;\n        if (!_3944)\n        {\n            _3953 = q.z > planes.y;\n        }\n        else\n        {\n            _3953 = _3944;\n        }\n        bool _3966;\n        if (!_3953)\n        {\n            _3966 = abs(q.x) > (_3854.w * q.z);\n        }\n        else\n        {\n            _3966 = _3953;\n        }\n        bool _3979;\n        if (!_3966)\n        {\n            _3979 = abs(q.y) > (_3854.w * q.z);\n        }\n        else\n        {\n            _3979 = _3966;\n        }\n        if (_3979)\n        {\n            return 1.0f;\n        }\n        float _3986 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3765.xy, min(sqrt(1.0f - (_3986 * _3986)) / max(abs(dot(n, _3872)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3861.xy, _3854.w, 0.0f);\n        int _4059 = clamp(int(floor(log2(max(max((_2626_fa_vsm_sel.x * dot(world - _2626_fa_shadow_eye.xyz, _2626_fa_shadow_fwd.xyz)) + _2626_fa_vsm_sel.y, 0.0f) / max(_3854.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3765.z)), int(_3861.z + 0.5f), 5);\n        own = _4059;\n        bool _4064 = (_3835 == 2) && (_4059 < 5);\n        wide = _4064;\n        tries = _4064 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4073 = (_3756 + 2) + (face * 6);\n        int param_15 = _4073;\n        int param_16 = _4073 + 1;\n        int param_17 = _4073 + 3;\n        float4 _4087 = fa_light_texel(param_17);\n        int param_18 = _4073 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4073 + 5;\n        float4 _4096 = fa_light_texel(param_19);\n        float _4108 = _4096.x * max(dot(_4087, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4125 = clamp(dot(n, _4087.xyz), -1.0f, 1.0f);\n        float _4144 = min(sqrt(1.0f - (_4125 * _4125)) / max(abs(dot(n, world - lpos)) / max(dot(_4087, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4147 = _3765.y;\n        float _4149;\n        if (_4147 > 0.0f)\n        {\n            _4149 = _4147;\n        }\n        else\n        {\n            _4149 = 1.5f * _4108;\n        }\n        float4 _4169 = float4(world + (n * (_4149 * _3830)), 1.0f);\n        float _4173 = dot(_4087, _4169);\n        if (_4173 < _4096.y)\n        {\n            return 1.0f;\n        }\n        float2 _4190 = float2(dot(fa_light_texel(param_15), _4169), dot(fa_light_texel(param_16), _4169)) / _4173.xx;\n        uv = _4190;\n        bool _4195 = _4190.x < rect.x;\n        bool _4204;\n        if (!_4195)\n        {\n            _4204 = uv.x > rect.z;\n        }\n        else\n        {\n            _4204 = _4195;\n        }\n        bool _4213;\n        if (!_4204)\n        {\n            _4213 = uv.y < rect.y;\n        }\n        else\n        {\n            _4213 = _4204;\n        }\n        bool _4222;\n        if (!_4213)\n        {\n            _4222 = uv.y > rect.w;\n        }\n        else\n        {\n            _4222 = _4213;\n        }\n        if (_4222)\n        {\n            return 1.0f;\n        }\n        float _4228 = _3765.x;\n        float _4230;\n        if (_4228 > 0.0f)\n        {\n            _4230 = _4228;\n        }\n        else\n        {\n            _4230 = 1.5f * _4108;\n        }\n        z = float4(_4173 - (_4230 * (1.0f + (0.5f * _4144))), _4108, (_4108 * min(_4144, 3.0f)) * 0.5f, 0.0f);\n        planes = _4096.yz;\n    }\n    float s = -1.0f;\n    int _4270;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4302;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3794)\n        {\n            if (wide)\n            {\n                _4270 = min((own + 2), 5);\n            }\n            else\n            {\n                _4270 = own;\n            }\n            int param_20 = _4270;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4291 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4291;\n            if (_4291 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4302 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4302 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3835;\n        float param_37 = _3760.w;\n        float param_38 = _4302;\n        float _4345 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4345 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4345;\n        if (_3794)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4365;\n    if (s < 0.0f)\n    {\n        _4365 = 1.0f;\n    }\n    else\n    {\n        _4365 = lerp(1.0f, s, fade);\n    }\n    return _4365;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5607 = _763_fa_ct_b.w > 0.5f;\n    bool _5613;\n    if (_5607)\n    {\n        _5613 = _763_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5613 = _5607;\n    }\n    bool _5619;\n    if (_5613)\n    {\n        _5619 = _2626_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5619 = _5613;\n    }\n    if (_5619)\n    {\n        int param = (int(_2626_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5631 = fa_light_texel(param);\n        float _5632 = _5631.z;\n        if (_5632 > 0.5f)\n        {\n            traced = true;\n            float _5645 = dot(_763_fa_ct_fwd.xyz, world) + _763_fa_ct_fwd.w;\n            float _5650 = fa_rt_slope;\n            float _5651 = ((0.00200000009499490261077880859375f * _5645) + 0.00999999977648258209228515625f) + _5650;\n            float4 _5657 = float4(world, 1.0f);\n            float _5662 = dot(_763_fa_ct_vpw, _5657);\n            if (_5662 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5679 = float2(dot(_763_fa_ct_vpx, _5657), dot(_763_fa_ct_vpy, _5657)) / _5662.xx;\n                float _5684 = (_5679.x * 0.5f) + 0.5f;\n                float _5688;\n                if (_763_fa_ct_a.y > 0.5f)\n                {\n                    _5688 = (_5679.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5688 = 0.5f - (_5679.y * 0.5f);\n                }\n                bool _5704 = _5684 >= 0.0f;\n                bool _5710;\n                if (_5704)\n                {\n                    _5710 = _5684 < 1.0f;\n                }\n                else\n                {\n                    _5710 = _5704;\n                }\n                bool _5716;\n                if (_5710)\n                {\n                    _5716 = _5688 >= 0.0f;\n                }\n                else\n                {\n                    _5716 = _5710;\n                }\n                bool _5722;\n                if (_5716)\n                {\n                    _5722 = _5688 < 1.0f;\n                }\n                else\n                {\n                    _5722 = _5716;\n                }\n                if (_5722)\n                {\n                    int2 _5729 = int2(_763_fa_ct_a.zw);\n                    int2 _5740 = clamp(int2(float2(_5684, _5688) * _763_fa_ct_a.zw), int2(0, 0), _5729 - int2(1, 1));\n                    float _5744;\n                    if (_5632 < 1.5f)\n                    {\n                        _5744 = 1.0f;\n                    }\n                    else\n                    {\n                        _5744 = (_5632 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5759 = fa_screen_tex.Load(int3(_5740, 0));\n                    bool _5762 = _5759.w > 0.5f;\n                    bool _5772;\n                    if (_5762)\n                    {\n                        _5772 = abs(_5645 - _5759.x) <= _5651;\n                    }\n                    else\n                    {\n                        _5772 = _5762;\n                    }\n                    if (_5772)\n                    {\n                        best = mod(floor(_5759.z / _5744), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5740;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5740 + int2(-1, -1);\n                        int2 param_2 = _5729;\n                        float param_3 = _5645;\n                        float param_4 = _5651;\n                        float param_5 = _5744;\n                        float param_6 = best;\n                        float _5797 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5797;\n                        int2 param_7 = _5740 + int2(0, -1);\n                        int2 param_8 = _5729;\n                        float param_9 = _5645;\n                        float param_10 = _5651;\n                        float param_11 = _5744;\n                        float param_12 = _5797;\n                        float _5811 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5811;\n                        int2 param_13 = _5740 + int2(1, -1);\n                        int2 param_14 = _5729;\n                        float param_15 = _5645;\n                        float param_16 = _5651;\n                        float param_17 = _5744;\n                        float param_18 = _5811;\n                        float _5825 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5825;\n                        int2 param_19 = _5740 + int2(-1, 0);\n                        int2 param_20 = _5729;\n                        float param_21 = _5645;\n                        float param_22 = _5651;\n                        float param_23 = _5744;\n                        float param_24 = _5825;\n                        float _5839 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5839;\n                        int2 param_25 = _5740 + int2(1, 0);\n                        int2 param_26 = _5729;\n                        float param_27 = _5645;\n                        float param_28 = _5651;\n                        float param_29 = _5744;\n                        float param_30 = _5839;\n                        float _5853 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5853;\n                        int2 param_31 = _5740 + int2(-1, 1);\n                        int2 param_32 = _5729;\n                        float param_33 = _5645;\n                        float param_34 = _5651;\n                        float param_35 = _5744;\n                        float param_36 = _5853;\n                        float _5867 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5867;\n                        int2 param_37 = _5740 + int2(0, 1);\n                        int2 param_38 = _5729;\n                        float param_39 = _5645;\n                        float param_40 = _5651;\n                        float param_41 = _5744;\n                        float param_42 = _5867;\n                        float _5881 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5881;\n                        int2 param_43 = _5740 + int2(1, 1);\n                        int2 param_44 = _5729;\n                        float param_45 = _5645;\n                        float param_46 = _5651;\n                        float param_47 = _5744;\n                        float param_48 = _5881;\n                        float _5895 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5895;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5898 = !traced;\n    bool _5905;\n    if (!_5898)\n    {\n        _5905 = _763_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5905 = _5898;\n    }\n    if (_5905)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5918 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5918;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8049 = _763_fa_ct_a.x < 0.5f;\n    bool _8056;\n    if (!_8049)\n    {\n        _8056 = _2626_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8056 = _8049;\n    }\n    if (_8056)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2626_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8069 = fa_light_texel(param);\n    float _8070 = _8069.y;\n    float len = _8070;\n    if (_8070 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8080 = _763_fa_stereo_px.x > 0.0f;\n    bool _8088;\n    if (_8080)\n    {\n        _8088 = gl_FragCoord.x >= _763_fa_stereo_px.x;\n    }\n    else\n    {\n        _8088 = _8080;\n    }\n    float4 _8089;\n    if (_8088)\n    {\n        _8089 = _763_fa_camera_pos_r;\n    }\n    else\n    {\n        _8089 = _763_fa_camera_pos;\n    }\n    float _8100 = length(world - _8089.xyz);\n    float _8109 = 1.0f - smoothstep(0.5f * _763_fa_ct_b.x, _763_fa_ct_b.x, _8100);\n    if (_8109 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8115 = len;\n    float _8118 = min(_8115, 0.89999997615814208984375f * dist);\n    len = _8118;\n    float _8123 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8100);\n    float _8128 = _8123 + (0.5f * _8118);\n    float3 _8134 = world + (gn * _8123);\n    float _8136 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8197;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8151 = (float(k) + _8136) * 0.083333335816860198974609375f;\n        float3 _8159 = _8134 + (l * (_8151 * len));\n        float4 _8165 = float4(_8159, 1.0f);\n        float _8170 = dot(_763_fa_ct_vpw, _8165);\n        if (_8170 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8188 = float2(dot(_763_fa_ct_vpx, _8165), dot(_763_fa_ct_vpy, _8165)) / _8170.xx;\n        float _8192 = _8188.x * 0.5f;\n        float _8193 = _8192 + 0.5f;\n        if (_763_fa_ct_a.y > 0.5f)\n        {\n            _8197 = (_8188.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8197 = 0.5f - (_8188.y * 0.5f);\n        }\n        bool _8213 = _8193 < 0.0f;\n        bool _8220;\n        if (!_8213)\n        {\n            _8220 = _8193 >= 1.0f;\n        }\n        else\n        {\n            _8220 = _8213;\n        }\n        bool _8227;\n        if (!_8220)\n        {\n            _8227 = _8197 < 0.0f;\n        }\n        else\n        {\n            _8227 = _8220;\n        }\n        bool _8234;\n        if (!_8227)\n        {\n            _8234 = _8197 >= 1.0f;\n        }\n        else\n        {\n            _8234 = _8227;\n        }\n        if (_8234)\n        {\n            break;\n        }\n        float4 _8258 = fa_screen_tex.Load(int3(clamp(int2(float2(_8193, _8197) * _763_fa_ct_a.zw), int2(0, 0), int2(_763_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8258.w < 0.5f)\n        {\n            continue;\n        }\n        float _8276 = (dot(_763_fa_ct_fwd.xyz, _8159) + _763_fa_ct_fwd.w) - _8258.x;\n        if ((_8276 > _8123) && (_8276 < _8128))\n        {\n            occ = max(occ, (1.0f - (_8151 * _8151)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8193, 0.5f - _8192), min(_8197, 1.0f - _8197))));\n        }\n    }\n    return 1.0f - (occ * _8109);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8971 = fa_baked_keep(param);\n    if (_8971 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _13563 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _13563;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8997 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _13565 = _8997.color;\n    float _13566 = _8997.attenuation;\n    float _13567 = _8997.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9001 = shadow_always || fa_light_is_area;\n    bool _9008;\n    if (!_9001)\n    {\n        _9008 = _2626_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9008 = _9001;\n    }\n    bool _9017;\n    if (!_9008)\n    {\n        _9017 = dot(seen, _8997.direction) > 0.0f;\n    }\n    else\n    {\n        _9017 = _9008;\n    }\n    bool _9026;\n    if (!_9017)\n    {\n        _9026 = dot(coat, _8997.direction) > 0.0f;\n    }\n    else\n    {\n        _9026 = _9017;\n    }\n    bool _9033;\n    if (_9026)\n    {\n        _9033 = _8997.type == 0;\n    }\n    else\n    {\n        _9033 = _9026;\n    }\n    if (_9033 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8997.direction;\n        float _9044 = fa_shadow_factor(param_5, param_6);\n        _13567 = _9044;\n        _13565 = (_13565 * _9044) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9061;\n        if (_9026)\n        {\n            _9061 = _8997.type != 0;\n        }\n        else\n        {\n            _9061 = _9026;\n        }\n        bool _9067;\n        if (_9061)\n        {\n            _9067 = _13566 > 0.0f;\n        }\n        else\n        {\n            _9067 = _9061;\n        }\n        if (_9067)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8997.direction;\n            float _9086 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13567 = _9086;\n            _13565 = (_13565 * _9086) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9105;\n    if (_9026)\n    {\n        _9105 = _763_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9105 = _9026;\n    }\n    bool _9111;\n    if (_9105)\n    {\n        _9111 = _13566 > 0.0f;\n    }\n    else\n    {\n        _9111 = _9105;\n    }\n    if (_9111)\n    {\n        float _9118;\n        if (_8997.type == 0)\n        {\n            _9118 = 1000000000.0f;\n        }\n        else\n        {\n            _9118 = _8997._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8997.direction;\n        float param_18 = _9118;\n        float _9136 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13567 *= _9136;\n        _13565 *= _9136;\n    }\n    float _9149 = _13566;\n    float _9150 = _9149 * _8971;\n    _13566 = _9150;\n    float3 _9154 = _13565;\n    float3 _9155 = _9154 * _8971;\n    _13565 = _9155;\n    LightSample _13582 = { _8997.direction, _9155, _9150, _13567, _8997._distance, _8997.type };\n    return _13582;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9226 = v - (n * dot(v, n));\n    float3 t = _9226;\n    float _9230 = dot(_9226, _9226);\n    float l2 = _9230;\n    if (_9230 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9240;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9240 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9240 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9240;\n        l2 = dot(_9240, _9240);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9627;\n    if ((j == 0) || (j == 7))\n    {\n        _9627 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9637;\n        if ((j == 3) || (j == 4))\n        {\n            _9637 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9637 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9627 = _9637;\n    }\n    float _9658;\n    if ((j == 1) || (j == 2))\n    {\n        _9658 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9667;\n        if ((j == 5) || (j == 6))\n        {\n            _9667 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9667 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9658 = _9667;\n    }\n    return (pc + (ex * _9627)) + (ey * _9658);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9275 = dot(a, a);\n    float _9279 = dot(b, b);\n    if ((_9275 < 1.0000000195414813782625560981111e-24f) || (_9279 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9293 = a * rsqrt(_9275);\n    float3 _9298 = b * rsqrt(_9279);\n    float _9302 = dot(_9293, _9298);\n    float _9305 = abs(_9302);\n    float g = (((((((((((0.0416471660137176513671875f * _9305) - 0.1924748718738555908203125f) * _9305) + 0.4179156124591827392578125f) * _9305) - 0.616057217121124267578125f) * _9305) + 0.777722418308258056640625f) * _9305) - 0.999542415142059326171875f) * _9305) + 1.570791721343994140625f;\n    if (_9302 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9302 * _9302), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9293, _9298) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9362 = a.z > 0.0f;\n    bool _9366 = b.z > 0.0f;\n    if (_9362 && _9366)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9362 != _9366)\n        {\n            float3 _9401 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9401.z = 0.0f;\n            if (_9362)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9401;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9401;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9401;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9401;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9450 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9476 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9502 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9528 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9450;\n    float3 param_1 = _9476;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9476;\n    float3 param_7 = _9502;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9502;\n    float3 param_13 = _9528;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9528;\n    float3 param_19 = _9450;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9696 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9714;\n    for (int k = 0; k < (2 * _9696); k++)\n    {\n        bool _9711 = k >= _9696;\n        if (_9711)\n        {\n            _9714 = k - _9696;\n        }\n        else\n        {\n            _9714 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9696 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9760 = 2 * _9714;\n            int param_4 = _9760 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9760 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9760 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9797 = _9711.xxxx;\n        float4 param_16 = float4(_9797.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9797.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9797.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9797.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9808 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9711)\n        {\n            float2 _13898 = sum;\n            _13898.y = _13898.y + _9808;\n            sum = _13898;\n        }\n        else\n        {\n            float2 _13901 = sum;\n            _13901.x = _13901.x + _9808;\n            sum = _13901;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9832 = fa_light_base(param);\n    int param_1 = _9832;\n    int param_2 = _9832 + 1;\n    int param_3 = _9832 + 2;\n    int param_4 = _9832 + 4;\n    float4 _9854 = fa_light_texel(param_4);\n    int param_5 = _9832 + 5;\n    float4 _9859 = fa_light_texel(param_5);\n    int param_6 = _9832 + 6;\n    float4 _9864 = fa_light_texel(param_6);\n    float _9865 = _9864.w;\n    float3 _9870 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9872 = _9865 < 1.5f;\n    bool _9879;\n    if (_9872)\n    {\n        _9879 = dot(normalize(fa_light_texel(param_3).xyz), _9870) >= 0.0f;\n    }\n    else\n    {\n        _9879 = _9872;\n    }\n    if (_9879)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9888 = (_9865 > 0.5f) && _9872;\n    float _9892 = _9888 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9895 = _9854.xyz;\n    float _9897 = _9854.w;\n    float3 _9903 = _9859.xyz;\n    float _9905 = _9859.w;\n    float3 up = _9903 * (_9905 * _9892);\n    float _9911;\n    if (_9888)\n    {\n        _9911 = (3.1415927410125732421875f * _9897) * _9897;\n    }\n    else\n    {\n        _9911 = (4.0f * _9897) * _9905;\n    }\n    if (_9865 > 1.5f)\n    {\n        float3 _9937 = cross(_9895, -_9870);\n        float3 perp = _9937;\n        float _9941 = dot(_9937, _9937);\n        float3 _9944;\n        if (_9941 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9944 = perp * rsqrt(_9941);\n        }\n        else\n        {\n            _9944 = _9903;\n        }\n        perp = _9944;\n        up = _9944 * _9905;\n    }\n    float _9965 = max(_9911, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9975 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9975;\n    float3 param_10 = n;\n    float3 param_11 = _9870;\n    float3 param_12 = _9975;\n    float3 param_13 = n;\n    float3 param_14 = _9895 * (_9897 * _9892);\n    float3 param_15 = _9975;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10006 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10006;\n    float2 param_21 = _10006 + float2(64.0f, 0.0f);\n    float4 _10016 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9865;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10028 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10028.x) + (((f0 * _10016.x) + ((f90.xxx - f0) * _10016.y)) * _10028.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9870, _9870)) + _9965) / _9965) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7660 = 1.0f / alpha;\n    return ((2.0f + _7660) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7660)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7695 = max(dot(L.nc, l), 0.0f);\n    float _7701 = max(dot(L.nc, h), 0.0f);\n    float _7710 = ((_7701 * _7701) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7710) * _7710)) * (0.5f / max(lerp((2.0f * _7695) * L.coat_ndv, _7695 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7695)) * _7695;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10065;\n    if (L.sheen_on)\n    {\n        _10065 = L.sheen_scale;\n    }\n    else\n    {\n        _10065 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10065);\n    float3 _10078 = normalize(l + v);\n    int param = li;\n    float3 _10089 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10098 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10078), 0.0f);\n        float param_3 = _10098;\n        float param_4 = ndv;\n        result += ((L.sheen * _10089) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10098)) * _10098) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10078;\n        float param_8 = max(dot(v, _10078), 0.0f);\n        result += (_10089 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7563 = tdh / at;\n    float _7567 = bdh / ab;\n    float _7579 = ((_7563 * _7563) + (_7567 * _7567)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7579) * _7579);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7763 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7767 = max(_7763 * 0.25f, 1.0f);\n    float _7789 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7793 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7789) * pow(sqrt(max(1.0f - (_7789 * _7789), 0.0f)), _7763)) * (_7763 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7793) * pow(sqrt(max(1.0f - (_7793 * _7793), 0.0f)), _7767)) * (_7767 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7840 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7853 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7919 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7919) * _7919);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7853 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7840);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7853;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7853 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7840, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7840));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5265 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5272 = fa_screen_tex.Load(int3(_5265, 0));\n    float _5278 = abs(d - _5272.x);\n    if ((_5272.w > 0.5f) && (_5278 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5278;\n        fa_rt_many_px = _5265;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5295 = float4(world, 1.0f);\n    float2 _5314 = float2(dot(_763_fa_ct_vpx, _5295), dot(_763_fa_ct_vpy, _5295)) / max(dot(_763_fa_ct_vpw, _5295), 9.9999997473787516355514526367188e-05f).xx;\n    float _5323;\n    if (_763_fa_ct_a.y > 0.5f)\n    {\n        _5323 = (_5314.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5323 = 0.5f - (_5314.y * 0.5f);\n    }\n    int2 _5341 = int2(_763_fa_ct_a.zw);\n    int2 _5352 = clamp(int2(float2((_5314.x * 0.5f) + 0.5f, _5323) * _763_fa_ct_a.zw), int2(0, 0), _5341 - int2(1, 1));\n    float _5361 = dot(_763_fa_ct_fwd.xyz, world) + _763_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5352;\n    int2 param_1 = _5341;\n    float param_2 = _5361;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5361)))\n    {\n        int2 param_3 = _5352 + int2(-1, 0);\n        int2 param_4 = _5341;\n        float param_5 = _5361;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5352 + int2(1, 0);\n        int2 param_7 = _5341;\n        float param_8 = _5361;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5352 + int2(0, -1);\n        int2 param_10 = _5341;\n        float param_11 = _5361;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5352 + int2(0, 1);\n        int2 param_13 = _5341;\n        float param_14 = _5361;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5352 + int2(-1, -1);\n        int2 param_16 = _5341;\n        float param_17 = _5361;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5352 + int2(1, -1);\n        int2 param_19 = _5341;\n        float param_20 = _5361;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5352 + int2(-1, 1);\n        int2 param_22 = _5341;\n        float param_23 = _5361;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5352 + int2(1, 1);\n        int2 param_25 = _5341;\n        float param_26 = _5361;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5352 + int2(-2, 0);\n        int2 param_28 = _5341;\n        float param_29 = _5361;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5352 + int2(2, 0);\n        int2 param_31 = _5341;\n        float param_32 = _5361;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5352 + int2(0, -2);\n        int2 param_34 = _5341;\n        float param_35 = _5361;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5352 + int2(0, 2);\n        int2 param_37 = _5341;\n        float param_38 = _5361;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5352 + int2(-2, -2);\n        int2 param_40 = _5341;\n        float param_41 = _5361;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5352 + int2(2, -2);\n        int2 param_43 = _5341;\n        float param_44 = _5361;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5352 + int2(-2, 2);\n        int2 param_46 = _5341;\n        float param_47 = _5361;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5352 + int2(2, 2);\n        int2 param_49 = _5341;\n        float param_50 = _5361;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5352 + int2(-3, 0);\n        int2 param_52 = _5341;\n        float param_53 = _5361;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5352 + int2(3, 0);\n        int2 param_55 = _5341;\n        float param_56 = _5361;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5352 + int2(0, -3);\n        int2 param_58 = _5341;\n        float param_59 = _5361;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5352 + int2(0, 3);\n        int2 param_61 = _5341;\n        float param_62 = _5361;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5575 = _5341.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5575, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5575, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6828 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6831 = _6828.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6831 * _6831, exp2((-9.27999973297119140625f) * ndv)) * _6831) + _6828.y)) + _6828.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6263 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6270 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6277 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6283 = dot(bx.xyz, d);\n    float _6287 = dot(by.xyz, d);\n    float _6291 = dot(bz.xyz, d);\n    float _6297;\n    if (_6283 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6297 = (1.0f - _6263) / _6283;\n    }\n    else\n    {\n        float _6311;\n        if (_6283 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6311 = ((-1.0f) - _6263) / _6283;\n        }\n        else\n        {\n            _6311 = 1000000015047466219876688855040.0f;\n        }\n        _6297 = _6311;\n    }\n    float tx = _6297;\n    float _6328;\n    if (_6287 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6328 = (1.0f - _6270) / _6287;\n    }\n    else\n    {\n        float _6341;\n        if (_6287 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6341 = ((-1.0f) - _6270) / _6287;\n        }\n        else\n        {\n            _6341 = 1000000015047466219876688855040.0f;\n        }\n        _6328 = _6341;\n    }\n    float ty = _6328;\n    float _6357;\n    if (_6291 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6357 = (1.0f - _6277) / _6291;\n    }\n    else\n    {\n        float _6370;\n        if (_6291 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6370 = ((-1.0f) - _6277) / _6291;\n        }\n        else\n        {\n            _6370 = 1000000015047466219876688855040.0f;\n        }\n        _6357 = _6370;\n    }\n    float _6382 = tx;\n    float _6385 = (_6382 > 0.0f) ? _6382 : 1000000015047466219876688855040.0f;\n    tx = _6385;\n    float _6386 = ty;\n    float _6389 = (_6386 > 0.0f) ? _6386 : 1000000015047466219876688855040.0f;\n    ty = _6389;\n    float _6399 = min(_6385, min(_6389, (_6357 > 0.0f) ? _6357 : 1000000015047466219876688855040.0f));\n    if (_6399 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6415 = (fa_world_pos + (d * _6399)) - posw.xyz;\n    float3 _6420;\n    if (dot(_6415, _6415) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6420 = normalize(_6415);\n    }\n    else\n    {\n        _6420 = d;\n    }\n    return _6420;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6096;\n    if (lv == 0)\n    {\n        _6096 = 0.0f;\n    }\n    else\n    {\n        _6096 = res + 2.0f;\n    }\n    float _6106;\n    if (lv == 0)\n    {\n        _6106 = 0.0f;\n    }\n    else\n    {\n        _6106 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6096, _6106)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6152;\n    if (res > 64.5f)\n    {\n        _6152 = 5.0f;\n    }\n    else\n    {\n        _6152 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6167 = clamp(rough, 0.0f, 1.0f) * (_6152 - 1.0f);\n    int _6174 = int(min(floor(_6167), _6152 - 2.0f));\n    float _6179 = _6167 - float(_6174);\n    float3 param = d;\n    float2 _6183 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6174;\n    float2 param_4 = _6183;\n    float3 _6193 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6179 < 0.00200000009499490261077880859375f)\n    {\n        return _6193;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6174 + 1;\n    float2 param_8 = _6183;\n    return lerp(_6193, fa_probe_level(param_5, param_6, param_7, param_8), _6179.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6446 = (1.0f - _763_fa_rpa_tile.w) - _763_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6450 = _6446 > 0.0005000000237487256526947021484375f;\n    bool _6456;\n    if (_6450)\n    {\n        _6456 = _763_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6456 = _6450;\n    }\n    if (_6456)\n    {\n        float _6462 = rough * rough;\n        float _6491 = 0.60000002384185791015625f * _6462;\n        outc = lerp(lerp(_763_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_763_fa_env_horizon.xyz, _763_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6462)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6491, 0.0500000007450580596923828125f + _6491, d.y).xxx), ((_763_fa_env_sky.xyz + _763_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6462 * 0.60000002384185791015625f).xxx) * _6446;\n    }\n    float4 _6555;\n    float4 _6576;\n    float4 _6590;\n    float4 _6604;\n    float4 _6618;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _763_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6446;\n        bool _6545;\n        if (_6450)\n        {\n            _6545 = _763_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6545 = _6450;\n        }\n        bool run = _6545;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6555 = _763_fa_rpa_tile;\n            }\n            else\n            {\n                _6555 = _763_fa_rpb_tile;\n            }\n            origin = _6555.xy;\n            res = _6555.z;\n            wgt = _6555.w;\n            run = _6555.w > 0.0f;\n            if (t == 1)\n            {\n                _6576 = _763_fa_rpa_pos;\n            }\n            else\n            {\n                _6576 = _763_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6590 = _763_fa_rpa_bx;\n            }\n            else\n            {\n                _6590 = _763_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6604 = _763_fa_rpa_by;\n            }\n            else\n            {\n                _6604 = _763_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6618 = _763_fa_rpa_bz;\n            }\n            else\n            {\n                _6618 = _763_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6576;\n                float4 param_2 = _6590;\n                float4 param_3 = _6604;\n                float4 param_4 = _6618;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7383 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7383, _7383) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7383), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7411;\n            if (L.aniso >= 0.0f)\n            {\n                _7411 = L.b;\n            }\n            else\n            {\n                _7411 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7411, v), _7411), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7442 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7442.x) + (L.f90.xxx * _7442.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7512 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7512.x) + _7512.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_763_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_763_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8379 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8383 = fa_xm_origin(param_1);\n    float2 _8389 = (uv * _8379) - 0.5f.xx;\n    float2 _8392 = frac(_8389);\n    float2 _8395 = floor(_8389);\n    float2 param_2 = _8379;\n    float2 param_3 = _8383;\n    float2 param_4 = _8395;\n    float2 param_5 = _8379;\n    float2 param_6 = _8383;\n    float2 param_7 = _8395 + float2(1.0f, 0.0f);\n    float2 param_8 = _8379;\n    float2 param_9 = _8383;\n    float2 param_10 = _8395 + float2(0.0f, 1.0f);\n    float2 param_11 = _8379;\n    float2 param_12 = _8383;\n    float2 param_13 = _8395 + 1.0f.xx;\n    float3 _8437 = _8392.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8437), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8437), _8392.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8456 = max(_763_fa_tr_b.w - 1.0f, 0.0f);\n    float _8460 = clamp(lod, 0.0f, _8456);\n    int _8464 = int(floor(_8460));\n    int param = _8464;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8474 = float(_8464);\n    float _8475 = _8460 - _8474;\n    bool _8477 = _8475 > 0.001000000047497451305389404296875f;\n    bool _8484;\n    if (_8477)\n    {\n        _8484 = _8474 < _8456;\n    }\n    else\n    {\n        _8484 = _8477;\n    }\n    if (_8484)\n    {\n        int param_2 = _8464 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8475.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8510 = fa_env_brdf(param, param_1);\n    float3 _8534 = ((1.0f.xxx - clamp((f0 * _8510.x) + (f90.xxx * _8510.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8534;\n    float _8540 = max(s.thickness, 0.0f);\n    bool _8545 = _8540 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8545)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8540);\n    }\n    bool _8570 = _763_fa_tr_a.w > 1.5f;\n    bool _8576;\n    if (_8570)\n    {\n        _8576 = _763_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8576 = _8570;\n    }\n    bool _8583;\n    if (!_8576)\n    {\n        _8583 = _763_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8583 = _8576;\n    }\n    if (_8583)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8598 = float4(fa_world_pos, 1.0f);\n    float _8603 = dot(_763_fa_ct_vpw, _8598);\n    float2 uv0 = 0.5f.xx;\n    if (_8603 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8621 = float2(dot(_763_fa_ct_vpx, _8598), dot(_763_fa_ct_vpy, _8598)) / _8603.xx;\n        float _8629;\n        if (_763_fa_ct_a.y > 0.5f)\n        {\n            _8629 = (_8621.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8629 = 0.5f - (_8621.y * 0.5f);\n        }\n        uv0 = float2((_8621.x * 0.5f) + 0.5f, _8629);\n    }\n    if (_763_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8650 = fa_xm_size(param_2);\n        float2 _8658 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8650);\n        if (fa_screen_tex.Load(int3(int2(_8658), 0)).w > 0.5f)\n        {\n            int _8678 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8700 = abs(dx) > _8678;\n                    bool _8708;\n                    if (!_8700)\n                    {\n                        _8708 = abs(dy) > _8678;\n                    }\n                    else\n                    {\n                        _8708 = _8700;\n                    }\n                    if (_8708)\n                    {\n                        continue;\n                    }\n                    float4 _8729 = fa_screen_tex.Load(int3(int2(clamp(_8658 + float2(float(dx), float(dy)), 0.0f.xx, _8650 - 1.0f.xx)), 0));\n                    if (_8729.w > 0.5f)\n                    {\n                        acc += _8729.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8534 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8545)\n    {\n        float4 _8777 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8540), 1.0f);\n        float _8782 = dot(_763_fa_ct_vpw, _8777);\n        uv = 0.5f.xx;\n        if (_8782 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8799 = float2(dot(_763_fa_ct_vpx, _8777), dot(_763_fa_ct_vpy, _8777)) / _8782.xx;\n            float _8807;\n            if (_763_fa_ct_a.y > 0.5f)\n            {\n                _8807 = (_8799.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8807 = 0.5f - (_8799.y * 0.5f);\n            }\n            uv = float2((_8799.x * 0.5f) + 0.5f, _8807);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_763_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2626_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2626_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4909 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4912;\n            if (_4909 == 0)\n            {\n                _4912 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4920;\n                if (_4909 == 1)\n                {\n                    _4920 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4928;\n                    if (_4909 == 2)\n                    {\n                        _4928 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4936;\n                        if (_4909 == 3)\n                        {\n                            _4936 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4946 = (_4909 == 4).xxx;\n                            _4936 = float3(_4946.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4946.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4946.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4928 = _4936;\n                    }\n                    _4920 = _4928;\n                }\n                _4912 = _4920;\n            }\n            paint = lerp(_4912, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4968 = int(_2626_fa_shadow_cfg.x + 0.5f);\n    float _4978 = dot(world - _2626_fa_shadow_eye.xyz, _2626_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4981 = _4968 > 0;\n    bool _4990;\n    if (_4981)\n    {\n        int param = _4968 - 1;\n        _4990 = _4978 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4990 = _4981;\n    }\n    if (_4990)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4994 = _4968 > 1;\n        bool _5001;\n        if (_4994)\n        {\n            _5001 = _4978 > _2626_fa_shadow_split.x;\n        }\n        else\n        {\n            _5001 = _4994;\n        }\n        if (_5001)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5005 = _4968 > 2;\n        bool _5012;\n        if (_5005)\n        {\n            _5012 = _4978 > _2626_fa_shadow_split.y;\n        }\n        else\n        {\n            _5012 = _5005;\n        }\n        if (_5012)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5016 = _4968 > 3;\n        bool _5023;\n        if (_5016)\n        {\n            _5023 = _4978 > _2626_fa_shadow_split.z;\n        }\n        else\n        {\n            _5023 = _5016;\n        }\n        if (_5023)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10234 = int2(frag) & int2(3, 3);\n    int _10237 = _10234.x;\n    int _10240 = _10234.y;\n    int _10241 = _10240 & 1;\n    int _10254 = _10240 >> 1;\n    return (float((4 * ((2 * ((_10237 & 1) ^ _10241)) + _10241)) + ((2 * ((_10237 >> 1) ^ _10254)) + _10254)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10277 = _763_fa_retro.z > 0.5f;\n    if (_10277)\n    {\n        float3 param = c;\n        float3 _10282 = fa_linear_to_srgb(param);\n        c = _10282;\n    }\n    float _10287 = exp2(_763_fa_retro.x) - 1.0f;\n    float _10292;\n    if (_763_fa_retro.y > 0.5f)\n    {\n        float _10302;\n        if (gl_FragCoord.x >= _763_fa_stereo_px.x)\n        {\n            _10302 = _763_fa_stereo_px.x;\n        }\n        else\n        {\n            _10302 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10302, 0.0f);\n        _10292 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10292 = 0.5f;\n    }\n    c = floor((c * _10287) + _10292.xxx) / _10287.xxx;\n    if (_10277)\n    {\n        float3 param_2 = c;\n        float3 _10332 = fa_srgb_to_linear(param_2);\n        c = _10332;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13086 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13086 = -_13086;\n    }\n    float2 param = fa_uv;\n    float2 _12145 = fa_retro_uv(param);\n    bool _12152 = _763_fa_stereo_px.x > 0.0f;\n    bool _12160;\n    if (_12152)\n    {\n        _12160 = gl_FragCoord.x >= _763_fa_stereo_px.x;\n    }\n    else\n    {\n        _12160 = _12152;\n    }\n    float4 _12161;\n    if (_12160)\n    {\n        _12161 = _763_fa_camera_pos_r;\n    }\n    else\n    {\n        _12161 = _763_fa_camera_pos;\n    }\n    float3 _12173 = normalize(_12161.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13099 = { fa_world_pos, _13086, fa_world_tangent, _12145, fa_vertex_color, _12173, gl_FrontFacing };\n    SurfaceInput param_2 = _13099;\n    Surface _12181 = fa_standard_surface(param_2);\n    float3 _13117 = _12181.albedo;\n    float _13118 = _12181.alpha;\n    float3 _13119 = _12181.normal;\n    float _13120 = _12181.metallic;\n    float _13121 = _12181.roughness;\n    float _13122 = _12181.occlusion;\n    float3 _13123 = _12181.emission;\n    float _13124 = _12181.clearcoat;\n    float _13125 = _12181.clearcoat_roughness;\n    float3 _13126 = _12181.sheen_color;\n    float _13127 = _12181.sheen_roughness;\n    float _13128 = _12181.anisotropy;\n    float _13129 = _12181.anisotropy_rotation;\n    float _13130 = _12181.specular;\n    float _13131 = _12181.ior;\n    float3 _13132 = _12181.specular_color;\n    float _13133 = _12181.transmission;\n    float _13134 = _12181.thickness;\n    float3 _13135 = _12181.attenuation_color;\n    float _13136 = _12181.attenuation_distance;\n    float _13137 = _12181.hair;\n    float _13138 = _12181.hair_shift;\n    float _13139 = _12181.hair_secondary_shift;\n    float3 _13140 = _12181.hair_secondary_color;\n    float _13141 = _12181.hair_wrap;\n    float2 _13142 = _12181.hair_flow;\n    SurfaceInput _13107 = { fa_world_pos, _13086, fa_world_tangent, _12145, fa_vertex_color, _12173, gl_FrontFacing };\n    SurfaceInput param_3 = _13107;\n    Surface param_4 = _12181;\n    surface(param_3, param_4);\n    _13117 = param_4.albedo;\n    _13118 = param_4.alpha;\n    _13119 = param_4.normal;\n    _13120 = param_4.metallic;\n    _13121 = param_4.roughness;\n    _13122 = param_4.occlusion;\n    _13123 = param_4.emission;\n    _13124 = param_4.clearcoat;\n    _13125 = param_4.clearcoat_roughness;\n    _13126 = param_4.sheen_color;\n    _13127 = param_4.sheen_roughness;\n    _13128 = param_4.anisotropy;\n    _13129 = param_4.anisotropy_rotation;\n    _13130 = param_4.specular;\n    _13131 = param_4.ior;\n    _13132 = param_4.specular_color;\n    _13133 = param_4.transmission;\n    _13134 = param_4.thickness;\n    _13135 = param_4.attenuation_color;\n    _13136 = param_4.attenuation_distance;\n    _13137 = param_4.hair;\n    _13138 = param_4.hair_shift;\n    _13139 = param_4.hair_secondary_shift;\n    _13140 = param_4.hair_secondary_color;\n    _13141 = param_4.hair_wrap;\n    _13142 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13086;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13117 = param_7;\n    _13119 = param_8;\n    if (_763_fa_emissive.w < 0.5f)\n    {\n        Surface _13248 = { _13117, _13118, _13119, _13120, _13121, _13122, _13123, _13124, _13125, _13126, _13127, _13128, _13129, _13130, _13131, _13132, _13133, _13134, _13135, _13136, _13137, _13138, _13139, _13140, _13141, _13142 };\n        Surface param_9 = _13248;\n        float3 param_10 = _13086;\n        fa_apply_weather(param_9, param_10);\n        _13117 = param_9.albedo;\n        _13118 = param_9.alpha;\n        _13119 = param_9.normal;\n        _13120 = param_9.metallic;\n        _13121 = param_9.roughness;\n        _13122 = param_9.occlusion;\n        _13123 = param_9.emission;\n        _13124 = param_9.clearcoat;\n        _13125 = param_9.clearcoat_roughness;\n        _13126 = param_9.sheen_color;\n        _13127 = param_9.sheen_roughness;\n        _13128 = param_9.anisotropy;\n        _13129 = param_9.anisotropy_rotation;\n        _13130 = param_9.specular;\n        _13131 = param_9.ior;\n        _13132 = param_9.specular_color;\n        _13133 = param_9.transmission;\n        _13134 = param_9.thickness;\n        _13135 = param_9.attenuation_color;\n        _13136 = param_9.attenuation_distance;\n        _13137 = param_9.hair;\n        _13138 = param_9.hair_shift;\n        _13139 = param_9.hair_secondary_shift;\n        _13140 = param_9.hair_secondary_color;\n        _13141 = param_9.hair_wrap;\n        _13142 = param_9.hair_flow;\n    }\n    float param_11 = _13118;\n    float _12220 = fa_alpha_clip(param_11);\n    _13118 = _12220;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_763_fa_emissive.w > 0.5f)\n    {\n        result = _13117;\n    }\n    else\n    {\n        float3 _12239 = normalize(_13119);\n        float _12246 = clamp(_13120, 0.0f, 1.0f);\n        float _12250 = clamp(_13121, 0.0500000007450580596923828125f, 1.0f);\n        float _12254 = _12250 * _12250;\n        float _12258 = _12254 * _12254;\n        float _12263 = max(dot(_12239, _12173), 9.9999997473787516355514526367188e-05f);\n        float _12269 = 1.0f - _12246;\n        float _12270 = clamp(_13133, 0.0f, 1.0f) * _12269;\n        float3 _12279 = (_13117 * _12269) * (1.0f - _12270);\n        float3 _12286 = lerp(0.039999999105930328369140625f.xxx, _13117, _12246.xxx);\n        float3 f0 = _12286;\n        SurfaceInput _13115 = { fa_world_pos, _13086, fa_world_tangent, _12145, fa_vertex_color, _12173, gl_FrontFacing };\n        SurfaceInput param_12 = _13115;\n        Surface _13301 = { _13117, _13118, _13119, _13120, _13121, _13122, _13123, _13124, _13125, _13126, _13127, _13128, _13129, _13130, _13131, _13132, _13133, _13134, _13135, _13136, _13137, _13138, _13139, _13140, _13141, _13142 };\n        Surface param_13 = _13301;\n        float3 param_14 = _12239;\n        float3 param_15 = _12173;\n        float param_16 = _12246;\n        float param_17 = _12250;\n        float3 param_18 = _12286;\n        FaLayers _12302 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _12239;\n        float3 lit = (fa_indirect_diffuse(param_19) * _12279) * _13122;\n        if (_12302.on)\n        {\n            lit *= _12302.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_763_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _12400;\n        float _12471;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_20 = ln;\n            int _12343 = fa_cl_light(param_20);\n            int param_21 = _12343;\n            if (fa_baked_keep(param_21) <= 0.0f)\n            {\n                continue;\n            }\n            bool _12357 = (_763_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _12364;\n            if (_12357)\n            {\n                int param_22 = _12343;\n                _12364 = !fa_light_looped(param_22);\n            }\n            else\n            {\n                _12364 = _12357;\n            }\n            if (_12364)\n            {\n                continue;\n            }\n            float3 sgn = _13086;\n            bool _12373 = _763_fa_leaf_a.x > 0.0f;\n            bool _12380;\n            if (_12373)\n            {\n                int param_23 = _12343;\n                _12380 = fa_light_type(param_23) < 2.5f;\n            }\n            else\n            {\n                _12380 = _12373;\n            }\n            if (_12380)\n            {\n                int param_24 = _12343;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _13086;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _12399;\n            if (_12302.on)\n            {\n                _12399 = _12302.coat > 0.0f;\n            }\n            else\n            {\n                _12399 = _12302.on;\n            }\n            if (_12399)\n            {\n                _12400 = _12302.nc;\n            }\n            else\n            {\n                _12400 = _12239;\n            }\n            bool _12420;\n            if (!_12373)\n            {\n                _12420 = _12302.on && _12302.hair_on;\n            }\n            else\n            {\n                _12420 = _12373;\n            }\n            int param_27 = _12343;\n            float3 param_28 = fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _12239;\n            float3 param_31 = _12400;\n            bool param_32 = _12420;\n            LightSample _12435 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _12442 = dot(_12239, _12435.direction);\n            float _12443 = max(_12442, 0.0f);\n            float _12449 = _12435.attenuation * _12435.shadow;\n            float3 _12454 = normalize(_12435.direction + _12173);\n            float _12459 = max(dot(_12239, _12454), 0.0f);\n            float _12464 = max(dot(_12173, _12454), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_12302.on)\n                {\n                    _12471 = _12302.f90;\n                }\n                else\n                {\n                    _12471 = 1.0f;\n                }\n                int param_33 = _12343;\n                float3 param_34 = fa_world_pos;\n                float3 param_35 = _12239;\n                float3 param_36 = _12173;\n                float3 param_37 = _12279;\n                float3 param_38 = f0;\n                float param_39 = _12471;\n                float param_40 = _12250;\n                float param_41 = _12263;\n                float param_42 = _12449;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_12302.on)\n                {\n                    FaLayers param_43 = _12302;\n                    float3 param_44 = area;\n                    int param_45 = _12343;\n                    float3 param_46 = _12239;\n                    float3 param_47 = _12173;\n                    float3 param_48 = _12435.direction;\n                    float param_49 = _12263;\n                    float param_50 = _12449;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_12302.on)\n                {\n                    FaLayers param_51 = _12302;\n                    float3 param_52 = _12279;\n                    float3 param_53 = f0;\n                    float3 param_54 = _12239;\n                    float3 param_55 = _12173;\n                    float3 param_56 = _12435.direction;\n                    float3 param_57 = _12454;\n                    float param_58 = _12443;\n                    float param_59 = _12263;\n                    float param_60 = _12459;\n                    float param_61 = _12464;\n                    float param_62 = _12254;\n                    float param_63 = _12258;\n                    int param_64 = _12343;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _12449));\n                }\n                else\n                {\n                    float _12575 = ((_12459 * _12459) * (_12258 - 1.0f)) + 1.0f;\n                    int param_65 = _12343;\n                    lit += (((_12279 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _12464, 5.0f))) * (((_12258 / ((3.1415927410125732421875f * _12575) * _12575)) * (0.5f / max(lerp((2.0f * _12443) * _12263, _12443 + _12263, _12254), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _12443))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_12443 * _12449));\n                }\n            }\n            if (_12373 && (!fa_light_is_area))\n            {\n                float _12643 = clamp(-_12442, 0.0f, 1.0f);\n                if (_12643 > 0.0f)\n                {\n                    int param_66 = _12343;\n                    lit += (((_12279 * _763_fa_leaf_b.xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_12449 * _12643) * pow(clamp(dot(_12173, -_12435.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _763_fa_leaf_a.y)) * _763_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_763_fa_gi_px.z > 0.5f)\n        {\n            float3 param_67 = fa_world_pos;\n            float3 param_68 = _12279;\n            float3 param_69 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _12695 = fa_rt_many(param_67, param_68, param_69);\n            lit += _12695;\n        }\n        FaLayers param_70 = _12302;\n        float3 param_71 = _12239;\n        float3 param_72 = _12173;\n        float3 param_73 = f0;\n        float param_74 = _12250;\n        float param_75 = _13122;\n        lit += fa_layers_ibl(param_70, param_71, param_72, param_73, param_74, param_75);\n        if (_12270 > 0.0f)\n        {\n            float _12720;\n            if (_12302.on)\n            {\n                _12720 = _12302.f90;\n            }\n            else\n            {\n                _12720 = 1.0f;\n            }\n            float _12728;\n            if (_12302.on)\n            {\n                _12728 = _12302.base_scale;\n            }\n            else\n            {\n                _12728 = 1.0f;\n            }\n            Surface _13328 = { _13117, _13118, _13119, _13120, _13121, _13122, _13123, _13124, _13125, _13126, _13127, _13128, _13129, _13130, _13131, _13132, _13133, _13134, _13135, _13136, _13137, _13138, _13139, _13140, _13141, _13142 };\n            Surface param_76 = _13328;\n            float3 param_77 = _12239;\n            float3 param_78 = _12173;\n            float param_79 = _12250;\n            float3 param_80 = f0;\n            float param_81 = _12720;\n            float param_82 = _12728;\n            float param_83 = _12270;\n            float param_84 = fa_tr_blend;\n            float3 _12752 = fa_transmitted(param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83, param_84);\n            fa_tr_blend = param_84;\n            lit += _12752;\n        }\n        result = lit;\n    }\n    float3 _12759 = result;\n    float3 _12760 = _12759 + _13123;\n    result = _12760;\n    float3 param_85 = _12760;\n    float3 param_86 = fa_world_pos;\n    result = fa_shadow_debug(param_85, param_86);\n    bool _12769 = _763_fa_fog.w > 0.0f;\n    bool _12776;\n    if (!_12769)\n    {\n        _12776 = _763_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12776 = _12769;\n    }\n    if (_12776)\n    {\n        bool _12792;\n        if (_12152)\n        {\n            _12792 = gl_FragCoord.x >= _763_fa_stereo_px.x;\n        }\n        else\n        {\n            _12792 = _12152;\n        }\n        float4 _12793;\n        if (_12792)\n        {\n            _12793 = _763_fa_camera_pos_r;\n        }\n        else\n        {\n            _12793 = _763_fa_camera_pos;\n        }\n        float3 _12803 = fa_world_pos - _12793.xyz;\n        float _12809 = dot(_12803, _763_fa_fog_c.xyz);\n        bool _12813 = _763_fa_fog_c.w > 0.5f;\n        float _12814;\n        if (_12813)\n        {\n            _12814 = _12809;\n        }\n        else\n        {\n            _12814 = length(_12803);\n        }\n        float _12826 = _12814 - _763_fa_fog_b.x;\n        if (_12826 > 0.0f)\n        {\n            float _12835 = _763_fa_fog.w * _12826;\n            float tau = _12835 * _12835;\n            if (_763_fa_fog_b.y > 0.0f)\n            {\n                float _12851;\n                if (_12813)\n                {\n                    _12851 = fa_world_pos.y - (_763_fa_fog_c.y * _12809);\n                }\n                else\n                {\n                    bool _12871;\n                    if (_12152)\n                    {\n                        _12871 = gl_FragCoord.x >= _763_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12871 = _12152;\n                    }\n                    float4 _12872;\n                    if (_12871)\n                    {\n                        _12872 = _763_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12872 = _763_fa_camera_pos;\n                    }\n                    _12851 = _12872.y;\n                }\n                float _12891 = lerp(_12851, fa_world_pos.y, clamp(_763_fa_fog_b.x / _12814, 0.0f, 1.0f));\n                float _12895 = fa_world_pos.y - _12891;\n                float _12900 = _12891 - _763_fa_fog_b.z;\n                float _12905 = fa_world_pos.y - _763_fa_fog_b.z;\n                bool _12908 = _12900 <= 0.0f;\n                bool _12909 = !_12908;\n                bool _12915;\n                if (_12909)\n                {\n                    _12915 = _763_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12915 = _12908;\n                }\n                float _12916;\n                if (_12915)\n                {\n                    _12916 = _763_fa_fog_b.y;\n                }\n                else\n                {\n                    _12916 = _763_fa_fog_b.y * exp(-min(_763_fa_fog_b.w * _12900, 80.0f));\n                }\n                bool _12943;\n                if (_12909)\n                {\n                    _12943 = _763_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12943 = _12908;\n                }\n                float _12944;\n                if (_12943)\n                {\n                    _12944 = _763_fa_fog_b.y * _12900;\n                }\n                else\n                {\n                    _12944 = (_763_fa_fog_b.y * (1.0f - exp(-min(_763_fa_fog_b.w * _12900, 80.0f)))) / _763_fa_fog_b.w;\n                }\n                bool _12969 = _12905 <= 0.0f;\n                bool _12976;\n                if (!_12969)\n                {\n                    _12976 = _763_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12976 = _12969;\n                }\n                float _12977;\n                if (_12976)\n                {\n                    _12977 = _763_fa_fog_b.y * _12905;\n                }\n                else\n                {\n                    _12977 = (_763_fa_fog_b.y * (1.0f - exp(-min(_763_fa_fog_b.w * _12905, 80.0f)))) / _763_fa_fog_b.w;\n                }\n                float _13004;\n                if (abs(_12895) < 0.001000000047497451305389404296875f)\n                {\n                    _13004 = _12916;\n                }\n                else\n                {\n                    _13004 = (_12977 - _12944) / _12895;\n                }\n                tau += (_12826 * max(_13004, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_763_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12814 - _763_fa_retro_b.x) / max(_763_fa_retro_b.y - _763_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _763_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13057 = 1.0f - fa_tr_blend;\n        result /= _13057.xxx;\n        _13118 *= _13057;\n    }\n    if (_763_fa_retro.x > 0.0f)\n    {\n        float3 param_87 = result;\n        float3 _13074 = fa_retro_depth(param_87);\n        result = _13074;\n    }\n    fa_frag_color = float4(result, _13118);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_763",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2626",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10156",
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
            "inst_name": "_763",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2626",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10156",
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
            "inst_name": "_763",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2626",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10156",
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
            "inst_name": "_763",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2626",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10156",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _154_fa_camera_pos : packoffset(c0);\n    float4 _154_fa_ambient : packoffset(c1);\n    float4 _154_fa_base_color : packoffset(c2);\n    float4 _154_fa_emissive : packoffset(c3);\n    float4 _154_fa_model_emissive : packoffset(c4);\n    float4 _154_fa_pbr : packoffset(c5);\n    float4 _154_fa_maps : packoffset(c6);\n    float4 _154_fa_fog : packoffset(c7);\n    float4 _154_fa_fog_b : packoffset(c8);\n    float4 _154_fa_fog_c : packoffset(c9);\n    float4 _154_fa_counts : packoffset(c10);\n    float4 _154_fa_env_sky : packoffset(c11);\n    float4 _154_fa_env_horizon : packoffset(c12);\n    float4 _154_fa_time : packoffset(c13);\n    float4 _154_fa_cl_vpx : packoffset(c14);\n    float4 _154_fa_cl_vpy : packoffset(c15);\n    float4 _154_fa_cl_vpw : packoffset(c16);\n    float4 _154_fa_cl_fwd : packoffset(c17);\n    float4 _154_fa_cl_grid : packoffset(c18);\n    float4 _154_fa_cl_info : packoffset(c19);\n    float4 _154_fa_layers_a : packoffset(c20);\n    float4 _154_fa_layers_b : packoffset(c21);\n    float4 _154_fa_layers_c : packoffset(c22);\n    float4 _154_fa_layers_d : packoffset(c23);\n    float4 _154_fa_ct_a : packoffset(c24);\n    float4 _154_fa_ct_b : packoffset(c25);\n    float4 _154_fa_ct_vpx : packoffset(c26);\n    float4 _154_fa_ct_vpy : packoffset(c27);\n    float4 _154_fa_ct_vpw : packoffset(c28);\n    float4 _154_fa_ct_fwd : packoffset(c29);\n    float4 _154_fa_tr_a : packoffset(c30);\n    float4 _154_fa_tr_b : packoffset(c31);\n    float4 _154_fa_probe_sh[9] : packoffset(c32);\n    float4 _154_fa_atlas : packoffset(c41);\n    float4 _154_fa_rpa_tile : packoffset(c42);\n    float4 _154_fa_rpa_pos : packoffset(c43);\n    float4 _154_fa_rpa_bx : packoffset(c44);\n    float4 _154_fa_rpa_by : packoffset(c45);\n    float4 _154_fa_rpa_bz : packoffset(c46);\n    float4 _154_fa_rpb_tile : packoffset(c47);\n    float4 _154_fa_rpb_pos : packoffset(c48);\n    float4 _154_fa_rpb_bx : packoffset(c49);\n    float4 _154_fa_rpb_by : packoffset(c50);\n    float4 _154_fa_rpb_bz : packoffset(c51);\n    float4 _154_fa_gi : packoffset(c52);\n    float4 _154_fa_gi_px : packoffset(c53);\n    float4 _154_fa_retro : packoffset(c54);\n    float4 _154_fa_retro_b : packoffset(c55);\n    float4 _154_fa_layers_e : packoffset(c56);\n    float4 _154_fa_layers_f : packoffset(c57);\n    float4 _154_fa_leaf_a : packoffset(c58);\n    float4 _154_fa_leaf_b : packoffset(c59);\n    float4 _154_fa_weather : packoffset(c60);\n    float4 _154_fa_weather2 : packoffset(c61);\n    float4 _154_fa_weather3 : packoffset(c62);\n    float4 _154_fa_weather4 : packoffset(c63);\n    float4 _154_fa_camera_pos_r : packoffset(c64);\n    float4 _154_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _209_alphaCutoff : packoffset(c0);\n    float _209_fa_pad0 : packoffset(c0.y);\n    float _209_fa_pad1 : packoffset(c0.z);\n    float _209_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _286;\n    if (_154_fa_retro_b.z > 0.5f)\n    {\n        _286 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _286 = uv;\n    }\n    return _286;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _269 = fa_linear_to_srgb(param);\n        c = _269;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _278 = fa_srgb_to_linear(param_1);\n            c = _278;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _75;\n    if (i.front_facing)\n    {\n        _75 = i.world_normal;\n    }\n    else\n    {\n        _75 = -i.world_normal;\n    }\n    float3 _100 = normalize(i.world_tangent.xyz - (_75 * dot(_75, i.world_tangent.xyz)));\n    float3 _128 = normalize(((_100 * m.x) + ((cross(_75, _100) * i.world_tangent.w) * m.y)) + (_75 * m.z));\n    float3 _131;\n    if (i.front_facing)\n    {\n        _131 = _128;\n    }\n    else\n    {\n        _131 = -_128;\n    }\n    return _131;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _154_fa_env_horizon.w);\n    float param = _154_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _336 = fa_tex_fix(param_2, param_3);\n    float4 _1052 = base_t;\n    _1052.x = _336.x;\n    _1052.y = _336.y;\n    _1052.z = _336.z;\n    base_t = _1052;\n    float4 _352 = (_1052 * _154_fa_base_color) * i.vertex_color;\n    float3 _995 = i.world_normal;\n    float2 _1018 = 0.0f.xx;\n    if (_154_fa_maps.z > 0.5f)\n    {\n        float param_4 = _154_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _154_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _390 = fa_tex_fix(param_6, param_7);\n        float3 m = (_390 * 2.0f) - 1.0f.xxx;\n        bool _398 = _154_fa_layers_f.w > 0.5f;\n        bool _405;\n        if (_398)\n        {\n            _405 = _154_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _405 = _398;\n        }\n        if (_405)\n        {\n            _1018 = m.xy;\n        }\n        else\n        {\n            float3 _414 = m;\n            float2 _416 = _414.xy * _154_fa_maps.x;\n            float3 _1060 = _414;\n            _1060.x = _416.x;\n            _1060.y = _416.y;\n            m = _1060;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1060;\n            _995 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _154_fa_env_horizon.w);\n    float param_10 = _154_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _447 = fa_tex_fix(param_12, param_13);\n    float4 _1063 = mrt;\n    _1063.x = _447.x;\n    _1063.y = _447.y;\n    _1063.z = _447.z;\n    mrt = _1063;\n    float4 _479 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _154_fa_env_horizon.w);\n    float param_14 = _154_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _479.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _491 = fa_tex_fix(param_16, param_17);\n    float param_18 = _154_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _154_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _523 = fa_tex_fix(param_20, param_21);\n    float _1000 = _154_fa_layers_a.x;\n    float _1001 = _154_fa_layers_a.y;\n    float _1004 = _154_fa_layers_a.z;\n    float _1003 = _154_fa_layers_b.w;\n    float _1006 = _154_fa_layers_c.x;\n    if (_154_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_154_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1000 *= _491.y;\n            _1001 *= _491.z;\n            _1003 *= _479.w;\n        }\n        if (_154_fa_layers_c.z > 1.5f)\n        {\n            _1004 *= mrt.x;\n            _1006 *= mrt.w;\n        }\n    }\n    Surface _1045 = { _352.xyz, _352.w, _995, clamp(_154_fa_pbr.x * _447.z, 0.0f, 1.0f), clamp(_154_fa_pbr.y * _447.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_154_fa_maps.y * (_491.x - 1.0f)), _154_fa_emissive.xyz + (_154_fa_model_emissive.xyz * _523), _1000, _1001, _154_fa_layers_b.xyz, _1003, _1004, _154_fa_layers_a.w, _1006, _154_fa_layers_c.y, _154_fa_layers_d.xyz, _154_fa_tr_a.x, _154_fa_tr_a.y, _154_fa_tr_b.xyz, _154_fa_tr_a.z, _154_fa_layers_e.x, _154_fa_layers_e.y, _154_fa_layers_e.z, _154_fa_layers_f.xyz, _154_fa_layers_e.w, _1018 };\n    return _1045;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _209_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _160;\n    if (gl_FragCoord.x >= _154_fa_stereo_px.x)\n    {\n        _160 = _154_fa_stereo_px.x;\n    }\n    else\n    {\n        _160 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_160, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_154_fa_gi.w != 0.0f)\n    {\n        float _188 = fa_dither_noise();\n        bool _191;\n        if (_154_fa_gi.w > 0.0f)\n        {\n            _191 = _188 >= _154_fa_gi.w;\n        }\n        else\n        {\n            _191 = _188 < (-_154_fa_gi.w);\n        }\n        if (_191)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _866 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _866 = -_866;\n    }\n    float2 param = fa_uv;\n    float2 _693 = fa_retro_uv(param);\n    bool _700 = _154_fa_stereo_px.x > 0.0f;\n    bool _708;\n    if (_700)\n    {\n        _708 = gl_FragCoord.x >= _154_fa_stereo_px.x;\n    }\n    else\n    {\n        _708 = _700;\n    }\n    float4 _709;\n    if (_708)\n    {\n        _709 = _154_fa_camera_pos_r;\n    }\n    else\n    {\n        _709 = _154_fa_camera_pos;\n    }\n    float3 _722 = normalize(_709.xyz - fa_world_pos);\n    SurfaceInput _879 = { fa_world_pos, _866, fa_world_tangent, _693, fa_vertex_color, _722, gl_FrontFacing };\n    SurfaceInput param_1 = _879;\n    Surface _727 = fa_standard_surface(param_1);\n    float3 _890 = _727.normal;\n    SurfaceInput _887 = { fa_world_pos, _866, fa_world_tangent, _693, fa_vertex_color, _722, gl_FrontFacing };\n    SurfaceInput param_2 = _887;\n    Surface param_3 = _727;\n    surface(param_2, param_3);\n    _890 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _737 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _743 = normalize(_890);\n    float3 _758 = normalize(float3(dot(fa_pre_r0, _743), dot(fa_pre_r1, _743), dot(fa_pre_r2, _743)));\n    float _770 = _758.z;\n    float2 e = _758.xy / ((abs(_758.x) + abs(_758.y)) + abs(_770)).xx;\n    if (_770 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _813 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _820;\n    if (_813)\n    {\n        _820 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _820 = _813;\n    }\n    if (_820)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_154",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_209",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_209",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_209",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_209",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n    float4 _162_fa_wind_a : packoffset(c14);\n    float4 _162_fa_wind_b : packoffset(c15);\n    row_major float4x4 _162_fa_view_proj_r : packoffset(c16);\n    float4 _162_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _326 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _326;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _309 = _264.world_pos;\n    fa_world_pos = _309;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_309, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _223_fa_camera_pos : packoffset(c0);\n    float4 _223_fa_ambient : packoffset(c1);\n    float4 _223_fa_base_color : packoffset(c2);\n    float4 _223_fa_emissive : packoffset(c3);\n    float4 _223_fa_model_emissive : packoffset(c4);\n    float4 _223_fa_pbr : packoffset(c5);\n    float4 _223_fa_maps : packoffset(c6);\n    float4 _223_fa_fog : packoffset(c7);\n    float4 _223_fa_fog_b : packoffset(c8);\n    float4 _223_fa_fog_c : packoffset(c9);\n    float4 _223_fa_counts : packoffset(c10);\n    float4 _223_fa_env_sky : packoffset(c11);\n    float4 _223_fa_env_horizon : packoffset(c12);\n    float4 _223_fa_time : packoffset(c13);\n    float4 _223_fa_cl_vpx : packoffset(c14);\n    float4 _223_fa_cl_vpy : packoffset(c15);\n    float4 _223_fa_cl_vpw : packoffset(c16);\n    float4 _223_fa_cl_fwd : packoffset(c17);\n    float4 _223_fa_cl_grid : packoffset(c18);\n    float4 _223_fa_cl_info : packoffset(c19);\n    float4 _223_fa_layers_a : packoffset(c20);\n    float4 _223_fa_layers_b : packoffset(c21);\n    float4 _223_fa_layers_c : packoffset(c22);\n    float4 _223_fa_layers_d : packoffset(c23);\n    float4 _223_fa_ct_a : packoffset(c24);\n    float4 _223_fa_ct_b : packoffset(c25);\n    float4 _223_fa_ct_vpx : packoffset(c26);\n    float4 _223_fa_ct_vpy : packoffset(c27);\n    float4 _223_fa_ct_vpw : packoffset(c28);\n    float4 _223_fa_ct_fwd : packoffset(c29);\n    float4 _223_fa_tr_a : packoffset(c30);\n    float4 _223_fa_tr_b : packoffset(c31);\n    float4 _223_fa_probe_sh[9] : packoffset(c32);\n    float4 _223_fa_atlas : packoffset(c41);\n    float4 _223_fa_rpa_tile : packoffset(c42);\n    float4 _223_fa_rpa_pos : packoffset(c43);\n    float4 _223_fa_rpa_bx : packoffset(c44);\n    float4 _223_fa_rpa_by : packoffset(c45);\n    float4 _223_fa_rpa_bz : packoffset(c46);\n    float4 _223_fa_rpb_tile : packoffset(c47);\n    float4 _223_fa_rpb_pos : packoffset(c48);\n    float4 _223_fa_rpb_bx : packoffset(c49);\n    float4 _223_fa_rpb_by : packoffset(c50);\n    float4 _223_fa_rpb_bz : packoffset(c51);\n    float4 _223_fa_gi : packoffset(c52);\n    float4 _223_fa_gi_px : packoffset(c53);\n    float4 _223_fa_retro : packoffset(c54);\n    float4 _223_fa_retro_b : packoffset(c55);\n    float4 _223_fa_layers_e : packoffset(c56);\n    float4 _223_fa_layers_f : packoffset(c57);\n    float4 _223_fa_leaf_a : packoffset(c58);\n    float4 _223_fa_leaf_b : packoffset(c59);\n    float4 _223_fa_weather : packoffset(c60);\n    float4 _223_fa_weather2 : packoffset(c61);\n    float4 _223_fa_weather3 : packoffset(c62);\n    float4 _223_fa_weather4 : packoffset(c63);\n    float4 _223_fa_camera_pos_r : packoffset(c64);\n    float4 _223_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _751_alphaCutoff : packoffset(c0);\n    float _751_fa_pad0 : packoffset(c0.y);\n    float _751_fa_pad1 : packoffset(c0.z);\n    float _751_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_hash_pos;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _181 = fa_linear_to_srgb(param);\n        c = _181;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _190 = fa_srgb_to_linear(param_1);\n            c = _190;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _66;\n    if (i.front_facing)\n    {\n        _66 = i.world_normal;\n    }\n    else\n    {\n        _66 = -i.world_normal;\n    }\n    float3 _91 = normalize(i.world_tangent.xyz - (_66 * dot(_66, i.world_tangent.xyz)));\n    float3 _119 = normalize(((_91 * m.x) + ((cross(_66, _91) * i.world_tangent.w) * m.y)) + (_66 * m.z));\n    float3 _122;\n    if (i.front_facing)\n    {\n        _122 = _119;\n    }\n    else\n    {\n        _122 = -_119;\n    }\n    return _122;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _223_fa_env_horizon.w);\n    float param = _223_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _239 = fa_tex_fix(param_2, param_3);\n    float4 _978 = base_t;\n    _978.x = _239.x;\n    _978.y = _239.y;\n    _978.z = _239.z;\n    base_t = _978;\n    float4 _255 = (_978 * _223_fa_base_color) * i.vertex_color;\n    float3 _927 = i.world_normal;\n    float2 _950 = 0.0f.xx;\n    if (_223_fa_maps.z > 0.5f)\n    {\n        float param_4 = _223_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _223_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _294 = fa_tex_fix(param_6, param_7);\n        float3 m = (_294 * 2.0f) - 1.0f.xxx;\n        bool _302 = _223_fa_layers_f.w > 0.5f;\n        bool _309;\n        if (_302)\n        {\n            _309 = _223_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _309 = _302;\n        }\n        if (_309)\n        {\n            _950 = m.xy;\n        }\n        else\n        {\n            float3 _318 = m;\n            float2 _320 = _318.xy * _223_fa_maps.x;\n            float3 _986 = _318;\n            _986.x = _320.x;\n            _986.y = _320.y;\n            m = _986;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _986;\n            _927 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _223_fa_env_horizon.w);\n    float param_10 = _223_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _351 = fa_tex_fix(param_12, param_13);\n    float4 _989 = mrt;\n    _989.x = _351.x;\n    _989.y = _351.y;\n    _989.z = _351.z;\n    mrt = _989;\n    float4 _383 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _223_fa_env_horizon.w);\n    float param_14 = _223_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _383.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _395 = fa_tex_fix(param_16, param_17);\n    float param_18 = _223_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _223_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _427 = fa_tex_fix(param_20, param_21);\n    float _932 = _223_fa_layers_a.x;\n    float _933 = _223_fa_layers_a.y;\n    float _936 = _223_fa_layers_a.z;\n    float _935 = _223_fa_layers_b.w;\n    float _938 = _223_fa_layers_c.x;\n    if (_223_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_223_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _932 *= _395.y;\n            _933 *= _395.z;\n            _935 *= _383.w;\n        }\n        if (_223_fa_layers_c.z > 1.5f)\n        {\n            _936 *= mrt.x;\n            _938 *= mrt.w;\n        }\n    }\n    Surface _977 = { _255.xyz, _255.w, _927, clamp(_223_fa_pbr.x * _351.z, 0.0f, 1.0f), clamp(_223_fa_pbr.y * _351.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_223_fa_maps.y * (_395.x - 1.0f)), _223_fa_emissive.xyz + (_223_fa_model_emissive.xyz * _427), _932, _933, _223_fa_layers_b.xyz, _935, _936, _223_fa_layers_a.w, _938, _223_fa_layers_c.y, _223_fa_layers_d.xyz, _223_fa_tr_a.x, _223_fa_tr_a.y, _223_fa_tr_b.xyz, _223_fa_tr_a.z, _223_fa_layers_e.x, _223_fa_layers_e.y, _223_fa_layers_e.z, _223_fa_layers_f.xyz, _223_fa_layers_e.w, _950 };\n    return _977;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat fa_shadow_hash3(inout float3 p)\n{\n    p = frac(p * 0.103100001811981201171875f);\n    p += dot(p, p.zyx + 31.31999969482421875f.xxx).xxx;\n    return frac((p.x + p.y) * p.z);\n}\n\nfloat fa_shadow_threshold()\n{\n    float3 _588 = ddx(fa_hash_pos);\n    float3 _591 = ddy(fa_hash_pos);\n    float _596 = log2(max(max(length(_588), length(_591)), 9.9999999747524270787835121154785e-07f));\n    float _599 = frac(_596);\n    float3 _608 = fa_hash_pos * exp2(-floor(_596));\n    float3 param = floor(_608 + 0.37000000476837158203125f.xxx);\n    float _614 = fa_shadow_hash3(param);\n    float3 param_1 = floor((_608 * 0.5f) + 0.37000000476837158203125f.xxx);\n    float _623 = fa_shadow_hash3(param_1);\n    float _625 = lerp(_614, _623, _599);\n    float _632 = clamp(min(_599, 1.0f - _599), 9.9999997473787516355514526367188e-05f, 0.5f);\n    if (_625 < _632)\n    {\n        return (_625 * _625) / ((2.0f * _632) * (1.0f - _632));\n    }\n    float _650 = 1.0f - _632;\n    if (_625 < _650)\n    {\n        return (_625 - (0.5f * _632)) / _650;\n    }\n    float _663 = 1.0f - _625;\n    return 1.0f - ((_663 * _663) / ((2.0f * _632) * _650));\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _798 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _798 = -_798;\n    }\n    bool _712 = _223_fa_stereo_px.x > 0.0f;\n    bool _722;\n    if (_712)\n    {\n        _722 = gl_FragCoord.x >= _223_fa_stereo_px.x;\n    }\n    else\n    {\n        _722 = _712;\n    }\n    float4 _723;\n    if (_722)\n    {\n        _723 = _223_fa_camera_pos_r;\n    }\n    else\n    {\n        _723 = _223_fa_camera_pos;\n    }\n    float3 _736 = normalize(_723.xyz - fa_world_pos);\n    SurfaceInput _811 = { fa_world_pos, _798, fa_world_tangent, fa_uv, fa_vertex_color, _736, gl_FrontFacing };\n    SurfaceInput param = _811;\n    Surface _741 = fa_standard_surface(param);\n    float _821 = _741.alpha;\n    SurfaceInput _819 = { fa_world_pos, _798, fa_world_tangent, fa_uv, fa_vertex_color, _736, gl_FrontFacing };\n    SurfaceInput param_1 = _819;\n    Surface param_2 = _741;\n    surface(param_1, param_2);\n    _821 = param_2.alpha;\n    float threshold = _751_alphaCutoff;\n    float _755 = fa_shadow_threshold();\n    if (_223_fa_layers_c.w > 1.5f)\n    {\n        threshold += ((((_755 * 0.99800002574920654296875f) + (-0.499000012874603271484375f)) * 2.0f) * min(_751_alphaCutoff, 1.0f - _751_alphaCutoff));\n    }\n    if (_821 < threshold)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_hash_pos = stage_input.fa_hash_pos;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_162",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_223",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_751",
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
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _192_fa_view_proj : packoffset(c0);\n    row_major float4x4 _192_fa_light_vp : packoffset(c4);\n    float4 _192_fa_uv_scale : packoffset(c8);\n    float4 _192_fa_time : packoffset(c9);\n    float4 _192_fa_lm_so : packoffset(c10);\n    float4 _192_fa_retro : packoffset(c11);\n    float4 _192_fa_weather : packoffset(c12);\n    float4 _192_fa_weather2 : packoffset(c13);\n    float4 _192_fa_wind_a : packoffset(c14);\n    float4 _192_fa_wind_b : packoffset(c15);\n    row_major float4x4 _192_fa_view_proj_r : packoffset(c16);\n    float4 _192_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _257_fa_skin_info : packoffset(c0);\n    float4 _257_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(_257_fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexIndex >= _290)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexIndex) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _642 = { mul(float4(position, 1.0f), model).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _642;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _625 = _580.world_pos;\n    fa_world_pos = _625;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_625, 1.0f), _192_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_192",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_257",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_223",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_751",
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
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _181_fa_view_proj : packoffset(c0);\n    row_major float4x4 _181_fa_light_vp : packoffset(c4);\n    float4 _181_fa_uv_scale : packoffset(c8);\n    float4 _181_fa_time : packoffset(c9);\n    float4 _181_fa_lm_so : packoffset(c10);\n    float4 _181_fa_retro : packoffset(c11);\n    float4 _181_fa_weather : packoffset(c12);\n    float4 _181_fa_weather2 : packoffset(c13);\n    float4 _181_fa_wind_a : packoffset(c14);\n    float4 _181_fa_wind_b : packoffset(c15);\n    row_major float4x4 _181_fa_view_proj_r : packoffset(c16);\n    float4 _181_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _268_fa_skin_info : packoffset(c0);\n    float4 _268_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_268_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _282 = int(_268_fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = asfloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0f) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0f)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0f))\n        {\n            float4 _415 = total.xxxx;\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _628 = { mul(float4(position, 1.0f), model).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _628;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_543, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _611 = _566.world_pos;\n    fa_world_pos = _611;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_611, 1.0f), _181_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_181",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_268",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_223",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_751",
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
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _207_fa_view_proj : packoffset(c0);\n    row_major float4x4 _207_fa_light_vp : packoffset(c4);\n    float4 _207_fa_uv_scale : packoffset(c8);\n    float4 _207_fa_time : packoffset(c9);\n    float4 _207_fa_lm_so : packoffset(c10);\n    float4 _207_fa_retro : packoffset(c11);\n    float4 _207_fa_weather : packoffset(c12);\n    float4 _207_fa_weather2 : packoffset(c13);\n    float4 _207_fa_wind_a : packoffset(c14);\n    float4 _207_fa_wind_b : packoffset(c15);\n    row_major float4x4 _207_fa_view_proj_r : packoffset(c16);\n    float4 _207_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _294_fa_skin_info : packoffset(c0);\n    float4 _294_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_294_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _308 = int(_294_fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = asfloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0f) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0f)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0f))\n        {\n            float4 _441 = total.xxxx;\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(_294_fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexIndex >= _549)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexIndex) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _911 = { mul(float4(position, 1.0f), model).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _911;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_810, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _894 = _849.world_pos;\n    fa_world_pos = _894;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_894, 1.0f), _207_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_207",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_294",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_223",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_751",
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
      "fsFrom": "shadow"
    }
  }
}
