{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
  "slang": "hlsl5",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _481 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _481;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _488 = _309.world_pos;\n    fa_world_pos = _488;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_488, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _493 = clip;\n        inside = _493.w + (_356 * _493.x);\n        _493.x = (0.5f * _493.x) + ((0.5f * _356) * _493.w);\n        clip = _493;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7021[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _847_fa_camera_pos : packoffset(c0);\n    float4 _847_fa_ambient : packoffset(c1);\n    float4 _847_fa_base_color : packoffset(c2);\n    float4 _847_fa_emissive : packoffset(c3);\n    float4 _847_fa_model_emissive : packoffset(c4);\n    float4 _847_fa_pbr : packoffset(c5);\n    float4 _847_fa_maps : packoffset(c6);\n    float4 _847_fa_fog : packoffset(c7);\n    float4 _847_fa_fog_b : packoffset(c8);\n    float4 _847_fa_fog_c : packoffset(c9);\n    float4 _847_fa_counts : packoffset(c10);\n    float4 _847_fa_env_sky : packoffset(c11);\n    float4 _847_fa_env_horizon : packoffset(c12);\n    float4 _847_fa_time : packoffset(c13);\n    float4 _847_fa_cl_vpx : packoffset(c14);\n    float4 _847_fa_cl_vpy : packoffset(c15);\n    float4 _847_fa_cl_vpw : packoffset(c16);\n    float4 _847_fa_cl_fwd : packoffset(c17);\n    float4 _847_fa_cl_grid : packoffset(c18);\n    float4 _847_fa_cl_info : packoffset(c19);\n    float4 _847_fa_layers_a : packoffset(c20);\n    float4 _847_fa_layers_b : packoffset(c21);\n    float4 _847_fa_layers_c : packoffset(c22);\n    float4 _847_fa_layers_d : packoffset(c23);\n    float4 _847_fa_ct_a : packoffset(c24);\n    float4 _847_fa_ct_b : packoffset(c25);\n    float4 _847_fa_ct_vpx : packoffset(c26);\n    float4 _847_fa_ct_vpy : packoffset(c27);\n    float4 _847_fa_ct_vpw : packoffset(c28);\n    float4 _847_fa_ct_fwd : packoffset(c29);\n    float4 _847_fa_tr_a : packoffset(c30);\n    float4 _847_fa_tr_b : packoffset(c31);\n    float4 _847_fa_probe_sh[9] : packoffset(c32);\n    float4 _847_fa_atlas : packoffset(c41);\n    float4 _847_fa_rpa_tile : packoffset(c42);\n    float4 _847_fa_rpa_pos : packoffset(c43);\n    float4 _847_fa_rpa_bx : packoffset(c44);\n    float4 _847_fa_rpa_by : packoffset(c45);\n    float4 _847_fa_rpa_bz : packoffset(c46);\n    float4 _847_fa_rpb_tile : packoffset(c47);\n    float4 _847_fa_rpb_pos : packoffset(c48);\n    float4 _847_fa_rpb_bx : packoffset(c49);\n    float4 _847_fa_rpb_by : packoffset(c50);\n    float4 _847_fa_rpb_bz : packoffset(c51);\n    float4 _847_fa_gi : packoffset(c52);\n    float4 _847_fa_gi_px : packoffset(c53);\n    float4 _847_fa_pv : packoffset(c54);\n    float4 _847_fa_retro : packoffset(c55);\n    float4 _847_fa_retro_b : packoffset(c56);\n    float4 _847_fa_layers_e : packoffset(c57);\n    float4 _847_fa_layers_f : packoffset(c58);\n    float4 _847_fa_leaf_a : packoffset(c59);\n    float4 _847_fa_leaf_b : packoffset(c60);\n    float4 _847_fa_weather : packoffset(c61);\n    float4 _847_fa_weather2 : packoffset(c62);\n    float4 _847_fa_vt[5] : packoffset(c63);\n    float4 _847_fa_weather3 : packoffset(c68);\n    float4 _847_fa_weather4 : packoffset(c69);\n    float4 _847_fa_camera_pos_r : packoffset(c70);\n    float4 _847_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2709_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2709_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2709_fa_shadow_info[4] : packoffset(c20);\n    float4 _2709_fa_shadow_split : packoffset(c24);\n    float4 _2709_fa_shadow_cfg : packoffset(c25);\n    float4 _2709_fa_shadow_bias : packoffset(c26);\n    float4 _2709_fa_shadow_eye : packoffset(c27);\n    float4 _2709_fa_shadow_fwd : packoffset(c28);\n    float4 _2709_fa_shadow_lcfg : packoffset(c29);\n    float4 _2709_fa_vsm_win[12] : packoffset(c30);\n    float4 _2709_fa_vsm_ax : packoffset(c42);\n    float4 _2709_fa_vsm_ay : packoffset(c43);\n    float4 _2709_fa_vsm_az : packoffset(c44);\n    float4 _2709_fa_vsm_sel : packoffset(c45);\n    float4 _2709_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _10639_alphaCutoff : packoffset(c0);\n    float _10639_fa_pad0 : packoffset(c0.y);\n    float _10639_fa_pad1 : packoffset(c0.z);\n    float _10639_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> mask : register(t6);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10701;\n    if (_847_fa_retro_b.z > 0.5f)\n    {\n        _10701 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10701 = uv;\n    }\n    return _10701;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1975 = _847_fa_cl_info.x < 0.0f;\n    bool _1982;\n    if (!_1975)\n    {\n        _1982 = _847_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1982 = _1975;\n    }\n    bool _1990;\n    if (!_1982)\n    {\n        _1990 = _847_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1990 = _1982;\n    }\n    bool _1997;\n    if (!_1990)\n    {\n        _1997 = _847_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1997 = _1990;\n    }\n    bool _2004;\n    if (!_1997)\n    {\n        _2004 = _847_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _2004 = _1997;\n    }\n    if (_2004)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _2014 = float4(world_pos, 1.0f);\n    float _2020 = dot(_847_fa_cl_vpw, _2014);\n    if (!(_2020 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2042 = float2(dot(_847_fa_cl_vpx, _2014), dot(_847_fa_cl_vpy, _2014)) / _2020.xx;\n    int _2046 = int(_847_fa_cl_grid.x);\n    int _2050 = int(_847_fa_cl_grid.y);\n    int param = (int(_847_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_847_fa_cl_fwd.xyz, world_pos) + _847_fa_cl_fwd.w, _847_fa_cl_grid.w) / _847_fa_cl_grid.w) * _847_fa_cl_grid.z)), 0, int(_847_fa_cl_info.y) - 1) * _2050) + clamp(int(floor(((_2042.y * 0.5f) + 0.5f) * _847_fa_cl_grid.y)), 0, _2050 - 1)) * _2046)) + clamp(int(floor(((_2042.x * 0.5f) + 0.5f) * _847_fa_cl_grid.x)), 0, _2046 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2126 = fa_cluster_texel(param);\n    return int2(int(_2126.x), int(_2126.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9003 = dot(_847_fa_ct_fwd.xyz, world_pos) + _847_fa_ct_fwd.w;\n    float _9006 = fwidth(_9003);\n    bool _9009 = _847_fa_ct_b.y > 0.5f;\n    bool _9016;\n    if (!_9009)\n    {\n        _9016 = _847_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9016 = _9009;\n    }\n    if (_9016)\n    {\n        fa_rt_slope = min(1.5f * _9006, 0.100000001490116119384765625f * _9003);\n    }\n    fa_cl_ndir = int(_847_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9031 = fa_cluster_lookup(param);\n    fa_cl_slot = _9031.x;\n    fa_cl_local = _9031.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10266;\n    if (info.x < 0.0f)\n    {\n        _10266 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10266 = info.x;\n    }\n    int _10277 = int(_10266);\n    int param = _10277 + (level >> 1);\n    float4 _10284 = fa_vt_texel(param);\n    float2 _10289;\n    if ((level & 1) == 0)\n    {\n        _10289 = _10284.xy;\n    }\n    else\n    {\n        _10289 = _10284.zw;\n    }\n    float2 _10307 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10310 = frac(uv);\n    float2 _10324 = min(floor((_10310 * _10307) * 0.0078125f.xx), ceil(_10307 * 0.0078125f.xx) - 1.0f.xx);\n    int _10340 = (int(_10289.x) + (int(_10324.y) * int(_10289.y))) + int(_10324.x);\n    int param_1 = (_10277 + 8) + (_10340 >> 2);\n    float4 _10348 = fa_vt_texel(param_1);\n    int _10351 = _10340 & 3;\n    float _10355;\n    if (_10351 == 0)\n    {\n        _10355 = _10348.x;\n    }\n    else\n    {\n        float _10363;\n        if (_10351 == 1)\n        {\n            _10363 = _10348.y;\n        }\n        else\n        {\n            float _10371;\n            if (_10351 == 2)\n            {\n                _10371 = _10348.z;\n            }\n            else\n            {\n                _10371 = _10348.w;\n            }\n            _10363 = _10371;\n        }\n        _10355 = _10363;\n    }\n    float _10385 = max(_10355 - 1.0f, 0.0f);\n    float _10390 = floor(_10385 * 0.000244140625f);\n    float _10395 = _10385 - (_10390 * 4096.0f);\n    float _10399 = floor(_10395 * 0.015625f);\n    float2 _10415 = max(floor(info.yz * exp2(-_10390)), 1.0f.xx);\n    return float4((((float2(_10395 - (_10399 * 64.0f), _10399) * 136.0f) + 4.0f.xx) + clamp((_10310 * _10415) - (min(floor(_10324 * exp2(float(level) - _10390)), ceil(_10415 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10415 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10468 = dx * info.yz;\n    float2 _10473 = dy * info.yz;\n    float _10477 = dot(_10468, _10468);\n    float _10481 = dot(_10473, _10473);\n    float _10502 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10511 = clamp((0.5f * log2(max(max(min(_10477, _10481), max(_10477, _10481) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10502);\n    float _10514 = floor(_10511);\n    weight = _10511 - _10514;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10514);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10514 + 1.0f, _10502));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10541 = dx * tap.zw;\n    float2 _10546 = dy * tap.zw;\n    float _10554 = max(length(_10541), length(_10546)) * side;\n    float _10558;\n    if (_10554 > 4.0f)\n    {\n        _10558 = 4.0f / _10554;\n    }\n    else\n    {\n        _10558 = 1.0f;\n    }\n    return float4(_10541 * _10558, _10546 * _10558);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10600 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10606 = min(_10600, 128.0f.xx - _10600);\n    float3 _10619 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10627 = (min(_10606.x, _10606.y) < 2.0f).xxx;\n    return float4(float3(_10627.x ? 0.0f.xxx.x : _10619.x, _10627.y ? 0.0f.xxx.y : _10619.y, _10627.z ? 0.0f.xxx.z : _10619.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10685 = fa_linear_to_srgb(param);\n        c = _10685;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10693 = fa_srgb_to_linear(param_1);\n            c = _10693;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _769;\n    if (i.front_facing)\n    {\n        _769 = i.world_normal;\n    }\n    else\n    {\n        _769 = -i.world_normal;\n    }\n    float3 _793 = normalize(i.world_tangent.xyz - (_769 * dot(_769, i.world_tangent.xyz)));\n    float3 _820 = normalize(((_793 * m.x) + ((cross(_769, _793) * i.world_tangent.w) * m.y)) + (_769 * m.z));\n    float3 _823;\n    if (i.front_facing)\n    {\n        _823 = _820;\n    }\n    else\n    {\n        _823 = -_820;\n    }\n    return _823;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10830 = ddx(i.uv);\n    float2 _10834 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_847_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _847_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10830;\n        float2 param_3 = _10834;\n        float param_4 = _847_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10830;\n        float2 param_9 = _10834;\n        float4 param_10 = param_5;\n        float param_11 = _847_fa_vt[0].w;\n        float4 _10874 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10830;\n        float2 param_13 = _10834;\n        float4 param_14 = param_6;\n        float param_15 = _847_fa_vt[0].w;\n        float4 _10885 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10874.xy, _10874.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10885.xy, _10885.zw), param_7.xxxx);\n        if (_847_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _847_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _847_fa_env_horizon.w);\n    }\n    float param_19 = _847_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10944 = fa_tex_fix(param_21, param_22);\n    float4 _16235 = base_t;\n    _16235.x = _10944.x;\n    _16235.y = _10944.y;\n    _16235.z = _10944.z;\n    base_t = _16235;\n    float4 _10958 = (_16235 * _847_fa_base_color) * i.vertex_color;\n    float3 _15888 = i.world_normal;\n    float2 _15911 = 0.0f.xx;\n    if (_847_fa_maps.z > 0.5f)\n    {\n        float2 _10978 = ddx(i.uv);\n        float2 _10982 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_847_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _847_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _10978;\n            float2 param_26 = _10982;\n            float param_27 = _847_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _10978;\n            float2 param_32 = _10982;\n            float4 param_33 = param_28;\n            float param_34 = _847_fa_vt[1].w;\n            float4 _11021 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _10978;\n            float2 param_36 = _10982;\n            float4 param_37 = param_29;\n            float param_38 = _847_fa_vt[1].w;\n            float4 _11032 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11021.xy, _11021.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11032.xy, _11032.zw), param_30.xxxx);\n            if (_847_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _847_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _847_fa_env_horizon.w);\n        }\n        float param_42 = _847_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11091 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11091 * 2.0f) - 1.0f.xxx;\n        bool _11098 = _847_fa_layers_f.w > 0.5f;\n        bool _11105;\n        if (_11098)\n        {\n            _11105 = _847_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11105 = _11098;\n        }\n        if (_11105)\n        {\n            _15911 = m.xy;\n        }\n        else\n        {\n            float3 _11114 = m;\n            float2 _11116 = _11114.xy * _847_fa_maps.x;\n            float3 _16244 = _11114;\n            _16244.x = _11116.x;\n            _16244.y = _11116.y;\n            m = _16244;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _16244;\n            _15888 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11130 = ddx(i.uv);\n    float2 _11134 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_847_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _847_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11130;\n        float2 param_51 = _11134;\n        float param_52 = _847_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11130;\n        float2 param_57 = _11134;\n        float4 param_58 = param_53;\n        float param_59 = _847_fa_vt[2].w;\n        float4 _11173 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11130;\n        float2 param_61 = _11134;\n        float4 param_62 = param_54;\n        float param_63 = _847_fa_vt[2].w;\n        float4 _11184 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11173.xy, _11173.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11184.xy, _11184.zw), param_55.xxxx);\n        if (_847_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _847_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _847_fa_env_horizon.w);\n    }\n    float param_67 = _847_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11242 = fa_tex_fix(param_69, param_70);\n    float4 _16248 = mrt;\n    _16248.x = _11242.x;\n    _16248.y = _11242.y;\n    _16248.z = _11242.z;\n    mrt = _16248;\n    float2 _11266 = ddx(i.uv);\n    float2 _11270 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_847_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _847_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11266;\n        float2 param_74 = _11270;\n        float param_75 = _847_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11266;\n        float2 param_80 = _11270;\n        float4 param_81 = param_76;\n        float param_82 = _847_fa_vt[3].w;\n        float4 _11309 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11266;\n        float2 param_84 = _11270;\n        float4 param_85 = param_77;\n        float param_86 = _847_fa_vt[3].w;\n        float4 _11320 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11309.xy, _11309.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11320.xy, _11320.zw), param_78.xxxx);\n        if (_847_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _847_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _847_fa_env_horizon.w);\n    }\n    float param_90 = _847_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11379 = fa_tex_fix(param_92, param_93);\n    float2 _11391 = ddx(i.uv);\n    float2 _11395 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_847_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _847_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11391;\n        float2 param_97 = _11395;\n        float param_98 = _847_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11391;\n        float2 param_103 = _11395;\n        float4 param_104 = param_99;\n        float param_105 = _847_fa_vt[4].w;\n        float4 _11434 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11391;\n        float2 param_107 = _11395;\n        float4 param_108 = param_100;\n        float param_109 = _847_fa_vt[4].w;\n        float4 _11445 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11434.xy, _11434.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11445.xy, _11445.zw), param_101.xxxx);\n        if (_847_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _847_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _847_fa_env_horizon.w);\n    }\n    float param_113 = _847_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11509 = fa_tex_fix(param_115, param_116);\n    float _15893 = _847_fa_layers_a.x;\n    float _15894 = _847_fa_layers_a.y;\n    float _15897 = _847_fa_layers_a.z;\n    float _15896 = _847_fa_layers_b.w;\n    float _15899 = _847_fa_layers_c.x;\n    if (_847_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_847_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _15893 *= _11379.y;\n            _15894 *= _11379.z;\n            _15896 *= occ_t.w;\n        }\n        if (_847_fa_layers_c.z > 1.5f)\n        {\n            _15897 *= mrt.x;\n            _15899 *= mrt.w;\n        }\n    }\n    Surface _15938 = { _10958.xyz, _10958.w, _15888, clamp(_847_fa_pbr.x * _11242.z, 0.0f, 1.0f), clamp(_847_fa_pbr.y * _11242.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_847_fa_maps.y * (_11379.x - 1.0f)), _847_fa_emissive.xyz + (_847_fa_model_emissive.xyz * _11509), _15893, _15894, _847_fa_layers_b.xyz, _15896, _15897, _847_fa_layers_a.w, _15899, _847_fa_layers_c.y, _847_fa_layers_d.xyz, _847_fa_tr_a.x, _847_fa_tr_a.y, _847_fa_tr_b.xyz, _847_fa_tr_a.z, _847_fa_layers_e.x, _847_fa_layers_e.y, _847_fa_layers_e.z, _847_fa_layers_f.xyz, _847_fa_layers_e.w, _15911 };\n    return _15938;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2206 = rect.zw - rect.xy;\n    float2 _2210 = _2206 * atlas;\n    float2 _2214 = ddx * _2210;\n    float2 _2218 = ddy * _2210;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2206), clamp(0.5f * log2(max(max(dot(_2214, _2214), dot(_2218, _2218)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2251 = _847_fa_counts.y < 0.5f;\n    bool _2258;\n    if (!_2251)\n    {\n        _2258 = _847_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2258 = _2251;\n    }\n    if (_2258)\n    {\n        return;\n    }\n    float3 _2264 = ddx(world_pos);\n    float3 _2267 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2271 = fa_cluster_texel(param);\n    int _2275 = int(_2271.w);\n    if (_2275 < 1)\n    {\n        return;\n    }\n    int _2285 = int(_847_fa_counts.y + 0.5f);\n    int param_1 = _2285;\n    float4 _2289 = fa_light_texel(param_1);\n    float2 _2292 = _2289.yz;\n    int _2296 = int(_2289.w);\n    int param_2 = _2285 + 1;\n    float4 _2301 = fa_light_texel(param_2);\n    float _2302 = _2301.x;\n    int _2308 = int(_847_fa_counts.w + 0.5f) - 1;\n    int _2312 = int(_2271.z);\n    float3 _2577;\n    for (int k = 0; k < _2275; k++)\n    {\n        int _2325 = _2312 + k;\n        int param_3 = _2296 + (_2325 >> 2);\n        int _2342 = (_2285 + 2) + (int(fa_light_texel(param_3)[_2325 & 3]) * 7);\n        int param_4 = _2342 + 6;\n        float4 _2347 = fa_light_texel(param_4);\n        if (((int(_2347.w + 0.5f) >> _2308) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2342;\n        float4 _2362 = fa_light_texel(param_5);\n        int param_6 = _2342 + 1;\n        float4 _2367 = fa_light_texel(param_6);\n        int param_7 = _2342 + 2;\n        float4 _2372 = fa_light_texel(param_7);\n        float3 _2375 = _2362.xyz;\n        float _2380 = dot(_2375, world_pos) + _2362.w;\n        float3 _2382 = _2367.xyz;\n        float _2387 = dot(_2382, world_pos) + _2367.w;\n        float3 _2389 = _2372.xyz;\n        float _2394 = dot(_2389, world_pos) + _2372.w;\n        bool _2399 = abs(_2380) > 0.5f;\n        bool _2407;\n        if (!_2399)\n        {\n            _2407 = abs(_2387) > 0.5f;\n        }\n        else\n        {\n            _2407 = _2399;\n        }\n        bool _2415;\n        if (!_2407)\n        {\n            _2415 = abs(_2394) > 0.5f;\n        }\n        else\n        {\n            _2415 = _2407;\n        }\n        if (_2415)\n        {\n            continue;\n        }\n        float _2430 = clamp(dot(geo_normal, normalize(_2389)) * _2347.z, 0.0f, 1.0f);\n        if (_2430 <= 0.0f)\n        {\n            continue;\n        }\n        float _2450 = (clamp((0.5f - abs(_2394)) * 10.0f, 0.0f, 1.0f) * _2430) * _2347.x;\n        float2 _2458 = float2(_2380 + 0.5f, 0.5f - _2387);\n        float2 _2468 = float2(dot(_2375, _2264), dot(_2382, _2264));\n        float2 _2478 = float2(dot(_2375, _2267), dot(_2382, _2267));\n        int param_8 = _2342 + 5;\n        float4 _2483 = fa_light_texel(param_8);\n        int param_9 = _2342 + 3;\n        float4 _2488 = fa_light_texel(param_9);\n        int param_10 = _2342 + 4;\n        float4 _2493 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2483.xyz;\n        bool _2503 = _2488.z > _2488.x;\n        if (_2503)\n        {\n            float4 param_11 = _2488;\n            float2 param_12 = _2458;\n            float2 param_13 = _2292;\n            float2 param_14 = _2468;\n            float2 param_15 = _2478;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2302 > 0.5f) && (_2302 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2529 = fa_dc_to_linear(param_16);\n                float4 _15989 = tx;\n                _15989.x = _2529.x;\n                _15989.y = _2529.y;\n                _15989.z = _2529.z;\n                tx = _15989;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2450 * tex_a) * _2483.w, 0.0f, 1.0f).xxx);\n        if (_2493.z > _2493.x)\n        {\n            float4 param_17 = _2493;\n            float2 param_18 = _2458;\n            float2 param_19 = _2292;\n            float2 param_20 = _2468;\n            float2 param_21 = _2478;\n            float4 _2573 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2302 > 1.5f)\n            {\n                float3 param_22 = _2573.xyz;\n                float3 _2583 = fa_dc_to_srgb(param_22);\n                _2577 = _2583;\n            }\n            else\n            {\n                _2577 = _2573.xyz;\n            }\n            float3 _2592 = (_2577 * 2.0f) - 1.0f.xxx;\n            float2 _2597 = _2592.xy * _2347.y;\n            float3 _2619 = (normalize(_2375) * _2597.x) + (normalize(_2382) * _2597.y);\n            float3 _2622 = normalize(normal);\n            normal = normalize(lerp(_2622, normalize((_2622 * max(_2592.z, 0.0500000007450580596923828125f)) + (_2619 - (_2622 * dot(_2622, _2619)))), clamp(_2450 * (_2503 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11838 = ix < org.x;\n    bool _11847;\n    if (!_11838)\n    {\n        _11847 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11847 = _11838;\n    }\n    bool _11855;\n    if (!_11847)\n    {\n        _11855 = iz < org.y;\n    }\n    else\n    {\n        _11855 = _11847;\n    }\n    bool _11864;\n    if (!_11855)\n    {\n        _11864 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11864 = _11855;\n    }\n    if (_11864)\n    {\n        return 0.0f;\n    }\n    int _11874 = ((ix & 31) * 32) + (iz & 31);\n    int _11879 = base + (_11874 >> 2);\n    float4 _11890 = fa_light_tex.Load(int3(int2(_11879 & 1023, _11879 >> 10), 0));\n    int _11893 = _11874 & 3;\n    float _11897;\n    if (_11893 == 0)\n    {\n        _11897 = _11890.x;\n    }\n    else\n    {\n        float _11905;\n        if (_11893 == 1)\n        {\n            _11905 = _11890.y;\n        }\n        else\n        {\n            float _11913;\n            if (_11893 == 2)\n            {\n                _11913 = _11890.z;\n            }\n            else\n            {\n                _11913 = _11890.w;\n            }\n            _11905 = _11913;\n        }\n        _11897 = _11905;\n    }\n    return float(y < (_11897 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_847_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11943 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11948 = _11943.xz - 0.5f.xx;\n    float2 _11951 = floor(_11948);\n    float2 _11955 = _11948 - _11951;\n    int _11959 = int(_11951.x);\n    int _11963 = int(_11951.y);\n    int _11967 = int(_847_fa_weather3.x);\n    int2 _11975 = int2(int(_847_fa_weather3.y), int(_847_fa_weather3.z));\n    int param = _11959;\n    int param_1 = _11963;\n    float _11983 = _11943.y;\n    float param_2 = _11983;\n    int param_3 = _11967;\n    int2 param_4 = _11975;\n    int _11991 = _11959 + 1;\n    int param_5 = _11991;\n    int param_6 = _11963;\n    float param_7 = _11983;\n    int param_8 = _11967;\n    int2 param_9 = _11975;\n    int _12005 = _11963 + 1;\n    int param_10 = _11959;\n    int param_11 = _12005;\n    float param_12 = _11983;\n    int param_13 = _11967;\n    int2 param_14 = _11975;\n    int param_15 = _11991;\n    int param_16 = _12005;\n    float param_17 = _11983;\n    int param_18 = _11967;\n    int2 param_19 = _11975;\n    float _12035 = _11955.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12035), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12035), _11955.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _847_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11625 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11635 = _11625 + dot(_11625, _11625.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11635.x + _11635.y) * _11635.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11649 = floor(p);\n    float2 _11652 = frac(p);\n    float2 _11660 = (_11652 * _11652) * (3.0f.xx - (_11652 * 2.0f));\n    float2 _11665 = mod(_11649, period.xx);\n    float2 _11672 = mod(_11649 + 1.0f.xx, period.xx);\n    float2 param = _11665;\n    float2 param_1 = float2(_11672.x, _11665.y);\n    float _11684 = _11660.x;\n    float2 param_2 = float2(_11665.x, _11672.y);\n    float2 param_3 = _11672;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11684), lerp(fa_hash21(param_2), fa_hash21(param_3), _11684), _11660.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11727 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11727 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11735 = xz * 3.0f;\n    float2 _11741 = mod(floor(_11735), 3840.0f.xx);\n    float2 param = _11741 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11759 = frac(_11735) - 0.5f.xx;\n    float2 param_1 = _11741 + 3.0f.xx;\n    float2 param_2 = _11741 + 29.0f.xx;\n    float2 _11777 = _11759 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11741 + 17.0f.xx;\n    float _11789 = frac((_847_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11792 = length(_11777);\n    float _11797 = _11792 - (_11789 * 0.3499999940395355224609375f);\n    return (_11777 / max(_11792, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11797 * 70.0f) * (((1.0f - _11789) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11797)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11759.x), abs(_11759.y))))) * _11727);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12051 = clamp(_847_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12051;\n    float _12055 = clamp(_847_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12055;\n    float _12059 = clamp(_847_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12059;\n    if (((_12051 <= 0.0f) && (_12055 <= 0.0f)) && (_12059 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12077 = 1.0f - fa_shelter(param);\n    float _12079 = wet;\n    float _12080 = _12079 * _12077;\n    wet = _12080;\n    float _12082 = snow;\n    float _12083 = _12082 * _12077;\n    snow = _12083;\n    float _12085 = pud;\n    float _12086 = _12085 * _12077;\n    pud = _12086;\n    if (((_12080 <= 0.0f) && (_12083 <= 0.0f)) && (_12086 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12101 = s.normal;\n    float _12105 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12101).y);\n    float _12108 = s.metallic;\n    float _12110 = 1.0f - clamp(_12108, 0.0f, 1.0f);\n    float _12114 = 1.0f - _12105;\n    float _12115 = wet * _12114;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12115) * _12110));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12115);\n    float _12138 = (0.300000011920928955078125f * _12115) * _12110;\n    if (_12138 > s.clearcoat)\n    {\n        s.clearcoat = _12138;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12151;\n    if (pud > 0.0f)\n    {\n        _12151 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12151 = 0.0f;\n    }\n    if (_12151 > 0.0f)\n    {\n        float2 _12169 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12169 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12169 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12202 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12151) * _12114;\n        if (_12202 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12202.xxx);\n            float _12217 = clamp(_847_fa_weather2.x, 0.0f, 1.0f);\n            if (_12217 > 0.0f)\n            {\n                float2 param_5 = _12169;\n                float param_6 = _12217;\n                float param_7 = fa_footprint;\n                float2 _12229 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12229.x, 0.0f, _12229.y) * _12202);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12202));\n            s.metallic *= (1.0f - _12202);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12202);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12202);\n            s.clearcoat = max(s.clearcoat, _12202);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_847_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12105 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12114;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12105);\n    s.clearcoat *= _12114;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _10639_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _853;\n    if (gl_FragCoord.x >= _847_fa_stereo_px.x)\n    {\n        _853 = _847_fa_stereo_px.x;\n    }\n    else\n    {\n        _853 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_853, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_847_fa_gi.w != 0.0f)\n    {\n        float _881 = fa_dither_noise();\n        bool _884;\n        if (_847_fa_gi.w > 0.0f)\n        {\n            _884 = _881 >= _847_fa_gi.w;\n        }\n        else\n        {\n            _884 = _881 < (-_847_fa_gi.w);\n        }\n        if (_884)\n        {\n            discard;\n        }\n    }\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12930 = float(3 << rootLevel);\n    float span = _12930;\n    float3 _12936 = floor(rel / _12930.xxx);\n    bool _12939 = any(bool3(_12936.x < 0.0f.xxx.x, _12936.y < 0.0f.xxx.y, _12936.z < 0.0f.xxx.z));\n    bool _12947;\n    if (!_12939)\n    {\n        _12947 = any(bool3(_12936.x >= dims.x, _12936.y >= dims.y, _12936.z >= dims.z));\n    }\n    else\n    {\n        _12947 = _12939;\n    }\n    if (_12947)\n    {\n        return 0;\n    }\n    int _12967 = int((_12936.x + (dims.x * (_12936.y + (dims.y * _12936.z)))) + 0.5f);\n    int param = base + (_12967 / 4);\n    int code = int(fa_light_texel(param)[_12967 & 3]);\n    float3 org = _12936 * span;\n    int _12985 = rootLevel + 2;\n    for (int k = 0; (k < _12985) && (code > 0); k++)\n    {\n        float _12998 = span;\n        float _12999 = _12998 * 0.5f;\n        span = _12999;\n        float3 _13001 = org;\n        float3 _13006 = step(_13001 + _12999.xxx, rel);\n        org = _13001 + (_13006 * _12999);\n        int _13024 = int(((_13006.x + (2.0f * _13006.y)) + (4.0f * _13006.z)) + 0.5f);\n        int param_1 = (base + code) + (_13024 / 4);\n        code = int(fa_light_texel(param_1)[_13024 & 3]);\n    }\n    int _13041;\n    if (code < 0)\n    {\n        _13041 = -code;\n    }\n    else\n    {\n        _13041 = 0;\n    }\n    return _13041;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6166_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6166_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6127 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6130 = _6127.x;\n    float _6132 = _6127.z;\n    float2 e = float2(_6130, _6132);\n    if (_6127.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6132)) * ((_6130 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6130)) * ((_6132 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13056 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13064 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13072 = fa_light_texel(param_2);\n    float _13076 = max(_13056.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13084 = (fa_world_pos - _13056.xyz) / _13076.xxx;\n    int _13091 = region + int(_13072.x + 0.5f);\n    int param_3 = _13091;\n    float3 param_4 = _13084;\n    float3 param_5 = _13064.xyz;\n    int param_6 = int(_13064.w + 0.5f);\n    int _13105 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13105 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13119 = _13084 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13123 = _13091 + _13105;\n    int param_7 = _13123;\n    float4 _13125 = fa_light_texel(param_7);\n    bool _13129 = _13125.x < 0.0f;\n    int _13132;\n    if (_13129)\n    {\n        _13132 = min(int(_13125.y + 0.5f), 8);\n    }\n    else\n    {\n        _13132 = 1;\n    }\n    float _13146 = 0.3257350027561187744140625f * n.y;\n    float _13150 = 0.3257350027561187744140625f * n.z;\n    float _13154 = 0.3257350027561187744140625f * n.x;\n    float _13161 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13168 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13177 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13184 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13197 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13207 = 8 + int(_13072.w);\n    int _13219;\n    float _13375;\n    float _13388;\n    float _13402;\n    for (int i = 0; i < _13132; i++)\n    {\n        if (_13129)\n        {\n            int param_8 = (_13123 + 1) + (i / 4);\n            _13219 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13219 = _13105;\n        }\n        float4 brick = _13125;\n        if (_13129)\n        {\n            int param_9 = _13091 + _13219;\n            brick = fa_light_texel(param_9);\n        }\n        int _13252 = int(brick.x + 0.5f);\n        int _13255 = _13252 & 15;\n        float _13259 = float(1 << _13255);\n        bool _13262 = !_13129;\n        bool _13268;\n        if (_13262)\n        {\n            _13268 = (_13252 & 16) != 0;\n        }\n        else\n        {\n            _13268 = _13262;\n        }\n        bool _13272 = (_13252 & 32) != 0;\n        float3 spot = _13084;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13129)\n        {\n            float3 _13281 = spot;\n            float3 _13290 = clamp(_13281, brick.yzw, brick.yzw + (3.0f * _13259).xxx);\n            float _13297 = 1.0f - (length(_13281 - _13290) / _13259);\n            within = _13297;\n            spot = _13290;\n            if (!(_13297 > 0.0f))\n            {\n                continue;\n            }\n            float _13307 = 1.0f - within;\n            pull = within / max(_13307 * _13307, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13076 * _13259;\n            info.x = float(_13255);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13334 = (spot - brick.yzw) / _13259.xxx;\n        float3 _13337 = floor(_13334);\n        float3 _13338 = clamp(_13337, 0.0f.xxx, 2.0f.xxx);\n        float3 _13343 = clamp(_13334 - _13338, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13207; k++)\n        {\n            float _13361 = float(k & 1);\n            float _13365 = float((k >> 1) & 1);\n            float _13369 = float((k >> 2) & 1);\n            if (_13361 > 0.5f)\n            {\n                _13375 = _13343.x;\n            }\n            else\n            {\n                _13375 = 1.0f - _13343.x;\n            }\n            if (_13365 > 0.5f)\n            {\n                _13388 = _13343.y;\n            }\n            else\n            {\n                _13388 = 1.0f - _13343.y;\n            }\n            if (_13369 > 0.5f)\n            {\n                _13402 = _13343.z;\n            }\n            else\n            {\n                _13402 = 1.0f - _13343.z;\n            }\n            float w = (_13375 * _13388) * _13402;\n            float3 _13416 = _13338 + float3(_13361, _13365, _13369);\n            int _13429 = int(((_13416.x + (4.0f * _13416.y)) + (16.0f * _13416.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13091 + _13219) + 1) + (_13429 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13449 = int(blocks[_13429 & 3]);\n            if (_13449 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13449 < 0))\n            {\n                continue;\n            }\n            float2 _13476 = float2(float(_13449 % 102) * 10.0f, 1024.0f + (float(_13449 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13272)\n            {\n                float2 param_11 = _13476 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13499 = ((_13119 - (brick.yzw + (_13416 * _13259))) * _13076) - moved;\n            float _13502 = length(_13499);\n            if (_13502 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13511 = _13499 / _13502.xxx;\n                float _13518 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13511, n)) * 0.5f);\n                w *= (_13518 * _13518);\n                if (!_13268)\n                {\n                    float3 param_12 = _13511;\n                    float2 param_13 = (_13476 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13539 = fa_gi_fetch(param_13);\n                    float _13546 = min(_13502 / _13072.y, 1.0f);\n                    float _13549 = _13539.x;\n                    if (_13546 > _13549)\n                    {\n                        float _13562 = max(_13539.y - (_13549 * _13549), 0.0f);\n                        float _13567 = _13546 - _13549;\n                        float _13576 = _13562 / max(_13562 + (_13567 * _13567), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_13576 * _13576) * _13576);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13476 + float2(0.5f, 10.5f);\n            float4 _13596 = fa_gi_fetch(param_14);\n            float2 param_15 = _13476 + float2(1.5f, 10.5f);\n            float4 _13601 = fa_gi_fetch(param_15);\n            float2 param_16 = _13476 + float2(2.5f, 10.5f);\n            float4 _13606 = fa_gi_fetch(param_16);\n            float2 param_17 = _13476 + float2(3.5f, 10.5f);\n            float4 _13611 = fa_gi_fetch(param_17);\n            float2 param_18 = _13476 + float2(4.5f, 10.5f);\n            float4 _13616 = fa_gi_fetch(param_18);\n            float2 param_19 = _13476 + float2(5.5f, 10.5f);\n            float4 _13621 = fa_gi_fetch(param_19);\n            float2 param_20 = _13476 + float2(6.5f, 10.5f);\n            here += ((((((((((_13596.xyz * 0.2820948064327239990234375f) + (float3(_13596.w, _13601.xy) * _13146)) + (float3(_13601.zw, _13606.x) * _13150)) + (_13606.yzw * _13154)) + (_13611.xyz * _13161)) + (float3(_13611.w, _13616.xy) * _13168)) + (float3(_13616.zw, _13621.x) * _13177)) + (_13621.yzw * _13184)) + (fa_gi_fetch(param_20).xyz * _13197)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _13712 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_13712 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_13712 / total));\n        weights += _13712;\n        if (_13262 || (_13712 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13337, 1.0f.xxx), 2.0f);\n        }\n        if (_13129 && (_13712 > strongest))\n        {\n            strongest = _13712;\n            spacing = _13076 * _13259;\n            info.x = float(_13255);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13072.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _13786 = !moving;\n    bool _13793;\n    if (_13786)\n    {\n        _13793 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13793 = _13786;\n    }\n    if (_13793)\n    {\n        return;\n    }\n    float4 _13798 = slot;\n    float _13800 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13798;\n    spacing = _13800;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _13809 = left * layer.w;\n    bool _13812 = !(left > 0.001000000047497451305389404296875f);\n    bool _13819;\n    if (!_13812)\n    {\n        _13819 = !(_13809 > 0.0f);\n    }\n    else\n    {\n        _13819 = _13812;\n    }\n    if (_13819)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13809);\n    left -= _13809;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _13837 = int(_847_fa_pv.x + 0.5f);\n    int _13842 = int(_847_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13842) && (i < 8); i++)\n    {\n        int param = _13837;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13884 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13884;\n        if (!(_13884.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13842 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6947 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6955 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6958 = int(_6947);\n    int _6961 = int(_6955);\n    float _6971 = _6955 - float(_6961);\n    int _7025 = (_6958 * 9) + _6961;\n    int _7045 = ((_6958 + 1) * 9) + _6961;\n    return lerp(lerp(_7021[_7025], _7021[_7025 + 1], _6971), lerp(_7021[_7045], _7021[_7045 + 1], _6971), _6947 - float(_6958));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _15797 = false;\n    float _15798 = 1.0f;\n    float _15799 = 1.0f;\n    float _15800 = 1.0f;\n    float _15801 = 0.0f;\n    float _15802 = 0.0f;\n    float _15803 = 0.0f;\n    float _15804 = 0.0f;\n    float _15806 = 1.0f;\n    bool _15807 = false;\n    float3 _15808 = 0.0f.xxx;\n    float _15809 = 1.0f;\n    float _15810 = 1.0f;\n    float _15811 = 1.0f;\n    float _15812 = 0.0f;\n    float _15813 = 0.0f;\n    float3 _15814 = float3(1.0f, 0.0f, 0.0f);\n    float3 _15815 = float3(0.0f, 0.0f, 1.0f);\n    float _15816 = 1.0f;\n    float _15817 = 1.0f;\n    bool _15818 = false;\n    float _15819 = 0.0f;\n    float3 _15820 = float3(1.0f, 0.0f, 0.0f);\n    float _15821 = 0.0f;\n    float _15822 = 0.0f;\n    float3 _15823 = 1.0f.xxx;\n    float _15824 = 0.0f;\n    float _7104 = clamp(s.specular, 0.0f, 1.0f);\n    float _7108 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7113 = (_7104 != 1.0f) || (_7108 != 1.5f);\n    bool _7121;\n    if (!_7113)\n    {\n        _7121 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7121 = _7113;\n    }\n    if (_7121)\n    {\n        float _7129 = (_7108 - 1.0f) / (_7108 + 1.0f);\n        f0 = lerp(min((_7129 * _7129).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7104, s.albedo, metallic.xxx);\n        _15798 = lerp(_7104, 1.0f, metallic);\n        _15797 = true;\n    }\n    float _7156 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7156 > 0.0f)\n    {\n        float _7164 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _15801 = _7156;\n        _15802 = _7164;\n        float _7171 = _7164 * _7164;\n        _15803 = _7171;\n        _15804 = _7171 * _7171;\n        float _7183 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _15806 = _7183;\n        _15799 = 1.0f - (_7156 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7183, 0.0f, 1.0f), 5.0f))));\n        _15797 = true;\n    }\n    float3 _7202 = max(s.sheen_color, 0.0f.xxx);\n    float _7211 = max(_7202.x, max(_7202.y, _7202.z));\n    if (_7211 > 0.0f)\n    {\n        float _7219 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _15807 = true;\n        _15808 = _7202;\n        _15809 = _7219;\n        _15810 = _7219 * _7219;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7219;\n        float _7236 = fa_sheen_albedo(param, param_1);\n        _15812 = _7236;\n        _15811 = 1.0f - min(_7211 * _7236, 1.0f);\n        _15797 = true;\n    }\n    _15800 = _15799 * _15811;\n    float _7255 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7255 != 0.0f)\n    {\n        float3 _7270 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7270;\n        if (dot(_7270, _7270) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7282 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7282.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7282.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7282.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7286 = t;\n        float3 _7287 = normalize(_7286);\n        t = _7287;\n        float3 _7312 = normalize((_7287 * cos(s.anisotropy_rotation)) + ((cross(n, _7287) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _15814 = _7312;\n        _15815 = cross(n, _7312);\n        float _7322 = roughness * roughness;\n        float _7328 = lerp(_7322, 1.0f, _7255 * _7255);\n        bool _7330 = _7255 > 0.0f;\n        _15816 = _7330 ? _7328 : _7322;\n        _15817 = _7330 ? _7322 : _7328;\n        _15813 = _7255;\n        _15797 = true;\n    }\n    float _7347 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7347 > 0.0f)\n    {\n        float3 _7362 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7362;\n        if (dot(_7362, _7362) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7373 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7373.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7373.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7373.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7377 = t_1;\n        float3 _7378 = normalize(_7377);\n        t_1 = _7378;\n        float3 _7387 = cross(n, _7378) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _15820 = normalize((t_1 * s.hair_flow.x) + (_7387 * s.hair_flow.y));\n        }\n        else\n        {\n            _15820 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7387 * sin(s.anisotropy_rotation)));\n        }\n        _15818 = true;\n        _15819 = _7347;\n        _15821 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _15822 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _15823 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _15824 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7347;\n        _15797 = true;\n    }\n    FaLayers _15853 = { _15797, _15798, _15799, _15800, _15801, _15802, _15803, _15804, i.world_normal, _15806, _15807, _15808, _15809, _15810, _15811, _15812, _15813, _15814, _15815, _15816, _15817, _15818, _15819, _15820, _15821, _15822, _15823, _15824 };\n    return _15853;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_847_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6107 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6107;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_847_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6759 = (1.0f - _847_fa_rpa_tile.w) - _847_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6764 = _847_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6759 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6764)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _847_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6759;\n            }\n        }\n        else\n        {\n            amb = _847_fa_ambient.xyz * _6759;\n        }\n    }\n    bool _6814 = _847_fa_rpa_tile.w > 0.0f;\n    if (_6814)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _847_fa_rpa_tile.xy;\n            float param_4 = _847_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _847_fa_rpa_tile.w);\n        }\n    }\n    bool _6845 = _847_fa_rpb_tile.w > 0.0f;\n    if (_6845)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _847_fa_rpb_tile.xy;\n            float param_7 = _847_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _847_fa_rpb_tile.w);\n        }\n    }\n    if ((_6764 || _6814) || _6845)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12317 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12322 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12327 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12332 = fa_light_texel(param_3);\n    bool _12335 = _12332.z < 0.5f;\n    bool _12343;\n    if (!_12335)\n    {\n        _12343 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12343 = _12335;\n    }\n    if (_12343)\n    {\n        return 0.0f.xxx;\n    }\n    float _12350 = max(_12317.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12353 = _12322.xyz;\n    float3 _12357 = _12317.xyz;\n    float3 _12361 = (fa_world_pos - _12357) / _12350.xxx;\n    float3 _12370 = min(_12361 + 0.5f.xxx, (_12353 - 0.5f.xxx) - _12361);\n    float _12379 = min(_12370.x, min(_12370.y, _12370.z));\n    if (!(_12379 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12394 = _12353 - 1.0f.xxx;\n    float3 _12395 = clamp(_12361, 0.0f.xxx, _12394);\n    float3 _12403 = min(floor(_12395), max(_12353 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12407 = _12395 - _12403;\n    float3 _12418 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12350));\n    int _12423 = int(_12327.y + 0.5f);\n    float _12428 = 0.3257350027561187744140625f * n.y;\n    float _12432 = 0.3257350027561187744140625f * n.z;\n    float _12436 = 0.3257350027561187744140625f * n.x;\n    float _12443 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12450 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12459 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12466 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12479 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12486 = 8 + int(_12332.w);\n    float _12513;\n    float _12526;\n    float _12540;\n    for (int k = 0; k < _12486; k++)\n    {\n        float _12499 = float(k & 1);\n        float _12503 = float((k >> 1) & 1);\n        float _12507 = float((k >> 2) & 1);\n        if (_12499 > 0.5f)\n        {\n            _12513 = _12407.x;\n        }\n        else\n        {\n            _12513 = 1.0f - _12407.x;\n        }\n        if (_12503 > 0.5f)\n        {\n            _12526 = _12407.y;\n        }\n        else\n        {\n            _12526 = 1.0f - _12407.y;\n        }\n        if (_12507 > 0.5f)\n        {\n            _12540 = _12407.z;\n        }\n        else\n        {\n            _12540 = 1.0f - _12407.z;\n        }\n        float _12550 = (_12513 * _12526) * _12540;\n        if (!(_12550 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12563 = min(_12403 + float3(_12499, _12503, _12507), _12394);\n        int _12583 = int(((_12327.x + _12563.x) + (_12322.x * (_12563.y + (_12322.y * _12563.z)))) + 0.5f);\n        float2 _12597 = float2(float(_12583 % _12423) * 10.0f, 1024.0f + (float(_12583 / _12423) * 11.0f));\n        float2 param_4 = _12597 + float2(9.5f, 10.5f);\n        float4 _12605 = fa_gi_fetch(param_4);\n        bool _12608 = _12605.y < 0.5f;\n        bool _12617;\n        if (!_12608)\n        {\n            _12617 = _12605.x > _12332.y;\n        }\n        else\n        {\n            _12617 = _12608;\n        }\n        if (_12617)\n        {\n            continue;\n        }\n        float3 _12629 = _12418 - (_12357 + (_12563 * _12350));\n        float _12632 = length(_12629);\n        float3 _12638 = _12629 / max(_12632, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12648 = max(9.9999997473787516355514526367188e-05f, (dot(-_12638, n) + 1.0f) * 0.5f);\n        float w = _12550 * (_12648 * _12648);\n        float3 param_5 = _12638;\n        float2 param_6 = (_12597 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12667 = fa_gi_fetch(param_6);\n        float _12674 = _12632 / max(_12327.z, 9.9999997473787516355514526367188e-05f);\n        float _12677 = _12667.x;\n        if (_12674 > _12677)\n        {\n            float _12690 = max(_12667.y - (_12677 * _12677), 0.0f);\n            float _12695 = _12674 - _12677;\n            float _12704 = _12690 / max(_12690 + (_12695 * _12695), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12704 * _12704) * _12704);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12597 + float2(0.5f, 10.5f);\n        float2 param_8 = _12597 + float2(1.5f, 10.5f);\n        float2 param_9 = _12597 + float2(2.5f, 10.5f);\n        float2 param_10 = _12597 + float2(3.5f, 10.5f);\n        float2 param_11 = _12597 + float2(4.5f, 10.5f);\n        float2 param_12 = _12597 + float2(5.5f, 10.5f);\n        float2 param_13 = _12597 + float2(6.5f, 10.5f);\n        float2 param_14 = _12597 + float2(7.5f, 10.5f);\n        float2 param_15 = _12597 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12428)) + (fa_gi_fetch(param_9).xyz * _12432)) + (fa_gi_fetch(param_10).xyz * _12436)) + (fa_gi_fetch(param_11).xyz * _12443)) + (fa_gi_fetch(param_12).xyz * _12450)) + (fa_gi_fetch(param_13).xyz * _12459)) + (fa_gi_fetch(param_14).xyz * _12466)) + (fa_gi_fetch(param_15).xyz * _12479)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12379 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12827;\n    if (_847_fa_gi.z > 0.5f)\n    {\n        _12827 = _12332.x;\n    }\n    else\n    {\n        _12827 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12327.w * _12827);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _12847 = _847_fa_stereo_px.x > 0.0f;\n    bool _12855;\n    if (_12847)\n    {\n        _12855 = gl_FragCoord.x >= _847_fa_stereo_px.x;\n    }\n    else\n    {\n        _12855 = _12847;\n    }\n    float4 _12856;\n    if (_12855)\n    {\n        _12856 = _847_fa_camera_pos_r;\n    }\n    else\n    {\n        _12856 = _847_fa_camera_pos;\n    }\n    float3 _12868 = normalize(_12856.xyz - fa_world_pos);\n    int _12873 = int(_847_fa_gi.x + 0.5f);\n    int _12878 = int(_847_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12878) && (k < 8); k++)\n    {\n        int param = _12873 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12868;\n        float3 _12903 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12908 = param_3 * left;\n        acc += (_12903 * _12908);\n        left -= _12908;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14221 = 1.0f - fa_pv_cover;\n    float left = _14221;\n    if ((_847_fa_gi.y > 0.5f) && (_14221 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14236 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14236;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_847_fa_gi_px.x > 0.5f)\n    {\n        float4 _14277 = float4(fa_world_pos, 1.0f);\n        float2 _14296 = float2(dot(_847_fa_ct_vpx, _14277), dot(_847_fa_ct_vpy, _14277)) / max(dot(_847_fa_ct_vpw, _14277), 9.9999997473787516355514526367188e-05f).xx;\n        float _14305;\n        if (_847_fa_ct_a.y > 0.5f)\n        {\n            _14305 = (_14296.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14305 = 0.5f - (_14296.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14296.x * 0.5f) + 0.5f, _14305) * _847_fa_ct_a.zw), int2(0, 0), int2(_847_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_847_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _847_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_847_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_847_fa_cl_info.x) + int(_847_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_847_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8933;\n    if (fa_lm.z > 0.5f)\n    {\n        _8933 = 0.0f;\n    }\n    else\n    {\n        _8933 = (1.0f - clamp(_847_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8949 = _847_fa_gi_px.y > 0.5f;\n    if ((_8933 >= 1.0f) && (!_8949))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8964 = fa_light_texel(param_1);\n    bool _8979;\n    if (_8949)\n    {\n        _8979 = (int(_8964.y + 0.5f) & (int(_847_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _8979 = _8949;\n    }\n    if (_8979)\n    {\n        return 0.0f;\n    }\n    bool _8984 = _8933 < 1.0f;\n    bool _8990;\n    if (_8984)\n    {\n        _8990 = _8964.w > 0.5f;\n    }\n    else\n    {\n        _8990 = _8984;\n    }\n    return _8990 ? _8933 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9252 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9258;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9258 = normalize(_9252);\n    }\n    else\n    {\n        _9258 = normalize(_9252 - world_pos);\n    }\n    float3 _9273;\n    if (dot(gn, _9258) < 0.0f)\n    {\n        _9273 = -gn;\n    }\n    else\n    {\n        _9273 = gn;\n    }\n    return _9273;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1089_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1089_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1208 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1221 = (c - (ru * hx)) - p;\n        float3 _1227 = ru * (2.0f * hx);\n        float _1233 = max(dot(_1227, _1227), 9.9999999392252902907785028219223e-09f);\n        float _1237 = dot(_1221, _1227);\n        float t = clamp((-_1237) / _1233, 0.0f, 1.0f);\n        if (_1208)\n        {\n            float _1252 = dot(r, _1227);\n            float _1258 = _1233 - (_1252 * _1252);\n            if (abs(_1258) > (9.9999997473787516355514526367188e-06f * _1233))\n            {\n                t = clamp(((dot(r, _1221) * _1252) - _1237) / _1258, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1221) + (_1227 * t);\n    }\n    float3 q = p;\n    float _1290 = dot(r, axis);\n    bool _1298;\n    if (_1208)\n    {\n        _1298 = abs(_1290) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1298 = _1208;\n    }\n    if (_1298)\n    {\n        float _1308 = dot(c - p, axis) / _1290;\n        if (_1308 > 0.0f)\n        {\n            q = p + (r * _1308);\n        }\n    }\n    float3 _1321 = q - c;\n    float2 xy = float2(dot(_1321, ru), dot(_1321, uu));\n    if (shape > 0.5f)\n    {\n        float _1336 = length(xy);\n        if (_1336 > hx)\n        {\n            xy *= (hx / _1336);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _901 = abs(d);\n    float _903 = _901.x;\n    float _905 = _901.y;\n    bool _906 = _903 >= _905;\n    bool _914;\n    if (_906)\n    {\n        _914 = _903 >= _901.z;\n    }\n    else\n    {\n        _914 = _906;\n    }\n    int _915;\n    if (_914)\n    {\n        _915 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _928;\n        if (_905 >= _901.z)\n        {\n            _928 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _928 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _915 = _928;\n    }\n    return _915;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1127 = dot(d, right);\n    float _1131 = dot(d, up);\n    float _1142;\n    if (((_1127 * _1127) + (_1131 * _1131)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1142 = atan2(_1131, _1127) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1142 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1142 - floor(_1142)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1374 = fa_light_base(param);\n    bool _1378 = _847_fa_ambient.w > 4.5f;\n    int param_1 = _1374;\n    float4 _1382 = fa_light_texel(param_1);\n    int param_2 = _1374 + 1;\n    float4 _1387 = fa_light_texel(param_2);\n    float _1390 = _1387.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1400 = _1378 && (_1390 > 2.5f);\n    fa_light_is_area = _1400;\n    bool _1402 = _1390 < 0.5f;\n    float3 l;\n    if (_1402)\n    {\n        l = normalize(_1382.xyz);\n        if (_1378)\n        {\n            int param_3 = _1374 + 6;\n            float4 _1416 = fa_light_texel(param_3);\n            if (_1416.z > 0.5f)\n            {\n                int param_4 = _1374 + 4;\n                float4 _1426 = fa_light_texel(param_4);\n                int param_5 = _1374 + 5;\n                float4 _1431 = fa_light_texel(param_5);\n                float2 param_6 = _1416.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1426.xyz) * _1426.w, (-dot(world_pos, _1431.xyz)) * _1431.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1461 = _1382.xyz;\n        float3 _1463 = _1461 - world_pos;\n        float3 to_light = _1463;\n        float _1466 = length(_1463);\n        float reach = _1466;\n        bool front = true;\n        if (_1400)\n        {\n            int param_8 = _1374 + 7;\n            reach = max(_1466 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1374 + 4;\n            float4 _1490 = fa_light_texel(param_9);\n            int param_10 = _1374 + 5;\n            float4 _1495 = fa_light_texel(param_10);\n            int param_11 = _1374 + 6;\n            float4 _1500 = fa_light_texel(param_11);\n            float _1501 = _1500.w;\n            int param_12 = _1374 + 2;\n            float3 _1508 = normalize(fa_light_texel(param_12).xyz);\n            bool _1510 = _1501 > 1.5f;\n            bool _1518;\n            if (!_1510)\n            {\n                _1518 = dot(_1508, to_light) < 0.0f;\n            }\n            else\n            {\n                _1518 = _1510;\n            }\n            front = _1518;\n            float3 r = 0.0f.xxx;\n            bool _1523 = _847_fa_stereo_px.x > 0.0f;\n            bool _1531;\n            if (_1523)\n            {\n                _1531 = gl_FragCoord.x >= _847_fa_stereo_px.x;\n            }\n            else\n            {\n                _1531 = _1523;\n            }\n            float4 _1532;\n            if (_1531)\n            {\n                _1532 = _847_fa_camera_pos_r;\n            }\n            else\n            {\n                _1532 = _847_fa_camera_pos;\n            }\n            float3 _1545 = _1532.xyz - world_pos;\n            bool _1549 = dot(n, n) > 0.5f;\n            bool _1557;\n            if (_1549)\n            {\n                _1557 = dot(_1545, _1545) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1557 = _1549;\n            }\n            if (_1557)\n            {\n                r = reflect(-normalize(_1545), normalize(n));\n            }\n            float3 param_13 = _1461;\n            float3 param_14 = _1508;\n            float3 param_15 = _1490.xyz;\n            float3 param_16 = _1495.xyz;\n            float param_17 = _1490.w;\n            float param_18 = _1495.w;\n            float param_19 = _1501;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1593 = length(to_light);\n        dist = _1593;\n        l = to_light / max(_1593, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1607 = reach / max(_1382.w, 0.001000000047497451305389404296875f);\n        float _1613 = clamp(1.0f - (_1607 * _1607), 0.0f, 1.0f);\n        float _1615;\n        if (front)\n        {\n            _1615 = _1613 * _1613;\n        }\n        else\n        {\n            _1615 = 0.0f;\n        }\n        atten = _1615;\n        bool _1626 = _1390 < 2.5f;\n        if ((_1390 > 1.5f) && _1626)\n        {\n            int param_22 = _1374 + 2;\n            float4 _1634 = fa_light_texel(param_22);\n            float _1644 = _1634.w;\n            int param_23 = _1374 + 3;\n            float4 _1649 = fa_light_texel(param_23);\n            float _1650 = _1649.x;\n            float cos_inner = _1650;\n            if (_1650 > 1.5f)\n            {\n                cos_inner = lerp(_1644, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1644, cos_inner, dot(-l, normalize(_1634.xyz)));\n        }\n        if (_1378 && (_1390 < 1.5f))\n        {\n            int param_24 = _1374 + 6;\n            float4 _1674 = fa_light_texel(param_24);\n            if (_1674.z > 0.5f)\n            {\n                float3 _1682 = -to_light;\n                int param_25 = _1374 + 4;\n                int param_26 = _1374 + 5;\n                float3 _1696 = fa_light_texel(param_25).xyz;\n                float3 _1700 = fa_light_texel(param_26).xyz;\n                float3 _1709 = float3(dot(_1682, _1696), dot(_1682, _1700), dot(_1682, cross(_1696, _1700)));\n                float3 param_27 = _1709;\n                int _1713 = fa_cube_face(param_27);\n                int param_28 = _1713;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1740 = float2(dot(_1709, cross(param_29, param_30)), dot(_1709, param_30)) / max(dot(_1709, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1744 = _1713 / 3;\n                float2 param_31 = _1674.xy + (float2(float(_1713 - (_1744 * 3)), float(_1744)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1740.x), 0.5f - (0.5f * _1740.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1374 + 7;\n            float4 _1774 = fa_light_texel(param_33);\n            if (_1774.z > 0.5f)\n            {\n                int param_34 = _1374 + 2;\n                int param_35 = _1374 + 4;\n                int param_36 = _1374 + 5;\n                float2 param_37 = _1774.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1378 && _1626)\n            {\n                int param_42 = _1374 + 6;\n                float4 _1821 = fa_light_texel(param_42);\n                int param_43 = _1374 + 7;\n                float4 _1826 = fa_light_texel(param_43);\n                bool _1829 = _1821.z > 0.5f;\n                bool _1836;\n                if (!_1829)\n                {\n                    _1836 = _1826.z > 0.5f;\n                }\n                else\n                {\n                    _1836 = _1829;\n                }\n                if (_1836)\n                {\n                    int param_44 = _1374 + 2;\n                    float4 _1843 = fa_light_texel(param_44);\n                    float3 _1847 = normalize(_1843.xyz);\n                    int param_45 = _1374 + 4;\n                    float4 _1852 = fa_light_texel(param_45);\n                    int param_46 = _1374 + 5;\n                    float4 _1857 = fa_light_texel(param_46);\n                    if (_1829)\n                    {\n                        float3 _1865 = -to_light;\n                        float _1872 = _1843.w;\n                        float _1888 = 0.5f / max(dot(_1865, _1847) * (sqrt(max(1.0f - (_1872 * _1872), 0.0f)) / max(_1872, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1821.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1865, _1852.xyz) * _1888), 0.5f - (dot(_1865, _1857.xyz) * _1888));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1826.z > 0.5f)\n                    {\n                        float2 param_49 = _1826.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1847;\n                        float3 param_52 = _1852.xyz;\n                        float3 param_53 = _1857.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _15785 = _1387.xyz * atten;\n    if (_1378)\n    {\n        _15785 *= fa_light_tint;\n    }\n    int _1957;\n    if (_1402)\n    {\n        _1957 = 0;\n    }\n    else\n    {\n        _1957 = ((_1390 > 1.5f) && (_1390 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _15796 = { l, _15785, atten, 1.0f, dist, _1957 };\n    return _15796;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2697;\n    if (i == 0)\n    {\n        _2697 = _2709_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2715;\n        if (i == 1)\n        {\n            _2715 = _2709_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2723;\n            if (i == 2)\n            {\n                _2723 = _2709_fa_shadow_split.z;\n            }\n            else\n            {\n                _2723 = _2709_fa_shadow_split.w;\n            }\n            _2715 = _2723;\n        }\n        _2697 = _2715;\n    }\n    return _2697;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2709_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3165 = fa_vsm_texel(param);\n    int _3168 = entry & 3;\n    float _3171;\n    if (_3168 == 0)\n    {\n        _3171 = _3165.x;\n    }\n    else\n    {\n        float _3179;\n        if (_3168 == 1)\n        {\n            _3179 = _3165.y;\n        }\n        else\n        {\n            float _3187;\n            if (_3168 == 2)\n            {\n                _3187 = _3165.z;\n            }\n            else\n            {\n                _3187 = _3165.w;\n            }\n            _3179 = _3187;\n        }\n        _3171 = _3179;\n    }\n    return _3171;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3214 = 0.125f * exp2(float(level));\n    float _3220 = exp2(float(got - level));\n    float _3243 = _3214 * _3220;\n    return float4(_2709_fa_vsm_win[got].xy + (floor((page + floor(((_2709_fa_vsm_win[level].xy - _2709_fa_vsm_win[got].xy) / _3214.xx) + 0.5f.xx)) / _3220.xx) * _3243), _3243, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3262 = 0.125f * exp2(float(level));\n    float2 _3271 = floor((at - _2709_fa_vsm_win[level].xy) / _3262.xx);\n    float _3273 = _3271.x;\n    bool _3274 = _3273 < 0.0f;\n    bool _3281;\n    if (!_3274)\n    {\n        _3281 = _3271.y < 0.0f;\n    }\n    else\n    {\n        _3281 = _3274;\n    }\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = _3273 >= 64.0f;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    bool _3295;\n    if (!_3288)\n    {\n        _3295 = _3271.y >= 64.0f;\n    }\n    else\n    {\n        _3295 = _3288;\n    }\n    if (_3295)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3311 = (int2(_2709_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3271)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3311.y * 64) + _3311.x;\n    float _3323 = fa_vsm_entry(param, param_1);\n    if (_3323 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3335 = (int(_3323 + 0.5f) >> 14) & 15;\n    if (_3335 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3335;\n        float2 param_4 = _3271;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3323);\n    }\n    return float4(_2709_fa_vsm_win[level].xy + (_3271 * _3262), _3262, _3323);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3372 = int(found.w + 0.5f);\n    int _3380 = (_3372 & 16383) - 1;\n    int _3386 = int(_2709_fa_vsm_az.w + 0.5f);\n    float _3390 = found.z * 0.0078125f;\n    float _3395;\n    if (_2709_fa_shadow_bias.y > 0.0f)\n    {\n        _3395 = _2709_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3395 = found.z * 0.01171875f;\n    }\n    float _3408 = _3395 * b.z;\n    int _3434 = _3380 / _3386;\n    float2 _3445 = float2(float(_3380 - (_3434 * _3386)), float(_3434)) * 136.0f;\n    uv = ((_3445 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3408)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2709_fa_vsm_atlas.xy;\n    rect = float4((_3445 + 0.5f.xx) / _2709_fa_vsm_atlas.xy, (_3445 + 135.5f.xx) / _2709_fa_vsm_atlas.xy);\n    float _3479 = max(_2709_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3484;\n    if (_2709_fa_shadow_bias.x > 0.0f)\n    {\n        _3484 = _2709_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3484 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3408)) - _2709_fa_vsm_ax.w) * _2709_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3484 * (1.0f + (0.5f * b.w))) / _3479), _3390, _3479, ((_3390 * min(b.w, 3.0f)) * 0.5f) / _3479);\n    fa_vsm_fresh = float(_3372 >> 18);\n    return (_3372 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _3012 = max(_2709_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _3017 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3023 = sqrt(1.0f - (_3017 * _3017));\n    float _3031 = min(_3023 / max(_3017, 0.20000000298023223876953125f), 4.0f);\n    float _3036;\n    if (_2709_fa_shadow_bias.y > 0.0f)\n    {\n        _3036 = _2709_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3036 = 1.5f * _2709_fa_shadow_info[ci].x;\n    }\n    float4 _3061 = mul(float4(world + (n * (_3036 * _3023)), 1.0f), _2709_fa_shadow_mat[ci]);\n    rect = _2709_fa_shadow_rect[ci];\n    uv = _3061.xy;\n    z = 0.0f.xxxx;\n    float _3069 = _3061.x;\n    bool _3072 = _3069 < rect.x;\n    bool _3081;\n    if (!_3072)\n    {\n        _3081 = _3069 > rect.z;\n    }\n    else\n    {\n        _3081 = _3072;\n    }\n    bool _3090;\n    if (!_3081)\n    {\n        _3090 = _3061.y < rect.y;\n    }\n    else\n    {\n        _3090 = _3081;\n    }\n    bool _3099;\n    if (!_3090)\n    {\n        _3099 = _3061.y > rect.w;\n    }\n    else\n    {\n        _3099 = _3090;\n    }\n    bool _3106;\n    if (!_3099)\n    {\n        _3106 = _3061.z > 1.0f;\n    }\n    else\n    {\n        _3106 = _3099;\n    }\n    if (_3106)\n    {\n        return false;\n    }\n    float _3115;\n    if (_2709_fa_shadow_bias.x > 0.0f)\n    {\n        _3115 = _2709_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3115 = 1.5f * _2709_fa_shadow_info[ci].x;\n    }\n    z = float4(_3061.z - ((_3115 * (1.0f + (0.5f * _3031))) / _3012), _2709_fa_shadow_info[ci].x, _3012, ((_2709_fa_shadow_info[ci].x * min(_3031, 3.0f)) * 0.5f) / _3012);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2756 = fa_shadow_depth(param, param_1);\n    float _2760;\n    if (conv.x < 0.5f)\n    {\n        _2760 = _2756;\n    }\n    else\n    {\n        _2760 = (conv.y * conv.z) / (conv.z - (_2756 * (conv.z - conv.y)));\n    }\n    return _2760;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2661;\n    if (gl_FragCoord.x >= _847_fa_stereo_px.x)\n    {\n        _2661 = _847_fa_stereo_px.x;\n    }\n    else\n    {\n        _2661 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2661, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2806 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2812 = float2(cos(_2806), sin(_2806));\n    float2 dir = _2812;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2821;\n        if (k < 0.0f)\n        {\n            _2821 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2821 = k;\n        }\n        float _2843 = clamp((_2821 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2861 = sqrt((float(i) + 0.5f) * 0.0625f) * _2843;\n            float2 param_3 = uv + (dir * (_2709_fa_shadow_bias.zw * _2861));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2875 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2875 < (zr - (_2861 * plane)))\n            {\n                sum += _2875;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2903 = sum / cnt;\n        float _2913;\n        if (k < 0.0f)\n        {\n            _2913 = (-k) / max(_2903, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2913 = k;\n        }\n        fa_shadow_want = ((max(zr - _2903, 0.0f) * unit) * _2913) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2812;\n    }\n    float lit = 0.0f;\n    int _2947 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2947; i_1++)\n    {\n        float _2966 = sqrt((float(i_1) + 0.5f) / float(_2947)) * radius;\n        float2 param_7 = uv + (dir * (_2709_fa_shadow_bias.zw * _2966));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2966 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2947);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_847_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4468 = int(_2709_fa_shadow_cfg.x + 0.5f);\n    if (_4468 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4477 = _2709_fa_shadow_lcfg.y > 0.5f;\n    float _4487 = dot(world - _2709_fa_shadow_eye.xyz, _2709_fa_shadow_fwd.xyz);\n    float _4490;\n    if (_4477)\n    {\n        _4490 = _2709_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4468 - 1;\n        _4490 = fa_shadow_split_at(param);\n    }\n    if (_4487 > _4490)\n    {\n        return 1.0f;\n    }\n    int _4512 = int(_2709_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4477)\n    {\n        int _4529 = int(_2709_fa_vsm_sel.w + 0.5f);\n        float _4544 = log2(max(((_2709_fa_vsm_sel.x * _4487) + _2709_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2709_fa_vsm_sel.z;\n        int _4549 = clamp(int(floor(_4544)), 0, _4529);\n        own = _4549;\n        if (((_2709_fa_shadow_cfg.y > 0.0f) && (_4544 > 0.0f)) && (_4549 < _4529))\n        {\n            t = clamp((frac(_4544) - (1.0f - _2709_fa_shadow_cfg.y)) / _2709_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4574 = (_4512 == 2) && (own < _4529);\n        wide = _4574;\n        int _4576;\n        if (_4574)\n        {\n            _4576 = min((own + 2), _4529);\n        }\n        else\n        {\n            _4576 = own;\n        }\n        m = _4576;\n        end = _4529 + 1;\n        tries = _4529 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4592 = _4468 > 1;\n        bool _4599;\n        if (_4592)\n        {\n            _4599 = _4487 > _2709_fa_shadow_split.x;\n        }\n        else\n        {\n            _4599 = _4592;\n        }\n        if (_4599)\n        {\n            m = 1;\n        }\n        bool _4603 = _4468 > 2;\n        bool _4610;\n        if (_4603)\n        {\n            _4610 = _4487 > _2709_fa_shadow_split.y;\n        }\n        else\n        {\n            _4610 = _4603;\n        }\n        if (_4610)\n        {\n            m = 2;\n        }\n        bool _4614 = _4468 > 3;\n        bool _4621;\n        if (_4614)\n        {\n            _4621 = _4487 > _2709_fa_shadow_split.z;\n        }\n        else\n        {\n            _4621 = _4614;\n        }\n        if (_4621)\n        {\n            m = 3;\n        }\n        int _4625 = min(_4468, 4);\n        end = _4625;\n        tries = _4625;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4477)\n    {\n        pa = float4(dot(world, _2709_fa_vsm_ax.xyz), dot(world, _2709_fa_vsm_ay.xyz), dot(n, _2709_fa_vsm_ax.xyz), dot(n, _2709_fa_vsm_ay.xyz));\n        float _4661 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4667 = sqrt(1.0f - (_4661 * _4661));\n        pb = float4(dot(world, _2709_fa_vsm_az.xyz), dot(n, _2709_fa_vsm_az.xyz), _4667, min(_4667 / max(_4661, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4760;\n    int _4831;\n    float _4859;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4477)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4714 = fa_vsm_page_at(param_1, param_2);\n            float _4716 = _4714.w;\n            bool _4717 = _4716 >= 0.0f;\n            has = _4717;\n            none = (_4716 > (-1.5f)) && (!_4717);\n            if (_4717)\n            {\n                float4 param_3 = _4714;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4737 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4737;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4753 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4753;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4760 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4760 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4512;\n            float param_25 = _2709_fa_shadow_cfg.w;\n            float param_26 = _4760;\n            float _4802 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4802;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4831 = end;\n            }\n            else\n            {\n                _4831 = m + 1;\n            }\n            m = _4831;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4477)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2709_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4859 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4859 = _2709_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4878 = _2709_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4859, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4487 - (fa_shadow_split_at(param_29) - _4878)) / _4878, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4477)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4477)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4927 = max(_2709_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2709_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4487 - (_2709_fa_shadow_split.x - _4927)) / _4927, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4948;\n        if ((found + 1) < _4468)\n        {\n            _4948 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4948 = 1.0f;\n        }\n        s = lerp(s, _4948, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5122 = _847_fa_ct_b.y > 0.5f;\n    bool _5128;\n    if (_5122)\n    {\n        _5128 = _847_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5128 = _5122;\n    }\n    if (_5128)\n    {\n        float _5142 = dot(_847_fa_ct_fwd.xyz, fa_world_pos) + _847_fa_ct_fwd.w;\n        float4 _5150 = float4(fa_world_pos, 1.0f);\n        float _5156 = dot(_847_fa_ct_vpw, _5150);\n        if (_5156 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5175 = float2(dot(_847_fa_ct_vpx, _5150), dot(_847_fa_ct_vpy, _5150)) / _5156.xx;\n            float _5180 = (_5175.x * 0.5f) + 0.5f;\n            float _5184;\n            if (_847_fa_ct_a.y > 0.5f)\n            {\n                _5184 = (_5175.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5184 = 0.5f - (_5175.y * 0.5f);\n            }\n            bool _5200 = _5180 >= 0.0f;\n            bool _5206;\n            if (_5200)\n            {\n                _5206 = _5180 < 1.0f;\n            }\n            else\n            {\n                _5206 = _5200;\n            }\n            bool _5212;\n            if (_5206)\n            {\n                _5212 = _5184 >= 0.0f;\n            }\n            else\n            {\n                _5212 = _5206;\n            }\n            bool _5218;\n            if (_5212)\n            {\n                _5218 = _5184 < 1.0f;\n            }\n            else\n            {\n                _5218 = _5212;\n            }\n            if (_5218)\n            {\n                float4 _5242 = fa_screen_tex.Load(int3(clamp(int2(float2(_5180, _5184) * _847_fa_ct_a.zw), int2(0, 0), int2(_847_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5245 = _5242.w > 0.5f;\n                bool _5261;\n                if (_5245)\n                {\n                    _5261 = abs(_5142 - _5242.x) <= (((0.00200000009499490261077880859375f * _5142) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5261 = _5245;\n                }\n                if (_5261)\n                {\n                    rt_hit = true;\n                    rt_vis = _5242.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5270 = _847_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5270)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5283 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5283;\n    }\n    if (rt_hit)\n    {\n        float _5288;\n        if (_5270)\n        {\n            _5288 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5288 = rt_vis;\n        }\n        return _5288;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5306 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5313 = fa_screen_tex.Load(int3(_5306, 0));\n    bool _5316 = _5313.w > 0.5f;\n    bool _5326;\n    if (_5316)\n    {\n        _5326 = abs(d - _5313.x) <= tol;\n    }\n    else\n    {\n        _5326 = _5316;\n    }\n    if (_5326)\n    {\n        best = min(best, mod(floor(_5313.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5306;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3543 = int(face.y + 0.5f);\n    int _3554 = 32 >> _3543;\n    int _3557 = 32 >> ((want < _3543) ? _3543 : want);\n    int n = _3557;\n    float2 _3569 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3581 = int2(clamp(floor(_3569 * float(_3557)), 0.0f.xx, float(_3557 - 1).xx));\n    int2 page = _3581;\n    int _3599 = (((((_3554 * _3554) - (_3557 * _3557)) * 4) / 3) + (_3581.y * _3557)) + _3581.x;\n    int param = int(face.x + 0.5f) + (_3599 >> 2);\n    float4 _3609 = fa_light_texel(param);\n    int _3612 = _3599 & 3;\n    float _3616;\n    if (_3612 == 0)\n    {\n        _3616 = _3609.x;\n    }\n    else\n    {\n        float _3624;\n        if (_3612 == 1)\n        {\n            _3624 = _3609.y;\n        }\n        else\n        {\n            float _3632;\n            if (_3612 == 2)\n            {\n                _3632 = _3609.z;\n            }\n            else\n            {\n                _3632 = _3609.w;\n            }\n            _3624 = _3632;\n        }\n        _3616 = _3624;\n    }\n    if (_3616 < 0.5f)\n    {\n        return -1;\n    }\n    int _3651 = int(_3616 + 0.5f);\n    int _3655 = (_3651 >> 14) & 15;\n    int _3657 = 32 >> _3655;\n    n = _3657;\n    float _3660 = float(_3657);\n    page = int2(clamp(floor(_3569 * _3660), 0.0f.xx, float(_3657 - 1).xx));\n    int _3672 = (_3651 & 16383) - 1;\n    int _3677 = int(_2709_fa_vsm_az.w + 0.5f);\n    float _3688 = ((2.0f * face.z) * q.z) / (_3660 * 128.0f);\n    float _3693;\n    if (biases.y > 0.0f)\n    {\n        _3693 = biases.y;\n    }\n    else\n    {\n        _3693 = 1.5f * _3688;\n    }\n    float3 _3707 = q + (dq * _3693);\n    float _3715 = _3707.z;\n    int _3735 = _3672 / _3677;\n    float2 _3745 = float2(float(_3672 - (_3735 * _3677)), float(_3735)) * 136.0f;\n    uv = ((_3745 + 4.0f.xx) + clamp(((((_3707.xy / ((2.0f * face.z) * max(_3715, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2709_fa_vsm_atlas.xy;\n    rect = float4((_3745 + 0.5f.xx) / _2709_fa_vsm_atlas.xy, (_3745 + 135.5f.xx) / _2709_fa_vsm_atlas.xy);\n    float _3775;\n    if (biases.x > 0.0f)\n    {\n        _3775 = biases.x;\n    }\n    else\n    {\n        _3775 = 1.5f * _3688;\n    }\n    z = float4(_3715 - (_3775 * (1.0f + (0.5f * biases.z))), _3688, (_3688 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3651 >> 18);\n    return _3655;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3809 = _847_fa_pbr.z < 0.5f;\n    bool _3816;\n    if (!_3809)\n    {\n        _3816 = _2709_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3816 = _3809;\n    }\n    if (_3816)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2709_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3829 = fa_light_texel(param);\n    float _3830 = _3829.x;\n    if (_3830 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3839 = int(_3830 + 0.5f);\n    int param_1 = _3839;\n    float4 _3843 = fa_light_texel(param_1);\n    int param_2 = _3839 + 1;\n    float4 _3848 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3851 = _3843.y;\n    if (_3851 > 0.0f)\n    {\n        float _3868 = 1.0f - smoothstep(0.75f * _3851, _3851, length(world - _2709_fa_shadow_eye.xyz));\n        fade = _3868;\n        if (_3868 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3876 = _3843.x;\n    bool _3877 = _3876 > 2.5f;\n    int face = 0;\n    bool _3881 = _3876 > 3.5f;\n    bool _3893;\n    if (!_3881)\n    {\n        bool _3886 = !_3877;\n        bool _3892;\n        if (_3886)\n        {\n            _3892 = _3876 > 1.5f;\n        }\n        else\n        {\n            _3892 = _3886;\n        }\n        _3893 = _3892;\n    }\n    else\n    {\n        _3893 = _3881;\n    }\n    if (_3893)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3907 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3913 = sqrt(1.0f - (_3907 * _3907));\n    int _3918 = int(_3843.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3877)\n    {\n        int param_4 = _3839 + 2;\n        float4 _3937 = fa_light_texel(param_4);\n        int param_5 = (_3839 + 3) + face;\n        float4 _3944 = fa_light_texel(param_5);\n        if (_3944.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3955 = world - lpos;\n        float3 axis;\n        if (_3881)\n        {\n            int param_6 = face;\n            float3 param_7 = _3955;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3913;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3839 + 4;\n            float3 _3985 = fa_light_texel(param_12).xyz;\n            int param_13 = _3839 + 5;\n            float3 _3991 = fa_light_texel(param_13).xyz;\n            int param_14 = _3839 + 6;\n            float3 _3997 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3955, _3985), dot(_3955, _3991), dot(_3955, _3997));\n            float3 _4017 = float3(dot(n, _3985), dot(n, _3991), dot(n, _3997));\n            axis = _4017;\n            dq = _4017 * _3913;\n        }\n        planes = _3937.xy;\n        bool _4027 = q.z < _3937.x;\n        bool _4036;\n        if (!_4027)\n        {\n            _4036 = q.z > planes.y;\n        }\n        else\n        {\n            _4036 = _4027;\n        }\n        bool _4049;\n        if (!_4036)\n        {\n            _4049 = abs(q.x) > (_3937.w * q.z);\n        }\n        else\n        {\n            _4049 = _4036;\n        }\n        bool _4062;\n        if (!_4049)\n        {\n            _4062 = abs(q.y) > (_3937.w * q.z);\n        }\n        else\n        {\n            _4062 = _4049;\n        }\n        if (_4062)\n        {\n            return 1.0f;\n        }\n        float _4069 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3848.xy, min(sqrt(1.0f - (_4069 * _4069)) / max(abs(dot(n, _3955)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3944.xy, _3937.w, 0.0f);\n        int _4142 = clamp(int(floor(log2(max(max((_2709_fa_vsm_sel.x * dot(world - _2709_fa_shadow_eye.xyz, _2709_fa_shadow_fwd.xyz)) + _2709_fa_vsm_sel.y, 0.0f) / max(_3937.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3848.z)), int(_3944.z + 0.5f), 5);\n        own = _4142;\n        bool _4147 = (_3918 == 2) && (_4142 < 5);\n        wide = _4147;\n        tries = _4147 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4156 = (_3839 + 2) + (face * 6);\n        int param_15 = _4156;\n        int param_16 = _4156 + 1;\n        int param_17 = _4156 + 3;\n        float4 _4170 = fa_light_texel(param_17);\n        int param_18 = _4156 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4156 + 5;\n        float4 _4179 = fa_light_texel(param_19);\n        float _4191 = _4179.x * max(dot(_4170, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4208 = clamp(dot(n, _4170.xyz), -1.0f, 1.0f);\n        float _4227 = min(sqrt(1.0f - (_4208 * _4208)) / max(abs(dot(n, world - lpos)) / max(dot(_4170, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4230 = _3848.y;\n        float _4232;\n        if (_4230 > 0.0f)\n        {\n            _4232 = _4230;\n        }\n        else\n        {\n            _4232 = 1.5f * _4191;\n        }\n        float4 _4252 = float4(world + (n * (_4232 * _3913)), 1.0f);\n        float _4256 = dot(_4170, _4252);\n        if (_4256 < _4179.y)\n        {\n            return 1.0f;\n        }\n        float2 _4273 = float2(dot(fa_light_texel(param_15), _4252), dot(fa_light_texel(param_16), _4252)) / _4256.xx;\n        uv = _4273;\n        bool _4278 = _4273.x < rect.x;\n        bool _4287;\n        if (!_4278)\n        {\n            _4287 = uv.x > rect.z;\n        }\n        else\n        {\n            _4287 = _4278;\n        }\n        bool _4296;\n        if (!_4287)\n        {\n            _4296 = uv.y < rect.y;\n        }\n        else\n        {\n            _4296 = _4287;\n        }\n        bool _4305;\n        if (!_4296)\n        {\n            _4305 = uv.y > rect.w;\n        }\n        else\n        {\n            _4305 = _4296;\n        }\n        if (_4305)\n        {\n            return 1.0f;\n        }\n        float _4311 = _3848.x;\n        float _4313;\n        if (_4311 > 0.0f)\n        {\n            _4313 = _4311;\n        }\n        else\n        {\n            _4313 = 1.5f * _4191;\n        }\n        z = float4(_4256 - (_4313 * (1.0f + (0.5f * _4227))), _4191, (_4191 * min(_4227, 3.0f)) * 0.5f, 0.0f);\n        planes = _4179.yz;\n    }\n    float s = -1.0f;\n    int _4353;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4385;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3877)\n        {\n            if (wide)\n            {\n                _4353 = min((own + 2), 5);\n            }\n            else\n            {\n                _4353 = own;\n            }\n            int param_20 = _4353;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4374 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4374;\n            if (_4374 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4385 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4385 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3918;\n        float param_37 = _3843.w;\n        float param_38 = _4385;\n        float _4428 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4428 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4428;\n        if (_3877)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4448;\n    if (s < 0.0f)\n    {\n        _4448 = 1.0f;\n    }\n    else\n    {\n        _4448 = lerp(1.0f, s, fade);\n    }\n    return _4448;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5690 = _847_fa_ct_b.w > 0.5f;\n    bool _5696;\n    if (_5690)\n    {\n        _5696 = _847_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5696 = _5690;\n    }\n    bool _5702;\n    if (_5696)\n    {\n        _5702 = _2709_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5702 = _5696;\n    }\n    if (_5702)\n    {\n        int param = (int(_2709_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5714 = fa_light_texel(param);\n        float _5715 = _5714.z;\n        if (_5715 > 0.5f)\n        {\n            traced = true;\n            float _5728 = dot(_847_fa_ct_fwd.xyz, world) + _847_fa_ct_fwd.w;\n            float _5733 = fa_rt_slope;\n            float _5734 = ((0.00200000009499490261077880859375f * _5728) + 0.00999999977648258209228515625f) + _5733;\n            float4 _5740 = float4(world, 1.0f);\n            float _5745 = dot(_847_fa_ct_vpw, _5740);\n            if (_5745 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5762 = float2(dot(_847_fa_ct_vpx, _5740), dot(_847_fa_ct_vpy, _5740)) / _5745.xx;\n                float _5767 = (_5762.x * 0.5f) + 0.5f;\n                float _5771;\n                if (_847_fa_ct_a.y > 0.5f)\n                {\n                    _5771 = (_5762.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5771 = 0.5f - (_5762.y * 0.5f);\n                }\n                bool _5787 = _5767 >= 0.0f;\n                bool _5793;\n                if (_5787)\n                {\n                    _5793 = _5767 < 1.0f;\n                }\n                else\n                {\n                    _5793 = _5787;\n                }\n                bool _5799;\n                if (_5793)\n                {\n                    _5799 = _5771 >= 0.0f;\n                }\n                else\n                {\n                    _5799 = _5793;\n                }\n                bool _5805;\n                if (_5799)\n                {\n                    _5805 = _5771 < 1.0f;\n                }\n                else\n                {\n                    _5805 = _5799;\n                }\n                if (_5805)\n                {\n                    int2 _5812 = int2(_847_fa_ct_a.zw);\n                    int2 _5823 = clamp(int2(float2(_5767, _5771) * _847_fa_ct_a.zw), int2(0, 0), _5812 - int2(1, 1));\n                    float _5827;\n                    if (_5715 < 1.5f)\n                    {\n                        _5827 = 1.0f;\n                    }\n                    else\n                    {\n                        _5827 = (_5715 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5842 = fa_screen_tex.Load(int3(_5823, 0));\n                    bool _5845 = _5842.w > 0.5f;\n                    bool _5855;\n                    if (_5845)\n                    {\n                        _5855 = abs(_5728 - _5842.x) <= _5734;\n                    }\n                    else\n                    {\n                        _5855 = _5845;\n                    }\n                    if (_5855)\n                    {\n                        best = mod(floor(_5842.z / _5827), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5823;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5823 + int2(-1, -1);\n                        int2 param_2 = _5812;\n                        float param_3 = _5728;\n                        float param_4 = _5734;\n                        float param_5 = _5827;\n                        float param_6 = best;\n                        float _5880 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5880;\n                        int2 param_7 = _5823 + int2(0, -1);\n                        int2 param_8 = _5812;\n                        float param_9 = _5728;\n                        float param_10 = _5734;\n                        float param_11 = _5827;\n                        float param_12 = _5880;\n                        float _5894 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5894;\n                        int2 param_13 = _5823 + int2(1, -1);\n                        int2 param_14 = _5812;\n                        float param_15 = _5728;\n                        float param_16 = _5734;\n                        float param_17 = _5827;\n                        float param_18 = _5894;\n                        float _5908 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5908;\n                        int2 param_19 = _5823 + int2(-1, 0);\n                        int2 param_20 = _5812;\n                        float param_21 = _5728;\n                        float param_22 = _5734;\n                        float param_23 = _5827;\n                        float param_24 = _5908;\n                        float _5922 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5922;\n                        int2 param_25 = _5823 + int2(1, 0);\n                        int2 param_26 = _5812;\n                        float param_27 = _5728;\n                        float param_28 = _5734;\n                        float param_29 = _5827;\n                        float param_30 = _5922;\n                        float _5936 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5936;\n                        int2 param_31 = _5823 + int2(-1, 1);\n                        int2 param_32 = _5812;\n                        float param_33 = _5728;\n                        float param_34 = _5734;\n                        float param_35 = _5827;\n                        float param_36 = _5936;\n                        float _5950 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5950;\n                        int2 param_37 = _5823 + int2(0, 1);\n                        int2 param_38 = _5812;\n                        float param_39 = _5728;\n                        float param_40 = _5734;\n                        float param_41 = _5827;\n                        float param_42 = _5950;\n                        float _5964 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5964;\n                        int2 param_43 = _5823 + int2(1, 1);\n                        int2 param_44 = _5812;\n                        float param_45 = _5728;\n                        float param_46 = _5734;\n                        float param_47 = _5827;\n                        float param_48 = _5964;\n                        float _5978 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5978;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5981 = !traced;\n    bool _5988;\n    if (!_5981)\n    {\n        _5988 = _847_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5988 = _5981;\n    }\n    if (_5988)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _6001 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _6001;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8132 = _847_fa_ct_a.x < 0.5f;\n    bool _8139;\n    if (!_8132)\n    {\n        _8139 = _2709_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8139 = _8132;\n    }\n    if (_8139)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2709_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8152 = fa_light_texel(param);\n    float _8153 = _8152.y;\n    float len = _8153;\n    if (_8153 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8163 = _847_fa_stereo_px.x > 0.0f;\n    bool _8171;\n    if (_8163)\n    {\n        _8171 = gl_FragCoord.x >= _847_fa_stereo_px.x;\n    }\n    else\n    {\n        _8171 = _8163;\n    }\n    float4 _8172;\n    if (_8171)\n    {\n        _8172 = _847_fa_camera_pos_r;\n    }\n    else\n    {\n        _8172 = _847_fa_camera_pos;\n    }\n    float _8183 = length(world - _8172.xyz);\n    float _8192 = 1.0f - smoothstep(0.5f * _847_fa_ct_b.x, _847_fa_ct_b.x, _8183);\n    if (_8192 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8198 = len;\n    float _8201 = min(_8198, 0.89999997615814208984375f * dist);\n    len = _8201;\n    float _8206 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8183);\n    float _8211 = _8206 + (0.5f * _8201);\n    float3 _8217 = world + (gn * _8206);\n    float _8219 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8280;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8234 = (float(k) + _8219) * 0.083333335816860198974609375f;\n        float3 _8242 = _8217 + (l * (_8234 * len));\n        float4 _8248 = float4(_8242, 1.0f);\n        float _8253 = dot(_847_fa_ct_vpw, _8248);\n        if (_8253 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8271 = float2(dot(_847_fa_ct_vpx, _8248), dot(_847_fa_ct_vpy, _8248)) / _8253.xx;\n        float _8275 = _8271.x * 0.5f;\n        float _8276 = _8275 + 0.5f;\n        if (_847_fa_ct_a.y > 0.5f)\n        {\n            _8280 = (_8271.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8280 = 0.5f - (_8271.y * 0.5f);\n        }\n        bool _8296 = _8276 < 0.0f;\n        bool _8303;\n        if (!_8296)\n        {\n            _8303 = _8276 >= 1.0f;\n        }\n        else\n        {\n            _8303 = _8296;\n        }\n        bool _8310;\n        if (!_8303)\n        {\n            _8310 = _8280 < 0.0f;\n        }\n        else\n        {\n            _8310 = _8303;\n        }\n        bool _8317;\n        if (!_8310)\n        {\n            _8317 = _8280 >= 1.0f;\n        }\n        else\n        {\n            _8317 = _8310;\n        }\n        if (_8317)\n        {\n            break;\n        }\n        float4 _8341 = fa_screen_tex.Load(int3(clamp(int2(float2(_8276, _8280) * _847_fa_ct_a.zw), int2(0, 0), int2(_847_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8341.w < 0.5f)\n        {\n            continue;\n        }\n        float _8359 = (dot(_847_fa_ct_fwd.xyz, _8242) + _847_fa_ct_fwd.w) - _8341.x;\n        if ((_8359 > _8206) && (_8359 < _8211))\n        {\n            occ = max(occ, (1.0f - (_8234 * _8234)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8276, 0.5f - _8275), min(_8280, 1.0f - _8280))));\n        }\n    }\n    return 1.0f - (occ * _8192);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9057 = fa_baked_keep(param);\n    if (_9057 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _15866 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _15866;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9083 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _15868 = _9083.color;\n    float _15869 = _9083.attenuation;\n    float _15870 = _9083.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9087 = shadow_always || fa_light_is_area;\n    bool _9094;\n    if (!_9087)\n    {\n        _9094 = _2709_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9094 = _9087;\n    }\n    bool _9103;\n    if (!_9094)\n    {\n        _9103 = dot(seen, _9083.direction) > 0.0f;\n    }\n    else\n    {\n        _9103 = _9094;\n    }\n    bool _9112;\n    if (!_9103)\n    {\n        _9112 = dot(coat, _9083.direction) > 0.0f;\n    }\n    else\n    {\n        _9112 = _9103;\n    }\n    bool _9119;\n    if (_9112)\n    {\n        _9119 = _9083.type == 0;\n    }\n    else\n    {\n        _9119 = _9112;\n    }\n    if (_9119 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9083.direction;\n        float _9130 = fa_shadow_factor(param_5, param_6);\n        _15870 = _9130;\n        _15868 = (_15868 * _9130) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9147;\n        if (_9112)\n        {\n            _9147 = _9083.type != 0;\n        }\n        else\n        {\n            _9147 = _9112;\n        }\n        bool _9153;\n        if (_9147)\n        {\n            _9153 = _15869 > 0.0f;\n        }\n        else\n        {\n            _9153 = _9147;\n        }\n        if (_9153)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9083.direction;\n            float _9172 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _15870 = _9172;\n            _15868 = (_15868 * _9172) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9191;\n    if (_9112)\n    {\n        _9191 = _847_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9191 = _9112;\n    }\n    bool _9197;\n    if (_9191)\n    {\n        _9197 = _15869 > 0.0f;\n    }\n    else\n    {\n        _9197 = _9191;\n    }\n    if (_9197)\n    {\n        float _9204;\n        if (_9083.type == 0)\n        {\n            _9204 = 1000000000.0f;\n        }\n        else\n        {\n            _9204 = _9083._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9083.direction;\n        float param_18 = _9204;\n        float _9222 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _15870 *= _9222;\n        _15868 *= _9222;\n    }\n    float _9235 = _15869;\n    float _9236 = _9235 * _9057;\n    _15869 = _9236;\n    float3 _9240 = _15868;\n    float3 _9241 = _9240 * _9057;\n    _15868 = _9241;\n    LightSample _15885 = { _9083.direction, _9241, _9236, _15870, _9083._distance, _9083.type };\n    return _15885;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9312 = v - (n * dot(v, n));\n    float3 t = _9312;\n    float _9316 = dot(_9312, _9312);\n    float l2 = _9316;\n    if (_9316 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9326;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9326 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9326 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9326;\n        l2 = dot(_9326, _9326);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9713;\n    if ((j == 0) || (j == 7))\n    {\n        _9713 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9723;\n        if ((j == 3) || (j == 4))\n        {\n            _9723 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9723 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9713 = _9723;\n    }\n    float _9744;\n    if ((j == 1) || (j == 2))\n    {\n        _9744 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9753;\n        if ((j == 5) || (j == 6))\n        {\n            _9753 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9753 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9744 = _9753;\n    }\n    return (pc + (ex * _9713)) + (ey * _9744);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9361 = dot(a, a);\n    float _9365 = dot(b, b);\n    if ((_9361 < 1.0000000195414813782625560981111e-24f) || (_9365 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9379 = a * rsqrt(_9361);\n    float3 _9384 = b * rsqrt(_9365);\n    float _9388 = dot(_9379, _9384);\n    float _9391 = abs(_9388);\n    float g = (((((((((((0.0416471660137176513671875f * _9391) - 0.1924748718738555908203125f) * _9391) + 0.4179156124591827392578125f) * _9391) - 0.616057217121124267578125f) * _9391) + 0.777722418308258056640625f) * _9391) - 0.999542415142059326171875f) * _9391) + 1.570791721343994140625f;\n    if (_9388 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9388 * _9388), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9379, _9384) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9448 = a.z > 0.0f;\n    bool _9452 = b.z > 0.0f;\n    if (_9448 && _9452)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9448 != _9452)\n        {\n            float3 _9487 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9487.z = 0.0f;\n            if (_9448)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9487;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9487;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9487;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9487;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9536 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9562 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9588 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9614 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9536;\n    float3 param_1 = _9562;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9562;\n    float3 param_7 = _9588;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9588;\n    float3 param_13 = _9614;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9614;\n    float3 param_19 = _9536;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9782 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9800;\n    for (int k = 0; k < (2 * _9782); k++)\n    {\n        bool _9797 = k >= _9782;\n        if (_9797)\n        {\n            _9800 = k - _9782;\n        }\n        else\n        {\n            _9800 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9782 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9846 = 2 * _9800;\n            int param_4 = _9846 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9846 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9846 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9883 = _9797.xxxx;\n        float4 param_16 = float4(_9883.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9883.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9883.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9883.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9894 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9797)\n        {\n            float2 _16201 = sum;\n            _16201.y = _16201.y + _9894;\n            sum = _16201;\n        }\n        else\n        {\n            float2 _16204 = sum;\n            _16204.x = _16204.x + _9894;\n            sum = _16204;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9918 = fa_light_base(param);\n    int param_1 = _9918;\n    int param_2 = _9918 + 1;\n    int param_3 = _9918 + 2;\n    int param_4 = _9918 + 4;\n    float4 _9940 = fa_light_texel(param_4);\n    int param_5 = _9918 + 5;\n    float4 _9945 = fa_light_texel(param_5);\n    int param_6 = _9918 + 6;\n    float4 _9950 = fa_light_texel(param_6);\n    float _9951 = _9950.w;\n    float3 _9956 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9958 = _9951 < 1.5f;\n    bool _9965;\n    if (_9958)\n    {\n        _9965 = dot(normalize(fa_light_texel(param_3).xyz), _9956) >= 0.0f;\n    }\n    else\n    {\n        _9965 = _9958;\n    }\n    if (_9965)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9974 = (_9951 > 0.5f) && _9958;\n    float _9978 = _9974 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9981 = _9940.xyz;\n    float _9983 = _9940.w;\n    float3 _9989 = _9945.xyz;\n    float _9991 = _9945.w;\n    float3 up = _9989 * (_9991 * _9978);\n    float _9997;\n    if (_9974)\n    {\n        _9997 = (3.1415927410125732421875f * _9983) * _9983;\n    }\n    else\n    {\n        _9997 = (4.0f * _9983) * _9991;\n    }\n    if (_9951 > 1.5f)\n    {\n        float3 _10023 = cross(_9981, -_9956);\n        float3 perp = _10023;\n        float _10027 = dot(_10023, _10023);\n        float3 _10030;\n        if (_10027 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10030 = perp * rsqrt(_10027);\n        }\n        else\n        {\n            _10030 = _9989;\n        }\n        perp = _10030;\n        up = _10030 * _9991;\n    }\n    float _10051 = max(_9997, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10061 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10061;\n    float3 param_10 = n;\n    float3 param_11 = _9956;\n    float3 param_12 = _10061;\n    float3 param_13 = n;\n    float3 param_14 = _9981 * (_9983 * _9978);\n    float3 param_15 = _10061;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10092 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10092;\n    float2 param_21 = _10092 + float2(64.0f, 0.0f);\n    float4 _10102 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9951;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10114 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10114.x) + (((f0 * _10102.x) + ((f90.xxx - f0) * _10102.y)) * _10114.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9956, _9956)) + _10051) / _10051) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7743 = 1.0f / alpha;\n    return ((2.0f + _7743) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7743)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7778 = max(dot(L.nc, l), 0.0f);\n    float _7784 = max(dot(L.nc, h), 0.0f);\n    float _7793 = ((_7784 * _7784) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7793) * _7793)) * (0.5f / max(lerp((2.0f * _7778) * L.coat_ndv, _7778 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7778)) * _7778;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10151;\n    if (L.sheen_on)\n    {\n        _10151 = L.sheen_scale;\n    }\n    else\n    {\n        _10151 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10151);\n    float3 _10164 = normalize(l + v);\n    int param = li;\n    float3 _10175 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10184 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10164), 0.0f);\n        float param_3 = _10184;\n        float param_4 = ndv;\n        result += ((L.sheen * _10175) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10184)) * _10184) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10164;\n        float param_8 = max(dot(v, _10164), 0.0f);\n        result += (_10175 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7646 = tdh / at;\n    float _7650 = bdh / ab;\n    float _7662 = ((_7646 * _7646) + (_7650 * _7650)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7662) * _7662);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7846 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7850 = max(_7846 * 0.25f, 1.0f);\n    float _7872 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7876 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7872) * pow(sqrt(max(1.0f - (_7872 * _7872), 0.0f)), _7846)) * (_7846 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7876) * pow(sqrt(max(1.0f - (_7876 * _7876), 0.0f)), _7850)) * (_7850 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7923 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7936 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8002 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8002) * _8002);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7936 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7923);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7936;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7936 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7923, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7923));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5348 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5355 = fa_screen_tex.Load(int3(_5348, 0));\n    float _5361 = abs(d - _5355.x);\n    if ((_5355.w > 0.5f) && (_5361 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5361;\n        fa_rt_many_px = _5348;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5378 = float4(world, 1.0f);\n    float2 _5397 = float2(dot(_847_fa_ct_vpx, _5378), dot(_847_fa_ct_vpy, _5378)) / max(dot(_847_fa_ct_vpw, _5378), 9.9999997473787516355514526367188e-05f).xx;\n    float _5406;\n    if (_847_fa_ct_a.y > 0.5f)\n    {\n        _5406 = (_5397.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5406 = 0.5f - (_5397.y * 0.5f);\n    }\n    int2 _5424 = int2(_847_fa_ct_a.zw);\n    int2 _5435 = clamp(int2(float2((_5397.x * 0.5f) + 0.5f, _5406) * _847_fa_ct_a.zw), int2(0, 0), _5424 - int2(1, 1));\n    float _5444 = dot(_847_fa_ct_fwd.xyz, world) + _847_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5435;\n    int2 param_1 = _5424;\n    float param_2 = _5444;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5444)))\n    {\n        int2 param_3 = _5435 + int2(-1, 0);\n        int2 param_4 = _5424;\n        float param_5 = _5444;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5435 + int2(1, 0);\n        int2 param_7 = _5424;\n        float param_8 = _5444;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5435 + int2(0, -1);\n        int2 param_10 = _5424;\n        float param_11 = _5444;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5435 + int2(0, 1);\n        int2 param_13 = _5424;\n        float param_14 = _5444;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5435 + int2(-1, -1);\n        int2 param_16 = _5424;\n        float param_17 = _5444;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5435 + int2(1, -1);\n        int2 param_19 = _5424;\n        float param_20 = _5444;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5435 + int2(-1, 1);\n        int2 param_22 = _5424;\n        float param_23 = _5444;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5435 + int2(1, 1);\n        int2 param_25 = _5424;\n        float param_26 = _5444;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5435 + int2(-2, 0);\n        int2 param_28 = _5424;\n        float param_29 = _5444;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5435 + int2(2, 0);\n        int2 param_31 = _5424;\n        float param_32 = _5444;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5435 + int2(0, -2);\n        int2 param_34 = _5424;\n        float param_35 = _5444;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5435 + int2(0, 2);\n        int2 param_37 = _5424;\n        float param_38 = _5444;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5435 + int2(-2, -2);\n        int2 param_40 = _5424;\n        float param_41 = _5444;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5435 + int2(2, -2);\n        int2 param_43 = _5424;\n        float param_44 = _5444;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5435 + int2(-2, 2);\n        int2 param_46 = _5424;\n        float param_47 = _5444;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5435 + int2(2, 2);\n        int2 param_49 = _5424;\n        float param_50 = _5444;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5435 + int2(-3, 0);\n        int2 param_52 = _5424;\n        float param_53 = _5444;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5435 + int2(3, 0);\n        int2 param_55 = _5424;\n        float param_56 = _5444;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5435 + int2(0, -3);\n        int2 param_58 = _5424;\n        float param_59 = _5444;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5435 + int2(0, 3);\n        int2 param_61 = _5424;\n        float param_62 = _5444;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5658 = _5424.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5658, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5658, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6911 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6914 = _6911.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6914 * _6914, exp2((-9.27999973297119140625f) * ndv)) * _6914) + _6911.y)) + _6911.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6346 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6353 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6360 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6366 = dot(bx.xyz, d);\n    float _6370 = dot(by.xyz, d);\n    float _6374 = dot(bz.xyz, d);\n    float _6380;\n    if (_6366 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6380 = (1.0f - _6346) / _6366;\n    }\n    else\n    {\n        float _6394;\n        if (_6366 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6394 = ((-1.0f) - _6346) / _6366;\n        }\n        else\n        {\n            _6394 = 1000000015047466219876688855040.0f;\n        }\n        _6380 = _6394;\n    }\n    float tx = _6380;\n    float _6411;\n    if (_6370 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6411 = (1.0f - _6353) / _6370;\n    }\n    else\n    {\n        float _6424;\n        if (_6370 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6424 = ((-1.0f) - _6353) / _6370;\n        }\n        else\n        {\n            _6424 = 1000000015047466219876688855040.0f;\n        }\n        _6411 = _6424;\n    }\n    float ty = _6411;\n    float _6440;\n    if (_6374 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6440 = (1.0f - _6360) / _6374;\n    }\n    else\n    {\n        float _6453;\n        if (_6374 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6453 = ((-1.0f) - _6360) / _6374;\n        }\n        else\n        {\n            _6453 = 1000000015047466219876688855040.0f;\n        }\n        _6440 = _6453;\n    }\n    float _6465 = tx;\n    float _6468 = (_6465 > 0.0f) ? _6465 : 1000000015047466219876688855040.0f;\n    tx = _6468;\n    float _6469 = ty;\n    float _6472 = (_6469 > 0.0f) ? _6469 : 1000000015047466219876688855040.0f;\n    ty = _6472;\n    float _6482 = min(_6468, min(_6472, (_6440 > 0.0f) ? _6440 : 1000000015047466219876688855040.0f));\n    if (_6482 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6498 = (fa_world_pos + (d * _6482)) - posw.xyz;\n    float3 _6503;\n    if (dot(_6498, _6498) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6503 = normalize(_6498);\n    }\n    else\n    {\n        _6503 = d;\n    }\n    return _6503;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6179;\n    if (lv == 0)\n    {\n        _6179 = 0.0f;\n    }\n    else\n    {\n        _6179 = res + 2.0f;\n    }\n    float _6189;\n    if (lv == 0)\n    {\n        _6189 = 0.0f;\n    }\n    else\n    {\n        _6189 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6179, _6189)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6235;\n    if (res > 64.5f)\n    {\n        _6235 = 5.0f;\n    }\n    else\n    {\n        _6235 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6250 = clamp(rough, 0.0f, 1.0f) * (_6235 - 1.0f);\n    int _6257 = int(min(floor(_6250), _6235 - 2.0f));\n    float _6262 = _6250 - float(_6257);\n    float3 param = d;\n    float2 _6266 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6257;\n    float2 param_4 = _6266;\n    float3 _6276 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6262 < 0.00200000009499490261077880859375f)\n    {\n        return _6276;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6257 + 1;\n    float2 param_8 = _6266;\n    return lerp(_6276, fa_probe_level(param_5, param_6, param_7, param_8), _6262.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6529 = (1.0f - _847_fa_rpa_tile.w) - _847_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6533 = _6529 > 0.0005000000237487256526947021484375f;\n    bool _6539;\n    if (_6533)\n    {\n        _6539 = _847_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6539 = _6533;\n    }\n    if (_6539)\n    {\n        float _6545 = rough * rough;\n        float _6574 = 0.60000002384185791015625f * _6545;\n        outc = lerp(lerp(_847_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_847_fa_env_horizon.xyz, _847_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6545)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6574, 0.0500000007450580596923828125f + _6574, d.y).xxx), ((_847_fa_env_sky.xyz + _847_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6545 * 0.60000002384185791015625f).xxx) * _6529;\n    }\n    float4 _6638;\n    float4 _6659;\n    float4 _6673;\n    float4 _6687;\n    float4 _6701;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _847_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6529;\n        bool _6628;\n        if (_6533)\n        {\n            _6628 = _847_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6628 = _6533;\n        }\n        bool run = _6628;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6638 = _847_fa_rpa_tile;\n            }\n            else\n            {\n                _6638 = _847_fa_rpb_tile;\n            }\n            origin = _6638.xy;\n            res = _6638.z;\n            wgt = _6638.w;\n            run = _6638.w > 0.0f;\n            if (t == 1)\n            {\n                _6659 = _847_fa_rpa_pos;\n            }\n            else\n            {\n                _6659 = _847_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6673 = _847_fa_rpa_bx;\n            }\n            else\n            {\n                _6673 = _847_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6687 = _847_fa_rpa_by;\n            }\n            else\n            {\n                _6687 = _847_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6701 = _847_fa_rpa_bz;\n            }\n            else\n            {\n                _6701 = _847_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6659;\n                float4 param_2 = _6673;\n                float4 param_3 = _6687;\n                float4 param_4 = _6701;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7466 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7466, _7466) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7466), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7494;\n            if (L.aniso >= 0.0f)\n            {\n                _7494 = L.b;\n            }\n            else\n            {\n                _7494 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7494, v), _7494), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7525 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7525.x) + (L.f90.xxx * _7525.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7595 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7595.x) + _7595.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14118 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14118 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14118);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_847_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_847_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8462 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8466 = fa_xm_origin(param_1);\n    float2 _8472 = (uv * _8462) - 0.5f.xx;\n    float2 _8475 = frac(_8472);\n    float2 _8478 = floor(_8472);\n    float2 param_2 = _8462;\n    float2 param_3 = _8466;\n    float2 param_4 = _8478;\n    float2 param_5 = _8462;\n    float2 param_6 = _8466;\n    float2 param_7 = _8478 + float2(1.0f, 0.0f);\n    float2 param_8 = _8462;\n    float2 param_9 = _8466;\n    float2 param_10 = _8478 + float2(0.0f, 1.0f);\n    float2 param_11 = _8462;\n    float2 param_12 = _8466;\n    float2 param_13 = _8478 + 1.0f.xx;\n    float3 _8520 = _8475.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8520), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8520), _8475.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8539 = max(_847_fa_tr_b.w - 1.0f, 0.0f);\n    float _8543 = clamp(lod, 0.0f, _8539);\n    int _8547 = int(floor(_8543));\n    int param = _8547;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8557 = float(_8547);\n    float _8558 = _8543 - _8557;\n    bool _8560 = _8558 > 0.001000000047497451305389404296875f;\n    bool _8567;\n    if (_8560)\n    {\n        _8567 = _8557 < _8539;\n    }\n    else\n    {\n        _8567 = _8560;\n    }\n    if (_8567)\n    {\n        int param_2 = _8547 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8558.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8593 = fa_env_brdf(param, param_1);\n    float3 _8617 = ((1.0f.xxx - clamp((f0 * _8593.x) + (f90.xxx * _8593.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8617;\n    float _8623 = max(s.thickness, 0.0f);\n    bool _8628 = _8623 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8628)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8623);\n    }\n    bool _8653 = _847_fa_tr_a.w > 1.5f;\n    bool _8659;\n    if (_8653)\n    {\n        _8659 = _847_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8659 = _8653;\n    }\n    bool _8666;\n    if (!_8659)\n    {\n        _8666 = _847_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8666 = _8659;\n    }\n    if (_8666)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8681 = float4(fa_world_pos, 1.0f);\n    float _8686 = dot(_847_fa_ct_vpw, _8681);\n    float2 uv0 = 0.5f.xx;\n    if (_8686 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8704 = float2(dot(_847_fa_ct_vpx, _8681), dot(_847_fa_ct_vpy, _8681)) / _8686.xx;\n        float _8712;\n        if (_847_fa_ct_a.y > 0.5f)\n        {\n            _8712 = (_8704.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8712 = 0.5f - (_8704.y * 0.5f);\n        }\n        uv0 = float2((_8704.x * 0.5f) + 0.5f, _8712);\n    }\n    if (_847_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8733 = fa_xm_size(param_2);\n        float2 _8741 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8733);\n        if (fa_screen_tex.Load(int3(int2(_8741), 0)).w > 0.5f)\n        {\n            int _8761 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8783 = abs(dx) > _8761;\n                    bool _8791;\n                    if (!_8783)\n                    {\n                        _8791 = abs(dy) > _8761;\n                    }\n                    else\n                    {\n                        _8791 = _8783;\n                    }\n                    if (_8791)\n                    {\n                        continue;\n                    }\n                    float4 _8812 = fa_screen_tex.Load(int3(int2(clamp(_8741 + float2(float(dx), float(dy)), 0.0f.xx, _8733 - 1.0f.xx)), 0));\n                    if (_8812.w > 0.5f)\n                    {\n                        acc += _8812.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8617 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8628)\n    {\n        float4 _8860 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8623), 1.0f);\n        float _8865 = dot(_847_fa_ct_vpw, _8860);\n        uv = 0.5f.xx;\n        if (_8865 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8882 = float2(dot(_847_fa_ct_vpx, _8860), dot(_847_fa_ct_vpy, _8860)) / _8865.xx;\n            float _8890;\n            if (_847_fa_ct_a.y > 0.5f)\n            {\n                _8890 = (_8882.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8890 = 0.5f - (_8882.y * 0.5f);\n            }\n            uv = float2((_8882.x * 0.5f) + 0.5f, _8890);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_847_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2709_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2709_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4992 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4995;\n            if (_4992 == 0)\n            {\n                _4995 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _5003;\n                if (_4992 == 1)\n                {\n                    _5003 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _5011;\n                    if (_4992 == 2)\n                    {\n                        _5011 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _5019;\n                        if (_4992 == 3)\n                        {\n                            _5019 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _5029 = (_4992 == 4).xxx;\n                            _5019 = float3(_5029.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _5029.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _5029.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _5011 = _5019;\n                    }\n                    _5003 = _5011;\n                }\n                _4995 = _5003;\n            }\n            paint = lerp(_4995, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5051 = int(_2709_fa_shadow_cfg.x + 0.5f);\n    float _5061 = dot(world - _2709_fa_shadow_eye.xyz, _2709_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5064 = _5051 > 0;\n    bool _5073;\n    if (_5064)\n    {\n        int param = _5051 - 1;\n        _5073 = _5061 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5073 = _5064;\n    }\n    if (_5073)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5077 = _5051 > 1;\n        bool _5084;\n        if (_5077)\n        {\n            _5084 = _5061 > _2709_fa_shadow_split.x;\n        }\n        else\n        {\n            _5084 = _5077;\n        }\n        if (_5084)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5088 = _5051 > 2;\n        bool _5095;\n        if (_5088)\n        {\n            _5095 = _5061 > _2709_fa_shadow_split.y;\n        }\n        else\n        {\n            _5095 = _5088;\n        }\n        if (_5095)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5099 = _5051 > 3;\n        bool _5106;\n        if (_5099)\n        {\n            _5106 = _5061 > _2709_fa_shadow_split.z;\n        }\n        else\n        {\n            _5106 = _5099;\n        }\n        if (_5106)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_847_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14170 = int(fa_pv_info.x + 0.5f);\n    float3 _14174;\n    if (_14170 == 0)\n    {\n        _14174 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14181;\n        if (_14170 == 1)\n        {\n            _14181 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14191 = (_14170 == 2).xxx;\n            _14181 = float3(_14191.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14191.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14191.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14174 = _14181;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14174 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10717 = int2(frag) & int2(3, 3);\n    int _10720 = _10717.x;\n    int _10723 = _10717.y;\n    int _10724 = _10723 & 1;\n    int _10737 = _10723 >> 1;\n    return (float((4 * ((2 * ((_10720 & 1) ^ _10724)) + _10724)) + ((2 * ((_10720 >> 1) ^ _10737)) + _10737)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10760 = _847_fa_retro.z > 0.5f;\n    if (_10760)\n    {\n        float3 param = c;\n        float3 _10765 = fa_linear_to_srgb(param);\n        c = _10765;\n    }\n    float _10770 = exp2(_847_fa_retro.x) - 1.0f;\n    float _10775;\n    if (_847_fa_retro.y > 0.5f)\n    {\n        float _10785;\n        if (gl_FragCoord.x >= _847_fa_stereo_px.x)\n        {\n            _10785 = _847_fa_stereo_px.x;\n        }\n        else\n        {\n            _10785 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10785, 0.0f);\n        _10775 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10775 = 0.5f;\n    }\n    c = floor((c * _10770) + _10775.xxx) / _10770.xxx;\n    if (_10760)\n    {\n        float3 param_2 = c;\n        float3 _10815 = fa_srgb_to_linear(param_2);\n        c = _10815;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _15389 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _15389 = -_15389;\n    }\n    float2 param = fa_uv;\n    float2 _14423 = fa_retro_uv(param);\n    bool _14430 = _847_fa_stereo_px.x > 0.0f;\n    bool _14438;\n    if (_14430)\n    {\n        _14438 = gl_FragCoord.x >= _847_fa_stereo_px.x;\n    }\n    else\n    {\n        _14438 = _14430;\n    }\n    float4 _14439;\n    if (_14438)\n    {\n        _14439 = _847_fa_camera_pos_r;\n    }\n    else\n    {\n        _14439 = _847_fa_camera_pos;\n    }\n    float3 _14451 = normalize(_14439.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _15402 = { fa_world_pos, _15389, fa_world_tangent, _14423, fa_vertex_color, _14451, gl_FrontFacing };\n    SurfaceInput param_2 = _15402;\n    Surface _14459 = fa_standard_surface(param_2);\n    float3 _15420 = _14459.albedo;\n    float _15421 = _14459.alpha;\n    float3 _15422 = _14459.normal;\n    float _15423 = _14459.metallic;\n    float _15424 = _14459.roughness;\n    float _15425 = _14459.occlusion;\n    float3 _15426 = _14459.emission;\n    float _15427 = _14459.clearcoat;\n    float _15428 = _14459.clearcoat_roughness;\n    float3 _15429 = _14459.sheen_color;\n    float _15430 = _14459.sheen_roughness;\n    float _15431 = _14459.anisotropy;\n    float _15432 = _14459.anisotropy_rotation;\n    float _15433 = _14459.specular;\n    float _15434 = _14459.ior;\n    float3 _15435 = _14459.specular_color;\n    float _15436 = _14459.transmission;\n    float _15437 = _14459.thickness;\n    float3 _15438 = _14459.attenuation_color;\n    float _15439 = _14459.attenuation_distance;\n    float _15440 = _14459.hair;\n    float _15441 = _14459.hair_shift;\n    float _15442 = _14459.hair_secondary_shift;\n    float3 _15443 = _14459.hair_secondary_color;\n    float _15444 = _14459.hair_wrap;\n    float2 _15445 = _14459.hair_flow;\n    SurfaceInput _15410 = { fa_world_pos, _15389, fa_world_tangent, _14423, fa_vertex_color, _14451, gl_FrontFacing };\n    SurfaceInput param_3 = _15410;\n    Surface param_4 = _14459;\n    surface(param_3, param_4);\n    _15420 = param_4.albedo;\n    _15421 = param_4.alpha;\n    _15422 = param_4.normal;\n    _15423 = param_4.metallic;\n    _15424 = param_4.roughness;\n    _15425 = param_4.occlusion;\n    _15426 = param_4.emission;\n    _15427 = param_4.clearcoat;\n    _15428 = param_4.clearcoat_roughness;\n    _15429 = param_4.sheen_color;\n    _15430 = param_4.sheen_roughness;\n    _15431 = param_4.anisotropy;\n    _15432 = param_4.anisotropy_rotation;\n    _15433 = param_4.specular;\n    _15434 = param_4.ior;\n    _15435 = param_4.specular_color;\n    _15436 = param_4.transmission;\n    _15437 = param_4.thickness;\n    _15438 = param_4.attenuation_color;\n    _15439 = param_4.attenuation_distance;\n    _15440 = param_4.hair;\n    _15441 = param_4.hair_shift;\n    _15442 = param_4.hair_secondary_shift;\n    _15443 = param_4.hair_secondary_color;\n    _15444 = param_4.hair_wrap;\n    _15445 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _15389;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _15420 = param_7;\n    _15422 = param_8;\n    if (_847_fa_emissive.w < 0.5f)\n    {\n        Surface _15551 = { _15420, _15421, _15422, _15423, _15424, _15425, _15426, _15427, _15428, _15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445 };\n        Surface param_9 = _15551;\n        float3 param_10 = _15389;\n        fa_apply_weather(param_9, param_10);\n        _15420 = param_9.albedo;\n        _15421 = param_9.alpha;\n        _15422 = param_9.normal;\n        _15423 = param_9.metallic;\n        _15424 = param_9.roughness;\n        _15425 = param_9.occlusion;\n        _15426 = param_9.emission;\n        _15427 = param_9.clearcoat;\n        _15428 = param_9.clearcoat_roughness;\n        _15429 = param_9.sheen_color;\n        _15430 = param_9.sheen_roughness;\n        _15431 = param_9.anisotropy;\n        _15432 = param_9.anisotropy_rotation;\n        _15433 = param_9.specular;\n        _15434 = param_9.ior;\n        _15435 = param_9.specular_color;\n        _15436 = param_9.transmission;\n        _15437 = param_9.thickness;\n        _15438 = param_9.attenuation_color;\n        _15439 = param_9.attenuation_distance;\n        _15440 = param_9.hair;\n        _15441 = param_9.hair_shift;\n        _15442 = param_9.hair_secondary_shift;\n        _15443 = param_9.hair_secondary_color;\n        _15444 = param_9.hair_wrap;\n        _15445 = param_9.hair_flow;\n    }\n    float param_11 = _15421;\n    float _14498 = fa_alpha_clip(param_11);\n    _15421 = _14498;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_847_fa_emissive.w > 0.5f)\n    {\n        result = _15420;\n    }\n    else\n    {\n        float3 _14517 = normalize(_15422);\n        bool _14523 = _847_fa_pv.y > 0.5f;\n        bool _14529;\n        if (_14523)\n        {\n            _14529 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _14529 = _14523;\n        }\n        if (_14529)\n        {\n            float3 param_12 = _14517;\n            float3 param_13 = _14451;\n            fa_pv_apply(param_12, param_13);\n        }\n        float _14540 = clamp(_15423, 0.0f, 1.0f);\n        float _14544 = clamp(_15424, 0.0500000007450580596923828125f, 1.0f);\n        float _14548 = _14544 * _14544;\n        float _14552 = _14548 * _14548;\n        float _14557 = max(dot(_14517, _14451), 9.9999997473787516355514526367188e-05f);\n        float _14563 = 1.0f - _14540;\n        float _14564 = clamp(_15436, 0.0f, 1.0f) * _14563;\n        float3 _14573 = (_15420 * _14563) * (1.0f - _14564);\n        float3 _14580 = lerp(0.039999999105930328369140625f.xxx, _15420, _14540.xxx);\n        float3 f0 = _14580;\n        SurfaceInput _15418 = { fa_world_pos, _15389, fa_world_tangent, _14423, fa_vertex_color, _14451, gl_FrontFacing };\n        SurfaceInput param_14 = _15418;\n        Surface _15604 = { _15420, _15421, _15422, _15423, _15424, _15425, _15426, _15427, _15428, _15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445 };\n        Surface param_15 = _15604;\n        float3 param_16 = _14517;\n        float3 param_17 = _14451;\n        float param_18 = _14540;\n        float param_19 = _14544;\n        float3 param_20 = _14580;\n        FaLayers _14596 = fa_layers_setup(param_14, param_15, param_16, param_17, param_18, param_19, param_20);\n        f0 = param_20;\n        float3 param_21 = _14517;\n        float3 lit = (fa_indirect_diffuse(param_21) * _14573) * _15425;\n        if (_14596.on)\n        {\n            lit *= _14596.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_847_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _14694;\n        float _14765;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_22 = ln;\n            int _14637 = fa_cl_light(param_22);\n            int param_23 = _14637;\n            if (fa_baked_keep(param_23) <= 0.0f)\n            {\n                continue;\n            }\n            bool _14651 = (_847_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _14658;\n            if (_14651)\n            {\n                int param_24 = _14637;\n                _14658 = !fa_light_looped(param_24);\n            }\n            else\n            {\n                _14658 = _14651;\n            }\n            if (_14658)\n            {\n                continue;\n            }\n            float3 sgn = _15389;\n            bool _14667 = _847_fa_leaf_a.x > 0.0f;\n            bool _14674;\n            if (_14667)\n            {\n                int param_25 = _14637;\n                _14674 = fa_light_type(param_25) < 2.5f;\n            }\n            else\n            {\n                _14674 = _14667;\n            }\n            if (_14674)\n            {\n                int param_26 = _14637;\n                float3 param_27 = fa_world_pos;\n                float3 param_28 = _15389;\n                sgn = fa_leaf_shadow_normal(param_26, param_27, param_28);\n            }\n            bool _14693;\n            if (_14596.on)\n            {\n                _14693 = _14596.coat > 0.0f;\n            }\n            else\n            {\n                _14693 = _14596.on;\n            }\n            if (_14693)\n            {\n                _14694 = _14596.nc;\n            }\n            else\n            {\n                _14694 = _14517;\n            }\n            bool _14714;\n            if (!_14667)\n            {\n                _14714 = _14596.on && _14596.hair_on;\n            }\n            else\n            {\n                _14714 = _14667;\n            }\n            int param_29 = _14637;\n            float3 param_30 = fa_world_pos;\n            float3 param_31 = sgn;\n            float3 param_32 = _14517;\n            float3 param_33 = _14694;\n            bool param_34 = _14714;\n            LightSample _14729 = fa_light_shadowed(param_29, param_30, param_31, param_32, param_33, param_34);\n            float _14736 = dot(_14517, _14729.direction);\n            float _14737 = max(_14736, 0.0f);\n            float _14743 = _14729.attenuation * _14729.shadow;\n            float3 _14748 = normalize(_14729.direction + _14451);\n            float _14753 = max(dot(_14517, _14748), 0.0f);\n            float _14758 = max(dot(_14451, _14748), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_14596.on)\n                {\n                    _14765 = _14596.f90;\n                }\n                else\n                {\n                    _14765 = 1.0f;\n                }\n                int param_35 = _14637;\n                float3 param_36 = fa_world_pos;\n                float3 param_37 = _14517;\n                float3 param_38 = _14451;\n                float3 param_39 = _14573;\n                float3 param_40 = f0;\n                float param_41 = _14765;\n                float param_42 = _14544;\n                float param_43 = _14557;\n                float param_44 = _14743;\n                float3 area = fa_area_shade(param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44);\n                if (_14596.on)\n                {\n                    FaLayers param_45 = _14596;\n                    float3 param_46 = area;\n                    int param_47 = _14637;\n                    float3 param_48 = _14517;\n                    float3 param_49 = _14451;\n                    float3 param_50 = _14729.direction;\n                    float param_51 = _14557;\n                    float param_52 = _14743;\n                    area = fa_area_layers(param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_14596.on)\n                {\n                    FaLayers param_53 = _14596;\n                    float3 param_54 = _14573;\n                    float3 param_55 = f0;\n                    float3 param_56 = _14517;\n                    float3 param_57 = _14451;\n                    float3 param_58 = _14729.direction;\n                    float3 param_59 = _14748;\n                    float param_60 = _14737;\n                    float param_61 = _14557;\n                    float param_62 = _14753;\n                    float param_63 = _14758;\n                    float param_64 = _14548;\n                    float param_65 = _14552;\n                    int param_66 = _14637;\n                    lit += (fa_layers_light(param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65) * ((fa_light_rgb(param_66) * fa_light_tint) * _14743));\n                }\n                else\n                {\n                    float _14869 = ((_14753 * _14753) * (_14552 - 1.0f)) + 1.0f;\n                    int param_67 = _14637;\n                    lit += (((_14573 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _14758, 5.0f))) * (((_14552 / ((3.1415927410125732421875f * _14869) * _14869)) * (0.5f / max(lerp((2.0f * _14737) * _14557, _14737 + _14557, _14548), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _14737))) * (fa_light_rgb(param_67) * fa_light_tint)) * (_14737 * _14743));\n                }\n            }\n            if (_14667 && (!fa_light_is_area))\n            {\n                float _14937 = clamp(-_14736, 0.0f, 1.0f);\n                if (_14937 > 0.0f)\n                {\n                    int param_68 = _14637;\n                    lit += (((_14573 * _847_fa_leaf_b.xyz) * (fa_light_rgb(param_68) * fa_light_tint)) * (((_14743 * _14937) * pow(clamp(dot(_14451, -_14729.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _847_fa_leaf_a.y)) * _847_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_847_fa_gi_px.z > 0.5f)\n        {\n            float3 param_69 = fa_world_pos;\n            float3 param_70 = _14573;\n            float3 param_71 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _14989 = fa_rt_many(param_69, param_70, param_71);\n            lit += _14989;\n        }\n        FaLayers param_72 = _14596;\n        float3 param_73 = _14517;\n        float3 param_74 = _14451;\n        float3 param_75 = f0;\n        float param_76 = _14544;\n        float param_77 = _15425;\n        float3 param_78 = _14517;\n        float param_79 = _14544;\n        lit += (fa_layers_ibl(param_72, param_73, param_74, param_75, param_76, param_77) * fa_pv_reflect(param_78, param_79));\n        if (_14564 > 0.0f)\n        {\n            float _15020;\n            if (_14596.on)\n            {\n                _15020 = _14596.f90;\n            }\n            else\n            {\n                _15020 = 1.0f;\n            }\n            float _15028;\n            if (_14596.on)\n            {\n                _15028 = _14596.base_scale;\n            }\n            else\n            {\n                _15028 = 1.0f;\n            }\n            Surface _15631 = { _15420, _15421, _15422, _15423, _15424, _15425, _15426, _15427, _15428, _15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445 };\n            Surface param_80 = _15631;\n            float3 param_81 = _14517;\n            float3 param_82 = _14451;\n            float param_83 = _14544;\n            float3 param_84 = f0;\n            float param_85 = _15020;\n            float param_86 = _15028;\n            float param_87 = _14564;\n            float param_88 = fa_tr_blend;\n            float3 _15052 = fa_transmitted(param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88);\n            fa_tr_blend = param_88;\n            lit += _15052;\n        }\n        result = lit;\n    }\n    float3 _15059 = result;\n    float3 _15060 = _15059 + _15426;\n    result = _15060;\n    float3 param_89 = _15060;\n    float3 param_90 = fa_world_pos;\n    float3 _15066 = fa_shadow_debug(param_89, param_90);\n    result = _15066;\n    float3 param_91 = _15066;\n    result = fa_pv_debug(param_91);\n    bool _15072 = _847_fa_fog.w > 0.0f;\n    bool _15079;\n    if (!_15072)\n    {\n        _15079 = _847_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _15079 = _15072;\n    }\n    if (_15079)\n    {\n        bool _15095;\n        if (_14430)\n        {\n            _15095 = gl_FragCoord.x >= _847_fa_stereo_px.x;\n        }\n        else\n        {\n            _15095 = _14430;\n        }\n        float4 _15096;\n        if (_15095)\n        {\n            _15096 = _847_fa_camera_pos_r;\n        }\n        else\n        {\n            _15096 = _847_fa_camera_pos;\n        }\n        float3 _15106 = fa_world_pos - _15096.xyz;\n        float _15112 = dot(_15106, _847_fa_fog_c.xyz);\n        bool _15116 = _847_fa_fog_c.w > 0.5f;\n        float _15117;\n        if (_15116)\n        {\n            _15117 = _15112;\n        }\n        else\n        {\n            _15117 = length(_15106);\n        }\n        float _15129 = _15117 - _847_fa_fog_b.x;\n        if (_15129 > 0.0f)\n        {\n            float _15138 = _847_fa_fog.w * _15129;\n            float tau = _15138 * _15138;\n            if (_847_fa_fog_b.y > 0.0f)\n            {\n                float _15154;\n                if (_15116)\n                {\n                    _15154 = fa_world_pos.y - (_847_fa_fog_c.y * _15112);\n                }\n                else\n                {\n                    bool _15174;\n                    if (_14430)\n                    {\n                        _15174 = gl_FragCoord.x >= _847_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15174 = _14430;\n                    }\n                    float4 _15175;\n                    if (_15174)\n                    {\n                        _15175 = _847_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15175 = _847_fa_camera_pos;\n                    }\n                    _15154 = _15175.y;\n                }\n                float _15194 = lerp(_15154, fa_world_pos.y, clamp(_847_fa_fog_b.x / _15117, 0.0f, 1.0f));\n                float _15198 = fa_world_pos.y - _15194;\n                float _15203 = _15194 - _847_fa_fog_b.z;\n                float _15208 = fa_world_pos.y - _847_fa_fog_b.z;\n                bool _15211 = _15203 <= 0.0f;\n                bool _15212 = !_15211;\n                bool _15218;\n                if (_15212)\n                {\n                    _15218 = _847_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15218 = _15211;\n                }\n                float _15219;\n                if (_15218)\n                {\n                    _15219 = _847_fa_fog_b.y;\n                }\n                else\n                {\n                    _15219 = _847_fa_fog_b.y * exp(-min(_847_fa_fog_b.w * _15203, 80.0f));\n                }\n                bool _15246;\n                if (_15212)\n                {\n                    _15246 = _847_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15246 = _15211;\n                }\n                float _15247;\n                if (_15246)\n                {\n                    _15247 = _847_fa_fog_b.y * _15203;\n                }\n                else\n                {\n                    _15247 = (_847_fa_fog_b.y * (1.0f - exp(-min(_847_fa_fog_b.w * _15203, 80.0f)))) / _847_fa_fog_b.w;\n                }\n                bool _15272 = _15208 <= 0.0f;\n                bool _15279;\n                if (!_15272)\n                {\n                    _15279 = _847_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15279 = _15272;\n                }\n                float _15280;\n                if (_15279)\n                {\n                    _15280 = _847_fa_fog_b.y * _15208;\n                }\n                else\n                {\n                    _15280 = (_847_fa_fog_b.y * (1.0f - exp(-min(_847_fa_fog_b.w * _15208, 80.0f)))) / _847_fa_fog_b.w;\n                }\n                float _15307;\n                if (abs(_15198) < 0.001000000047497451305389404296875f)\n                {\n                    _15307 = _15219;\n                }\n                else\n                {\n                    _15307 = (_15280 - _15247) / _15198;\n                }\n                tau += (_15129 * max(_15307, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_847_fa_retro.w > 0.5f)\n            {\n                f = clamp((_15117 - _847_fa_retro_b.x) / max(_847_fa_retro_b.y - _847_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _847_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _15360 = 1.0f - fa_tr_blend;\n        result /= _15360.xxx;\n        _15421 *= _15360;\n    }\n    if (_847_fa_retro.x > 0.0f)\n    {\n        float3 param_92 = result;\n        float3 _15377 = fa_retro_depth(param_92);\n        result = _15377;\n    }\n    fa_frag_color = float4(result, _15421);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_847",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2709",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10639",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
      }
    },
    "mesh_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _788 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _788;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _795 = _602.world_pos;\n    fa_world_pos = _795;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_795, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _808 = clip;\n        inside = _808.w + (_649 * _808.x);\n        _808.x = (0.5f * _808.x) + ((0.5f * _649) * _808.w);\n        clip = _808;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2709",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10639",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_376_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _389 = int(_376_fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = asfloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0f) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0f)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0f))\n        {\n            float4 _522 = total.xxxx;\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _777 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _777;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _784 = _596.world_pos;\n    fa_world_pos = _784;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = mul(float4(_784, 1.0f), fa_view_proj_eye());\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _643 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _801 = clip;\n        inside = _801.w + (_643 * _801.x);\n        _801.x = (0.5f * _801.x) + ((0.5f * _643) * _801.w);\n        clip = _801;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_737, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_847",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2709",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10639",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1057 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1057;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1064 = _861.world_pos;\n    fa_world_pos = _1064;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1064, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1089 = clip;\n        inside = _1089.w + (_908 * _1089.x);\n        _1089.x = (0.5f * _1089.x) + ((0.5f * _908) * _1089.w);\n        clip = _1089;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2709",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10639",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _641 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _641;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _648 = _391.world_pos;\n    float4 _401 = float4(_648, 1.0f);\n    fa_world_pos = _648;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_648 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _196_fa_camera_pos : packoffset(c0);\n    float4 _196_fa_ambient : packoffset(c1);\n    float4 _196_fa_base_color : packoffset(c2);\n    float4 _196_fa_emissive : packoffset(c3);\n    float4 _196_fa_model_emissive : packoffset(c4);\n    float4 _196_fa_pbr : packoffset(c5);\n    float4 _196_fa_maps : packoffset(c6);\n    float4 _196_fa_fog : packoffset(c7);\n    float4 _196_fa_fog_b : packoffset(c8);\n    float4 _196_fa_fog_c : packoffset(c9);\n    float4 _196_fa_counts : packoffset(c10);\n    float4 _196_fa_env_sky : packoffset(c11);\n    float4 _196_fa_env_horizon : packoffset(c12);\n    float4 _196_fa_time : packoffset(c13);\n    float4 _196_fa_cl_vpx : packoffset(c14);\n    float4 _196_fa_cl_vpy : packoffset(c15);\n    float4 _196_fa_cl_vpw : packoffset(c16);\n    float4 _196_fa_cl_fwd : packoffset(c17);\n    float4 _196_fa_cl_grid : packoffset(c18);\n    float4 _196_fa_cl_info : packoffset(c19);\n    float4 _196_fa_layers_a : packoffset(c20);\n    float4 _196_fa_layers_b : packoffset(c21);\n    float4 _196_fa_layers_c : packoffset(c22);\n    float4 _196_fa_layers_d : packoffset(c23);\n    float4 _196_fa_ct_a : packoffset(c24);\n    float4 _196_fa_ct_b : packoffset(c25);\n    float4 _196_fa_ct_vpx : packoffset(c26);\n    float4 _196_fa_ct_vpy : packoffset(c27);\n    float4 _196_fa_ct_vpw : packoffset(c28);\n    float4 _196_fa_ct_fwd : packoffset(c29);\n    float4 _196_fa_tr_a : packoffset(c30);\n    float4 _196_fa_tr_b : packoffset(c31);\n    float4 _196_fa_probe_sh[9] : packoffset(c32);\n    float4 _196_fa_atlas : packoffset(c41);\n    float4 _196_fa_rpa_tile : packoffset(c42);\n    float4 _196_fa_rpa_pos : packoffset(c43);\n    float4 _196_fa_rpa_bx : packoffset(c44);\n    float4 _196_fa_rpa_by : packoffset(c45);\n    float4 _196_fa_rpa_bz : packoffset(c46);\n    float4 _196_fa_rpb_tile : packoffset(c47);\n    float4 _196_fa_rpb_pos : packoffset(c48);\n    float4 _196_fa_rpb_bx : packoffset(c49);\n    float4 _196_fa_rpb_by : packoffset(c50);\n    float4 _196_fa_rpb_bz : packoffset(c51);\n    float4 _196_fa_gi : packoffset(c52);\n    float4 _196_fa_gi_px : packoffset(c53);\n    float4 _196_fa_pv : packoffset(c54);\n    float4 _196_fa_retro : packoffset(c55);\n    float4 _196_fa_retro_b : packoffset(c56);\n    float4 _196_fa_layers_e : packoffset(c57);\n    float4 _196_fa_layers_f : packoffset(c58);\n    float4 _196_fa_leaf_a : packoffset(c59);\n    float4 _196_fa_leaf_b : packoffset(c60);\n    float4 _196_fa_weather : packoffset(c61);\n    float4 _196_fa_weather2 : packoffset(c62);\n    float4 _196_fa_vt[5] : packoffset(c63);\n    float4 _196_fa_weather3 : packoffset(c68);\n    float4 _196_fa_weather4 : packoffset(c69);\n    float4 _196_fa_camera_pos_r : packoffset(c70);\n    float4 _196_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _676_alphaCutoff : packoffset(c0);\n    float _676_fa_pad0 : packoffset(c0.y);\n    float _676_fa_pad1 : packoffset(c0.z);\n    float _676_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_light_tex : register(t6);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _750;\n    if (_196_fa_retro_b.z > 0.5f)\n    {\n        _750 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _750 = uv;\n    }\n    return _750;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _288;\n    if (info.x < 0.0f)\n    {\n        _288 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _288 = info.x;\n    }\n    int _300 = int(_288);\n    int param = _300 + (level >> 1);\n    float4 _307 = fa_vt_texel(param);\n    float2 _312;\n    if ((level & 1) == 0)\n    {\n        _312 = _307.xy;\n    }\n    else\n    {\n        _312 = _307.zw;\n    }\n    float2 _331 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _334 = frac(uv);\n    float2 _349 = min(floor((_334 * _331) * 0.0078125f.xx), ceil(_331 * 0.0078125f.xx) - 1.0f.xx);\n    int _365 = (int(_312.x) + (int(_349.y) * int(_312.y))) + int(_349.x);\n    int param_1 = (_300 + 8) + (_365 >> 2);\n    float4 _374 = fa_vt_texel(param_1);\n    int _377 = _365 & 3;\n    float _381;\n    if (_377 == 0)\n    {\n        _381 = _374.x;\n    }\n    else\n    {\n        float _389;\n        if (_377 == 1)\n        {\n            _389 = _374.y;\n        }\n        else\n        {\n            float _397;\n            if (_377 == 2)\n            {\n                _397 = _374.z;\n            }\n            else\n            {\n                _397 = _374.w;\n            }\n            _389 = _397;\n        }\n        _381 = _389;\n    }\n    float _411 = max(_381 - 1.0f, 0.0f);\n    float _416 = floor(_411 * 0.000244140625f);\n    float _421 = _411 - (_416 * 4096.0f);\n    float _426 = floor(_421 * 0.015625f);\n    float2 _442 = max(floor(info.yz * exp2(-_416)), 1.0f.xx);\n    return float4((((float2(_421 - (_426 * 64.0f), _426) * 136.0f) + 4.0f.xx) + clamp((_334 * _442) - (min(floor(_349 * exp2(float(level) - _416)), ceil(_442 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _442 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _499 = dx * info.yz;\n    float2 _504 = dy * info.yz;\n    float _508 = dot(_499, _499);\n    float _512 = dot(_504, _504);\n    float _534 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _545 = clamp((0.5f * log2(max(max(min(_508, _512), max(_508, _512) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _534);\n    float _548 = floor(_545);\n    weight = _545 - _548;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_548);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_548 + 1.0f, _534));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _575 = dx * tap.zw;\n    float2 _580 = dy * tap.zw;\n    float _588 = max(length(_575), length(_580)) * side;\n    float _592;\n    if (_588 > 4.0f)\n    {\n        _592 = 4.0f / _588;\n    }\n    else\n    {\n        _592 = 1.0f;\n    }\n    return float4(_575 * _592, _580 * _592);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _634 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _640 = min(_634, 128.0f.xx - _634);\n    float3 _655 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _664 = (min(_640.x, _640.y) < 2.0f).xxx;\n    return float4(float3(_664.x ? 0.0f.xxx.x : _655.x, _664.y ? 0.0f.xxx.y : _655.y, _664.z ? 0.0f.xxx.z : _655.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _734 = fa_linear_to_srgb(param);\n        c = _734;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _742 = fa_srgb_to_linear(param_1);\n            c = _742;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _116;\n    if (i.front_facing)\n    {\n        _116 = i.world_normal;\n    }\n    else\n    {\n        _116 = -i.world_normal;\n    }\n    float3 _140 = normalize(i.world_tangent.xyz - (_116 * dot(_116, i.world_tangent.xyz)));\n    float3 _168 = normalize(((_140 * m.x) + ((cross(_116, _140) * i.world_tangent.w) * m.y)) + (_116 * m.z));\n    float3 _171;\n    if (i.front_facing)\n    {\n        _171 = _168;\n    }\n    else\n    {\n        _171 = -_168;\n    }\n    return _171;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _774 = ddx(i.uv);\n    float2 _778 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_196_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _196_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _774;\n        float2 param_3 = _778;\n        float param_4 = _196_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _774;\n        float2 param_9 = _778;\n        float4 param_10 = param_5;\n        float param_11 = _196_fa_vt[0].w;\n        float4 _820 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _774;\n        float2 param_13 = _778;\n        float4 param_14 = param_6;\n        float param_15 = _196_fa_vt[0].w;\n        float4 _831 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _820.xy, _820.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _831.xy, _831.zw), param_7.xxxx);\n        if (_196_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _196_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _196_fa_env_horizon.w);\n    }\n    float param_19 = _196_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _890 = fa_tex_fix(param_21, param_22);\n    float4 _1997 = base_t;\n    _1997.x = _890.x;\n    _1997.y = _890.y;\n    _1997.z = _890.z;\n    base_t = _1997;\n    float4 _905 = (_1997 * _196_fa_base_color) * i.vertex_color;\n    float3 _1929 = i.world_normal;\n    float2 _1952 = 0.0f.xx;\n    if (_196_fa_maps.z > 0.5f)\n    {\n        float2 _927 = ddx(i.uv);\n        float2 _931 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_196_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _196_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _927;\n            float2 param_26 = _931;\n            float param_27 = _196_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _927;\n            float2 param_32 = _931;\n            float4 param_33 = param_28;\n            float param_34 = _196_fa_vt[1].w;\n            float4 _970 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _927;\n            float2 param_36 = _931;\n            float4 param_37 = param_29;\n            float param_38 = _196_fa_vt[1].w;\n            float4 _981 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _970.xy, _970.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _981.xy, _981.zw), param_30.xxxx);\n            if (_196_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _196_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _196_fa_env_horizon.w);\n        }\n        float param_42 = _196_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _1040 = fa_tex_fix(param_44, param_45);\n        float3 m = (_1040 * 2.0f) - 1.0f.xxx;\n        bool _1047 = _196_fa_layers_f.w > 0.5f;\n        bool _1054;\n        if (_1047)\n        {\n            _1054 = _196_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _1054 = _1047;\n        }\n        if (_1054)\n        {\n            _1952 = m.xy;\n        }\n        else\n        {\n            float3 _1063 = m;\n            float2 _1065 = _1063.xy * _196_fa_maps.x;\n            float3 _2006 = _1063;\n            _2006.x = _1065.x;\n            _2006.y = _1065.y;\n            m = _2006;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _2006;\n            _1929 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1079 = ddx(i.uv);\n    float2 _1083 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_196_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _196_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1079;\n        float2 param_51 = _1083;\n        float param_52 = _196_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1079;\n        float2 param_57 = _1083;\n        float4 param_58 = param_53;\n        float param_59 = _196_fa_vt[2].w;\n        float4 _1122 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1079;\n        float2 param_61 = _1083;\n        float4 param_62 = param_54;\n        float param_63 = _196_fa_vt[2].w;\n        float4 _1133 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1122.xy, _1122.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1133.xy, _1133.zw), param_55.xxxx);\n        if (_196_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _196_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _196_fa_env_horizon.w);\n    }\n    float param_67 = _196_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1191 = fa_tex_fix(param_69, param_70);\n    float4 _2010 = mrt;\n    _2010.x = _1191.x;\n    _2010.y = _1191.y;\n    _2010.z = _1191.z;\n    mrt = _2010;\n    float2 _1217 = ddx(i.uv);\n    float2 _1221 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_196_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _196_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1217;\n        float2 param_74 = _1221;\n        float param_75 = _196_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1217;\n        float2 param_80 = _1221;\n        float4 param_81 = param_76;\n        float param_82 = _196_fa_vt[3].w;\n        float4 _1260 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1217;\n        float2 param_84 = _1221;\n        float4 param_85 = param_77;\n        float param_86 = _196_fa_vt[3].w;\n        float4 _1271 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1260.xy, _1260.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1271.xy, _1271.zw), param_78.xxxx);\n        if (_196_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _196_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _196_fa_env_horizon.w);\n    }\n    float param_90 = _196_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1331 = fa_tex_fix(param_92, param_93);\n    float2 _1343 = ddx(i.uv);\n    float2 _1347 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_196_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _196_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1343;\n        float2 param_97 = _1347;\n        float param_98 = _196_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1343;\n        float2 param_103 = _1347;\n        float4 param_104 = param_99;\n        float param_105 = _196_fa_vt[4].w;\n        float4 _1386 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1343;\n        float2 param_107 = _1347;\n        float4 param_108 = param_100;\n        float param_109 = _196_fa_vt[4].w;\n        float4 _1397 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1386.xy, _1386.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1397.xy, _1397.zw), param_101.xxxx);\n        if (_196_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _196_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _196_fa_env_horizon.w);\n    }\n    float param_113 = _196_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1461 = fa_tex_fix(param_115, param_116);\n    float _1934 = _196_fa_layers_a.x;\n    float _1935 = _196_fa_layers_a.y;\n    float _1938 = _196_fa_layers_a.z;\n    float _1937 = _196_fa_layers_b.w;\n    float _1940 = _196_fa_layers_c.x;\n    if (_196_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_196_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1934 *= _1331.y;\n            _1935 *= _1331.z;\n            _1937 *= occ_t.w;\n        }\n        if (_196_fa_layers_c.z > 1.5f)\n        {\n            _1938 *= mrt.x;\n            _1940 *= mrt.w;\n        }\n    }\n    Surface _1979 = { _905.xyz, _905.w, _1929, clamp(_196_fa_pbr.x * _1191.z, 0.0f, 1.0f), clamp(_196_fa_pbr.y * _1191.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_196_fa_maps.y * (_1331.x - 1.0f)), _196_fa_emissive.xyz + (_196_fa_model_emissive.xyz * _1461), _1934, _1935, _196_fa_layers_b.xyz, _1937, _1938, _196_fa_layers_a.w, _1940, _196_fa_layers_c.y, _196_fa_layers_d.xyz, _196_fa_tr_a.x, _196_fa_tr_a.y, _196_fa_tr_b.xyz, _196_fa_tr_a.z, _196_fa_layers_e.x, _196_fa_layers_e.y, _196_fa_layers_e.z, _196_fa_layers_f.xyz, _196_fa_layers_e.w, _1952 };\n    return _1979;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _676_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _202;\n    if (gl_FragCoord.x >= _196_fa_stereo_px.x)\n    {\n        _202 = _196_fa_stereo_px.x;\n    }\n    else\n    {\n        _202 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_202, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_196_fa_gi.w != 0.0f)\n    {\n        float _230 = fa_dither_noise();\n        bool _233;\n        if (_196_fa_gi.w > 0.0f)\n        {\n            _233 = _230 >= _196_fa_gi.w;\n        }\n        else\n        {\n            _233 = _230 < (-_196_fa_gi.w);\n        }\n        if (_233)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1800 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1800 = -_1800;\n    }\n    float2 param = fa_uv;\n    float2 _1629 = fa_retro_uv(param);\n    bool _1636 = _196_fa_stereo_px.x > 0.0f;\n    bool _1644;\n    if (_1636)\n    {\n        _1644 = gl_FragCoord.x >= _196_fa_stereo_px.x;\n    }\n    else\n    {\n        _1644 = _1636;\n    }\n    float4 _1645;\n    if (_1644)\n    {\n        _1645 = _196_fa_camera_pos_r;\n    }\n    else\n    {\n        _1645 = _196_fa_camera_pos;\n    }\n    float3 _1658 = normalize(_1645.xyz - fa_world_pos);\n    SurfaceInput _1813 = { fa_world_pos, _1800, fa_world_tangent, _1629, fa_vertex_color, _1658, gl_FrontFacing };\n    SurfaceInput param_1 = _1813;\n    Surface _1663 = fa_standard_surface(param_1);\n    float3 _1824 = _1663.normal;\n    SurfaceInput _1821 = { fa_world_pos, _1800, fa_world_tangent, _1629, fa_vertex_color, _1658, gl_FrontFacing };\n    SurfaceInput param_2 = _1821;\n    Surface param_3 = _1663;\n    surface(param_2, param_3);\n    _1824 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _1673 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _1679 = normalize(_1824);\n    float3 _1694 = normalize(float3(dot(fa_pre_r0, _1679), dot(fa_pre_r1, _1679), dot(fa_pre_r2, _1679)));\n    float _1706 = _1694.z;\n    float2 e = _1694.xy / ((abs(_1694.x) + abs(_1694.y)) + abs(_1706)).xx;\n    if (_1706 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1749 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1756;\n    if (_1749)\n    {\n        _1756 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1756 = _1749;\n    }\n    if (_1756)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_196",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_676",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1111 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1111;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1118 = _843.world_pos;\n    float4 _853 = float4(_1118, 1.0f);\n    fa_world_pos = _1118;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1118 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_676",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n    float4 _108_fa_wind_a : packoffset(c14);\n    float4 _108_fa_wind_b : packoffset(c15);\n    row_major float4x4 _108_fa_view_proj_r : packoffset(c16);\n    float4 _108_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _403_fa_skin_info : packoffset(c0);\n    float4 _403_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _883_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _883_fa_vel_prev_vp : packoffset(c4);\n    float4 _883_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _415 = int(_403_fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = asfloat(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0f) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0f)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0f))\n        {\n            float4 _548 = total.xxxx;\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _108_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1174 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1174;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _115 = _108_fa_stereo.x > 0.5f;\n    bool _125;\n    if (_115)\n    {\n        _125 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108_fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108_fa_view_proj;\n    }\n    return _127;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _143 = _108_fa_retro.x > 0.0f;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0f;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108_fa_retro.x * _108_fa_retro.y, _108_fa_retro.x) * 0.5f;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / _167.xx) * _163) + 0.5f.xx) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _191;\n    if (_108_fa_retro.z > 0.5f)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _633 = int(_403_fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = asfloat(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0f) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0f)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0f))\n        {\n            float4 _765 = total.xxxx;\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1071, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1181 = _902.world_pos;\n    float4 _912 = float4(_1181, 1.0f);\n    fa_world_pos = _1181;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = mul(_912, fa_view_proj_eye());\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_912, _108_fa_light_vp).z;\n    fa_pre_r0 = float3(_108_fa_light_vp[0].x, _108_fa_light_vp[1].x, _108_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108_fa_light_vp[0].y, _108_fa_light_vp[1].y, _108_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108_fa_light_vp[0].z, _108_fa_light_vp[1].z, _108_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_912, _883_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1181 + mul(_1000, fa_prev_model()).xyz) - mul(_1000, model).xyz, 1.0f), _883_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1131, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_196",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_676",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1610 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1610;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1617 = _1321.world_pos;\n    float4 _1331 = float4(_1617, 1.0f);\n    fa_world_pos = _1617;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1617 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_676",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n    float4 _162_fa_wind_a : packoffset(c14);\n    float4 _162_fa_wind_b : packoffset(c15);\n    row_major float4x4 _162_fa_view_proj_r : packoffset(c16);\n    float4 _162_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _332 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _332;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _315 = _264.world_pos;\n    fa_world_pos = _315;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_315, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _681_fa_camera_pos : packoffset(c0);\n    float4 _681_fa_ambient : packoffset(c1);\n    float4 _681_fa_base_color : packoffset(c2);\n    float4 _681_fa_emissive : packoffset(c3);\n    float4 _681_fa_model_emissive : packoffset(c4);\n    float4 _681_fa_pbr : packoffset(c5);\n    float4 _681_fa_maps : packoffset(c6);\n    float4 _681_fa_fog : packoffset(c7);\n    float4 _681_fa_fog_b : packoffset(c8);\n    float4 _681_fa_fog_c : packoffset(c9);\n    float4 _681_fa_counts : packoffset(c10);\n    float4 _681_fa_env_sky : packoffset(c11);\n    float4 _681_fa_env_horizon : packoffset(c12);\n    float4 _681_fa_time : packoffset(c13);\n    float4 _681_fa_cl_vpx : packoffset(c14);\n    float4 _681_fa_cl_vpy : packoffset(c15);\n    float4 _681_fa_cl_vpw : packoffset(c16);\n    float4 _681_fa_cl_fwd : packoffset(c17);\n    float4 _681_fa_cl_grid : packoffset(c18);\n    float4 _681_fa_cl_info : packoffset(c19);\n    float4 _681_fa_layers_a : packoffset(c20);\n    float4 _681_fa_layers_b : packoffset(c21);\n    float4 _681_fa_layers_c : packoffset(c22);\n    float4 _681_fa_layers_d : packoffset(c23);\n    float4 _681_fa_ct_a : packoffset(c24);\n    float4 _681_fa_ct_b : packoffset(c25);\n    float4 _681_fa_ct_vpx : packoffset(c26);\n    float4 _681_fa_ct_vpy : packoffset(c27);\n    float4 _681_fa_ct_vpw : packoffset(c28);\n    float4 _681_fa_ct_fwd : packoffset(c29);\n    float4 _681_fa_tr_a : packoffset(c30);\n    float4 _681_fa_tr_b : packoffset(c31);\n    float4 _681_fa_probe_sh[9] : packoffset(c32);\n    float4 _681_fa_atlas : packoffset(c41);\n    float4 _681_fa_rpa_tile : packoffset(c42);\n    float4 _681_fa_rpa_pos : packoffset(c43);\n    float4 _681_fa_rpa_bx : packoffset(c44);\n    float4 _681_fa_rpa_by : packoffset(c45);\n    float4 _681_fa_rpa_bz : packoffset(c46);\n    float4 _681_fa_rpb_tile : packoffset(c47);\n    float4 _681_fa_rpb_pos : packoffset(c48);\n    float4 _681_fa_rpb_bx : packoffset(c49);\n    float4 _681_fa_rpb_by : packoffset(c50);\n    float4 _681_fa_rpb_bz : packoffset(c51);\n    float4 _681_fa_gi : packoffset(c52);\n    float4 _681_fa_gi_px : packoffset(c53);\n    float4 _681_fa_pv : packoffset(c54);\n    float4 _681_fa_retro : packoffset(c55);\n    float4 _681_fa_retro_b : packoffset(c56);\n    float4 _681_fa_layers_e : packoffset(c57);\n    float4 _681_fa_layers_f : packoffset(c58);\n    float4 _681_fa_leaf_a : packoffset(c59);\n    float4 _681_fa_leaf_b : packoffset(c60);\n    float4 _681_fa_weather : packoffset(c61);\n    float4 _681_fa_weather2 : packoffset(c62);\n    float4 _681_fa_vt[5] : packoffset(c63);\n    float4 _681_fa_weather3 : packoffset(c68);\n    float4 _681_fa_weather4 : packoffset(c69);\n    float4 _681_fa_camera_pos_r : packoffset(c70);\n    float4 _681_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _1687_alphaCutoff : packoffset(c0);\n    float _1687_fa_pad0 : packoffset(c0.y);\n    float _1687_fa_pad1 : packoffset(c0.z);\n    float _1687_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_light_tex : register(t6);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_hash_pos;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _213;\n    if (info.x < 0.0f)\n    {\n        _213 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _213 = info.x;\n    }\n    int _225 = int(_213);\n    int param = _225 + (level >> 1);\n    float4 _232 = fa_vt_texel(param);\n    float2 _237;\n    if ((level & 1) == 0)\n    {\n        _237 = _232.xy;\n    }\n    else\n    {\n        _237 = _232.zw;\n    }\n    float2 _256 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _259 = frac(uv);\n    float2 _274 = min(floor((_259 * _256) * 0.0078125f.xx), ceil(_256 * 0.0078125f.xx) - 1.0f.xx);\n    int _290 = (int(_237.x) + (int(_274.y) * int(_237.y))) + int(_274.x);\n    int param_1 = (_225 + 8) + (_290 >> 2);\n    float4 _299 = fa_vt_texel(param_1);\n    int _302 = _290 & 3;\n    float _306;\n    if (_302 == 0)\n    {\n        _306 = _299.x;\n    }\n    else\n    {\n        float _314;\n        if (_302 == 1)\n        {\n            _314 = _299.y;\n        }\n        else\n        {\n            float _322;\n            if (_302 == 2)\n            {\n                _322 = _299.z;\n            }\n            else\n            {\n                _322 = _299.w;\n            }\n            _314 = _322;\n        }\n        _306 = _314;\n    }\n    float _336 = max(_306 - 1.0f, 0.0f);\n    float _341 = floor(_336 * 0.000244140625f);\n    float _346 = _336 - (_341 * 4096.0f);\n    float _351 = floor(_346 * 0.015625f);\n    float2 _367 = max(floor(info.yz * exp2(-_341)), 1.0f.xx);\n    return float4((((float2(_346 - (_351 * 64.0f), _351) * 136.0f) + 4.0f.xx) + clamp((_259 * _367) - (min(floor(_274 * exp2(float(level) - _341)), ceil(_367 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _367 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _424 = dx * info.yz;\n    float2 _429 = dy * info.yz;\n    float _433 = dot(_424, _424);\n    float _437 = dot(_429, _429);\n    float _459 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _470 = clamp((0.5f * log2(max(max(min(_433, _437), max(_433, _437) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _459);\n    float _473 = floor(_470);\n    weight = _470 - _473;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_473);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_473 + 1.0f, _459));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _500 = dx * tap.zw;\n    float2 _505 = dy * tap.zw;\n    float _513 = max(length(_500), length(_505)) * side;\n    float _517;\n    if (_513 > 4.0f)\n    {\n        _517 = 4.0f / _513;\n    }\n    else\n    {\n        _517 = 1.0f;\n    }\n    return float4(_500 * _517, _505 * _517);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _559 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _565 = min(_559, 128.0f.xx - _559);\n    float3 _580 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _589 = (min(_565.x, _565.y) < 2.0f).xxx;\n    return float4(float3(_589.x ? 0.0f.xxx.x : _580.x, _589.y ? 0.0f.xxx.y : _580.y, _589.z ? 0.0f.xxx.z : _580.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _646 = fa_linear_to_srgb(param);\n        c = _646;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _654 = fa_srgb_to_linear(param_1);\n            c = _654;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    float3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    float3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    float3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _670 = ddx(i.uv);\n    float2 _674 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_681_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _681_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _670;\n        float2 param_3 = _674;\n        float param_4 = _681_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _670;\n        float2 param_9 = _674;\n        float4 param_10 = param_5;\n        float param_11 = _681_fa_vt[0].w;\n        float4 _724 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _670;\n        float2 param_13 = _674;\n        float4 param_14 = param_6;\n        float param_15 = _681_fa_vt[0].w;\n        float4 _735 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _724.xy, _724.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _735.xy, _735.zw), param_7.xxxx);\n        if (_681_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _681_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _681_fa_env_horizon.w);\n    }\n    float param_19 = _681_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _794 = fa_tex_fix(param_21, param_22);\n    float4 _1923 = base_t;\n    _1923.x = _794.x;\n    _1923.y = _794.y;\n    _1923.z = _794.z;\n    base_t = _1923;\n    float4 _809 = (_1923 * _681_fa_base_color) * i.vertex_color;\n    float3 _1861 = i.world_normal;\n    float2 _1884 = 0.0f.xx;\n    if (_681_fa_maps.z > 0.5f)\n    {\n        float2 _831 = ddx(i.uv);\n        float2 _835 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_681_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _681_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _831;\n            float2 param_26 = _835;\n            float param_27 = _681_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _831;\n            float2 param_32 = _835;\n            float4 param_33 = param_28;\n            float param_34 = _681_fa_vt[1].w;\n            float4 _874 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _831;\n            float2 param_36 = _835;\n            float4 param_37 = param_29;\n            float param_38 = _681_fa_vt[1].w;\n            float4 _885 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _874.xy, _874.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _885.xy, _885.zw), param_30.xxxx);\n            if (_681_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _681_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _681_fa_env_horizon.w);\n        }\n        float param_42 = _681_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _944 = fa_tex_fix(param_44, param_45);\n        float3 m = (_944 * 2.0f) - 1.0f.xxx;\n        bool _951 = _681_fa_layers_f.w > 0.5f;\n        bool _958;\n        if (_951)\n        {\n            _958 = _681_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _958 = _951;\n        }\n        if (_958)\n        {\n            _1884 = m.xy;\n        }\n        else\n        {\n            float3 _967 = m;\n            float2 _969 = _967.xy * _681_fa_maps.x;\n            float3 _1932 = _967;\n            _1932.x = _969.x;\n            _1932.y = _969.y;\n            m = _1932;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1932;\n            _1861 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _983 = ddx(i.uv);\n    float2 _987 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_681_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _681_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _983;\n        float2 param_51 = _987;\n        float param_52 = _681_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _983;\n        float2 param_57 = _987;\n        float4 param_58 = param_53;\n        float param_59 = _681_fa_vt[2].w;\n        float4 _1026 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _983;\n        float2 param_61 = _987;\n        float4 param_62 = param_54;\n        float param_63 = _681_fa_vt[2].w;\n        float4 _1037 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1026.xy, _1026.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1037.xy, _1037.zw), param_55.xxxx);\n        if (_681_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _681_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _681_fa_env_horizon.w);\n    }\n    float param_67 = _681_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1095 = fa_tex_fix(param_69, param_70);\n    float4 _1936 = mrt;\n    _1936.x = _1095.x;\n    _1936.y = _1095.y;\n    _1936.z = _1095.z;\n    mrt = _1936;\n    float2 _1121 = ddx(i.uv);\n    float2 _1125 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_681_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _681_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1121;\n        float2 param_74 = _1125;\n        float param_75 = _681_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1121;\n        float2 param_80 = _1125;\n        float4 param_81 = param_76;\n        float param_82 = _681_fa_vt[3].w;\n        float4 _1164 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1121;\n        float2 param_84 = _1125;\n        float4 param_85 = param_77;\n        float param_86 = _681_fa_vt[3].w;\n        float4 _1175 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1164.xy, _1164.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1175.xy, _1175.zw), param_78.xxxx);\n        if (_681_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _681_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _681_fa_env_horizon.w);\n    }\n    float param_90 = _681_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1235 = fa_tex_fix(param_92, param_93);\n    float2 _1247 = ddx(i.uv);\n    float2 _1251 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_681_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _681_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1247;\n        float2 param_97 = _1251;\n        float param_98 = _681_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1247;\n        float2 param_103 = _1251;\n        float4 param_104 = param_99;\n        float param_105 = _681_fa_vt[4].w;\n        float4 _1290 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1247;\n        float2 param_107 = _1251;\n        float4 param_108 = param_100;\n        float param_109 = _681_fa_vt[4].w;\n        float4 _1301 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1290.xy, _1290.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1301.xy, _1301.zw), param_101.xxxx);\n        if (_681_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _681_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _681_fa_env_horizon.w);\n    }\n    float param_113 = _681_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1365 = fa_tex_fix(param_115, param_116);\n    float _1866 = _681_fa_layers_a.x;\n    float _1867 = _681_fa_layers_a.y;\n    float _1870 = _681_fa_layers_a.z;\n    float _1869 = _681_fa_layers_b.w;\n    float _1872 = _681_fa_layers_c.x;\n    if (_681_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_681_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1866 *= _1235.y;\n            _1867 *= _1235.z;\n            _1869 *= occ_t.w;\n        }\n        if (_681_fa_layers_c.z > 1.5f)\n        {\n            _1870 *= mrt.x;\n            _1872 *= mrt.w;\n        }\n    }\n    Surface _1911 = { _809.xyz, _809.w, _1861, clamp(_681_fa_pbr.x * _1095.z, 0.0f, 1.0f), clamp(_681_fa_pbr.y * _1095.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_681_fa_maps.y * (_1235.x - 1.0f)), _681_fa_emissive.xyz + (_681_fa_model_emissive.xyz * _1365), _1866, _1867, _681_fa_layers_b.xyz, _1869, _1870, _681_fa_layers_a.w, _1872, _681_fa_layers_c.y, _681_fa_layers_d.xyz, _681_fa_tr_a.x, _681_fa_tr_a.y, _681_fa_tr_b.xyz, _681_fa_tr_a.z, _681_fa_layers_e.x, _681_fa_layers_e.y, _681_fa_layers_e.z, _681_fa_layers_f.xyz, _681_fa_layers_e.w, _1884 };\n    return _1911;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_shadow_hash3(inout float3 p)\n{\n    p = frac(p * 0.103100001811981201171875f);\n    p += dot(p, p.zyx + 31.31999969482421875f.xxx).xxx;\n    return frac((p.x + p.y) * p.z);\n}\n\nfloat fa_shadow_threshold()\n{\n    float3 _1524 = ddx(fa_hash_pos);\n    float3 _1527 = ddy(fa_hash_pos);\n    float _1532 = log2(max(max(length(_1524), length(_1527)), 9.9999999747524270787835121154785e-07f));\n    float _1535 = frac(_1532);\n    float3 _1544 = fa_hash_pos * exp2(-floor(_1532));\n    float3 param = floor(_1544 + 0.37000000476837158203125f.xxx);\n    float _1550 = fa_shadow_hash3(param);\n    float3 param_1 = floor((_1544 * 0.5f) + 0.37000000476837158203125f.xxx);\n    float _1559 = fa_shadow_hash3(param_1);\n    float _1561 = lerp(_1550, _1559, _1535);\n    float _1568 = clamp(min(_1535, 1.0f - _1535), 9.9999997473787516355514526367188e-05f, 0.5f);\n    if (_1561 < _1568)\n    {\n        return (_1561 * _1561) / ((2.0f * _1568) * (1.0f - _1568));\n    }\n    float _1586 = 1.0f - _1568;\n    if (_1561 < _1586)\n    {\n        return (_1561 - (0.5f * _1568)) / _1586;\n    }\n    float _1599 = 1.0f - _1561;\n    return 1.0f - ((_1599 * _1599) / ((2.0f * _1568) * _1586));\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _1732 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1732 = -_1732;\n    }\n    bool _1648 = _681_fa_stereo_px.x > 0.0f;\n    bool _1658;\n    if (_1648)\n    {\n        _1658 = gl_FragCoord.x >= _681_fa_stereo_px.x;\n    }\n    else\n    {\n        _1658 = _1648;\n    }\n    float4 _1659;\n    if (_1658)\n    {\n        _1659 = _681_fa_camera_pos_r;\n    }\n    else\n    {\n        _1659 = _681_fa_camera_pos;\n    }\n    float3 _1672 = normalize(_1659.xyz - fa_world_pos);\n    SurfaceInput _1745 = { fa_world_pos, _1732, fa_world_tangent, fa_uv, fa_vertex_color, _1672, gl_FrontFacing };\n    SurfaceInput param = _1745;\n    Surface _1677 = fa_standard_surface(param);\n    float _1755 = _1677.alpha;\n    SurfaceInput _1753 = { fa_world_pos, _1732, fa_world_tangent, fa_uv, fa_vertex_color, _1672, gl_FrontFacing };\n    SurfaceInput param_1 = _1753;\n    Surface param_2 = _1677;\n    surface(param_1, param_2);\n    _1755 = param_2.alpha;\n    float threshold = _1687_alphaCutoff;\n    float _1691 = fa_shadow_threshold();\n    if (_681_fa_layers_c.w > 1.5f)\n    {\n        threshold += ((((_1691 * 0.99800002574920654296875f) + (-0.499000012874603271484375f)) * 2.0f) * min(_1687_alphaCutoff, 1.0f - _1687_alphaCutoff));\n    }\n    if (_1755 < threshold)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_hash_pos = stage_input.fa_hash_pos;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1687",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _192_fa_view_proj : packoffset(c0);\n    row_major float4x4 _192_fa_light_vp : packoffset(c4);\n    float4 _192_fa_uv_scale : packoffset(c8);\n    float4 _192_fa_time : packoffset(c9);\n    float4 _192_fa_lm_so : packoffset(c10);\n    float4 _192_fa_retro : packoffset(c11);\n    float4 _192_fa_weather : packoffset(c12);\n    float4 _192_fa_weather2 : packoffset(c13);\n    float4 _192_fa_wind_a : packoffset(c14);\n    float4 _192_fa_wind_b : packoffset(c15);\n    row_major float4x4 _192_fa_view_proj_r : packoffset(c16);\n    float4 _192_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _257_fa_skin_info : packoffset(c0);\n    float4 _257_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(_257_fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexIndex >= _290)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexIndex) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _644 = { mul(float4(position, 1.0f), model).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _644;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _627 = _580.world_pos;\n    fa_world_pos = _627;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_627, 1.0f), _192_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1687",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _181_fa_view_proj : packoffset(c0);\n    row_major float4x4 _181_fa_light_vp : packoffset(c4);\n    float4 _181_fa_uv_scale : packoffset(c8);\n    float4 _181_fa_time : packoffset(c9);\n    float4 _181_fa_lm_so : packoffset(c10);\n    float4 _181_fa_retro : packoffset(c11);\n    float4 _181_fa_weather : packoffset(c12);\n    float4 _181_fa_weather2 : packoffset(c13);\n    float4 _181_fa_wind_a : packoffset(c14);\n    float4 _181_fa_wind_b : packoffset(c15);\n    row_major float4x4 _181_fa_view_proj_r : packoffset(c16);\n    float4 _181_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _268_fa_skin_info : packoffset(c0);\n    float4 _268_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_268_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _282 = int(_268_fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = asfloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0f) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0f)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0f))\n        {\n            float4 _415 = total.xxxx;\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _630 = { mul(float4(position, 1.0f), model).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _630;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_543, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _613 = _566.world_pos;\n    fa_world_pos = _613;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_613, 1.0f), _181_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1687",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _207_fa_view_proj : packoffset(c0);\n    row_major float4x4 _207_fa_light_vp : packoffset(c4);\n    float4 _207_fa_uv_scale : packoffset(c8);\n    float4 _207_fa_time : packoffset(c9);\n    float4 _207_fa_lm_so : packoffset(c10);\n    float4 _207_fa_retro : packoffset(c11);\n    float4 _207_fa_weather : packoffset(c12);\n    float4 _207_fa_weather2 : packoffset(c13);\n    float4 _207_fa_wind_a : packoffset(c14);\n    float4 _207_fa_wind_b : packoffset(c15);\n    row_major float4x4 _207_fa_view_proj_r : packoffset(c16);\n    float4 _207_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _294_fa_skin_info : packoffset(c0);\n    float4 _294_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_hash_pos;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_hash_pos : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_294_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _308 = int(_294_fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = asfloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0f) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0f)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0f))\n        {\n            float4 _441 = total.xxxx;\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(_294_fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexIndex >= _549)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexIndex) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _913 = { mul(float4(position, 1.0f), model).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _913;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_810, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _896 = _849.world_pos;\n    fa_world_pos = _896;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mul(float4(_896, 1.0f), _207_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_hash_pos = fa_hash_pos;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1687",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
