{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "2d01da40cd2c9fc7f3dc66668b994ec1dac2aee589e74b3bc8c809f65e18e567",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6334[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _678_fa_camera_pos : packoffset(c0);\n    float4 _678_fa_ambient : packoffset(c1);\n    float4 _678_fa_base_color : packoffset(c2);\n    float4 _678_fa_emissive : packoffset(c3);\n    float4 _678_fa_model_emissive : packoffset(c4);\n    float4 _678_fa_pbr : packoffset(c5);\n    float4 _678_fa_maps : packoffset(c6);\n    float4 _678_fa_fog : packoffset(c7);\n    float4 _678_fa_fog_b : packoffset(c8);\n    float4 _678_fa_fog_c : packoffset(c9);\n    float4 _678_fa_counts : packoffset(c10);\n    float4 _678_fa_env_sky : packoffset(c11);\n    float4 _678_fa_env_horizon : packoffset(c12);\n    float4 _678_fa_time : packoffset(c13);\n    float4 _678_fa_cl_vpx : packoffset(c14);\n    float4 _678_fa_cl_vpy : packoffset(c15);\n    float4 _678_fa_cl_vpw : packoffset(c16);\n    float4 _678_fa_cl_fwd : packoffset(c17);\n    float4 _678_fa_cl_grid : packoffset(c18);\n    float4 _678_fa_cl_info : packoffset(c19);\n    float4 _678_fa_layers_a : packoffset(c20);\n    float4 _678_fa_layers_b : packoffset(c21);\n    float4 _678_fa_layers_c : packoffset(c22);\n    float4 _678_fa_layers_d : packoffset(c23);\n    float4 _678_fa_ct_a : packoffset(c24);\n    float4 _678_fa_ct_b : packoffset(c25);\n    float4 _678_fa_ct_vpx : packoffset(c26);\n    float4 _678_fa_ct_vpy : packoffset(c27);\n    float4 _678_fa_ct_vpw : packoffset(c28);\n    float4 _678_fa_ct_fwd : packoffset(c29);\n    float4 _678_fa_tr_a : packoffset(c30);\n    float4 _678_fa_tr_b : packoffset(c31);\n    float4 _678_fa_probe_sh[9] : packoffset(c32);\n    float4 _678_fa_atlas : packoffset(c41);\n    float4 _678_fa_rpa_tile : packoffset(c42);\n    float4 _678_fa_rpa_pos : packoffset(c43);\n    float4 _678_fa_rpa_bx : packoffset(c44);\n    float4 _678_fa_rpa_by : packoffset(c45);\n    float4 _678_fa_rpa_bz : packoffset(c46);\n    float4 _678_fa_rpb_tile : packoffset(c47);\n    float4 _678_fa_rpb_pos : packoffset(c48);\n    float4 _678_fa_rpb_bx : packoffset(c49);\n    float4 _678_fa_rpb_by : packoffset(c50);\n    float4 _678_fa_rpb_bz : packoffset(c51);\n    float4 _678_fa_gi : packoffset(c52);\n    float4 _678_fa_gi_px : packoffset(c53);\n    float4 _678_fa_retro : packoffset(c54);\n    float4 _678_fa_retro_b : packoffset(c55);\n    float4 _678_fa_layers_e : packoffset(c56);\n    float4 _678_fa_layers_f : packoffset(c57);\n    float4 _678_fa_leaf_a : packoffset(c58);\n    float4 _678_fa_leaf_b : packoffset(c59);\n    float4 _678_fa_weather : packoffset(c60);\n    float4 _678_fa_weather2 : packoffset(c61);\n    float4 _678_fa_weather3 : packoffset(c62);\n    float4 _678_fa_weather4 : packoffset(c63);\n    float4 _678_fa_camera_pos_r : packoffset(c64);\n    float4 _678_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2357_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2357_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2357_fa_shadow_info[4] : packoffset(c20);\n    float4 _2357_fa_shadow_split : packoffset(c24);\n    float4 _2357_fa_shadow_cfg : packoffset(c25);\n    float4 _2357_fa_shadow_bias : packoffset(c26);\n    float4 _2357_fa_shadow_eye : packoffset(c27);\n    float4 _2357_fa_shadow_fwd : packoffset(c28);\n    float4 _2357_fa_shadow_lcfg : packoffset(c29);\n    float4 _2357_fa_vsm_win[12] : packoffset(c30);\n    float4 _2357_fa_vsm_ax : packoffset(c42);\n    float4 _2357_fa_vsm_ay : packoffset(c43);\n    float4 _2357_fa_vsm_az : packoffset(c44);\n    float4 _2357_fa_vsm_sel : packoffset(c45);\n    float4 _2357_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7649;\n    if (_678_fa_retro_b.z > 0.5f)\n    {\n        _7649 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7649 = uv;\n    }\n    return _7649;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1619 = _678_fa_cl_info.x < 0.0f;\n    bool _1626;\n    if (!_1619)\n    {\n        _1626 = _678_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1626 = _1619;\n    }\n    bool _1634;\n    if (!_1626)\n    {\n        _1634 = _678_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1634 = _1626;\n    }\n    bool _1641;\n    if (!_1634)\n    {\n        _1641 = _678_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1641 = _1634;\n    }\n    bool _1648;\n    if (!_1641)\n    {\n        _1648 = _678_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1648 = _1641;\n    }\n    if (_1648)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1658 = float4(world_pos, 1.0f);\n    float _1664 = dot(_678_fa_cl_vpw, _1658);\n    if (!(_1664 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1686 = float2(dot(_678_fa_cl_vpx, _1658), dot(_678_fa_cl_vpy, _1658)) / _1664.xx;\n    int _1690 = int(_678_fa_cl_grid.x);\n    int _1694 = int(_678_fa_cl_grid.y);\n    int param = (int(_678_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_678_fa_cl_fwd.xyz, world_pos) + _678_fa_cl_fwd.w, _678_fa_cl_grid.w) / _678_fa_cl_grid.w) * _678_fa_cl_grid.z)), 0, int(_678_fa_cl_info.y) - 1) * _1694) + clamp(int(floor(((_1686.y * 0.5f) + 0.5f) * _678_fa_cl_grid.y)), 0, _1694 - 1)) * _1690)) + clamp(int(floor(((_1686.x * 0.5f) + 0.5f) * _678_fa_cl_grid.x)), 0, _1690 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1770 = fa_cluster_texel(param);\n    return int2(int(_1770.x), int(_1770.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7352 = dot(_678_fa_ct_fwd.xyz, world_pos) + _678_fa_ct_fwd.w;\n    float _7355 = fwidth(_7352);\n    bool _7358 = _678_fa_ct_b.y > 0.5f;\n    bool _7365;\n    if (!_7358)\n    {\n        _7365 = _678_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7365 = _7358;\n    }\n    if (_7365)\n    {\n        fa_rt_slope = min(1.5f * _7355, 0.100000001490116119384765625f * _7352);\n    }\n    fa_cl_ndir = int(_678_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7380 = fa_cluster_lookup(param);\n    fa_cl_slot = _7380.x;\n    fa_cl_local = _7380.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7633 = fa_linear_to_srgb(param);\n        c = _7633;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7641 = fa_srgb_to_linear(param_1);\n            c = _7641;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _486;\n    if (i.front_facing)\n    {\n        _486 = i.world_normal;\n    }\n    else\n    {\n        _486 = -i.world_normal;\n    }\n    float3 _510 = normalize(i.world_tangent.xyz - (_486 * dot(_486, i.world_tangent.xyz)));\n    float3 _537 = normalize(((_510 * m.x) + ((cross(_486, _510) * i.world_tangent.w) * m.y)) + (_486 * m.z));\n    float3 _540;\n    if (i.front_facing)\n    {\n        _540 = _537;\n    }\n    else\n    {\n        _540 = -_537;\n    }\n    return _540;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _678_fa_env_horizon.w);\n    float param = _678_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7795 = fa_tex_fix(param_2, param_3);\n    float4 _10819 = base_t;\n    _10819.x = _7795.x;\n    _10819.y = _7795.y;\n    _10819.z = _7795.z;\n    base_t = _10819;\n    float4 _7809 = (_10819 * _678_fa_base_color) * i.vertex_color;\n    float3 _10525 = i.world_normal;\n    float2 _10548 = 0.0f.xx;\n    if (_678_fa_maps.z > 0.5f)\n    {\n        float param_4 = _678_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _678_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7844 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7844 * 2.0f) - 1.0f.xxx;\n        bool _7851 = _678_fa_layers_f.w > 0.5f;\n        bool _7858;\n        if (_7851)\n        {\n            _7858 = _678_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7858 = _7851;\n        }\n        if (_7858)\n        {\n            _10548 = m.xy;\n        }\n        else\n        {\n            float3 _7867 = m;\n            float2 _7869 = _7867.xy * _678_fa_maps.x;\n            float3 _10827 = _7867;\n            _10827.x = _7869.x;\n            _10827.y = _7869.y;\n            m = _10827;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10827;\n            _10525 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _678_fa_env_horizon.w);\n    float param_10 = _678_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7899 = fa_tex_fix(param_12, param_13);\n    float4 _10830 = mrt;\n    _10830.x = _7899.x;\n    _10830.y = _7899.y;\n    _10830.z = _7899.z;\n    mrt = _10830;\n    float4 _7929 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _678_fa_env_horizon.w);\n    float param_14 = _678_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7929.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7940 = fa_tex_fix(param_16, param_17);\n    float param_18 = _678_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _678_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7972 = fa_tex_fix(param_20, param_21);\n    float _10530 = _678_fa_layers_a.x;\n    float _10531 = _678_fa_layers_a.y;\n    float _10534 = _678_fa_layers_a.z;\n    float _10533 = _678_fa_layers_b.w;\n    float _10536 = _678_fa_layers_c.x;\n    if (_678_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_678_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10530 *= _7940.y;\n            _10531 *= _7940.z;\n            _10533 *= _7929.w;\n        }\n        if (_678_fa_layers_c.z > 1.5f)\n        {\n            _10534 *= mrt.x;\n            _10536 *= mrt.w;\n        }\n    }\n    Surface _10575 = { _7809.xyz, _7809.w, _10525, clamp(_678_fa_pbr.x * _7899.z, 0.0f, 1.0f), clamp(_678_fa_pbr.y * _7899.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_678_fa_maps.y * (_7940.x - 1.0f)), _678_fa_emissive.xyz + (_678_fa_model_emissive.xyz * _7972), _10530, _10531, _678_fa_layers_b.xyz, _10533, _10534, _678_fa_layers_a.w, _10536, _678_fa_layers_c.y, _678_fa_layers_d.xyz, _678_fa_tr_a.x, _678_fa_tr_a.y, _678_fa_tr_b.xyz, _678_fa_tr_a.z, _678_fa_layers_e.x, _678_fa_layers_e.y, _678_fa_layers_e.z, _678_fa_layers_f.xyz, _678_fa_layers_e.w, _10548 };\n    return _10575;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1850 = rect.zw - rect.xy;\n    float2 _1854 = _1850 * atlas;\n    float2 _1858 = ddx * _1854;\n    float2 _1862 = ddy * _1854;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1850), clamp(0.5f * log2(max(max(dot(_1858, _1858), dot(_1862, _1862)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1895 = _678_fa_counts.y < 0.5f;\n    bool _1902;\n    if (!_1895)\n    {\n        _1902 = _678_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1902 = _1895;\n    }\n    if (_1902)\n    {\n        return;\n    }\n    float3 _1908 = ddx(world_pos);\n    float3 _1911 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1915 = fa_cluster_texel(param);\n    int _1919 = int(_1915.w);\n    if (_1919 < 1)\n    {\n        return;\n    }\n    int _1929 = int(_678_fa_counts.y + 0.5f);\n    int param_1 = _1929;\n    float4 _1933 = fa_light_texel(param_1);\n    float2 _1936 = _1933.yz;\n    int _1940 = int(_1933.w);\n    int param_2 = _1929 + 1;\n    float4 _1945 = fa_light_texel(param_2);\n    float _1946 = _1945.x;\n    int _1952 = int(_678_fa_counts.w + 0.5f) - 1;\n    int _1956 = int(_1915.z);\n    float3 _2221;\n    for (int k = 0; k < _1919; k++)\n    {\n        int _1969 = _1956 + k;\n        int param_3 = _1940 + (_1969 >> 2);\n        int _1986 = (_1929 + 2) + (int(fa_light_texel(param_3)[_1969 & 3]) * 7);\n        int param_4 = _1986 + 6;\n        float4 _1991 = fa_light_texel(param_4);\n        if (((int(_1991.w + 0.5f) >> _1952) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1986;\n        float4 _2006 = fa_light_texel(param_5);\n        int param_6 = _1986 + 1;\n        float4 _2011 = fa_light_texel(param_6);\n        int param_7 = _1986 + 2;\n        float4 _2016 = fa_light_texel(param_7);\n        float3 _2019 = _2006.xyz;\n        float _2024 = dot(_2019, world_pos) + _2006.w;\n        float3 _2026 = _2011.xyz;\n        float _2031 = dot(_2026, world_pos) + _2011.w;\n        float3 _2033 = _2016.xyz;\n        float _2038 = dot(_2033, world_pos) + _2016.w;\n        bool _2043 = abs(_2024) > 0.5f;\n        bool _2051;\n        if (!_2043)\n        {\n            _2051 = abs(_2031) > 0.5f;\n        }\n        else\n        {\n            _2051 = _2043;\n        }\n        bool _2059;\n        if (!_2051)\n        {\n            _2059 = abs(_2038) > 0.5f;\n        }\n        else\n        {\n            _2059 = _2051;\n        }\n        if (_2059)\n        {\n            continue;\n        }\n        float _2074 = clamp(dot(geo_normal, normalize(_2033)) * _1991.z, 0.0f, 1.0f);\n        if (_2074 <= 0.0f)\n        {\n            continue;\n        }\n        float _2094 = (clamp((0.5f - abs(_2038)) * 10.0f, 0.0f, 1.0f) * _2074) * _1991.x;\n        float2 _2102 = float2(_2024 + 0.5f, 0.5f - _2031);\n        float2 _2112 = float2(dot(_2019, _1908), dot(_2026, _1908));\n        float2 _2122 = float2(dot(_2019, _1911), dot(_2026, _1911));\n        int param_8 = _1986 + 5;\n        float4 _2127 = fa_light_texel(param_8);\n        int param_9 = _1986 + 3;\n        float4 _2132 = fa_light_texel(param_9);\n        int param_10 = _1986 + 4;\n        float4 _2137 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2127.xyz;\n        bool _2147 = _2132.z > _2132.x;\n        if (_2147)\n        {\n            float4 param_11 = _2132;\n            float2 param_12 = _2102;\n            float2 param_13 = _1936;\n            float2 param_14 = _2112;\n            float2 param_15 = _2122;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1946 > 0.5f) && (_1946 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2173 = fa_dc_to_linear(param_16);\n                float4 _10626 = tx;\n                _10626.x = _2173.x;\n                _10626.y = _2173.y;\n                _10626.z = _2173.z;\n                tx = _10626;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2094 * tex_a) * _2127.w, 0.0f, 1.0f).xxx);\n        if (_2137.z > _2137.x)\n        {\n            float4 param_17 = _2137;\n            float2 param_18 = _2102;\n            float2 param_19 = _1936;\n            float2 param_20 = _2112;\n            float2 param_21 = _2122;\n            float4 _2217 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1946 > 1.5f)\n            {\n                float3 param_22 = _2217.xyz;\n                float3 _2227 = fa_dc_to_srgb(param_22);\n                _2221 = _2227;\n            }\n            else\n            {\n                _2221 = _2217.xyz;\n            }\n            float3 _2236 = (_2221 * 2.0f) - 1.0f.xxx;\n            float2 _2241 = _2236.xy * _1991.y;\n            float3 _2263 = (normalize(_2019) * _2241.x) + (normalize(_2026) * _2241.y);\n            float3 _2266 = normalize(normal);\n            normal = normalize(lerp(_2266, normalize((_2266 * max(_2236.z, 0.0500000007450580596923828125f)) + (_2263 - (_2266 * dot(_2266, _2263)))), clamp(_2094 * (_2147 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8303 = ix < org.x;\n    bool _8312;\n    if (!_8303)\n    {\n        _8312 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8312 = _8303;\n    }\n    bool _8320;\n    if (!_8312)\n    {\n        _8320 = iz < org.y;\n    }\n    else\n    {\n        _8320 = _8312;\n    }\n    bool _8329;\n    if (!_8320)\n    {\n        _8329 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8329 = _8320;\n    }\n    if (_8329)\n    {\n        return 0.0f;\n    }\n    int _8339 = ((ix & 31) * 32) + (iz & 31);\n    int _8344 = base + (_8339 >> 2);\n    float4 _8355 = fa_light_tex.Load(int3(int2(_8344 & 1023, _8344 >> 10), 0));\n    int _8358 = _8339 & 3;\n    float _8362;\n    if (_8358 == 0)\n    {\n        _8362 = _8355.x;\n    }\n    else\n    {\n        float _8370;\n        if (_8358 == 1)\n        {\n            _8370 = _8355.y;\n        }\n        else\n        {\n            float _8378;\n            if (_8358 == 2)\n            {\n                _8378 = _8355.z;\n            }\n            else\n            {\n                _8378 = _8355.w;\n            }\n            _8370 = _8378;\n        }\n        _8362 = _8370;\n    }\n    return float(y < (_8362 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_678_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8408 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8413 = _8408.xz - 0.5f.xx;\n    float2 _8416 = floor(_8413);\n    float2 _8420 = _8413 - _8416;\n    int _8424 = int(_8416.x);\n    int _8428 = int(_8416.y);\n    int _8432 = int(_678_fa_weather3.x);\n    int2 _8440 = int2(int(_678_fa_weather3.y), int(_678_fa_weather3.z));\n    int param = _8424;\n    int param_1 = _8428;\n    float _8448 = _8408.y;\n    float param_2 = _8448;\n    int param_3 = _8432;\n    int2 param_4 = _8440;\n    int _8456 = _8424 + 1;\n    int param_5 = _8456;\n    int param_6 = _8428;\n    float param_7 = _8448;\n    int param_8 = _8432;\n    int2 param_9 = _8440;\n    int _8470 = _8428 + 1;\n    int param_10 = _8424;\n    int param_11 = _8470;\n    float param_12 = _8448;\n    int param_13 = _8432;\n    int2 param_14 = _8440;\n    int param_15 = _8456;\n    int param_16 = _8470;\n    float param_17 = _8448;\n    int param_18 = _8432;\n    int2 param_19 = _8440;\n    float _8500 = _8420.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8500), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8500), _8420.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _678_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8090 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8100 = _8090 + dot(_8090, _8090.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8100.x + _8100.y) * _8100.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8114 = floor(p);\n    float2 _8117 = frac(p);\n    float2 _8125 = (_8117 * _8117) * (3.0f.xx - (_8117 * 2.0f));\n    float2 _8130 = mod(_8114, period.xx);\n    float2 _8137 = mod(_8114 + 1.0f.xx, period.xx);\n    float2 param = _8130;\n    float2 param_1 = float2(_8137.x, _8130.y);\n    float _8149 = _8125.x;\n    float2 param_2 = float2(_8130.x, _8137.y);\n    float2 param_3 = _8137;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8149), lerp(fa_hash21(param_2), fa_hash21(param_3), _8149), _8125.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8192 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8192 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8200 = xz * 3.0f;\n    float2 _8206 = mod(floor(_8200), 3840.0f.xx);\n    float2 param = _8206 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8224 = frac(_8200) - 0.5f.xx;\n    float2 param_1 = _8206 + 3.0f.xx;\n    float2 param_2 = _8206 + 29.0f.xx;\n    float2 _8242 = _8224 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8206 + 17.0f.xx;\n    float _8254 = frac((_678_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8257 = length(_8242);\n    float _8262 = _8257 - (_8254 * 0.3499999940395355224609375f);\n    return (_8242 / max(_8257, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8262 * 70.0f) * (((1.0f - _8254) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8262)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8224.x), abs(_8224.y))))) * _8192);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8516 = clamp(_678_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8516;\n    float _8520 = clamp(_678_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8520;\n    float _8524 = clamp(_678_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8524;\n    if (((_8516 <= 0.0f) && (_8520 <= 0.0f)) && (_8524 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8542 = 1.0f - fa_shelter(param);\n    float _8544 = wet;\n    float _8545 = _8544 * _8542;\n    wet = _8545;\n    float _8547 = snow;\n    float _8548 = _8547 * _8542;\n    snow = _8548;\n    float _8550 = pud;\n    float _8551 = _8550 * _8542;\n    pud = _8551;\n    if (((_8545 <= 0.0f) && (_8548 <= 0.0f)) && (_8551 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8566 = s.normal;\n    float _8570 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8566).y);\n    float _8573 = s.metallic;\n    float _8575 = 1.0f - clamp(_8573, 0.0f, 1.0f);\n    float _8579 = 1.0f - _8570;\n    float _8580 = wet * _8579;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8580) * _8575));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8580);\n    float _8603 = (0.300000011920928955078125f * _8580) * _8575;\n    if (_8603 > s.clearcoat)\n    {\n        s.clearcoat = _8603;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8616;\n    if (pud > 0.0f)\n    {\n        _8616 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8616 = 0.0f;\n    }\n    if (_8616 > 0.0f)\n    {\n        float2 _8634 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8634 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8634 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8668 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8616) * _8579;\n        if (_8668 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8668.xxx);\n            float _8683 = clamp(_678_fa_weather2.x, 0.0f, 1.0f);\n            if (_8683 > 0.0f)\n            {\n                float2 param_5 = _8634;\n                float param_6 = _8683;\n                float param_7 = fa_footprint;\n                float2 _8695 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8695.x, 0.0f, _8695.y) * _8668);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8668));\n            s.metallic *= (1.0f - _8668);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8668);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8668);\n            s.clearcoat = max(s.clearcoat, _8668);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_678_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8570 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8579;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8570);\n    s.clearcoat *= _8579;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5478_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5478_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_678_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5419 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5419;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_678_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6071 = (1.0f - _678_fa_rpa_tile.w) - _678_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6076 = _678_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6071 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6076)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _678_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6071;\n            }\n        }\n        else\n        {\n            amb = _678_fa_ambient.xyz * _6071;\n        }\n    }\n    bool _6126 = _678_fa_rpa_tile.w > 0.0f;\n    if (_6126)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _678_fa_rpa_tile.xy;\n            float param_4 = _678_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _678_fa_rpa_tile.w);\n        }\n    }\n    bool _6157 = _678_fa_rpb_tile.w > 0.0f;\n    if (_6157)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _678_fa_rpb_tile.xy;\n            float param_7 = _678_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _678_fa_rpb_tile.w);\n        }\n    }\n    if ((_6076 || _6126) || _6157)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5439 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5442 = _5439.x;\n    float _5444 = _5439.z;\n    float2 e = float2(_5442, _5444);\n    if (_5439.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5444)) * ((_5442 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5442)) * ((_5444 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8784 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8789 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8794 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8799 = fa_light_texel(param_3);\n    bool _8802 = _8799.z < 0.5f;\n    bool _8810;\n    if (!_8802)\n    {\n        _8810 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8810 = _8802;\n    }\n    if (_8810)\n    {\n        return 0.0f.xxx;\n    }\n    float _8817 = max(_8784.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8820 = _8789.xyz;\n    float3 _8824 = _8784.xyz;\n    float3 _8828 = (fa_world_pos - _8824) / _8817.xxx;\n    float3 _8837 = min(_8828 + 0.5f.xxx, (_8820 - 0.5f.xxx) - _8828);\n    float _8846 = min(_8837.x, min(_8837.y, _8837.z));\n    if (!(_8846 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8861 = _8820 - 1.0f.xxx;\n    float3 _8862 = clamp(_8828, 0.0f.xxx, _8861);\n    float3 _8870 = min(floor(_8862), max(_8820 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8874 = _8862 - _8870;\n    float3 _8885 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8817));\n    int _8890 = int(_8794.y + 0.5f);\n    float _8895 = 0.3257350027561187744140625f * n.y;\n    float _8899 = 0.3257350027561187744140625f * n.z;\n    float _8903 = 0.3257350027561187744140625f * n.x;\n    float _8910 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8917 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8926 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8933 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8946 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8953 = 8 + int(_8799.w);\n    float _8980;\n    float _8993;\n    float _9007;\n    for (int k = 0; k < _8953; k++)\n    {\n        float _8966 = float(k & 1);\n        float _8970 = float((k >> 1) & 1);\n        float _8974 = float((k >> 2) & 1);\n        if (_8966 > 0.5f)\n        {\n            _8980 = _8874.x;\n        }\n        else\n        {\n            _8980 = 1.0f - _8874.x;\n        }\n        if (_8970 > 0.5f)\n        {\n            _8993 = _8874.y;\n        }\n        else\n        {\n            _8993 = 1.0f - _8874.y;\n        }\n        if (_8974 > 0.5f)\n        {\n            _9007 = _8874.z;\n        }\n        else\n        {\n            _9007 = 1.0f - _8874.z;\n        }\n        float _9017 = (_8980 * _8993) * _9007;\n        if (!(_9017 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9030 = min(_8870 + float3(_8966, _8970, _8974), _8861);\n        int _9050 = int(((_8794.x + _9030.x) + (_8789.x * (_9030.y + (_8789.y * _9030.z)))) + 0.5f);\n        float2 _9064 = float2(float(_9050 % _8890) * 10.0f, 1024.0f + (float(_9050 / _8890) * 11.0f));\n        float2 param_4 = _9064 + float2(9.5f, 10.5f);\n        float4 _9072 = fa_gi_fetch(param_4);\n        bool _9075 = _9072.y < 0.5f;\n        bool _9084;\n        if (!_9075)\n        {\n            _9084 = _9072.x > _8799.y;\n        }\n        else\n        {\n            _9084 = _9075;\n        }\n        if (_9084)\n        {\n            continue;\n        }\n        float3 _9096 = _8885 - (_8824 + (_9030 * _8817));\n        float _9099 = length(_9096);\n        float3 _9105 = _9096 / max(_9099, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9115 = max(9.9999997473787516355514526367188e-05f, (dot(-_9105, n) + 1.0f) * 0.5f);\n        float w = _9017 * (_9115 * _9115);\n        float3 param_5 = _9105;\n        float2 param_6 = (_9064 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9134 = fa_gi_fetch(param_6);\n        float _9141 = _9099 / max(_8794.z, 9.9999997473787516355514526367188e-05f);\n        float _9144 = _9134.x;\n        if (_9141 > _9144)\n        {\n            float _9157 = max(_9134.y - (_9144 * _9144), 0.0f);\n            float _9162 = _9141 - _9144;\n            float _9171 = _9157 / max(_9157 + (_9162 * _9162), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9171 * _9171) * _9171);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9064 + float2(0.5f, 10.5f);\n        float2 param_8 = _9064 + float2(1.5f, 10.5f);\n        float2 param_9 = _9064 + float2(2.5f, 10.5f);\n        float2 param_10 = _9064 + float2(3.5f, 10.5f);\n        float2 param_11 = _9064 + float2(4.5f, 10.5f);\n        float2 param_12 = _9064 + float2(5.5f, 10.5f);\n        float2 param_13 = _9064 + float2(6.5f, 10.5f);\n        float2 param_14 = _9064 + float2(7.5f, 10.5f);\n        float2 param_15 = _9064 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8895)) + (fa_gi_fetch(param_9).xyz * _8899)) + (fa_gi_fetch(param_10).xyz * _8903)) + (fa_gi_fetch(param_11).xyz * _8910)) + (fa_gi_fetch(param_12).xyz * _8917)) + (fa_gi_fetch(param_13).xyz * _8926)) + (fa_gi_fetch(param_14).xyz * _8933)) + (fa_gi_fetch(param_15).xyz * _8946)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8846 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9296;\n    if (_678_fa_gi.z > 0.5f)\n    {\n        _9296 = _8799.x;\n    }\n    else\n    {\n        _9296 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8794.w * _9296);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _9317 = _678_fa_stereo_px.x > 0.0f;\n    bool _9325;\n    if (_9317)\n    {\n        _9325 = gl_FragCoord.x >= _678_fa_stereo_px.x;\n    }\n    else\n    {\n        _9325 = _9317;\n    }\n    float4 _9326;\n    if (_9325)\n    {\n        _9326 = _678_fa_camera_pos_r;\n    }\n    else\n    {\n        _9326 = _678_fa_camera_pos;\n    }\n    float3 _9338 = normalize(_9326.xyz - fa_world_pos);\n    int _9343 = int(_678_fa_gi.x + 0.5f);\n    int _9348 = int(_678_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9348) && (k < 8); k++)\n    {\n        int param = _9343 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9338;\n        float3 _9373 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9378 = param_3 * left;\n        acc += (_9373 * _9378);\n        left -= _9378;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_678_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9407 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9407;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_678_fa_gi_px.x > 0.5f)\n    {\n        float4 _9448 = float4(fa_world_pos, 1.0f);\n        float2 _9467 = float2(dot(_678_fa_ct_vpx, _9448), dot(_678_fa_ct_vpy, _9448)) / max(dot(_678_fa_ct_vpw, _9448), 9.9999997473787516355514526367188e-05f).xx;\n        float _9476;\n        if (_678_fa_ct_a.y > 0.5f)\n        {\n            _9476 = (_9467.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9476 = 0.5f - (_9467.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_9467.x * 0.5f) + 0.5f, _9476) * _678_fa_ct_a.zw), int2(0, 0), int2(_678_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_678_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _678_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_678_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6259 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6267 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6270 = int(_6259);\n    int _6273 = int(_6267);\n    float _6283 = _6267 - float(_6273);\n    int _6338 = (_6270 * 9) + _6273;\n    int _6358 = ((_6270 + 1) * 9) + _6273;\n    return lerp(lerp(_6334[_6338], _6334[_6338 + 1], _6283), lerp(_6334[_6358], _6334[_6358 + 1], _6283), _6259 - float(_6270));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _10349 = false;\n    float _10350 = 1.0f;\n    float _10351 = 1.0f;\n    float _10352 = 1.0f;\n    float _10353 = 0.0f;\n    float _10354 = 0.0f;\n    float _10355 = 0.0f;\n    float _10356 = 0.0f;\n    float _10358 = 1.0f;\n    bool _10359 = false;\n    float3 _10360 = 0.0f.xxx;\n    float _10361 = 1.0f;\n    float _10362 = 1.0f;\n    float _10363 = 1.0f;\n    float _10364 = 0.0f;\n    float _10365 = 0.0f;\n    float3 _10366 = float3(1.0f, 0.0f, 0.0f);\n    float3 _10367 = float3(0.0f, 0.0f, 1.0f);\n    float _10368 = 1.0f;\n    float _10369 = 1.0f;\n    bool _10370 = false;\n    float _10371 = 0.0f;\n    float3 _10372 = float3(1.0f, 0.0f, 0.0f);\n    float _10373 = 0.0f;\n    float _10374 = 0.0f;\n    float3 _10375 = 1.0f.xxx;\n    float _10376 = 0.0f;\n    float _6417 = clamp(s.specular, 0.0f, 1.0f);\n    float _6421 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6426 = (_6417 != 1.0f) || (_6421 != 1.5f);\n    bool _6434;\n    if (!_6426)\n    {\n        _6434 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6434 = _6426;\n    }\n    if (_6434)\n    {\n        float _6442 = (_6421 - 1.0f) / (_6421 + 1.0f);\n        f0 = lerp(min((_6442 * _6442).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6417, s.albedo, metallic.xxx);\n        _10350 = lerp(_6417, 1.0f, metallic);\n        _10349 = true;\n    }\n    float _6469 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6469 > 0.0f)\n    {\n        float _6477 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _10353 = _6469;\n        _10354 = _6477;\n        float _6484 = _6477 * _6477;\n        _10355 = _6484;\n        _10356 = _6484 * _6484;\n        float _6496 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _10358 = _6496;\n        _10351 = 1.0f - (_6469 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6496, 0.0f, 1.0f), 5.0f))));\n        _10349 = true;\n    }\n    float3 _6515 = max(s.sheen_color, 0.0f.xxx);\n    float _6524 = max(_6515.x, max(_6515.y, _6515.z));\n    if (_6524 > 0.0f)\n    {\n        float _6532 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _10359 = true;\n        _10360 = _6515;\n        _10361 = _6532;\n        _10362 = _6532 * _6532;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6532;\n        float _6549 = fa_sheen_albedo(param, param_1);\n        _10364 = _6549;\n        _10363 = 1.0f - min(_6524 * _6549, 1.0f);\n        _10349 = true;\n    }\n    _10352 = _10351 * _10363;\n    float _6568 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6568 != 0.0f)\n    {\n        float3 _6583 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6583;\n        if (dot(_6583, _6583) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6595 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6595.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6595.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6595.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6599 = t;\n        float3 _6600 = normalize(_6599);\n        t = _6600;\n        float3 _6625 = normalize((_6600 * cos(s.anisotropy_rotation)) + ((cross(n, _6600) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _10366 = _6625;\n        _10367 = cross(n, _6625);\n        float _6635 = roughness * roughness;\n        float _6641 = lerp(_6635, 1.0f, _6568 * _6568);\n        bool _6643 = _6568 > 0.0f;\n        _10368 = _6643 ? _6641 : _6635;\n        _10369 = _6643 ? _6635 : _6641;\n        _10365 = _6568;\n        _10349 = true;\n    }\n    float _6660 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6660 > 0.0f)\n    {\n        float3 _6675 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6675;\n        if (dot(_6675, _6675) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6686 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6686.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6686.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6686.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6690 = t_1;\n        float3 _6691 = normalize(_6690);\n        t_1 = _6691;\n        float3 _6700 = cross(n, _6691) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _10372 = normalize((t_1 * s.hair_flow.x) + (_6700 * s.hair_flow.y));\n        }\n        else\n        {\n            _10372 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6700 * sin(s.anisotropy_rotation)));\n        }\n        _10370 = true;\n        _10371 = _6660;\n        _10373 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _10374 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _10375 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _10376 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6660;\n        _10349 = true;\n    }\n    FaLayers _10405 = { _10349, _10350, _10351, _10352, _10353, _10354, _10355, _10356, i.world_normal, _10358, _10359, _10360, _10361, _10362, _10363, _10364, _10365, _10366, _10367, _10368, _10369, _10370, _10371, _10372, _10373, _10374, _10375, _10376 };\n    return _10405;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6223 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6226 = _6223.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6226 * _6226, exp2((-9.27999973297119140625f) * ndv)) * _6226) + _6223.y)) + _6223.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5658 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5665 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5672 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5678 = dot(bx.xyz, d);\n    float _5682 = dot(by.xyz, d);\n    float _5686 = dot(bz.xyz, d);\n    float _5692;\n    if (_5678 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5692 = (1.0f - _5658) / _5678;\n    }\n    else\n    {\n        float _5706;\n        if (_5678 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5706 = ((-1.0f) - _5658) / _5678;\n        }\n        else\n        {\n            _5706 = 1000000015047466219876688855040.0f;\n        }\n        _5692 = _5706;\n    }\n    float tx = _5692;\n    float _5723;\n    if (_5682 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5723 = (1.0f - _5665) / _5682;\n    }\n    else\n    {\n        float _5736;\n        if (_5682 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5736 = ((-1.0f) - _5665) / _5682;\n        }\n        else\n        {\n            _5736 = 1000000015047466219876688855040.0f;\n        }\n        _5723 = _5736;\n    }\n    float ty = _5723;\n    float _5752;\n    if (_5686 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5752 = (1.0f - _5672) / _5686;\n    }\n    else\n    {\n        float _5765;\n        if (_5686 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5765 = ((-1.0f) - _5672) / _5686;\n        }\n        else\n        {\n            _5765 = 1000000015047466219876688855040.0f;\n        }\n        _5752 = _5765;\n    }\n    float _5777 = tx;\n    float _5780 = (_5777 > 0.0f) ? _5777 : 1000000015047466219876688855040.0f;\n    tx = _5780;\n    float _5781 = ty;\n    float _5784 = (_5781 > 0.0f) ? _5781 : 1000000015047466219876688855040.0f;\n    ty = _5784;\n    float _5794 = min(_5780, min(_5784, (_5752 > 0.0f) ? _5752 : 1000000015047466219876688855040.0f));\n    if (_5794 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5810 = (fa_world_pos + (d * _5794)) - posw.xyz;\n    float3 _5815;\n    if (dot(_5810, _5810) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5815 = normalize(_5810);\n    }\n    else\n    {\n        _5815 = d;\n    }\n    return _5815;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5491;\n    if (lv == 0)\n    {\n        _5491 = 0.0f;\n    }\n    else\n    {\n        _5491 = res + 2.0f;\n    }\n    float _5501;\n    if (lv == 0)\n    {\n        _5501 = 0.0f;\n    }\n    else\n    {\n        _5501 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5491, _5501)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5547;\n    if (res > 64.5f)\n    {\n        _5547 = 5.0f;\n    }\n    else\n    {\n        _5547 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5562 = clamp(rough, 0.0f, 1.0f) * (_5547 - 1.0f);\n    int _5569 = int(min(floor(_5562), _5547 - 2.0f));\n    float _5574 = _5562 - float(_5569);\n    float3 param = d;\n    float2 _5578 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5569;\n    float2 param_4 = _5578;\n    float3 _5588 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5574 < 0.00200000009499490261077880859375f)\n    {\n        return _5588;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5569 + 1;\n    float2 param_8 = _5578;\n    return lerp(_5588, fa_probe_level(param_5, param_6, param_7, param_8), _5574.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5841 = (1.0f - _678_fa_rpa_tile.w) - _678_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5845 = _5841 > 0.0005000000237487256526947021484375f;\n    bool _5851;\n    if (_5845)\n    {\n        _5851 = _678_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5851 = _5845;\n    }\n    if (_5851)\n    {\n        float _5857 = rough * rough;\n        float _5886 = 0.60000002384185791015625f * _5857;\n        outc = lerp(lerp(_678_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_678_fa_env_horizon.xyz, _678_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5857)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5886, 0.0500000007450580596923828125f + _5886, d.y).xxx), ((_678_fa_env_sky.xyz + _678_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5857 * 0.60000002384185791015625f).xxx) * _5841;\n    }\n    float4 _5950;\n    float4 _5971;\n    float4 _5985;\n    float4 _5999;\n    float4 _6013;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _678_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5841;\n        bool _5940;\n        if (_5845)\n        {\n            _5940 = _678_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5940 = _5845;\n        }\n        bool run = _5940;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5950 = _678_fa_rpa_tile;\n            }\n            else\n            {\n                _5950 = _678_fa_rpb_tile;\n            }\n            origin = _5950.xy;\n            res = _5950.z;\n            wgt = _5950.w;\n            run = _5950.w > 0.0f;\n            if (t == 1)\n            {\n                _5971 = _678_fa_rpa_pos;\n            }\n            else\n            {\n                _5971 = _678_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5985 = _678_fa_rpa_bx;\n            }\n            else\n            {\n                _5985 = _678_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5999 = _678_fa_rpa_by;\n            }\n            else\n            {\n                _5999 = _678_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6013 = _678_fa_rpa_bz;\n            }\n            else\n            {\n                _6013 = _678_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5971;\n                float4 param_2 = _5985;\n                float4 param_3 = _5999;\n                float4 param_4 = _6013;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6779 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6779, _6779) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6779), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6807;\n            if (L.aniso >= 0.0f)\n            {\n                _6807 = L.b;\n            }\n            else\n            {\n                _6807 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6807, v), _6807), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6838 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6838.x) + (L.f90.xxx * _6838.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6908 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6908.x) + _6908.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6959 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6963 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6974 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6974;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6959;\n    float param_5 = _6963;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6959.xxx);\n    FaLayers _6991 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6991;\n    float3 param_8 = _6974;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6963;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_678_fa_cl_info.x) + int(_678_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_678_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7285;\n    if (fa_lm.z > 0.5f)\n    {\n        _7285 = 0.0f;\n    }\n    else\n    {\n        _7285 = 1.0f - clamp(_678_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7298 = _678_fa_gi_px.y > 0.5f;\n    if ((_7285 >= 1.0f) && (!_7298))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7313 = fa_light_texel(param_1);\n    bool _7328;\n    if (_7298)\n    {\n        _7328 = (int(_7313.y + 0.5f) & (int(_678_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7328 = _7298;\n    }\n    if (_7328)\n    {\n        return 0.0f;\n    }\n    bool _7333 = _7285 < 1.0f;\n    bool _7339;\n    if (_7333)\n    {\n        _7339 = _7313.w > 0.5f;\n    }\n    else\n    {\n        _7339 = _7333;\n    }\n    return _7339 ? _7285 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _846 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _859 = (c - (ru * hx)) - p;\n        float3 _865 = ru * (2.0f * hx);\n        float _871 = max(dot(_865, _865), 9.9999999392252902907785028219223e-09f);\n        float _875 = dot(_859, _865);\n        float t = clamp((-_875) / _871, 0.0f, 1.0f);\n        if (_846)\n        {\n            float _890 = dot(r, _865);\n            float _896 = _871 - (_890 * _890);\n            if (abs(_896) > (9.9999997473787516355514526367188e-06f * _871))\n            {\n                t = clamp(((dot(r, _859) * _890) - _875) / _896, 0.0f, 1.0f);\n            }\n        }\n        return (p + _859) + (_865 * t);\n    }\n    float3 q = p;\n    float _928 = dot(r, axis);\n    bool _936;\n    if (_846)\n    {\n        _936 = abs(_928) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _936 = _846;\n    }\n    if (_936)\n    {\n        float _946 = dot(c - p, axis) / _928;\n        if (_946 > 0.0f)\n        {\n            q = p + (r * _946);\n        }\n    }\n    float3 _959 = q - c;\n    float2 xy = float2(dot(_959, ru), dot(_959, uu));\n    if (shape > 0.5f)\n    {\n        float _974 = length(xy);\n        if (_974 > hx)\n        {\n            xy *= (hx / _974);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _726_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _726_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _765 = dot(d, right);\n    float _769 = dot(d, up);\n    float _780;\n    if (((_765 * _765) + (_769 * _769)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _780 = atan2(_769, _765) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _780 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_780 - floor(_780)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _552 = abs(d);\n    float _554 = _552.x;\n    float _556 = _552.y;\n    bool _557 = _554 >= _556;\n    bool _565;\n    if (_557)\n    {\n        _565 = _554 >= _552.z;\n    }\n    else\n    {\n        _565 = _557;\n    }\n    int _566;\n    if (_565)\n    {\n        _566 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _580;\n        if (_556 >= _552.z)\n        {\n            _580 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _580 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _566 = _580;\n    }\n    return _566;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1012 = fa_light_base(param);\n    bool _1016 = _678_fa_ambient.w > 4.5f;\n    int param_1 = _1012;\n    float4 _1020 = fa_light_texel(param_1);\n    int param_2 = _1012 + 1;\n    float4 _1025 = fa_light_texel(param_2);\n    float _1028 = _1025.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1040 = _1016 && (_1028 > 2.5f);\n    fa_light_is_area = _1040;\n    bool _1042 = _1028 < 0.5f;\n    float3 l;\n    if (_1042)\n    {\n        l = normalize(_1020.xyz);\n        if (_1016)\n        {\n            int param_3 = _1012 + 6;\n            float4 _1056 = fa_light_texel(param_3);\n            if (_1056.z > 0.5f)\n            {\n                int param_4 = _1012 + 4;\n                float4 _1066 = fa_light_texel(param_4);\n                int param_5 = _1012 + 5;\n                float4 _1071 = fa_light_texel(param_5);\n                float2 param_6 = _1056.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1066.xyz) * _1066.w, (-dot(world_pos, _1071.xyz)) * _1071.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1101 = _1020.xyz;\n        float3 _1103 = _1101 - world_pos;\n        float3 to_light = _1103;\n        float _1106 = length(_1103);\n        float reach = _1106;\n        bool front = true;\n        if (_1040)\n        {\n            int param_8 = _1012 + 7;\n            reach = max(_1106 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1012 + 4;\n            float4 _1130 = fa_light_texel(param_9);\n            int param_10 = _1012 + 5;\n            float4 _1135 = fa_light_texel(param_10);\n            int param_11 = _1012 + 6;\n            float4 _1140 = fa_light_texel(param_11);\n            float _1141 = _1140.w;\n            int param_12 = _1012 + 2;\n            float3 _1148 = normalize(fa_light_texel(param_12).xyz);\n            bool _1150 = _1141 > 1.5f;\n            bool _1158;\n            if (!_1150)\n            {\n                _1158 = dot(_1148, to_light) < 0.0f;\n            }\n            else\n            {\n                _1158 = _1150;\n            }\n            front = _1158;\n            float3 r = 0.0f.xxx;\n            bool _1165 = _678_fa_stereo_px.x > 0.0f;\n            bool _1176;\n            if (_1165)\n            {\n                _1176 = gl_FragCoord.x >= _678_fa_stereo_px.x;\n            }\n            else\n            {\n                _1176 = _1165;\n            }\n            float4 _1177;\n            if (_1176)\n            {\n                _1177 = _678_fa_camera_pos_r;\n            }\n            else\n            {\n                _1177 = _678_fa_camera_pos;\n            }\n            float3 _1190 = _1177.xyz - world_pos;\n            bool _1194 = dot(n, n) > 0.5f;\n            bool _1202;\n            if (_1194)\n            {\n                _1202 = dot(_1190, _1190) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1202 = _1194;\n            }\n            if (_1202)\n            {\n                r = reflect(-normalize(_1190), normalize(n));\n            }\n            float3 param_13 = _1101;\n            float3 param_14 = _1148;\n            float3 param_15 = _1130.xyz;\n            float3 param_16 = _1135.xyz;\n            float param_17 = _1130.w;\n            float param_18 = _1135.w;\n            float param_19 = _1141;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1238 = length(to_light);\n        dist = _1238;\n        l = to_light / max(_1238, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1252 = reach / max(_1020.w, 0.001000000047497451305389404296875f);\n        float _1258 = clamp(1.0f - (_1252 * _1252), 0.0f, 1.0f);\n        float _1260;\n        if (front)\n        {\n            _1260 = _1258 * _1258;\n        }\n        else\n        {\n            _1260 = 0.0f;\n        }\n        atten = _1260;\n        bool _1271 = _1028 < 2.5f;\n        if ((_1028 > 1.5f) && _1271)\n        {\n            int param_22 = _1012 + 2;\n            float4 _1279 = fa_light_texel(param_22);\n            float _1289 = _1279.w;\n            int param_23 = _1012 + 3;\n            float4 _1294 = fa_light_texel(param_23);\n            float _1295 = _1294.x;\n            float cos_inner = _1295;\n            if (_1295 > 1.5f)\n            {\n                cos_inner = lerp(_1289, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1289, cos_inner, dot(-l, normalize(_1279.xyz)));\n        }\n        if (_1016 && (_1028 < 1.5f))\n        {\n            int param_24 = _1012 + 6;\n            float4 _1319 = fa_light_texel(param_24);\n            if (_1319.z > 0.5f)\n            {\n                float3 _1327 = -to_light;\n                int param_25 = _1012 + 4;\n                int param_26 = _1012 + 5;\n                float3 _1341 = fa_light_texel(param_25).xyz;\n                float3 _1345 = fa_light_texel(param_26).xyz;\n                float3 _1354 = float3(dot(_1327, _1341), dot(_1327, _1345), dot(_1327, cross(_1341, _1345)));\n                float3 param_27 = _1354;\n                int _1358 = fa_cube_face(param_27);\n                int param_28 = _1358;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1385 = float2(dot(_1354, cross(param_29, param_30)), dot(_1354, param_30)) / max(dot(_1354, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1389 = _1358 / 3;\n                float2 param_31 = _1319.xy + (float2(float(_1358 - (_1389 * 3)), float(_1389)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1385.x), 0.5f - (0.5f * _1385.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1012 + 7;\n            float4 _1419 = fa_light_texel(param_33);\n            if (_1419.z > 0.5f)\n            {\n                int param_34 = _1012 + 2;\n                int param_35 = _1012 + 4;\n                int param_36 = _1012 + 5;\n                float2 param_37 = _1419.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1016 && _1271)\n            {\n                int param_42 = _1012 + 6;\n                float4 _1466 = fa_light_texel(param_42);\n                int param_43 = _1012 + 7;\n                float4 _1471 = fa_light_texel(param_43);\n                bool _1474 = _1466.z > 0.5f;\n                bool _1481;\n                if (!_1474)\n                {\n                    _1481 = _1471.z > 0.5f;\n                }\n                else\n                {\n                    _1481 = _1474;\n                }\n                if (_1481)\n                {\n                    int param_44 = _1012 + 2;\n                    float4 _1488 = fa_light_texel(param_44);\n                    float3 _1492 = normalize(_1488.xyz);\n                    int param_45 = _1012 + 4;\n                    float4 _1497 = fa_light_texel(param_45);\n                    int param_46 = _1012 + 5;\n                    float4 _1502 = fa_light_texel(param_46);\n                    if (_1474)\n                    {\n                        float3 _1510 = -to_light;\n                        float _1517 = _1488.w;\n                        float _1533 = 0.5f / max(dot(_1510, _1492) * (sqrt(max(1.0f - (_1517 * _1517), 0.0f)) / max(_1517, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1466.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1510, _1497.xyz) * _1533), 0.5f - (dot(_1510, _1502.xyz) * _1533));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1471.z > 0.5f)\n                    {\n                        float2 param_49 = _1471.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1492;\n                        float3 param_52 = _1497.xyz;\n                        float3 param_53 = _1502.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10337 = _1025.xyz * atten;\n    if (_1016)\n    {\n        _10337 *= fa_light_tint;\n    }\n    int _1601;\n    if (_1042)\n    {\n        _1601 = 0;\n    }\n    else\n    {\n        _1601 = ((_1028 > 1.5f) && (_1028 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10348 = { l, _10337, atten, 1.0f, dist, _1601 };\n    return _10348;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4962 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4965 = _4962.w > 0.5f;\n    bool _4975;\n    if (_4965)\n    {\n        _4975 = abs(d - _4962.x) <= tol;\n    }\n    else\n    {\n        _4975 = _4965;\n    }\n    if (_4975)\n    {\n        best = min(best, mod(floor(_4962.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3192 = int(face.y + 0.5f);\n    int _3203 = 32 >> _3192;\n    int _3206 = 32 >> ((want < _3192) ? _3192 : want);\n    int n = _3206;\n    float2 _3218 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3230 = int2(clamp(floor(_3218 * float(_3206)), 0.0f.xx, float(_3206 - 1).xx));\n    int2 page = _3230;\n    int _3248 = (((((_3203 * _3203) - (_3206 * _3206)) * 4) / 3) + (_3230.y * _3206)) + _3230.x;\n    int param = int(face.x + 0.5f) + (_3248 >> 2);\n    float4 _3258 = fa_light_texel(param);\n    int _3261 = _3248 & 3;\n    float _3265;\n    if (_3261 == 0)\n    {\n        _3265 = _3258.x;\n    }\n    else\n    {\n        float _3273;\n        if (_3261 == 1)\n        {\n            _3273 = _3258.y;\n        }\n        else\n        {\n            float _3281;\n            if (_3261 == 2)\n            {\n                _3281 = _3258.z;\n            }\n            else\n            {\n                _3281 = _3258.w;\n            }\n            _3273 = _3281;\n        }\n        _3265 = _3273;\n    }\n    if (_3265 < 0.5f)\n    {\n        return -1;\n    }\n    int _3300 = int(_3265 + 0.5f);\n    int _3304 = (_3300 >> 14) & 15;\n    int _3306 = 32 >> _3304;\n    n = _3306;\n    float _3309 = float(_3306);\n    page = int2(clamp(floor(_3218 * _3309), 0.0f.xx, float(_3306 - 1).xx));\n    int _3321 = (_3300 & 16383) - 1;\n    int _3326 = int(_2357_fa_vsm_az.w + 0.5f);\n    float _3337 = ((2.0f * face.z) * q.z) / (_3309 * 128.0f);\n    float _3342;\n    if (biases.y > 0.0f)\n    {\n        _3342 = biases.y;\n    }\n    else\n    {\n        _3342 = 1.5f * _3337;\n    }\n    float3 _3356 = q + (dq * _3342);\n    float _3364 = _3356.z;\n    int _3384 = _3321 / _3326;\n    float2 _3394 = float2(float(_3321 - (_3384 * _3326)), float(_3384)) * 136.0f;\n    uv = ((_3394 + 4.0f.xx) + clamp(((((_3356.xy / ((2.0f * face.z) * max(_3364, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2357_fa_vsm_atlas.xy;\n    rect = float4((_3394 + 0.5f.xx) / _2357_fa_vsm_atlas.xy, (_3394 + 135.5f.xx) / _2357_fa_vsm_atlas.xy);\n    float _3424;\n    if (biases.x > 0.0f)\n    {\n        _3424 = biases.x;\n    }\n    else\n    {\n        _3424 = 1.5f * _3337;\n    }\n    z = float4(_3364 - (_3424 * (1.0f + (0.5f * biases.z))), _3337, (_3337 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3300 >> 18);\n    return _3304;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2404 = fa_shadow_depth(param, param_1);\n    float _2408;\n    if (conv.x < 0.5f)\n    {\n        _2408 = _2404;\n    }\n    else\n    {\n        _2408 = (conv.y * conv.z) / (conv.z - (_2404 * (conv.z - conv.y)));\n    }\n    return _2408;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2306;\n    if (gl_FragCoord.x >= _678_fa_stereo_px.x)\n    {\n        _2306 = _678_fa_stereo_px.x;\n    }\n    else\n    {\n        _2306 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2306, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2454 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2460 = float2(cos(_2454), sin(_2454));\n    float2 dir = _2460;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2469;\n        if (k < 0.0f)\n        {\n            _2469 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2469 = k;\n        }\n        float _2492 = clamp((_2469 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2510 = sqrt((float(i) + 0.5f) * 0.0625f) * _2492;\n            float2 param_3 = uv + (dir * (_2357_fa_shadow_bias.zw * _2510));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2524 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2524 < (zr - (_2510 * plane)))\n            {\n                sum += _2524;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2552 = sum / cnt;\n        float _2562;\n        if (k < 0.0f)\n        {\n            _2562 = (-k) / max(_2552, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2562 = k;\n        }\n        fa_shadow_want = ((max(zr - _2552, 0.0f) * unit) * _2562) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2460;\n    }\n    float lit = 0.0f;\n    int _2596 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2596; i_1++)\n    {\n        float _2615 = sqrt((float(i_1) + 0.5f) / float(_2596)) * radius;\n        float2 param_7 = uv + (dir * (_2357_fa_shadow_bias.zw * _2615));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2615 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2596);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3458 = _678_fa_pbr.z < 0.5f;\n    bool _3465;\n    if (!_3458)\n    {\n        _3465 = _2357_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3465 = _3458;\n    }\n    if (_3465)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2357_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3478 = fa_light_texel(param);\n    float _3479 = _3478.x;\n    if (_3479 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3488 = int(_3479 + 0.5f);\n    int param_1 = _3488;\n    float4 _3492 = fa_light_texel(param_1);\n    int param_2 = _3488 + 1;\n    float4 _3497 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3500 = _3492.y;\n    if (_3500 > 0.0f)\n    {\n        float _3517 = 1.0f - smoothstep(0.75f * _3500, _3500, length(world - _2357_fa_shadow_eye.xyz));\n        fade = _3517;\n        if (_3517 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3525 = _3492.x;\n    bool _3526 = _3525 > 2.5f;\n    int face = 0;\n    bool _3530 = _3525 > 3.5f;\n    bool _3542;\n    if (!_3530)\n    {\n        bool _3535 = !_3526;\n        bool _3541;\n        if (_3535)\n        {\n            _3541 = _3525 > 1.5f;\n        }\n        else\n        {\n            _3541 = _3535;\n        }\n        _3542 = _3541;\n    }\n    else\n    {\n        _3542 = _3530;\n    }\n    if (_3542)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3556 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3562 = sqrt(1.0f - (_3556 * _3556));\n    int _3567 = int(_3492.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3526)\n    {\n        int param_4 = _3488 + 2;\n        float4 _3586 = fa_light_texel(param_4);\n        int param_5 = (_3488 + 3) + face;\n        float4 _3593 = fa_light_texel(param_5);\n        if (_3593.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3604 = world - lpos;\n        float3 axis;\n        if (_3530)\n        {\n            int param_6 = face;\n            float3 param_7 = _3604;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3562;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3488 + 4;\n            float3 _3634 = fa_light_texel(param_12).xyz;\n            int param_13 = _3488 + 5;\n            float3 _3640 = fa_light_texel(param_13).xyz;\n            int param_14 = _3488 + 6;\n            float3 _3646 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3604, _3634), dot(_3604, _3640), dot(_3604, _3646));\n            float3 _3666 = float3(dot(n, _3634), dot(n, _3640), dot(n, _3646));\n            axis = _3666;\n            dq = _3666 * _3562;\n        }\n        planes = _3586.xy;\n        bool _3676 = q.z < _3586.x;\n        bool _3685;\n        if (!_3676)\n        {\n            _3685 = q.z > planes.y;\n        }\n        else\n        {\n            _3685 = _3676;\n        }\n        bool _3698;\n        if (!_3685)\n        {\n            _3698 = abs(q.x) > (_3586.w * q.z);\n        }\n        else\n        {\n            _3698 = _3685;\n        }\n        bool _3711;\n        if (!_3698)\n        {\n            _3711 = abs(q.y) > (_3586.w * q.z);\n        }\n        else\n        {\n            _3711 = _3698;\n        }\n        if (_3711)\n        {\n            return 1.0f;\n        }\n        float _3718 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3497.xy, min(sqrt(1.0f - (_3718 * _3718)) / max(abs(dot(n, _3604)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3593.xy, _3586.w, 0.0f);\n        int _3791 = clamp(int(floor(log2(max(max((_2357_fa_vsm_sel.x * dot(world - _2357_fa_shadow_eye.xyz, _2357_fa_shadow_fwd.xyz)) + _2357_fa_vsm_sel.y, 0.0f) / max(_3586.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3497.z)), int(_3593.z + 0.5f), 5);\n        own = _3791;\n        bool _3796 = (_3567 == 2) && (_3791 < 5);\n        wide = _3796;\n        tries = _3796 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3805 = (_3488 + 2) + (face * 6);\n        int param_15 = _3805;\n        int param_16 = _3805 + 1;\n        int param_17 = _3805 + 3;\n        float4 _3819 = fa_light_texel(param_17);\n        int param_18 = _3805 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3805 + 5;\n        float4 _3828 = fa_light_texel(param_19);\n        float _3840 = _3828.x * max(dot(_3819, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3857 = clamp(dot(n, _3819.xyz), -1.0f, 1.0f);\n        float _3876 = min(sqrt(1.0f - (_3857 * _3857)) / max(abs(dot(n, world - lpos)) / max(dot(_3819, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3879 = _3497.y;\n        float _3881;\n        if (_3879 > 0.0f)\n        {\n            _3881 = _3879;\n        }\n        else\n        {\n            _3881 = 1.5f * _3840;\n        }\n        float4 _3901 = float4(world + (n * (_3881 * _3562)), 1.0f);\n        float _3905 = dot(_3819, _3901);\n        if (_3905 < _3828.y)\n        {\n            return 1.0f;\n        }\n        float2 _3922 = float2(dot(fa_light_texel(param_15), _3901), dot(fa_light_texel(param_16), _3901)) / _3905.xx;\n        uv = _3922;\n        bool _3927 = _3922.x < rect.x;\n        bool _3936;\n        if (!_3927)\n        {\n            _3936 = uv.x > rect.z;\n        }\n        else\n        {\n            _3936 = _3927;\n        }\n        bool _3945;\n        if (!_3936)\n        {\n            _3945 = uv.y < rect.y;\n        }\n        else\n        {\n            _3945 = _3936;\n        }\n        bool _3954;\n        if (!_3945)\n        {\n            _3954 = uv.y > rect.w;\n        }\n        else\n        {\n            _3954 = _3945;\n        }\n        if (_3954)\n        {\n            return 1.0f;\n        }\n        float _3960 = _3497.x;\n        float _3962;\n        if (_3960 > 0.0f)\n        {\n            _3962 = _3960;\n        }\n        else\n        {\n            _3962 = 1.5f * _3840;\n        }\n        z = float4(_3905 - (_3962 * (1.0f + (0.5f * _3876))), _3840, (_3840 * min(_3876, 3.0f)) * 0.5f, 0.0f);\n        planes = _3828.yz;\n    }\n    float s = -1.0f;\n    int _4002;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4034;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3526)\n        {\n            if (wide)\n            {\n                _4002 = min((own + 2), 5);\n            }\n            else\n            {\n                _4002 = own;\n            }\n            int param_20 = _4002;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4023 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4023;\n            if (_4023 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4034 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4034 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3567;\n        float param_37 = _3492.w;\n        float param_38 = _4034;\n        float _4077 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4077 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4077;\n        if (_3526)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4097;\n    if (s < 0.0f)\n    {\n        _4097 = 1.0f;\n    }\n    else\n    {\n        _4097 = lerp(1.0f, s, fade);\n    }\n    return _4097;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4995 = _678_fa_ct_b.w > 0.5f;\n    bool _5001;\n    if (_4995)\n    {\n        _5001 = _678_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5001 = _4995;\n    }\n    bool _5007;\n    if (_5001)\n    {\n        _5007 = _2357_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5007 = _5001;\n    }\n    if (_5007)\n    {\n        int param = (int(_2357_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5019 = fa_light_texel(param);\n        float _5020 = _5019.z;\n        if (_5020 > 0.5f)\n        {\n            traced = true;\n            float _5033 = dot(_678_fa_ct_fwd.xyz, world) + _678_fa_ct_fwd.w;\n            float _5039 = ((0.00200000009499490261077880859375f * _5033) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5045 = float4(world, 1.0f);\n            float _5050 = dot(_678_fa_ct_vpw, _5045);\n            if (_5050 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5067 = float2(dot(_678_fa_ct_vpx, _5045), dot(_678_fa_ct_vpy, _5045)) / _5050.xx;\n                float _5072 = (_5067.x * 0.5f) + 0.5f;\n                float _5076;\n                if (_678_fa_ct_a.y > 0.5f)\n                {\n                    _5076 = (_5067.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5076 = 0.5f - (_5067.y * 0.5f);\n                }\n                bool _5092 = _5072 >= 0.0f;\n                bool _5098;\n                if (_5092)\n                {\n                    _5098 = _5072 < 1.0f;\n                }\n                else\n                {\n                    _5098 = _5092;\n                }\n                bool _5104;\n                if (_5098)\n                {\n                    _5104 = _5076 >= 0.0f;\n                }\n                else\n                {\n                    _5104 = _5098;\n                }\n                bool _5110;\n                if (_5104)\n                {\n                    _5110 = _5076 < 1.0f;\n                }\n                else\n                {\n                    _5110 = _5104;\n                }\n                if (_5110)\n                {\n                    int2 _5117 = int2(_678_fa_ct_a.zw);\n                    int2 _5128 = clamp(int2(float2(_5072, _5076) * _678_fa_ct_a.zw), int2(0, 0), _5117 - int2(1, 1));\n                    float _5132;\n                    if (_5020 < 1.5f)\n                    {\n                        _5132 = 1.0f;\n                    }\n                    else\n                    {\n                        _5132 = (_5020 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5147 = fa_screen_tex.Load(int3(_5128, 0));\n                    bool _5150 = _5147.w > 0.5f;\n                    bool _5160;\n                    if (_5150)\n                    {\n                        _5160 = abs(_5033 - _5147.x) <= _5039;\n                    }\n                    else\n                    {\n                        _5160 = _5150;\n                    }\n                    if (_5160)\n                    {\n                        best = mod(floor(_5147.z / _5132), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5128 + int2(-1, -1);\n                        int2 param_2 = _5117;\n                        float param_3 = _5033;\n                        float param_4 = _5039;\n                        float param_5 = _5132;\n                        float param_6 = best;\n                        float _5185 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5185;\n                        int2 param_7 = _5128 + int2(0, -1);\n                        int2 param_8 = _5117;\n                        float param_9 = _5033;\n                        float param_10 = _5039;\n                        float param_11 = _5132;\n                        float param_12 = _5185;\n                        float _5200 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5200;\n                        int2 param_13 = _5128 + int2(1, -1);\n                        int2 param_14 = _5117;\n                        float param_15 = _5033;\n                        float param_16 = _5039;\n                        float param_17 = _5132;\n                        float param_18 = _5200;\n                        float _5215 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5215;\n                        int2 param_19 = _5128 + int2(-1, 0);\n                        int2 param_20 = _5117;\n                        float param_21 = _5033;\n                        float param_22 = _5039;\n                        float param_23 = _5132;\n                        float param_24 = _5215;\n                        float _5230 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5230;\n                        int2 param_25 = _5128 + int2(1, 0);\n                        int2 param_26 = _5117;\n                        float param_27 = _5033;\n                        float param_28 = _5039;\n                        float param_29 = _5132;\n                        float param_30 = _5230;\n                        float _5245 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5245;\n                        int2 param_31 = _5128 + int2(-1, 1);\n                        int2 param_32 = _5117;\n                        float param_33 = _5033;\n                        float param_34 = _5039;\n                        float param_35 = _5132;\n                        float param_36 = _5245;\n                        float _5260 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5260;\n                        int2 param_37 = _5128 + int2(0, 1);\n                        int2 param_38 = _5117;\n                        float param_39 = _5033;\n                        float param_40 = _5039;\n                        float param_41 = _5132;\n                        float param_42 = _5260;\n                        float _5275 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5275;\n                        int2 param_43 = _5128 + int2(1, 1);\n                        int2 param_44 = _5117;\n                        float param_45 = _5033;\n                        float param_46 = _5039;\n                        float param_47 = _5132;\n                        float param_48 = _5275;\n                        float _5290 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5290;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5293 = !traced;\n    bool _5300;\n    if (!_5293)\n    {\n        _5300 = _678_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5300 = _5293;\n    }\n    if (_5300)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5313 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5313;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2345;\n    if (i == 0)\n    {\n        _2345 = _2357_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2363;\n        if (i == 1)\n        {\n            _2363 = _2357_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2371;\n            if (i == 2)\n            {\n                _2371 = _2357_fa_shadow_split.z;\n            }\n            else\n            {\n                _2371 = _2357_fa_shadow_split.w;\n            }\n            _2363 = _2371;\n        }\n        _2345 = _2363;\n    }\n    return _2345;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2661 = max(_2357_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2666 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2672 = sqrt(1.0f - (_2666 * _2666));\n    float _2680 = min(_2672 / max(_2666, 0.20000000298023223876953125f), 4.0f);\n    float _2685;\n    if (_2357_fa_shadow_bias.y > 0.0f)\n    {\n        _2685 = _2357_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2685 = 1.5f * _2357_fa_shadow_info[ci].x;\n    }\n    float4 _2710 = mul(float4(world + (n * (_2685 * _2672)), 1.0f), _2357_fa_shadow_mat[ci]);\n    rect = _2357_fa_shadow_rect[ci];\n    uv = _2710.xy;\n    z = 0.0f.xxxx;\n    float _2718 = _2710.x;\n    bool _2721 = _2718 < rect.x;\n    bool _2730;\n    if (!_2721)\n    {\n        _2730 = _2718 > rect.z;\n    }\n    else\n    {\n        _2730 = _2721;\n    }\n    bool _2739;\n    if (!_2730)\n    {\n        _2739 = _2710.y < rect.y;\n    }\n    else\n    {\n        _2739 = _2730;\n    }\n    bool _2748;\n    if (!_2739)\n    {\n        _2748 = _2710.y > rect.w;\n    }\n    else\n    {\n        _2748 = _2739;\n    }\n    bool _2755;\n    if (!_2748)\n    {\n        _2755 = _2710.z > 1.0f;\n    }\n    else\n    {\n        _2755 = _2748;\n    }\n    if (_2755)\n    {\n        return false;\n    }\n    float _2764;\n    if (_2357_fa_shadow_bias.x > 0.0f)\n    {\n        _2764 = _2357_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2764 = 1.5f * _2357_fa_shadow_info[ci].x;\n    }\n    z = float4(_2710.z - ((_2764 * (1.0f + (0.5f * _2680))) / _2661), _2357_fa_shadow_info[ci].x, _2661, ((_2357_fa_shadow_info[ci].x * min(_2680, 3.0f)) * 0.5f) / _2661);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2357_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2814 = fa_vsm_texel(param);\n    int _2817 = entry & 3;\n    float _2820;\n    if (_2817 == 0)\n    {\n        _2820 = _2814.x;\n    }\n    else\n    {\n        float _2828;\n        if (_2817 == 1)\n        {\n            _2828 = _2814.y;\n        }\n        else\n        {\n            float _2836;\n            if (_2817 == 2)\n            {\n                _2836 = _2814.z;\n            }\n            else\n            {\n                _2836 = _2814.w;\n            }\n            _2828 = _2836;\n        }\n        _2820 = _2828;\n    }\n    return _2820;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2863 = 0.125f * exp2(float(level));\n    float _2869 = exp2(float(got - level));\n    float _2892 = _2863 * _2869;\n    return float4(_2357_fa_vsm_win[got].xy + (floor((page + floor(((_2357_fa_vsm_win[level].xy - _2357_fa_vsm_win[got].xy) / _2863.xx) + 0.5f.xx)) / _2869.xx) * _2892), _2892, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2911 = 0.125f * exp2(float(level));\n    float2 _2920 = floor((at - _2357_fa_vsm_win[level].xy) / _2911.xx);\n    float _2922 = _2920.x;\n    bool _2923 = _2922 < 0.0f;\n    bool _2930;\n    if (!_2923)\n    {\n        _2930 = _2920.y < 0.0f;\n    }\n    else\n    {\n        _2930 = _2923;\n    }\n    bool _2937;\n    if (!_2930)\n    {\n        _2937 = _2922 >= 64.0f;\n    }\n    else\n    {\n        _2937 = _2930;\n    }\n    bool _2944;\n    if (!_2937)\n    {\n        _2944 = _2920.y >= 64.0f;\n    }\n    else\n    {\n        _2944 = _2937;\n    }\n    if (_2944)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2960 = (int2(_2357_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2920)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2960.y * 64) + _2960.x;\n    float _2972 = fa_vsm_entry(param, param_1);\n    if (_2972 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2984 = (int(_2972 + 0.5f) >> 14) & 15;\n    if (_2984 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2984;\n        float2 param_4 = _2920;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2972);\n    }\n    return float4(_2357_fa_vsm_win[level].xy + (_2920 * _2911), _2911, _2972);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3021 = int(found.w + 0.5f);\n    int _3029 = (_3021 & 16383) - 1;\n    int _3035 = int(_2357_fa_vsm_az.w + 0.5f);\n    float _3039 = found.z * 0.0078125f;\n    float _3044;\n    if (_2357_fa_shadow_bias.y > 0.0f)\n    {\n        _3044 = _2357_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3044 = found.z * 0.01171875f;\n    }\n    float _3057 = _3044 * b.z;\n    int _3083 = _3029 / _3035;\n    float2 _3094 = float2(float(_3029 - (_3083 * _3035)), float(_3083)) * 136.0f;\n    uv = ((_3094 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3057)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2357_fa_vsm_atlas.xy;\n    rect = float4((_3094 + 0.5f.xx) / _2357_fa_vsm_atlas.xy, (_3094 + 135.5f.xx) / _2357_fa_vsm_atlas.xy);\n    float _3128 = max(_2357_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3133;\n    if (_2357_fa_shadow_bias.x > 0.0f)\n    {\n        _3133 = _2357_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3133 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3057)) - _2357_fa_vsm_ax.w) * _2357_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3133 * (1.0f + (0.5f * b.w))) / _3128), _3039, _3128, ((_3039 * min(b.w, 3.0f)) * 0.5f) / _3128);\n    fa_vsm_fresh = float(_3021 >> 18);\n    return (_3021 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_678_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4117 = int(_2357_fa_shadow_cfg.x + 0.5f);\n    if (_4117 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4126 = _2357_fa_shadow_lcfg.y > 0.5f;\n    float _4136 = dot(world - _2357_fa_shadow_eye.xyz, _2357_fa_shadow_fwd.xyz);\n    float _4139;\n    if (_4126)\n    {\n        _4139 = _2357_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4117 - 1;\n        _4139 = fa_shadow_split_at(param);\n    }\n    if (_4136 > _4139)\n    {\n        return 1.0f;\n    }\n    int _4161 = int(_2357_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4126)\n    {\n        int _4178 = int(_2357_fa_vsm_sel.w + 0.5f);\n        float _4193 = log2(max(((_2357_fa_vsm_sel.x * _4136) + _2357_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2357_fa_vsm_sel.z;\n        int _4198 = clamp(int(floor(_4193)), 0, _4178);\n        own = _4198;\n        if (((_2357_fa_shadow_cfg.y > 0.0f) && (_4193 > 0.0f)) && (_4198 < _4178))\n        {\n            t = clamp((frac(_4193) - (1.0f - _2357_fa_shadow_cfg.y)) / _2357_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4223 = (_4161 == 2) && (own < _4178);\n        wide = _4223;\n        int _4225;\n        if (_4223)\n        {\n            _4225 = min((own + 2), _4178);\n        }\n        else\n        {\n            _4225 = own;\n        }\n        m = _4225;\n        end = _4178 + 1;\n        tries = _4178 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4241 = _4117 > 1;\n        bool _4248;\n        if (_4241)\n        {\n            _4248 = _4136 > _2357_fa_shadow_split.x;\n        }\n        else\n        {\n            _4248 = _4241;\n        }\n        if (_4248)\n        {\n            m = 1;\n        }\n        bool _4252 = _4117 > 2;\n        bool _4259;\n        if (_4252)\n        {\n            _4259 = _4136 > _2357_fa_shadow_split.y;\n        }\n        else\n        {\n            _4259 = _4252;\n        }\n        if (_4259)\n        {\n            m = 2;\n        }\n        bool _4263 = _4117 > 3;\n        bool _4270;\n        if (_4263)\n        {\n            _4270 = _4136 > _2357_fa_shadow_split.z;\n        }\n        else\n        {\n            _4270 = _4263;\n        }\n        if (_4270)\n        {\n            m = 3;\n        }\n        int _4274 = min(_4117, 4);\n        end = _4274;\n        tries = _4274;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4126)\n    {\n        pa = float4(dot(world, _2357_fa_vsm_ax.xyz), dot(world, _2357_fa_vsm_ay.xyz), dot(n, _2357_fa_vsm_ax.xyz), dot(n, _2357_fa_vsm_ay.xyz));\n        float _4310 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4316 = sqrt(1.0f - (_4310 * _4310));\n        pb = float4(dot(world, _2357_fa_vsm_az.xyz), dot(n, _2357_fa_vsm_az.xyz), _4316, min(_4316 / max(_4310, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4409;\n    int _4480;\n    float _4508;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4126)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4363 = fa_vsm_page_at(param_1, param_2);\n            float _4365 = _4363.w;\n            bool _4366 = _4365 >= 0.0f;\n            has = _4366;\n            none = (_4365 > (-1.5f)) && (!_4366);\n            if (_4366)\n            {\n                float4 param_3 = _4363;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4386 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4386;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4402 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4402;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4409 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4409 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4161;\n            float param_25 = _2357_fa_shadow_cfg.w;\n            float param_26 = _4409;\n            float _4451 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4451;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4480 = end;\n            }\n            else\n            {\n                _4480 = m + 1;\n            }\n            m = _4480;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4126)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2357_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4508 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4508 = _2357_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4527 = _2357_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4508, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4136 - (fa_shadow_split_at(param_29) - _4527)) / _4527, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4126)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4126)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4576 = max(_2357_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2357_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4136 - (_2357_fa_shadow_split.x - _4576)) / _4576, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4597;\n        if ((found + 1) < _4117)\n        {\n            _4597 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4597 = 1.0f;\n        }\n        s = lerp(s, _4597, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4769 = _678_fa_ct_b.y > 0.5f;\n    bool _4775;\n    if (_4769)\n    {\n        _4775 = _678_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4775 = _4769;\n    }\n    if (_4775)\n    {\n        float _4789 = dot(_678_fa_ct_fwd.xyz, fa_world_pos) + _678_fa_ct_fwd.w;\n        float4 _4797 = float4(fa_world_pos, 1.0f);\n        float _4803 = dot(_678_fa_ct_vpw, _4797);\n        if (_4803 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4822 = float2(dot(_678_fa_ct_vpx, _4797), dot(_678_fa_ct_vpy, _4797)) / _4803.xx;\n            float _4827 = (_4822.x * 0.5f) + 0.5f;\n            float _4831;\n            if (_678_fa_ct_a.y > 0.5f)\n            {\n                _4831 = (_4822.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4831 = 0.5f - (_4822.y * 0.5f);\n            }\n            bool _4847 = _4827 >= 0.0f;\n            bool _4853;\n            if (_4847)\n            {\n                _4853 = _4827 < 1.0f;\n            }\n            else\n            {\n                _4853 = _4847;\n            }\n            bool _4859;\n            if (_4853)\n            {\n                _4859 = _4831 >= 0.0f;\n            }\n            else\n            {\n                _4859 = _4853;\n            }\n            bool _4865;\n            if (_4859)\n            {\n                _4865 = _4831 < 1.0f;\n            }\n            else\n            {\n                _4865 = _4859;\n            }\n            if (_4865)\n            {\n                float4 _4890 = fa_screen_tex.Load(int3(clamp(int2(float2(_4827, _4831) * _678_fa_ct_a.zw), int2(0, 0), int2(_678_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4893 = _4890.w > 0.5f;\n                bool _4909;\n                if (_4893)\n                {\n                    _4909 = abs(_4789 - _4890.x) <= (((0.00200000009499490261077880859375f * _4789) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4909 = _4893;\n                }\n                if (_4909)\n                {\n                    rt_hit = true;\n                    rt_vis = _4890.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4916 = !rt_hit;\n    bool _4923;\n    if (!_4916)\n    {\n        _4923 = _678_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4923 = _4916;\n    }\n    if (_4923)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4932 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4932;\n    }\n    if (rt_hit)\n    {\n        float _4939;\n        if (_678_fa_ct_b.z > 0.5f)\n        {\n            _4939 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4939 = rt_vis;\n        }\n        return _4939;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7012 = _678_fa_ct_a.x < 0.5f;\n    bool _7019;\n    if (!_7012)\n    {\n        _7019 = _2357_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7019 = _7012;\n    }\n    if (_7019)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2357_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7032 = fa_light_texel(param);\n    float _7033 = _7032.y;\n    float len = _7033;\n    if (_7033 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7043 = _678_fa_stereo_px.x > 0.0f;\n    bool _7051;\n    if (_7043)\n    {\n        _7051 = gl_FragCoord.x >= _678_fa_stereo_px.x;\n    }\n    else\n    {\n        _7051 = _7043;\n    }\n    float4 _7052;\n    if (_7051)\n    {\n        _7052 = _678_fa_camera_pos_r;\n    }\n    else\n    {\n        _7052 = _678_fa_camera_pos;\n    }\n    float _7063 = length(world - _7052.xyz);\n    float _7072 = 1.0f - smoothstep(0.5f * _678_fa_ct_b.x, _678_fa_ct_b.x, _7063);\n    if (_7072 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7078 = len;\n    float _7081 = min(_7078, 0.89999997615814208984375f * dist);\n    len = _7081;\n    float _7086 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7063);\n    float _7091 = _7086 + (0.5f * _7081);\n    float3 _7097 = world + (gn * _7086);\n    float _7099 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7160;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7114 = (float(k) + _7099) * 0.083333335816860198974609375f;\n        float3 _7122 = _7097 + (l * (_7114 * len));\n        float4 _7128 = float4(_7122, 1.0f);\n        float _7133 = dot(_678_fa_ct_vpw, _7128);\n        if (_7133 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7151 = float2(dot(_678_fa_ct_vpx, _7128), dot(_678_fa_ct_vpy, _7128)) / _7133.xx;\n        float _7155 = _7151.x * 0.5f;\n        float _7156 = _7155 + 0.5f;\n        if (_678_fa_ct_a.y > 0.5f)\n        {\n            _7160 = (_7151.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7160 = 0.5f - (_7151.y * 0.5f);\n        }\n        bool _7176 = _7156 < 0.0f;\n        bool _7183;\n        if (!_7176)\n        {\n            _7183 = _7156 >= 1.0f;\n        }\n        else\n        {\n            _7183 = _7176;\n        }\n        bool _7190;\n        if (!_7183)\n        {\n            _7190 = _7160 < 0.0f;\n        }\n        else\n        {\n            _7190 = _7183;\n        }\n        bool _7197;\n        if (!_7190)\n        {\n            _7197 = _7160 >= 1.0f;\n        }\n        else\n        {\n            _7197 = _7190;\n        }\n        if (_7197)\n        {\n            break;\n        }\n        float4 _7221 = fa_screen_tex.Load(int3(clamp(int2(float2(_7156, _7160) * _678_fa_ct_a.zw), int2(0, 0), int2(_678_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7221.w < 0.5f)\n        {\n            continue;\n        }\n        float _7239 = (dot(_678_fa_ct_fwd.xyz, _7122) + _678_fa_ct_fwd.w) - _7221.x;\n        if ((_7239 > _7086) && (_7239 < _7091))\n        {\n            occ = max(occ, (1.0f - (_7114 * _7114)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7156, 0.5f - _7155), min(_7160, 1.0f - _7160))));\n        }\n    }\n    return 1.0f - (occ * _7072);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7406 = fa_baked_keep(param);\n    if (_7406 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10503 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10503;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7432 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10505 = _7432.color;\n    float _10506 = _7432.attenuation;\n    float _10507 = _7432.shadow;\n    bool _7436 = shadow_always || fa_light_is_area;\n    bool _7443;\n    if (!_7436)\n    {\n        _7443 = _2357_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7443 = _7436;\n    }\n    bool _7452;\n    if (!_7443)\n    {\n        _7452 = dot(seen, _7432.direction) > 0.0f;\n    }\n    else\n    {\n        _7452 = _7443;\n    }\n    bool _7461;\n    if (!_7452)\n    {\n        _7461 = dot(coat, _7432.direction) > 0.0f;\n    }\n    else\n    {\n        _7461 = _7452;\n    }\n    bool _7468;\n    if (_7461)\n    {\n        _7468 = _7432.type == 0;\n    }\n    else\n    {\n        _7468 = _7461;\n    }\n    if (_7468 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7432.direction;\n        float _7479 = fa_shadow_factor(param_5, param_6);\n        _10507 = _7479;\n        _10505 *= _7479;\n    }\n    else\n    {\n        bool _7494;\n        if (_7461)\n        {\n            _7494 = _7432.type != 0;\n        }\n        else\n        {\n            _7494 = _7461;\n        }\n        bool _7500;\n        if (_7494)\n        {\n            _7500 = _10506 > 0.0f;\n        }\n        else\n        {\n            _7500 = _7494;\n        }\n        if (_7500)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7432.direction;\n            float _7519 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10507 = _7519;\n            _10505 *= _7519;\n        }\n    }\n    bool _7533;\n    if (_7461)\n    {\n        _7533 = _678_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7533 = _7461;\n    }\n    bool _7539;\n    if (_7533)\n    {\n        _7539 = _10506 > 0.0f;\n    }\n    else\n    {\n        _7539 = _7533;\n    }\n    if (_7539)\n    {\n        float _7546;\n        if (_7432.type == 0)\n        {\n            _7546 = 1000000000.0f;\n        }\n        else\n        {\n            _7546 = _7432._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7432.direction;\n        float param_18 = _7546;\n        float _7564 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10507 *= _7564;\n        _10505 *= _7564;\n    }\n    float _7577 = _10506;\n    float _7578 = _7577 * _7406;\n    _10506 = _7578;\n    float3 _7582 = _10505;\n    float3 _7583 = _7582 * _7406;\n    _10505 = _7583;\n    LightSample _10522 = { _7432.direction, _7583, _7578, _10507, _7432._distance, _7432.type };\n    return _10522;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2357_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2357_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4641 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4644;\n            if (_4641 == 0)\n            {\n                _4644 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4652;\n                if (_4641 == 1)\n                {\n                    _4652 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4660;\n                    if (_4641 == 2)\n                    {\n                        _4660 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4668;\n                        if (_4641 == 3)\n                        {\n                            _4668 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4678 = (_4641 == 4).xxx;\n                            _4668 = float3(_4678.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4678.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4678.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4660 = _4668;\n                    }\n                    _4652 = _4660;\n                }\n                _4644 = _4652;\n            }\n            paint = lerp(_4644, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4700 = int(_2357_fa_shadow_cfg.x + 0.5f);\n    float _4710 = dot(world - _2357_fa_shadow_eye.xyz, _2357_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4713 = _4700 > 0;\n    bool _4722;\n    if (_4713)\n    {\n        int param = _4700 - 1;\n        _4722 = _4710 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4722 = _4713;\n    }\n    if (_4722)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4726 = _4700 > 1;\n        bool _4733;\n        if (_4726)\n        {\n            _4733 = _4710 > _2357_fa_shadow_split.x;\n        }\n        else\n        {\n            _4733 = _4726;\n        }\n        if (_4733)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4737 = _4700 > 2;\n        bool _4744;\n        if (_4737)\n        {\n            _4744 = _4710 > _2357_fa_shadow_split.y;\n        }\n        else\n        {\n            _4744 = _4737;\n        }\n        if (_4744)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4748 = _4700 > 3;\n        bool _4755;\n        if (_4748)\n        {\n            _4755 = _4710 > _2357_fa_shadow_split.z;\n        }\n        else\n        {\n            _4755 = _4748;\n        }\n        if (_4755)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7665 = int2(frag) & int2(3, 3);\n    int _7668 = _7665.x;\n    int _7671 = _7665.y;\n    int _7672 = _7671 & 1;\n    int _7685 = _7671 >> 1;\n    return (float((4 * ((2 * ((_7668 & 1) ^ _7672)) + _7672)) + ((2 * ((_7668 >> 1) ^ _7685)) + _7685)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7708 = _678_fa_retro.z > 0.5f;\n    if (_7708)\n    {\n        float3 param = c;\n        float3 _7713 = fa_linear_to_srgb(param);\n        c = _7713;\n    }\n    float _7718 = exp2(_678_fa_retro.x) - 1.0f;\n    float _7723;\n    if (_678_fa_retro.y > 0.5f)\n    {\n        float _7733;\n        if (gl_FragCoord.x >= _678_fa_stereo_px.x)\n        {\n            _7733 = _678_fa_stereo_px.x;\n        }\n        else\n        {\n            _7733 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7733, 0.0f);\n        _7723 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7723 = 0.5f;\n    }\n    c = floor((c * _7718) + _7723.xxx) / _7718.xxx;\n    if (_7708)\n    {\n        float3 param_2 = c;\n        float3 _7763 = fa_srgb_to_linear(param_2);\n        c = _7763;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10066 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10066 = -_10066;\n    }\n    float2 param = fa_uv;\n    float2 _9582 = fa_retro_uv(param);\n    bool _9589 = _678_fa_stereo_px.x > 0.0f;\n    bool _9597;\n    if (_9589)\n    {\n        _9597 = gl_FragCoord.x >= _678_fa_stereo_px.x;\n    }\n    else\n    {\n        _9597 = _9589;\n    }\n    float4 _9598;\n    if (_9597)\n    {\n        _9598 = _678_fa_camera_pos_r;\n    }\n    else\n    {\n        _9598 = _678_fa_camera_pos;\n    }\n    float3 _9610 = normalize(_9598.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10079 = { fa_world_pos, _10066, fa_world_tangent, _9582, fa_vertex_color, _9610, gl_FrontFacing };\n    SurfaceInput param_2 = _10079;\n    Surface _9618 = fa_standard_surface(param_2);\n    float3 _10105 = _9618.albedo;\n    float _10106 = _9618.alpha;\n    float3 _10107 = _9618.normal;\n    float _10108 = _9618.metallic;\n    float _10109 = _9618.roughness;\n    float _10110 = _9618.occlusion;\n    float3 _10111 = _9618.emission;\n    float _10112 = _9618.clearcoat;\n    float _10113 = _9618.clearcoat_roughness;\n    float3 _10114 = _9618.sheen_color;\n    float _10115 = _9618.sheen_roughness;\n    float _10116 = _9618.anisotropy;\n    float _10117 = _9618.anisotropy_rotation;\n    float _10118 = _9618.specular;\n    float _10119 = _9618.ior;\n    float3 _10120 = _9618.specular_color;\n    float _10121 = _9618.transmission;\n    float _10122 = _9618.thickness;\n    float3 _10123 = _9618.attenuation_color;\n    float _10124 = _9618.attenuation_distance;\n    float _10125 = _9618.hair;\n    float _10126 = _9618.hair_shift;\n    float _10127 = _9618.hair_secondary_shift;\n    float3 _10128 = _9618.hair_secondary_color;\n    float _10129 = _9618.hair_wrap;\n    float2 _10130 = _9618.hair_flow;\n    SurfaceInput _10087 = { fa_world_pos, _10066, fa_world_tangent, _9582, fa_vertex_color, _9610, gl_FrontFacing };\n    SurfaceInput param_3 = _10087;\n    Surface param_4 = _9618;\n    surface(param_3, param_4);\n    _10105 = param_4.albedo;\n    _10106 = param_4.alpha;\n    _10107 = param_4.normal;\n    _10108 = param_4.metallic;\n    _10109 = param_4.roughness;\n    _10110 = param_4.occlusion;\n    _10111 = param_4.emission;\n    _10112 = param_4.clearcoat;\n    _10113 = param_4.clearcoat_roughness;\n    _10114 = param_4.sheen_color;\n    _10115 = param_4.sheen_roughness;\n    _10116 = param_4.anisotropy;\n    _10117 = param_4.anisotropy_rotation;\n    _10118 = param_4.specular;\n    _10119 = param_4.ior;\n    _10120 = param_4.specular_color;\n    _10121 = param_4.transmission;\n    _10122 = param_4.thickness;\n    _10123 = param_4.attenuation_color;\n    _10124 = param_4.attenuation_distance;\n    _10125 = param_4.hair;\n    _10126 = param_4.hair_shift;\n    _10127 = param_4.hair_secondary_shift;\n    _10128 = param_4.hair_secondary_color;\n    _10129 = param_4.hair_wrap;\n    _10130 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10066;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10105 = param_7;\n    _10107 = param_8;\n    if (_678_fa_emissive.w < 0.5f)\n    {\n        Surface _10236 = { _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124, _10125, _10126, _10127, _10128, _10129, _10130 };\n        Surface param_9 = _10236;\n        float3 param_10 = _10066;\n        fa_apply_weather(param_9, param_10);\n        _10105 = param_9.albedo;\n        _10106 = param_9.alpha;\n        _10107 = param_9.normal;\n        _10108 = param_9.metallic;\n        _10109 = param_9.roughness;\n        _10110 = param_9.occlusion;\n        _10111 = param_9.emission;\n        _10112 = param_9.clearcoat;\n        _10113 = param_9.clearcoat_roughness;\n        _10114 = param_9.sheen_color;\n        _10115 = param_9.sheen_roughness;\n        _10116 = param_9.anisotropy;\n        _10117 = param_9.anisotropy_rotation;\n        _10118 = param_9.specular;\n        _10119 = param_9.ior;\n        _10120 = param_9.specular_color;\n        _10121 = param_9.transmission;\n        _10122 = param_9.thickness;\n        _10123 = param_9.attenuation_color;\n        _10124 = param_9.attenuation_distance;\n        _10125 = param_9.hair;\n        _10126 = param_9.hair_shift;\n        _10127 = param_9.hair_secondary_shift;\n        _10128 = param_9.hair_secondary_color;\n        _10129 = param_9.hair_wrap;\n        _10130 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_678_fa_emissive.w > 0.5f)\n    {\n        result = _10105;\n    }\n    else\n    {\n        float3 _9669 = _10107;\n        float3 _9670 = normalize(_9669);\n        _10107 = _9670;\n        float3 param_11 = _9670;\n        SurfaceInput _10095 = { fa_world_pos, _10066, fa_world_tangent, _9582, fa_vertex_color, _9610, gl_FrontFacing };\n        SurfaceInput param_12 = _10095;\n        Surface _10289 = { _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124, _10125, _10126, _10127, _10128, _10129, _10130 };\n        Surface param_13 = _10289;\n        float3 param_14 = fa_indirect_diffuse(param_11);\n        float3 lit = ambient(param_12, param_13, param_14);\n        int _9689 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9689; ln++)\n        {\n            int param_15 = ln;\n            int _9702 = fa_cl_light(param_15);\n            int param_16 = _9702;\n            if (fa_baked_keep(param_16) <= 0.0f)\n            {\n                continue;\n            }\n            int param_17 = _9702;\n            float3 param_18 = fa_world_pos;\n            float3 param_19 = _10066;\n            float3 param_20 = _10066;\n            float3 param_21 = _10066;\n            bool param_22 = true;\n            LightSample _9723 = fa_light_shadowed(param_17, param_18, param_19, param_20, param_21, param_22);\n            SurfaceInput _10103 = { fa_world_pos, _10066, fa_world_tangent, _9582, fa_vertex_color, _9610, gl_FrontFacing };\n            SurfaceInput param_23 = _10103;\n            Surface _10316 = { _10105, _10106, _10107, _10108, _10109, _10110, _10111, _10112, _10113, _10114, _10115, _10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124, _10125, _10126, _10127, _10128, _10129, _10130 };\n            Surface param_24 = _10316;\n            LightSample param_25 = _9723;\n            lit += light(param_23, param_24, param_25);\n        }\n        result = lit;\n    }\n    float3 _9738 = result;\n    float3 _9739 = _9738 + _10111;\n    result = _9739;\n    float3 param_26 = _9739;\n    float3 param_27 = fa_world_pos;\n    result = fa_shadow_debug(param_26, param_27);\n    bool _9748 = _678_fa_fog.w > 0.0f;\n    bool _9755;\n    if (!_9748)\n    {\n        _9755 = _678_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9755 = _9748;\n    }\n    if (_9755)\n    {\n        bool _9771;\n        if (_9589)\n        {\n            _9771 = gl_FragCoord.x >= _678_fa_stereo_px.x;\n        }\n        else\n        {\n            _9771 = _9589;\n        }\n        float4 _9772;\n        if (_9771)\n        {\n            _9772 = _678_fa_camera_pos_r;\n        }\n        else\n        {\n            _9772 = _678_fa_camera_pos;\n        }\n        float3 _9782 = fa_world_pos - _9772.xyz;\n        float _9788 = dot(_9782, _678_fa_fog_c.xyz);\n        bool _9792 = _678_fa_fog_c.w > 0.5f;\n        float _9793;\n        if (_9792)\n        {\n            _9793 = _9788;\n        }\n        else\n        {\n            _9793 = length(_9782);\n        }\n        float _9805 = _9793 - _678_fa_fog_b.x;\n        if (_9805 > 0.0f)\n        {\n            float _9814 = _678_fa_fog.w * _9805;\n            float tau = _9814 * _9814;\n            if (_678_fa_fog_b.y > 0.0f)\n            {\n                float _9830;\n                if (_9792)\n                {\n                    _9830 = fa_world_pos.y - (_678_fa_fog_c.y * _9788);\n                }\n                else\n                {\n                    bool _9850;\n                    if (_9589)\n                    {\n                        _9850 = gl_FragCoord.x >= _678_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9850 = _9589;\n                    }\n                    float4 _9851;\n                    if (_9850)\n                    {\n                        _9851 = _678_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9851 = _678_fa_camera_pos;\n                    }\n                    _9830 = _9851.y;\n                }\n                float _9870 = lerp(_9830, fa_world_pos.y, clamp(_678_fa_fog_b.x / _9793, 0.0f, 1.0f));\n                float _9874 = fa_world_pos.y - _9870;\n                float _9879 = _9870 - _678_fa_fog_b.z;\n                float _9884 = fa_world_pos.y - _678_fa_fog_b.z;\n                bool _9887 = _9879 <= 0.0f;\n                bool _9888 = !_9887;\n                bool _9894;\n                if (_9888)\n                {\n                    _9894 = _678_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9894 = _9887;\n                }\n                float _9895;\n                if (_9894)\n                {\n                    _9895 = _678_fa_fog_b.y;\n                }\n                else\n                {\n                    _9895 = _678_fa_fog_b.y * exp(-min(_678_fa_fog_b.w * _9879, 80.0f));\n                }\n                bool _9922;\n                if (_9888)\n                {\n                    _9922 = _678_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9922 = _9887;\n                }\n                float _9923;\n                if (_9922)\n                {\n                    _9923 = _678_fa_fog_b.y * _9879;\n                }\n                else\n                {\n                    _9923 = (_678_fa_fog_b.y * (1.0f - exp(-min(_678_fa_fog_b.w * _9879, 80.0f)))) / _678_fa_fog_b.w;\n                }\n                bool _9948 = _9884 <= 0.0f;\n                bool _9955;\n                if (!_9948)\n                {\n                    _9955 = _678_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9955 = _9948;\n                }\n                float _9956;\n                if (_9955)\n                {\n                    _9956 = _678_fa_fog_b.y * _9884;\n                }\n                else\n                {\n                    _9956 = (_678_fa_fog_b.y * (1.0f - exp(-min(_678_fa_fog_b.w * _9884, 80.0f)))) / _678_fa_fog_b.w;\n                }\n                float _9983;\n                if (abs(_9874) < 0.001000000047497451305389404296875f)\n                {\n                    _9983 = _9895;\n                }\n                else\n                {\n                    _9983 = (_9956 - _9923) / _9874;\n                }\n                tau += (_9805 * max(_9983, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_678_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9793 - _678_fa_retro_b.x) / max(_678_fa_retro_b.y - _678_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _678_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_678_fa_retro.x > 0.0f)\n    {\n        float3 param_28 = result;\n        float3 _10053 = fa_retro_depth(param_28);\n        result = _10053;\n    }\n    fa_frag_color = float4(result, _10106);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_678",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2357",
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
            "inst_name": "_678",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2357",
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
            "inst_name": "_678",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2357",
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
            "inst_name": "_678",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2357",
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
