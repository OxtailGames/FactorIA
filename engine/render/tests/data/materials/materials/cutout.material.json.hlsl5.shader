{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6617[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _776_fa_camera_pos : packoffset(c0);\n    float4 _776_fa_ambient : packoffset(c1);\n    float4 _776_fa_base_color : packoffset(c2);\n    float4 _776_fa_emissive : packoffset(c3);\n    float4 _776_fa_model_emissive : packoffset(c4);\n    float4 _776_fa_pbr : packoffset(c5);\n    float4 _776_fa_maps : packoffset(c6);\n    float4 _776_fa_fog : packoffset(c7);\n    float4 _776_fa_fog_b : packoffset(c8);\n    float4 _776_fa_fog_c : packoffset(c9);\n    float4 _776_fa_counts : packoffset(c10);\n    float4 _776_fa_env_sky : packoffset(c11);\n    float4 _776_fa_env_horizon : packoffset(c12);\n    float4 _776_fa_time : packoffset(c13);\n    float4 _776_fa_cl_vpx : packoffset(c14);\n    float4 _776_fa_cl_vpy : packoffset(c15);\n    float4 _776_fa_cl_vpw : packoffset(c16);\n    float4 _776_fa_cl_fwd : packoffset(c17);\n    float4 _776_fa_cl_grid : packoffset(c18);\n    float4 _776_fa_cl_info : packoffset(c19);\n    float4 _776_fa_layers_a : packoffset(c20);\n    float4 _776_fa_layers_b : packoffset(c21);\n    float4 _776_fa_layers_c : packoffset(c22);\n    float4 _776_fa_layers_d : packoffset(c23);\n    float4 _776_fa_ct_a : packoffset(c24);\n    float4 _776_fa_ct_b : packoffset(c25);\n    float4 _776_fa_ct_vpx : packoffset(c26);\n    float4 _776_fa_ct_vpy : packoffset(c27);\n    float4 _776_fa_ct_vpw : packoffset(c28);\n    float4 _776_fa_ct_fwd : packoffset(c29);\n    float4 _776_fa_tr_a : packoffset(c30);\n    float4 _776_fa_tr_b : packoffset(c31);\n    float4 _776_fa_probe_sh[9] : packoffset(c32);\n    float4 _776_fa_atlas : packoffset(c41);\n    float4 _776_fa_rpa_tile : packoffset(c42);\n    float4 _776_fa_rpa_pos : packoffset(c43);\n    float4 _776_fa_rpa_bx : packoffset(c44);\n    float4 _776_fa_rpa_by : packoffset(c45);\n    float4 _776_fa_rpa_bz : packoffset(c46);\n    float4 _776_fa_rpb_tile : packoffset(c47);\n    float4 _776_fa_rpb_pos : packoffset(c48);\n    float4 _776_fa_rpb_bx : packoffset(c49);\n    float4 _776_fa_rpb_by : packoffset(c50);\n    float4 _776_fa_rpb_bz : packoffset(c51);\n    float4 _776_fa_gi : packoffset(c52);\n    float4 _776_fa_gi_px : packoffset(c53);\n    float4 _776_fa_retro : packoffset(c54);\n    float4 _776_fa_retro_b : packoffset(c55);\n    float4 _776_fa_layers_e : packoffset(c56);\n    float4 _776_fa_layers_f : packoffset(c57);\n    float4 _776_fa_leaf_a : packoffset(c58);\n    float4 _776_fa_leaf_b : packoffset(c59);\n    float4 _776_fa_weather : packoffset(c60);\n    float4 _776_fa_weather2 : packoffset(c61);\n    float4 _776_fa_weather3 : packoffset(c62);\n    float4 _776_fa_weather4 : packoffset(c63);\n    float4 _776_fa_camera_pos_r : packoffset(c64);\n    float4 _776_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2640_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2640_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2640_fa_shadow_info[4] : packoffset(c20);\n    float4 _2640_fa_shadow_split : packoffset(c24);\n    float4 _2640_fa_shadow_cfg : packoffset(c25);\n    float4 _2640_fa_shadow_bias : packoffset(c26);\n    float4 _2640_fa_shadow_eye : packoffset(c27);\n    float4 _2640_fa_shadow_fwd : packoffset(c28);\n    float4 _2640_fa_shadow_lcfg : packoffset(c29);\n    float4 _2640_fa_vsm_win[12] : packoffset(c30);\n    float4 _2640_fa_vsm_ax : packoffset(c42);\n    float4 _2640_fa_vsm_ay : packoffset(c43);\n    float4 _2640_fa_vsm_az : packoffset(c44);\n    float4 _2640_fa_vsm_sel : packoffset(c45);\n    float4 _2640_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _9805_alphaCutoff : packoffset(c0);\n    float _9805_fa_pad0 : packoffset(c0.y);\n    float _9805_fa_pad1 : packoffset(c0.z);\n    float _9805_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> mask : register(t6);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9867;\n    if (_776_fa_retro_b.z > 0.5f)\n    {\n        _9867 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9867 = uv;\n    }\n    return _9867;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1906 = _776_fa_cl_info.x < 0.0f;\n    bool _1913;\n    if (!_1906)\n    {\n        _1913 = _776_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1913 = _1906;\n    }\n    bool _1921;\n    if (!_1913)\n    {\n        _1921 = _776_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1921 = _1913;\n    }\n    bool _1928;\n    if (!_1921)\n    {\n        _1928 = _776_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1928 = _1921;\n    }\n    bool _1935;\n    if (!_1928)\n    {\n        _1935 = _776_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1935 = _1928;\n    }\n    if (_1935)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1945 = float4(world_pos, 1.0f);\n    float _1951 = dot(_776_fa_cl_vpw, _1945);\n    if (!(_1951 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1973 = float2(dot(_776_fa_cl_vpx, _1945), dot(_776_fa_cl_vpy, _1945)) / _1951.xx;\n    int _1977 = int(_776_fa_cl_grid.x);\n    int _1981 = int(_776_fa_cl_grid.y);\n    int param = (int(_776_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_776_fa_cl_fwd.xyz, world_pos) + _776_fa_cl_fwd.w, _776_fa_cl_grid.w) / _776_fa_cl_grid.w) * _776_fa_cl_grid.z)), 0, int(_776_fa_cl_info.y) - 1) * _1981) + clamp(int(floor(((_1973.y * 0.5f) + 0.5f) * _776_fa_cl_grid.y)), 0, _1981 - 1)) * _1977)) + clamp(int(floor(((_1973.x * 0.5f) + 0.5f) * _776_fa_cl_grid.x)), 0, _1977 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2057 = fa_cluster_texel(param);\n    return int2(int(_2057.x), int(_2057.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8562 = dot(_776_fa_ct_fwd.xyz, world_pos) + _776_fa_ct_fwd.w;\n    float _8565 = fwidth(_8562);\n    bool _8568 = _776_fa_ct_b.y > 0.5f;\n    bool _8575;\n    if (!_8568)\n    {\n        _8575 = _776_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8575 = _8568;\n    }\n    if (_8575)\n    {\n        fa_rt_slope = min(1.5f * _8565, 0.100000001490116119384765625f * _8562);\n    }\n    fa_cl_ndir = int(_776_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8590 = fa_cluster_lookup(param);\n    fa_cl_slot = _8590.x;\n    fa_cl_local = _8590.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9851 = fa_linear_to_srgb(param);\n        c = _9851;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9859 = fa_srgb_to_linear(param_1);\n            c = _9859;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _700;\n    if (i.front_facing)\n    {\n        _700 = i.world_normal;\n    }\n    else\n    {\n        _700 = -i.world_normal;\n    }\n    float3 _724 = normalize(i.world_tangent.xyz - (_700 * dot(_700, i.world_tangent.xyz)));\n    float3 _751 = normalize(((_724 * m.x) + ((cross(_700, _724) * i.world_tangent.w) * m.y)) + (_700 * m.z));\n    float3 _754;\n    if (i.front_facing)\n    {\n        _754 = _751;\n    }\n    else\n    {\n        _754 = -_751;\n    }\n    return _754;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _776_fa_env_horizon.w);\n    float param = _776_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10013 = fa_tex_fix(param_2, param_3);\n    float4 _14614 = base_t;\n    _14614.x = _10013.x;\n    _14614.y = _10013.y;\n    _14614.z = _10013.z;\n    base_t = _14614;\n    float4 _10027 = (_14614 * _776_fa_base_color) * i.vertex_color;\n    float3 _14287 = i.world_normal;\n    float2 _14310 = 0.0f.xx;\n    if (_776_fa_maps.z > 0.5f)\n    {\n        float param_4 = _776_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _776_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10062 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10062 * 2.0f) - 1.0f.xxx;\n        bool _10069 = _776_fa_layers_f.w > 0.5f;\n        bool _10076;\n        if (_10069)\n        {\n            _10076 = _776_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10076 = _10069;\n        }\n        if (_10076)\n        {\n            _14310 = m.xy;\n        }\n        else\n        {\n            float3 _10085 = m;\n            float2 _10087 = _10085.xy * _776_fa_maps.x;\n            float3 _14622 = _10085;\n            _14622.x = _10087.x;\n            _14622.y = _10087.y;\n            m = _14622;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14622;\n            _14287 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _776_fa_env_horizon.w);\n    float param_10 = _776_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10117 = fa_tex_fix(param_12, param_13);\n    float4 _14625 = mrt;\n    _14625.x = _10117.x;\n    _14625.y = _10117.y;\n    _14625.z = _10117.z;\n    mrt = _14625;\n    float4 _10147 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _776_fa_env_horizon.w);\n    float param_14 = _776_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10147.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10158 = fa_tex_fix(param_16, param_17);\n    float param_18 = _776_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _776_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10190 = fa_tex_fix(param_20, param_21);\n    float _14292 = _776_fa_layers_a.x;\n    float _14293 = _776_fa_layers_a.y;\n    float _14296 = _776_fa_layers_a.z;\n    float _14295 = _776_fa_layers_b.w;\n    float _14298 = _776_fa_layers_c.x;\n    if (_776_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_776_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14292 *= _10158.y;\n            _14293 *= _10158.z;\n            _14295 *= _10147.w;\n        }\n        if (_776_fa_layers_c.z > 1.5f)\n        {\n            _14296 *= mrt.x;\n            _14298 *= mrt.w;\n        }\n    }\n    Surface _14337 = { _10027.xyz, _10027.w, _14287, clamp(_776_fa_pbr.x * _10117.z, 0.0f, 1.0f), clamp(_776_fa_pbr.y * _10117.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_776_fa_maps.y * (_10158.x - 1.0f)), _776_fa_emissive.xyz + (_776_fa_model_emissive.xyz * _10190), _14292, _14293, _776_fa_layers_b.xyz, _14295, _14296, _776_fa_layers_a.w, _14298, _776_fa_layers_c.y, _776_fa_layers_d.xyz, _776_fa_tr_a.x, _776_fa_tr_a.y, _776_fa_tr_b.xyz, _776_fa_tr_a.z, _776_fa_layers_e.x, _776_fa_layers_e.y, _776_fa_layers_e.z, _776_fa_layers_f.xyz, _776_fa_layers_e.w, _14310 };\n    return _14337;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2137 = rect.zw - rect.xy;\n    float2 _2141 = _2137 * atlas;\n    float2 _2145 = ddx * _2141;\n    float2 _2149 = ddy * _2141;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2137), clamp(0.5f * log2(max(max(dot(_2145, _2145), dot(_2149, _2149)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2182 = _776_fa_counts.y < 0.5f;\n    bool _2189;\n    if (!_2182)\n    {\n        _2189 = _776_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2189 = _2182;\n    }\n    if (_2189)\n    {\n        return;\n    }\n    float3 _2195 = ddx(world_pos);\n    float3 _2198 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2202 = fa_cluster_texel(param);\n    int _2206 = int(_2202.w);\n    if (_2206 < 1)\n    {\n        return;\n    }\n    int _2216 = int(_776_fa_counts.y + 0.5f);\n    int param_1 = _2216;\n    float4 _2220 = fa_light_texel(param_1);\n    float2 _2223 = _2220.yz;\n    int _2227 = int(_2220.w);\n    int param_2 = _2216 + 1;\n    float4 _2232 = fa_light_texel(param_2);\n    float _2233 = _2232.x;\n    int _2239 = int(_776_fa_counts.w + 0.5f) - 1;\n    int _2243 = int(_2202.z);\n    float3 _2508;\n    for (int k = 0; k < _2206; k++)\n    {\n        int _2256 = _2243 + k;\n        int param_3 = _2227 + (_2256 >> 2);\n        int _2273 = (_2216 + 2) + (int(fa_light_texel(param_3)[_2256 & 3]) * 7);\n        int param_4 = _2273 + 6;\n        float4 _2278 = fa_light_texel(param_4);\n        if (((int(_2278.w + 0.5f) >> _2239) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2273;\n        float4 _2293 = fa_light_texel(param_5);\n        int param_6 = _2273 + 1;\n        float4 _2298 = fa_light_texel(param_6);\n        int param_7 = _2273 + 2;\n        float4 _2303 = fa_light_texel(param_7);\n        float3 _2306 = _2293.xyz;\n        float _2311 = dot(_2306, world_pos) + _2293.w;\n        float3 _2313 = _2298.xyz;\n        float _2318 = dot(_2313, world_pos) + _2298.w;\n        float3 _2320 = _2303.xyz;\n        float _2325 = dot(_2320, world_pos) + _2303.w;\n        bool _2330 = abs(_2311) > 0.5f;\n        bool _2338;\n        if (!_2330)\n        {\n            _2338 = abs(_2318) > 0.5f;\n        }\n        else\n        {\n            _2338 = _2330;\n        }\n        bool _2346;\n        if (!_2338)\n        {\n            _2346 = abs(_2325) > 0.5f;\n        }\n        else\n        {\n            _2346 = _2338;\n        }\n        if (_2346)\n        {\n            continue;\n        }\n        float _2361 = clamp(dot(geo_normal, normalize(_2320)) * _2278.z, 0.0f, 1.0f);\n        if (_2361 <= 0.0f)\n        {\n            continue;\n        }\n        float _2381 = (clamp((0.5f - abs(_2325)) * 10.0f, 0.0f, 1.0f) * _2361) * _2278.x;\n        float2 _2389 = float2(_2311 + 0.5f, 0.5f - _2318);\n        float2 _2399 = float2(dot(_2306, _2195), dot(_2313, _2195));\n        float2 _2409 = float2(dot(_2306, _2198), dot(_2313, _2198));\n        int param_8 = _2273 + 5;\n        float4 _2414 = fa_light_texel(param_8);\n        int param_9 = _2273 + 3;\n        float4 _2419 = fa_light_texel(param_9);\n        int param_10 = _2273 + 4;\n        float4 _2424 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2414.xyz;\n        bool _2434 = _2419.z > _2419.x;\n        if (_2434)\n        {\n            float4 param_11 = _2419;\n            float2 param_12 = _2389;\n            float2 param_13 = _2223;\n            float2 param_14 = _2399;\n            float2 param_15 = _2409;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2233 > 0.5f) && (_2233 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2460 = fa_dc_to_linear(param_16);\n                float4 _14388 = tx;\n                _14388.x = _2460.x;\n                _14388.y = _2460.y;\n                _14388.z = _2460.z;\n                tx = _14388;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2381 * tex_a) * _2414.w, 0.0f, 1.0f).xxx);\n        if (_2424.z > _2424.x)\n        {\n            float4 param_17 = _2424;\n            float2 param_18 = _2389;\n            float2 param_19 = _2223;\n            float2 param_20 = _2399;\n            float2 param_21 = _2409;\n            float4 _2504 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2233 > 1.5f)\n            {\n                float3 param_22 = _2504.xyz;\n                float3 _2514 = fa_dc_to_srgb(param_22);\n                _2508 = _2514;\n            }\n            else\n            {\n                _2508 = _2504.xyz;\n            }\n            float3 _2523 = (_2508 * 2.0f) - 1.0f.xxx;\n            float2 _2528 = _2523.xy * _2278.y;\n            float3 _2550 = (normalize(_2306) * _2528.x) + (normalize(_2313) * _2528.y);\n            float3 _2553 = normalize(normal);\n            normal = normalize(lerp(_2553, normalize((_2553 * max(_2523.z, 0.0500000007450580596923828125f)) + (_2550 - (_2553 * dot(_2553, _2550)))), clamp(_2381 * (_2434 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10519 = ix < org.x;\n    bool _10528;\n    if (!_10519)\n    {\n        _10528 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10528 = _10519;\n    }\n    bool _10536;\n    if (!_10528)\n    {\n        _10536 = iz < org.y;\n    }\n    else\n    {\n        _10536 = _10528;\n    }\n    bool _10545;\n    if (!_10536)\n    {\n        _10545 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10545 = _10536;\n    }\n    if (_10545)\n    {\n        return 0.0f;\n    }\n    int _10555 = ((ix & 31) * 32) + (iz & 31);\n    int _10560 = base + (_10555 >> 2);\n    float4 _10571 = fa_light_tex.Load(int3(int2(_10560 & 1023, _10560 >> 10), 0));\n    int _10574 = _10555 & 3;\n    float _10578;\n    if (_10574 == 0)\n    {\n        _10578 = _10571.x;\n    }\n    else\n    {\n        float _10586;\n        if (_10574 == 1)\n        {\n            _10586 = _10571.y;\n        }\n        else\n        {\n            float _10594;\n            if (_10574 == 2)\n            {\n                _10594 = _10571.z;\n            }\n            else\n            {\n                _10594 = _10571.w;\n            }\n            _10586 = _10594;\n        }\n        _10578 = _10586;\n    }\n    return float(y < (_10578 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_776_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10624 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10629 = _10624.xz - 0.5f.xx;\n    float2 _10632 = floor(_10629);\n    float2 _10636 = _10629 - _10632;\n    int _10640 = int(_10632.x);\n    int _10644 = int(_10632.y);\n    int _10648 = int(_776_fa_weather3.x);\n    int2 _10656 = int2(int(_776_fa_weather3.y), int(_776_fa_weather3.z));\n    int param = _10640;\n    int param_1 = _10644;\n    float _10664 = _10624.y;\n    float param_2 = _10664;\n    int param_3 = _10648;\n    int2 param_4 = _10656;\n    int _10672 = _10640 + 1;\n    int param_5 = _10672;\n    int param_6 = _10644;\n    float param_7 = _10664;\n    int param_8 = _10648;\n    int2 param_9 = _10656;\n    int _10686 = _10644 + 1;\n    int param_10 = _10640;\n    int param_11 = _10686;\n    float param_12 = _10664;\n    int param_13 = _10648;\n    int2 param_14 = _10656;\n    int param_15 = _10672;\n    int param_16 = _10686;\n    float param_17 = _10664;\n    int param_18 = _10648;\n    int2 param_19 = _10656;\n    float _10716 = _10636.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10716), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10716), _10636.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _776_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10306 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10316 = _10306 + dot(_10306, _10306.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10316.x + _10316.y) * _10316.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10330 = floor(p);\n    float2 _10333 = frac(p);\n    float2 _10341 = (_10333 * _10333) * (3.0f.xx - (_10333 * 2.0f));\n    float2 _10346 = mod(_10330, period.xx);\n    float2 _10353 = mod(_10330 + 1.0f.xx, period.xx);\n    float2 param = _10346;\n    float2 param_1 = float2(_10353.x, _10346.y);\n    float _10365 = _10341.x;\n    float2 param_2 = float2(_10346.x, _10353.y);\n    float2 param_3 = _10353;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10365), lerp(fa_hash21(param_2), fa_hash21(param_3), _10365), _10341.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10408 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10408 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10416 = xz * 3.0f;\n    float2 _10422 = mod(floor(_10416), 3840.0f.xx);\n    float2 param = _10422 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10440 = frac(_10416) - 0.5f.xx;\n    float2 param_1 = _10422 + 3.0f.xx;\n    float2 param_2 = _10422 + 29.0f.xx;\n    float2 _10458 = _10440 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10422 + 17.0f.xx;\n    float _10470 = frac((_776_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10473 = length(_10458);\n    float _10478 = _10473 - (_10470 * 0.3499999940395355224609375f);\n    return (_10458 / max(_10473, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10478 * 70.0f) * (((1.0f - _10470) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10478)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10440.x), abs(_10440.y))))) * _10408);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10732 = clamp(_776_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10732;\n    float _10736 = clamp(_776_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10736;\n    float _10740 = clamp(_776_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10740;\n    if (((_10732 <= 0.0f) && (_10736 <= 0.0f)) && (_10740 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10758 = 1.0f - fa_shelter(param);\n    float _10760 = wet;\n    float _10761 = _10760 * _10758;\n    wet = _10761;\n    float _10763 = snow;\n    float _10764 = _10763 * _10758;\n    snow = _10764;\n    float _10766 = pud;\n    float _10767 = _10766 * _10758;\n    pud = _10767;\n    if (((_10761 <= 0.0f) && (_10764 <= 0.0f)) && (_10767 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10782 = s.normal;\n    float _10786 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10782).y);\n    float _10789 = s.metallic;\n    float _10791 = 1.0f - clamp(_10789, 0.0f, 1.0f);\n    float _10795 = 1.0f - _10786;\n    float _10796 = wet * _10795;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10796) * _10791));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10796);\n    float _10819 = (0.300000011920928955078125f * _10796) * _10791;\n    if (_10819 > s.clearcoat)\n    {\n        s.clearcoat = _10819;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10832;\n    if (pud > 0.0f)\n    {\n        _10832 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10832 = 0.0f;\n    }\n    if (_10832 > 0.0f)\n    {\n        float2 _10850 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10850 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10850 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10883 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10832) * _10795;\n        if (_10883 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10883.xxx);\n            float _10898 = clamp(_776_fa_weather2.x, 0.0f, 1.0f);\n            if (_10898 > 0.0f)\n            {\n                float2 param_5 = _10850;\n                float param_6 = _10898;\n                float param_7 = fa_footprint;\n                float2 _10910 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10910.x, 0.0f, _10910.y) * _10883);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10883));\n            s.metallic *= (1.0f - _10883);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10883);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10883);\n            s.clearcoat = max(s.clearcoat, _10883);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_776_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10786 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10795;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10786);\n    s.clearcoat *= _10795;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _9805_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _782;\n    if (gl_FragCoord.x >= _776_fa_stereo_px.x)\n    {\n        _782 = _776_fa_stereo_px.x;\n    }\n    else\n    {\n        _782 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_782, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_776_fa_gi.w != 0.0f)\n    {\n        float _810 = fa_dither_noise();\n        bool _813;\n        if (_776_fa_gi.w > 0.0f)\n        {\n            _813 = _810 >= _776_fa_gi.w;\n        }\n        else\n        {\n            _813 = _810 < (-_776_fa_gi.w);\n        }\n        if (_813)\n        {\n            discard;\n        }\n    }\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _11611 = float(3 << rootLevel);\n    float span = _11611;\n    float3 _11617 = floor(rel / _11611.xxx);\n    bool _11620 = any(bool3(_11617.x < 0.0f.xxx.x, _11617.y < 0.0f.xxx.y, _11617.z < 0.0f.xxx.z));\n    bool _11628;\n    if (!_11620)\n    {\n        _11628 = any(bool3(_11617.x >= dims.x, _11617.y >= dims.y, _11617.z >= dims.z));\n    }\n    else\n    {\n        _11628 = _11620;\n    }\n    if (_11628)\n    {\n        return 0;\n    }\n    int _11648 = int((_11617.x + (dims.x * (_11617.y + (dims.y * _11617.z)))) + 0.5f);\n    int param = base + (_11648 / 4);\n    int code = int(fa_light_texel(param)[_11648 & 3]);\n    float3 org = _11617 * span;\n    int _11666 = rootLevel + 2;\n    for (int k = 0; (k < _11666) && (code > 0); k++)\n    {\n        float _11679 = span;\n        float _11680 = _11679 * 0.5f;\n        span = _11680;\n        float3 _11682 = org;\n        float3 _11687 = step(_11682 + _11680.xxx, rel);\n        org = _11682 + (_11687 * _11680);\n        int _11705 = int(((_11687.x + (2.0f * _11687.y)) + (4.0f * _11687.z)) + 0.5f);\n        int param_1 = (base + code) + (_11705 / 4);\n        code = int(fa_light_texel(param_1)[_11705 & 3]);\n    }\n    int _11722;\n    if (code < 0)\n    {\n        _11722 = -code;\n    }\n    else\n    {\n        _11722 = 0;\n    }\n    return _11722;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5761_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5761_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5722 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5725 = _5722.x;\n    float _5727 = _5722.z;\n    float2 e = float2(_5725, _5727);\n    if (_5722.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5727)) * ((_5725 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5725)) * ((_5727 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _11737 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11745 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11753 = fa_light_texel(param_2);\n    float _11757 = max(_11737.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11765 = (fa_world_pos - _11737.xyz) / _11757.xxx;\n    int _11772 = region + int(_11753.x + 0.5f);\n    int param_3 = _11772;\n    float3 param_4 = _11765;\n    float3 param_5 = _11745.xyz;\n    int param_6 = int(_11745.w + 0.5f);\n    int _11786 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11786 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _11800 = _11765 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _11804 = _11772 + _11786;\n    int param_7 = _11804;\n    float4 _11806 = fa_light_texel(param_7);\n    bool _11810 = _11806.x < 0.0f;\n    int _11813;\n    if (_11810)\n    {\n        _11813 = min(int(_11806.y + 0.5f), 8);\n    }\n    else\n    {\n        _11813 = 1;\n    }\n    float _11827 = 0.3257350027561187744140625f * n.y;\n    float _11831 = 0.3257350027561187744140625f * n.z;\n    float _11835 = 0.3257350027561187744140625f * n.x;\n    float _11842 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11849 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11858 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11865 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11878 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _11888 = 8 + int(_11753.w);\n    int _11900;\n    float _12034;\n    float _12047;\n    float _12061;\n    for (int i = 0; i < _11813; i++)\n    {\n        if (_11810)\n        {\n            int param_8 = (_11804 + 1) + (i / 4);\n            _11900 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11900 = _11786;\n        }\n        int _11922 = _11772 + _11900;\n        int param_9 = _11922;\n        float4 _11924 = fa_light_texel(param_9);\n        int _11929 = int(_11924.x + 0.5f);\n        float _11933 = float(1 << _11929);\n        float3 spot = _11765;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_11810)\n        {\n            float3 _11942 = spot;\n            float3 _11944 = _11924.yzw;\n            float3 _11951 = clamp(_11942, _11944, _11944 + (3.0f * _11933).xxx);\n            float _11958 = 1.0f - (length(_11942 - _11951) / _11933);\n            within = _11958;\n            spot = _11951;\n            if (!(_11958 > 0.0f))\n            {\n                continue;\n            }\n            float _11968 = 1.0f - within;\n            pull = within / max(_11968 * _11968, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _11757 * _11933;\n            info.x = float(_11929);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _11991 = _11924.yzw;\n        float3 _11995 = (spot - _11991) / _11933.xxx;\n        float3 _11998 = floor(_11995);\n        float3 _11999 = clamp(_11998, 0.0f.xxx, 2.0f.xxx);\n        float3 _12004 = clamp(_11995 - _11999, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        for (int k = 0; k < _11888; k++)\n        {\n            float _12020 = float(k & 1);\n            float _12024 = float((k >> 1) & 1);\n            float _12028 = float((k >> 2) & 1);\n            if (_12020 > 0.5f)\n            {\n                _12034 = _12004.x;\n            }\n            else\n            {\n                _12034 = 1.0f - _12004.x;\n            }\n            if (_12024 > 0.5f)\n            {\n                _12047 = _12004.y;\n            }\n            else\n            {\n                _12047 = 1.0f - _12004.y;\n            }\n            if (_12028 > 0.5f)\n            {\n                _12061 = _12004.z;\n            }\n            else\n            {\n                _12061 = 1.0f - _12004.z;\n            }\n            float w = (_12034 * _12047) * _12061;\n            float3 _12075 = _11999 + float3(_12020, _12024, _12028);\n            int _12088 = int(((_12075.x + (4.0f * _12075.y)) + (16.0f * _12075.z)) + 0.5f);\n            int param_10 = (_11922 + 1) + (_12088 / 4);\n            int _12102 = int(fa_light_texel(param_10)[_12088 & 3]);\n            if (_12102 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12102 < 0))\n            {\n                continue;\n            }\n            float2 _12129 = float2(float(_12102 % 102) * 10.0f, 1024.0f + (float(_12102 / 102) * 11.0f));\n            float2 param_11 = _12129 + float2(9.5f, 10.5f);\n            float3 _12148 = ((_11800 - (_11991 + (_12075 * _11933))) * _11757) - fa_gi_fetch(param_11).xyz;\n            float _12151 = length(_12148);\n            if (_12151 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12160 = _12148 / _12151.xxx;\n                float _12167 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12160, n)) * 0.5f);\n                w *= (_12167 * _12167);\n                float3 param_12 = _12160;\n                float2 param_13 = (_12129 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                float4 _12184 = fa_gi_fetch(param_13);\n                float _12191 = min(_12151 / _11753.y, 1.0f);\n                float _12194 = _12184.x;\n                if (_12191 > _12194)\n                {\n                    float _12207 = max(_12184.y - (_12194 * _12194), 0.0f);\n                    float _12212 = _12191 - _12194;\n                    float _12221 = _12207 / max(_12207 + (_12212 * _12212), 9.9999999600419720025001879548654e-13f);\n                    w *= ((_12221 * _12221) * _12221);\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12129 + float2(0.5f, 10.5f);\n            float2 param_15 = _12129 + float2(1.5f, 10.5f);\n            float2 param_16 = _12129 + float2(2.5f, 10.5f);\n            float2 param_17 = _12129 + float2(3.5f, 10.5f);\n            float2 param_18 = _12129 + float2(4.5f, 10.5f);\n            float2 param_19 = _12129 + float2(5.5f, 10.5f);\n            float2 param_20 = _12129 + float2(6.5f, 10.5f);\n            float2 param_21 = _12129 + float2(7.5f, 10.5f);\n            float2 param_22 = _12129 + float2(8.5f, 10.5f);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_15).xyz * _11827)) + (fa_gi_fetch(param_16).xyz * _11831)) + (fa_gi_fetch(param_17).xyz * _11835)) + (fa_gi_fetch(param_18).xyz * _11842)) + (fa_gi_fetch(param_19).xyz * _11849)) + (fa_gi_fetch(param_20).xyz * _11858)) + (fa_gi_fetch(param_21).xyz * _11865)) + (fa_gi_fetch(param_22).xyz * _11878)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12329 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12329 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12329 / total));\n        weights += _12329;\n        if ((!_11810) || (_12329 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11998, 1.0f.xxx), 2.0f);\n        }\n        if (_11810 && (_12329 > strongest))\n        {\n            strongest = _12329;\n            spacing = _11757 * _11933;\n            info.x = float(_11929);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _11753.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12407 = int(_776_fa_gi_px.y + 0.5f);\n    int _12412 = int(_776_fa_gi_px.z + 0.5f);\n    int used = 0;\n    float param_4;\n    float3 param_5;\n    float spacings[8];\n    float4 found[8];\n    for (int i = 0; (i < _12412) && (i < 8); i++)\n    {\n        int param = _12407;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12439 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_12439.w > 0.0f))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _12479 = j - 1;\n            found[j] = found[_12479];\n            spacings[j] = spacings[_12479];\n            at = _12479;\n        }\n        found[at] = _12439;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    for (int k = 0; k < used; k++)\n    {\n        float _12524 = left * found[k].w;\n        bool _12527 = !(left > 0.001000000047497451305389404296875f);\n        bool _12534;\n        if (!_12527)\n        {\n            _12534 = !(_12524 > 0.0f);\n        }\n        else\n        {\n            _12534 = _12527;\n        }\n        if (_12534)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _12524);\n        left -= _12524;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0f - left;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6542 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6550 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6553 = int(_6542);\n    int _6556 = int(_6550);\n    float _6566 = _6550 - float(_6556);\n    int _6621 = (_6553 * 9) + _6556;\n    int _6641 = ((_6553 + 1) * 9) + _6556;\n    return lerp(lerp(_6617[_6621], _6617[_6621 + 1], _6566), lerp(_6617[_6641], _6617[_6641 + 1], _6566), _6542 - float(_6553));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14196 = false;\n    float _14197 = 1.0f;\n    float _14198 = 1.0f;\n    float _14199 = 1.0f;\n    float _14200 = 0.0f;\n    float _14201 = 0.0f;\n    float _14202 = 0.0f;\n    float _14203 = 0.0f;\n    float _14205 = 1.0f;\n    bool _14206 = false;\n    float3 _14207 = 0.0f.xxx;\n    float _14208 = 1.0f;\n    float _14209 = 1.0f;\n    float _14210 = 1.0f;\n    float _14211 = 0.0f;\n    float _14212 = 0.0f;\n    float3 _14213 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14214 = float3(0.0f, 0.0f, 1.0f);\n    float _14215 = 1.0f;\n    float _14216 = 1.0f;\n    bool _14217 = false;\n    float _14218 = 0.0f;\n    float3 _14219 = float3(1.0f, 0.0f, 0.0f);\n    float _14220 = 0.0f;\n    float _14221 = 0.0f;\n    float3 _14222 = 1.0f.xxx;\n    float _14223 = 0.0f;\n    float _6700 = clamp(s.specular, 0.0f, 1.0f);\n    float _6704 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6709 = (_6700 != 1.0f) || (_6704 != 1.5f);\n    bool _6717;\n    if (!_6709)\n    {\n        _6717 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6717 = _6709;\n    }\n    if (_6717)\n    {\n        float _6725 = (_6704 - 1.0f) / (_6704 + 1.0f);\n        f0 = lerp(min((_6725 * _6725).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6700, s.albedo, metallic.xxx);\n        _14197 = lerp(_6700, 1.0f, metallic);\n        _14196 = true;\n    }\n    float _6752 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6752 > 0.0f)\n    {\n        float _6760 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14200 = _6752;\n        _14201 = _6760;\n        float _6767 = _6760 * _6760;\n        _14202 = _6767;\n        _14203 = _6767 * _6767;\n        float _6779 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14205 = _6779;\n        _14198 = 1.0f - (_6752 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6779, 0.0f, 1.0f), 5.0f))));\n        _14196 = true;\n    }\n    float3 _6798 = max(s.sheen_color, 0.0f.xxx);\n    float _6807 = max(_6798.x, max(_6798.y, _6798.z));\n    if (_6807 > 0.0f)\n    {\n        float _6815 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14206 = true;\n        _14207 = _6798;\n        _14208 = _6815;\n        _14209 = _6815 * _6815;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6815;\n        float _6832 = fa_sheen_albedo(param, param_1);\n        _14211 = _6832;\n        _14210 = 1.0f - min(_6807 * _6832, 1.0f);\n        _14196 = true;\n    }\n    _14199 = _14198 * _14210;\n    float _6851 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6851 != 0.0f)\n    {\n        float3 _6866 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6866;\n        if (dot(_6866, _6866) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6878 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6878.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6878.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6878.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6882 = t;\n        float3 _6883 = normalize(_6882);\n        t = _6883;\n        float3 _6908 = normalize((_6883 * cos(s.anisotropy_rotation)) + ((cross(n, _6883) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14213 = _6908;\n        _14214 = cross(n, _6908);\n        float _6918 = roughness * roughness;\n        float _6924 = lerp(_6918, 1.0f, _6851 * _6851);\n        bool _6926 = _6851 > 0.0f;\n        _14215 = _6926 ? _6924 : _6918;\n        _14216 = _6926 ? _6918 : _6924;\n        _14212 = _6851;\n        _14196 = true;\n    }\n    float _6943 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6943 > 0.0f)\n    {\n        float3 _6958 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6958;\n        if (dot(_6958, _6958) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6969 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6969.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6969.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6969.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6973 = t_1;\n        float3 _6974 = normalize(_6973);\n        t_1 = _6974;\n        float3 _6983 = cross(n, _6974) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14219 = normalize((t_1 * s.hair_flow.x) + (_6983 * s.hair_flow.y));\n        }\n        else\n        {\n            _14219 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6983 * sin(s.anisotropy_rotation)));\n        }\n        _14217 = true;\n        _14218 = _6943;\n        _14220 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14221 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14222 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14223 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6943;\n        _14196 = true;\n    }\n    FaLayers _14252 = { _14196, _14197, _14198, _14199, _14200, _14201, _14202, _14203, i.world_normal, _14205, _14206, _14207, _14208, _14209, _14210, _14211, _14212, _14213, _14214, _14215, _14216, _14217, _14218, _14219, _14220, _14221, _14222, _14223 };\n    return _14252;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_776_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5702 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5702;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_776_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6354 = (1.0f - _776_fa_rpa_tile.w) - _776_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6359 = _776_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6354 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6359)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _776_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6354;\n            }\n        }\n        else\n        {\n            amb = _776_fa_ambient.xyz * _6354;\n        }\n    }\n    bool _6409 = _776_fa_rpa_tile.w > 0.0f;\n    if (_6409)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _776_fa_rpa_tile.xy;\n            float param_4 = _776_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _776_fa_rpa_tile.w);\n        }\n    }\n    bool _6440 = _776_fa_rpb_tile.w > 0.0f;\n    if (_6440)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _776_fa_rpb_tile.xy;\n            float param_7 = _776_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _776_fa_rpb_tile.w);\n        }\n    }\n    if ((_6359 || _6409) || _6440)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10998 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _11003 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _11008 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _11013 = fa_light_texel(param_3);\n    bool _11016 = _11013.z < 0.5f;\n    bool _11024;\n    if (!_11016)\n    {\n        _11024 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _11024 = _11016;\n    }\n    if (_11024)\n    {\n        return 0.0f.xxx;\n    }\n    float _11031 = max(_10998.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11034 = _11003.xyz;\n    float3 _11038 = _10998.xyz;\n    float3 _11042 = (fa_world_pos - _11038) / _11031.xxx;\n    float3 _11051 = min(_11042 + 0.5f.xxx, (_11034 - 0.5f.xxx) - _11042);\n    float _11060 = min(_11051.x, min(_11051.y, _11051.z));\n    if (!(_11060 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11075 = _11034 - 1.0f.xxx;\n    float3 _11076 = clamp(_11042, 0.0f.xxx, _11075);\n    float3 _11084 = min(floor(_11076), max(_11034 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11088 = _11076 - _11084;\n    float3 _11099 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _11031));\n    int _11104 = int(_11008.y + 0.5f);\n    float _11109 = 0.3257350027561187744140625f * n.y;\n    float _11113 = 0.3257350027561187744140625f * n.z;\n    float _11117 = 0.3257350027561187744140625f * n.x;\n    float _11124 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11131 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11140 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11147 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11160 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11167 = 8 + int(_11013.w);\n    float _11194;\n    float _11207;\n    float _11221;\n    for (int k = 0; k < _11167; k++)\n    {\n        float _11180 = float(k & 1);\n        float _11184 = float((k >> 1) & 1);\n        float _11188 = float((k >> 2) & 1);\n        if (_11180 > 0.5f)\n        {\n            _11194 = _11088.x;\n        }\n        else\n        {\n            _11194 = 1.0f - _11088.x;\n        }\n        if (_11184 > 0.5f)\n        {\n            _11207 = _11088.y;\n        }\n        else\n        {\n            _11207 = 1.0f - _11088.y;\n        }\n        if (_11188 > 0.5f)\n        {\n            _11221 = _11088.z;\n        }\n        else\n        {\n            _11221 = 1.0f - _11088.z;\n        }\n        float _11231 = (_11194 * _11207) * _11221;\n        if (!(_11231 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11244 = min(_11084 + float3(_11180, _11184, _11188), _11075);\n        int _11264 = int(((_11008.x + _11244.x) + (_11003.x * (_11244.y + (_11003.y * _11244.z)))) + 0.5f);\n        float2 _11278 = float2(float(_11264 % _11104) * 10.0f, 1024.0f + (float(_11264 / _11104) * 11.0f));\n        float2 param_4 = _11278 + float2(9.5f, 10.5f);\n        float4 _11286 = fa_gi_fetch(param_4);\n        bool _11289 = _11286.y < 0.5f;\n        bool _11298;\n        if (!_11289)\n        {\n            _11298 = _11286.x > _11013.y;\n        }\n        else\n        {\n            _11298 = _11289;\n        }\n        if (_11298)\n        {\n            continue;\n        }\n        float3 _11310 = _11099 - (_11038 + (_11244 * _11031));\n        float _11313 = length(_11310);\n        float3 _11319 = _11310 / max(_11313, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11329 = max(9.9999997473787516355514526367188e-05f, (dot(-_11319, n) + 1.0f) * 0.5f);\n        float w = _11231 * (_11329 * _11329);\n        float3 param_5 = _11319;\n        float2 param_6 = (_11278 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11348 = fa_gi_fetch(param_6);\n        float _11355 = _11313 / max(_11008.z, 9.9999997473787516355514526367188e-05f);\n        float _11358 = _11348.x;\n        if (_11355 > _11358)\n        {\n            float _11371 = max(_11348.y - (_11358 * _11358), 0.0f);\n            float _11376 = _11355 - _11358;\n            float _11385 = _11371 / max(_11371 + (_11376 * _11376), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11385 * _11385) * _11385);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11278 + float2(0.5f, 10.5f);\n        float2 param_8 = _11278 + float2(1.5f, 10.5f);\n        float2 param_9 = _11278 + float2(2.5f, 10.5f);\n        float2 param_10 = _11278 + float2(3.5f, 10.5f);\n        float2 param_11 = _11278 + float2(4.5f, 10.5f);\n        float2 param_12 = _11278 + float2(5.5f, 10.5f);\n        float2 param_13 = _11278 + float2(6.5f, 10.5f);\n        float2 param_14 = _11278 + float2(7.5f, 10.5f);\n        float2 param_15 = _11278 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11109)) + (fa_gi_fetch(param_9).xyz * _11113)) + (fa_gi_fetch(param_10).xyz * _11117)) + (fa_gi_fetch(param_11).xyz * _11124)) + (fa_gi_fetch(param_12).xyz * _11131)) + (fa_gi_fetch(param_13).xyz * _11140)) + (fa_gi_fetch(param_14).xyz * _11147)) + (fa_gi_fetch(param_15).xyz * _11160)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11060 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11508;\n    if (_776_fa_gi.z > 0.5f)\n    {\n        _11508 = _11013.x;\n    }\n    else\n    {\n        _11508 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_11008.w * _11508);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11528 = _776_fa_stereo_px.x > 0.0f;\n    bool _11536;\n    if (_11528)\n    {\n        _11536 = gl_FragCoord.x >= _776_fa_stereo_px.x;\n    }\n    else\n    {\n        _11536 = _11528;\n    }\n    float4 _11537;\n    if (_11536)\n    {\n        _11537 = _776_fa_camera_pos_r;\n    }\n    else\n    {\n        _11537 = _776_fa_camera_pos;\n    }\n    float3 _11549 = normalize(_11537.xyz - fa_world_pos);\n    int _11554 = int(_776_fa_gi.x + 0.5f);\n    int _11559 = int(_776_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11559) && (k < 8); k++)\n    {\n        int param = _11554 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11549;\n        float3 _11584 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11589 = param_3 * left;\n        acc += (_11584 * _11589);\n        left -= _11589;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _12661 = 1.0f - fa_pv_cover;\n    float left = _12661;\n    if ((_776_fa_gi.y > 0.5f) && (_12661 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12676 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12676;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_776_fa_gi_px.x > 0.5f)\n    {\n        float4 _12717 = float4(fa_world_pos, 1.0f);\n        float2 _12736 = float2(dot(_776_fa_ct_vpx, _12717), dot(_776_fa_ct_vpy, _12717)) / max(dot(_776_fa_ct_vpw, _12717), 9.9999997473787516355514526367188e-05f).xx;\n        float _12745;\n        if (_776_fa_ct_a.y > 0.5f)\n        {\n            _12745 = (_12736.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12745 = 0.5f - (_12736.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_12736.x * 0.5f) + 0.5f, _12745) * _776_fa_ct_a.zw), int2(0, 0), int2(_776_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_776_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _776_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_776_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_776_fa_cl_info.x) + int(_776_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_776_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8530;\n    if (fa_lm.z > 0.5f)\n    {\n        _8530 = 0.0f;\n    }\n    else\n    {\n        _8530 = (1.0f - clamp(_776_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8543 = _8530 < 1.0f;\n    bool _8549;\n    if (_8543)\n    {\n        int param = li;\n        _8549 = fa_light_baked(param);\n    }\n    else\n    {\n        _8549 = _8543;\n    }\n    return _8549 ? _8530 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8804 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8810;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8810 = normalize(_8804);\n    }\n    else\n    {\n        _8810 = normalize(_8804 - world_pos);\n    }\n    float3 _8825;\n    if (dot(gn, _8810) < 0.0f)\n    {\n        _8825 = -gn;\n    }\n    else\n    {\n        _8825 = gn;\n    }\n    return _8825;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1019_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1019_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1138 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1151 = (c - (ru * hx)) - p;\n        float3 _1157 = ru * (2.0f * hx);\n        float _1163 = max(dot(_1157, _1157), 9.9999999392252902907785028219223e-09f);\n        float _1167 = dot(_1151, _1157);\n        float t = clamp((-_1167) / _1163, 0.0f, 1.0f);\n        if (_1138)\n        {\n            float _1182 = dot(r, _1157);\n            float _1188 = _1163 - (_1182 * _1182);\n            if (abs(_1188) > (9.9999997473787516355514526367188e-06f * _1163))\n            {\n                t = clamp(((dot(r, _1151) * _1182) - _1167) / _1188, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1151) + (_1157 * t);\n    }\n    float3 q = p;\n    float _1220 = dot(r, axis);\n    bool _1228;\n    if (_1138)\n    {\n        _1228 = abs(_1220) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1228 = _1138;\n    }\n    if (_1228)\n    {\n        float _1238 = dot(c - p, axis) / _1220;\n        if (_1238 > 0.0f)\n        {\n            q = p + (r * _1238);\n        }\n    }\n    float3 _1251 = q - c;\n    float2 xy = float2(dot(_1251, ru), dot(_1251, uu));\n    if (shape > 0.5f)\n    {\n        float _1266 = length(xy);\n        if (_1266 > hx)\n        {\n            xy *= (hx / _1266);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _830 = abs(d);\n    float _832 = _830.x;\n    float _834 = _830.y;\n    bool _835 = _832 >= _834;\n    bool _843;\n    if (_835)\n    {\n        _843 = _832 >= _830.z;\n    }\n    else\n    {\n        _843 = _835;\n    }\n    int _844;\n    if (_843)\n    {\n        _844 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _858;\n        if (_834 >= _830.z)\n        {\n            _858 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _858 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _844 = _858;\n    }\n    return _844;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1058 = dot(d, right);\n    float _1062 = dot(d, up);\n    float _1073;\n    if (((_1058 * _1058) + (_1062 * _1062)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1073 = atan2(_1062, _1058) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1073 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1073 - floor(_1073)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1304 = fa_light_base(param);\n    bool _1308 = _776_fa_ambient.w > 4.5f;\n    int param_1 = _1304;\n    float4 _1312 = fa_light_texel(param_1);\n    int param_2 = _1304 + 1;\n    float4 _1317 = fa_light_texel(param_2);\n    float _1320 = _1317.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1331 = _1308 && (_1320 > 2.5f);\n    fa_light_is_area = _1331;\n    bool _1333 = _1320 < 0.5f;\n    float3 l;\n    if (_1333)\n    {\n        l = normalize(_1312.xyz);\n        if (_1308)\n        {\n            int param_3 = _1304 + 6;\n            float4 _1347 = fa_light_texel(param_3);\n            if (_1347.z > 0.5f)\n            {\n                int param_4 = _1304 + 4;\n                float4 _1357 = fa_light_texel(param_4);\n                int param_5 = _1304 + 5;\n                float4 _1362 = fa_light_texel(param_5);\n                float2 param_6 = _1347.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1357.xyz) * _1357.w, (-dot(world_pos, _1362.xyz)) * _1362.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1392 = _1312.xyz;\n        float3 _1394 = _1392 - world_pos;\n        float3 to_light = _1394;\n        float _1397 = length(_1394);\n        float reach = _1397;\n        bool front = true;\n        if (_1331)\n        {\n            int param_8 = _1304 + 7;\n            reach = max(_1397 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1304 + 4;\n            float4 _1421 = fa_light_texel(param_9);\n            int param_10 = _1304 + 5;\n            float4 _1426 = fa_light_texel(param_10);\n            int param_11 = _1304 + 6;\n            float4 _1431 = fa_light_texel(param_11);\n            float _1432 = _1431.w;\n            int param_12 = _1304 + 2;\n            float3 _1439 = normalize(fa_light_texel(param_12).xyz);\n            bool _1441 = _1432 > 1.5f;\n            bool _1449;\n            if (!_1441)\n            {\n                _1449 = dot(_1439, to_light) < 0.0f;\n            }\n            else\n            {\n                _1449 = _1441;\n            }\n            front = _1449;\n            float3 r = 0.0f.xxx;\n            bool _1454 = _776_fa_stereo_px.x > 0.0f;\n            bool _1462;\n            if (_1454)\n            {\n                _1462 = gl_FragCoord.x >= _776_fa_stereo_px.x;\n            }\n            else\n            {\n                _1462 = _1454;\n            }\n            float4 _1463;\n            if (_1462)\n            {\n                _1463 = _776_fa_camera_pos_r;\n            }\n            else\n            {\n                _1463 = _776_fa_camera_pos;\n            }\n            float3 _1476 = _1463.xyz - world_pos;\n            bool _1480 = dot(n, n) > 0.5f;\n            bool _1488;\n            if (_1480)\n            {\n                _1488 = dot(_1476, _1476) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1488 = _1480;\n            }\n            if (_1488)\n            {\n                r = reflect(-normalize(_1476), normalize(n));\n            }\n            float3 param_13 = _1392;\n            float3 param_14 = _1439;\n            float3 param_15 = _1421.xyz;\n            float3 param_16 = _1426.xyz;\n            float param_17 = _1421.w;\n            float param_18 = _1426.w;\n            float param_19 = _1432;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1524 = length(to_light);\n        dist = _1524;\n        l = to_light / max(_1524, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1538 = reach / max(_1312.w, 0.001000000047497451305389404296875f);\n        float _1544 = clamp(1.0f - (_1538 * _1538), 0.0f, 1.0f);\n        float _1546;\n        if (front)\n        {\n            _1546 = _1544 * _1544;\n        }\n        else\n        {\n            _1546 = 0.0f;\n        }\n        atten = _1546;\n        bool _1557 = _1320 < 2.5f;\n        if ((_1320 > 1.5f) && _1557)\n        {\n            int param_22 = _1304 + 2;\n            float4 _1565 = fa_light_texel(param_22);\n            float _1575 = _1565.w;\n            int param_23 = _1304 + 3;\n            float4 _1580 = fa_light_texel(param_23);\n            float _1581 = _1580.x;\n            float cos_inner = _1581;\n            if (_1581 > 1.5f)\n            {\n                cos_inner = lerp(_1575, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1575, cos_inner, dot(-l, normalize(_1565.xyz)));\n        }\n        if (_1308 && (_1320 < 1.5f))\n        {\n            int param_24 = _1304 + 6;\n            float4 _1605 = fa_light_texel(param_24);\n            if (_1605.z > 0.5f)\n            {\n                float3 _1613 = -to_light;\n                int param_25 = _1304 + 4;\n                int param_26 = _1304 + 5;\n                float3 _1627 = fa_light_texel(param_25).xyz;\n                float3 _1631 = fa_light_texel(param_26).xyz;\n                float3 _1640 = float3(dot(_1613, _1627), dot(_1613, _1631), dot(_1613, cross(_1627, _1631)));\n                float3 param_27 = _1640;\n                int _1644 = fa_cube_face(param_27);\n                int param_28 = _1644;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1671 = float2(dot(_1640, cross(param_29, param_30)), dot(_1640, param_30)) / max(dot(_1640, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1675 = _1644 / 3;\n                float2 param_31 = _1605.xy + (float2(float(_1644 - (_1675 * 3)), float(_1675)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1671.x), 0.5f - (0.5f * _1671.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1304 + 7;\n            float4 _1705 = fa_light_texel(param_33);\n            if (_1705.z > 0.5f)\n            {\n                int param_34 = _1304 + 2;\n                int param_35 = _1304 + 4;\n                int param_36 = _1304 + 5;\n                float2 param_37 = _1705.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1308 && _1557)\n            {\n                int param_42 = _1304 + 6;\n                float4 _1752 = fa_light_texel(param_42);\n                int param_43 = _1304 + 7;\n                float4 _1757 = fa_light_texel(param_43);\n                bool _1760 = _1752.z > 0.5f;\n                bool _1767;\n                if (!_1760)\n                {\n                    _1767 = _1757.z > 0.5f;\n                }\n                else\n                {\n                    _1767 = _1760;\n                }\n                if (_1767)\n                {\n                    int param_44 = _1304 + 2;\n                    float4 _1774 = fa_light_texel(param_44);\n                    float3 _1778 = normalize(_1774.xyz);\n                    int param_45 = _1304 + 4;\n                    float4 _1783 = fa_light_texel(param_45);\n                    int param_46 = _1304 + 5;\n                    float4 _1788 = fa_light_texel(param_46);\n                    if (_1760)\n                    {\n                        float3 _1796 = -to_light;\n                        float _1803 = _1774.w;\n                        float _1819 = 0.5f / max(dot(_1796, _1778) * (sqrt(max(1.0f - (_1803 * _1803), 0.0f)) / max(_1803, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1752.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1796, _1783.xyz) * _1819), 0.5f - (dot(_1796, _1788.xyz) * _1819));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1757.z > 0.5f)\n                    {\n                        float2 param_49 = _1757.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1778;\n                        float3 param_52 = _1783.xyz;\n                        float3 param_53 = _1788.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14184 = _1317.xyz * atten;\n    if (_1308)\n    {\n        _14184 *= fa_light_tint;\n    }\n    int _1888;\n    if (_1333)\n    {\n        _1888 = 0;\n    }\n    else\n    {\n        _1888 = ((_1320 > 1.5f) && (_1320 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14195 = { l, _14184, atten, 1.0f, dist, _1888 };\n    return _14195;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2628;\n    if (i == 0)\n    {\n        _2628 = _2640_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2646;\n        if (i == 1)\n        {\n            _2646 = _2640_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2654;\n            if (i == 2)\n            {\n                _2654 = _2640_fa_shadow_split.z;\n            }\n            else\n            {\n                _2654 = _2640_fa_shadow_split.w;\n            }\n            _2646 = _2654;\n        }\n        _2628 = _2646;\n    }\n    return _2628;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2640_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3097 = fa_vsm_texel(param);\n    int _3100 = entry & 3;\n    float _3103;\n    if (_3100 == 0)\n    {\n        _3103 = _3097.x;\n    }\n    else\n    {\n        float _3111;\n        if (_3100 == 1)\n        {\n            _3111 = _3097.y;\n        }\n        else\n        {\n            float _3119;\n            if (_3100 == 2)\n            {\n                _3119 = _3097.z;\n            }\n            else\n            {\n                _3119 = _3097.w;\n            }\n            _3111 = _3119;\n        }\n        _3103 = _3111;\n    }\n    return _3103;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3146 = 0.125f * exp2(float(level));\n    float _3152 = exp2(float(got - level));\n    float _3175 = _3146 * _3152;\n    return float4(_2640_fa_vsm_win[got].xy + (floor((page + floor(((_2640_fa_vsm_win[level].xy - _2640_fa_vsm_win[got].xy) / _3146.xx) + 0.5f.xx)) / _3152.xx) * _3175), _3175, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3194 = 0.125f * exp2(float(level));\n    float2 _3203 = floor((at - _2640_fa_vsm_win[level].xy) / _3194.xx);\n    float _3205 = _3203.x;\n    bool _3206 = _3205 < 0.0f;\n    bool _3213;\n    if (!_3206)\n    {\n        _3213 = _3203.y < 0.0f;\n    }\n    else\n    {\n        _3213 = _3206;\n    }\n    bool _3220;\n    if (!_3213)\n    {\n        _3220 = _3205 >= 64.0f;\n    }\n    else\n    {\n        _3220 = _3213;\n    }\n    bool _3227;\n    if (!_3220)\n    {\n        _3227 = _3203.y >= 64.0f;\n    }\n    else\n    {\n        _3227 = _3220;\n    }\n    if (_3227)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3243 = (int2(_2640_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3203)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3243.y * 64) + _3243.x;\n    float _3255 = fa_vsm_entry(param, param_1);\n    if (_3255 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3267 = (int(_3255 + 0.5f) >> 14) & 15;\n    if (_3267 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3267;\n        float2 param_4 = _3203;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3255);\n    }\n    return float4(_2640_fa_vsm_win[level].xy + (_3203 * _3194), _3194, _3255);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3304 = int(found.w + 0.5f);\n    int _3312 = (_3304 & 16383) - 1;\n    int _3318 = int(_2640_fa_vsm_az.w + 0.5f);\n    float _3322 = found.z * 0.0078125f;\n    float _3327;\n    if (_2640_fa_shadow_bias.y > 0.0f)\n    {\n        _3327 = _2640_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3327 = found.z * 0.01171875f;\n    }\n    float _3340 = _3327 * b.z;\n    int _3366 = _3312 / _3318;\n    float2 _3377 = float2(float(_3312 - (_3366 * _3318)), float(_3366)) * 136.0f;\n    uv = ((_3377 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3340)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2640_fa_vsm_atlas.xy;\n    rect = float4((_3377 + 0.5f.xx) / _2640_fa_vsm_atlas.xy, (_3377 + 135.5f.xx) / _2640_fa_vsm_atlas.xy);\n    float _3411 = max(_2640_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3416;\n    if (_2640_fa_shadow_bias.x > 0.0f)\n    {\n        _3416 = _2640_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3416 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3340)) - _2640_fa_vsm_ax.w) * _2640_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3416 * (1.0f + (0.5f * b.w))) / _3411), _3322, _3411, ((_3322 * min(b.w, 3.0f)) * 0.5f) / _3411);\n    fa_vsm_fresh = float(_3304 >> 18);\n    return (_3304 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2944 = max(_2640_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2949 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2955 = sqrt(1.0f - (_2949 * _2949));\n    float _2963 = min(_2955 / max(_2949, 0.20000000298023223876953125f), 4.0f);\n    float _2968;\n    if (_2640_fa_shadow_bias.y > 0.0f)\n    {\n        _2968 = _2640_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2968 = 1.5f * _2640_fa_shadow_info[ci].x;\n    }\n    float4 _2993 = mul(float4(world + (n * (_2968 * _2955)), 1.0f), _2640_fa_shadow_mat[ci]);\n    rect = _2640_fa_shadow_rect[ci];\n    uv = _2993.xy;\n    z = 0.0f.xxxx;\n    float _3001 = _2993.x;\n    bool _3004 = _3001 < rect.x;\n    bool _3013;\n    if (!_3004)\n    {\n        _3013 = _3001 > rect.z;\n    }\n    else\n    {\n        _3013 = _3004;\n    }\n    bool _3022;\n    if (!_3013)\n    {\n        _3022 = _2993.y < rect.y;\n    }\n    else\n    {\n        _3022 = _3013;\n    }\n    bool _3031;\n    if (!_3022)\n    {\n        _3031 = _2993.y > rect.w;\n    }\n    else\n    {\n        _3031 = _3022;\n    }\n    bool _3038;\n    if (!_3031)\n    {\n        _3038 = _2993.z > 1.0f;\n    }\n    else\n    {\n        _3038 = _3031;\n    }\n    if (_3038)\n    {\n        return false;\n    }\n    float _3047;\n    if (_2640_fa_shadow_bias.x > 0.0f)\n    {\n        _3047 = _2640_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3047 = 1.5f * _2640_fa_shadow_info[ci].x;\n    }\n    z = float4(_2993.z - ((_3047 * (1.0f + (0.5f * _2963))) / _2944), _2640_fa_shadow_info[ci].x, _2944, ((_2640_fa_shadow_info[ci].x * min(_2963, 3.0f)) * 0.5f) / _2944);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2687 = fa_shadow_depth(param, param_1);\n    float _2691;\n    if (conv.x < 0.5f)\n    {\n        _2691 = _2687;\n    }\n    else\n    {\n        _2691 = (conv.y * conv.z) / (conv.z - (_2687 * (conv.z - conv.y)));\n    }\n    return _2691;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2592;\n    if (gl_FragCoord.x >= _776_fa_stereo_px.x)\n    {\n        _2592 = _776_fa_stereo_px.x;\n    }\n    else\n    {\n        _2592 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2592, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2737 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2743 = float2(cos(_2737), sin(_2737));\n    float2 dir = _2743;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2752;\n        if (k < 0.0f)\n        {\n            _2752 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2752 = k;\n        }\n        float _2775 = clamp((_2752 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2793 = sqrt((float(i) + 0.5f) * 0.0625f) * _2775;\n            float2 param_3 = uv + (dir * (_2640_fa_shadow_bias.zw * _2793));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2807 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2807 < (zr - (_2793 * plane)))\n            {\n                sum += _2807;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2835 = sum / cnt;\n        float _2845;\n        if (k < 0.0f)\n        {\n            _2845 = (-k) / max(_2835, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2845 = k;\n        }\n        fa_shadow_want = ((max(zr - _2835, 0.0f) * unit) * _2845) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2743;\n    }\n    float lit = 0.0f;\n    int _2879 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2879; i_1++)\n    {\n        float _2898 = sqrt((float(i_1) + 0.5f) / float(_2879)) * radius;\n        float2 param_7 = uv + (dir * (_2640_fa_shadow_bias.zw * _2898));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2898 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2879);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_776_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4400 = int(_2640_fa_shadow_cfg.x + 0.5f);\n    if (_4400 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4409 = _2640_fa_shadow_lcfg.y > 0.5f;\n    float _4419 = dot(world - _2640_fa_shadow_eye.xyz, _2640_fa_shadow_fwd.xyz);\n    float _4422;\n    if (_4409)\n    {\n        _4422 = _2640_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4400 - 1;\n        _4422 = fa_shadow_split_at(param);\n    }\n    if (_4419 > _4422)\n    {\n        return 1.0f;\n    }\n    int _4444 = int(_2640_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4409)\n    {\n        int _4461 = int(_2640_fa_vsm_sel.w + 0.5f);\n        float _4476 = log2(max(((_2640_fa_vsm_sel.x * _4419) + _2640_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2640_fa_vsm_sel.z;\n        int _4481 = clamp(int(floor(_4476)), 0, _4461);\n        own = _4481;\n        if (((_2640_fa_shadow_cfg.y > 0.0f) && (_4476 > 0.0f)) && (_4481 < _4461))\n        {\n            t = clamp((frac(_4476) - (1.0f - _2640_fa_shadow_cfg.y)) / _2640_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4506 = (_4444 == 2) && (own < _4461);\n        wide = _4506;\n        int _4508;\n        if (_4506)\n        {\n            _4508 = min((own + 2), _4461);\n        }\n        else\n        {\n            _4508 = own;\n        }\n        m = _4508;\n        end = _4461 + 1;\n        tries = _4461 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4524 = _4400 > 1;\n        bool _4531;\n        if (_4524)\n        {\n            _4531 = _4419 > _2640_fa_shadow_split.x;\n        }\n        else\n        {\n            _4531 = _4524;\n        }\n        if (_4531)\n        {\n            m = 1;\n        }\n        bool _4535 = _4400 > 2;\n        bool _4542;\n        if (_4535)\n        {\n            _4542 = _4419 > _2640_fa_shadow_split.y;\n        }\n        else\n        {\n            _4542 = _4535;\n        }\n        if (_4542)\n        {\n            m = 2;\n        }\n        bool _4546 = _4400 > 3;\n        bool _4553;\n        if (_4546)\n        {\n            _4553 = _4419 > _2640_fa_shadow_split.z;\n        }\n        else\n        {\n            _4553 = _4546;\n        }\n        if (_4553)\n        {\n            m = 3;\n        }\n        int _4557 = min(_4400, 4);\n        end = _4557;\n        tries = _4557;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4409)\n    {\n        pa = float4(dot(world, _2640_fa_vsm_ax.xyz), dot(world, _2640_fa_vsm_ay.xyz), dot(n, _2640_fa_vsm_ax.xyz), dot(n, _2640_fa_vsm_ay.xyz));\n        float _4593 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4599 = sqrt(1.0f - (_4593 * _4593));\n        pb = float4(dot(world, _2640_fa_vsm_az.xyz), dot(n, _2640_fa_vsm_az.xyz), _4599, min(_4599 / max(_4593, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4692;\n    int _4763;\n    float _4791;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4409)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4646 = fa_vsm_page_at(param_1, param_2);\n            float _4648 = _4646.w;\n            bool _4649 = _4648 >= 0.0f;\n            has = _4649;\n            none = (_4648 > (-1.5f)) && (!_4649);\n            if (_4649)\n            {\n                float4 param_3 = _4646;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4669 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4669;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4685 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4685;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4692 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4692 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4444;\n            float param_25 = _2640_fa_shadow_cfg.w;\n            float param_26 = _4692;\n            float _4734 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4734;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4763 = end;\n            }\n            else\n            {\n                _4763 = m + 1;\n            }\n            m = _4763;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4409)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2640_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4791 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4791 = _2640_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4810 = _2640_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4791, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4419 - (fa_shadow_split_at(param_29) - _4810)) / _4810, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4409)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4409)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4859 = max(_2640_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2640_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4419 - (_2640_fa_shadow_split.x - _4859)) / _4859, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4880;\n        if ((found + 1) < _4400)\n        {\n            _4880 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4880 = 1.0f;\n        }\n        s = lerp(s, _4880, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _5052 = _776_fa_ct_b.y > 0.5f;\n    bool _5058;\n    if (_5052)\n    {\n        _5058 = _776_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5058 = _5052;\n    }\n    if (_5058)\n    {\n        float _5072 = dot(_776_fa_ct_fwd.xyz, fa_world_pos) + _776_fa_ct_fwd.w;\n        float4 _5080 = float4(fa_world_pos, 1.0f);\n        float _5086 = dot(_776_fa_ct_vpw, _5080);\n        if (_5086 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5105 = float2(dot(_776_fa_ct_vpx, _5080), dot(_776_fa_ct_vpy, _5080)) / _5086.xx;\n            float _5110 = (_5105.x * 0.5f) + 0.5f;\n            float _5114;\n            if (_776_fa_ct_a.y > 0.5f)\n            {\n                _5114 = (_5105.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5114 = 0.5f - (_5105.y * 0.5f);\n            }\n            bool _5130 = _5110 >= 0.0f;\n            bool _5136;\n            if (_5130)\n            {\n                _5136 = _5110 < 1.0f;\n            }\n            else\n            {\n                _5136 = _5130;\n            }\n            bool _5142;\n            if (_5136)\n            {\n                _5142 = _5114 >= 0.0f;\n            }\n            else\n            {\n                _5142 = _5136;\n            }\n            bool _5148;\n            if (_5142)\n            {\n                _5148 = _5114 < 1.0f;\n            }\n            else\n            {\n                _5148 = _5142;\n            }\n            if (_5148)\n            {\n                float4 _5173 = fa_screen_tex.Load(int3(clamp(int2(float2(_5110, _5114) * _776_fa_ct_a.zw), int2(0, 0), int2(_776_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5176 = _5173.w > 0.5f;\n                bool _5192;\n                if (_5176)\n                {\n                    _5192 = abs(_5072 - _5173.x) <= (((0.00200000009499490261077880859375f * _5072) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5192 = _5176;\n                }\n                if (_5192)\n                {\n                    rt_hit = true;\n                    rt_vis = _5173.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5199 = !rt_hit;\n    bool _5206;\n    if (!_5199)\n    {\n        _5206 = _776_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5206 = _5199;\n    }\n    if (_5206)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5215 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5215;\n    }\n    if (rt_hit)\n    {\n        float _5222;\n        if (_776_fa_ct_b.z > 0.5f)\n        {\n            _5222 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5222 = rt_vis;\n        }\n        return _5222;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5245 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5248 = _5245.w > 0.5f;\n    bool _5258;\n    if (_5248)\n    {\n        _5258 = abs(d - _5245.x) <= tol;\n    }\n    else\n    {\n        _5258 = _5248;\n    }\n    if (_5258)\n    {\n        best = min(best, mod(floor(_5245.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3475 = int(face.y + 0.5f);\n    int _3486 = 32 >> _3475;\n    int _3489 = 32 >> ((want < _3475) ? _3475 : want);\n    int n = _3489;\n    float2 _3501 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3513 = int2(clamp(floor(_3501 * float(_3489)), 0.0f.xx, float(_3489 - 1).xx));\n    int2 page = _3513;\n    int _3531 = (((((_3486 * _3486) - (_3489 * _3489)) * 4) / 3) + (_3513.y * _3489)) + _3513.x;\n    int param = int(face.x + 0.5f) + (_3531 >> 2);\n    float4 _3541 = fa_light_texel(param);\n    int _3544 = _3531 & 3;\n    float _3548;\n    if (_3544 == 0)\n    {\n        _3548 = _3541.x;\n    }\n    else\n    {\n        float _3556;\n        if (_3544 == 1)\n        {\n            _3556 = _3541.y;\n        }\n        else\n        {\n            float _3564;\n            if (_3544 == 2)\n            {\n                _3564 = _3541.z;\n            }\n            else\n            {\n                _3564 = _3541.w;\n            }\n            _3556 = _3564;\n        }\n        _3548 = _3556;\n    }\n    if (_3548 < 0.5f)\n    {\n        return -1;\n    }\n    int _3583 = int(_3548 + 0.5f);\n    int _3587 = (_3583 >> 14) & 15;\n    int _3589 = 32 >> _3587;\n    n = _3589;\n    float _3592 = float(_3589);\n    page = int2(clamp(floor(_3501 * _3592), 0.0f.xx, float(_3589 - 1).xx));\n    int _3604 = (_3583 & 16383) - 1;\n    int _3609 = int(_2640_fa_vsm_az.w + 0.5f);\n    float _3620 = ((2.0f * face.z) * q.z) / (_3592 * 128.0f);\n    float _3625;\n    if (biases.y > 0.0f)\n    {\n        _3625 = biases.y;\n    }\n    else\n    {\n        _3625 = 1.5f * _3620;\n    }\n    float3 _3639 = q + (dq * _3625);\n    float _3647 = _3639.z;\n    int _3667 = _3604 / _3609;\n    float2 _3677 = float2(float(_3604 - (_3667 * _3609)), float(_3667)) * 136.0f;\n    uv = ((_3677 + 4.0f.xx) + clamp(((((_3639.xy / ((2.0f * face.z) * max(_3647, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2640_fa_vsm_atlas.xy;\n    rect = float4((_3677 + 0.5f.xx) / _2640_fa_vsm_atlas.xy, (_3677 + 135.5f.xx) / _2640_fa_vsm_atlas.xy);\n    float _3707;\n    if (biases.x > 0.0f)\n    {\n        _3707 = biases.x;\n    }\n    else\n    {\n        _3707 = 1.5f * _3620;\n    }\n    z = float4(_3647 - (_3707 * (1.0f + (0.5f * biases.z))), _3620, (_3620 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3583 >> 18);\n    return _3587;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3741 = _776_fa_pbr.z < 0.5f;\n    bool _3748;\n    if (!_3741)\n    {\n        _3748 = _2640_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3748 = _3741;\n    }\n    if (_3748)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2640_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3761 = fa_light_texel(param);\n    float _3762 = _3761.x;\n    if (_3762 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3771 = int(_3762 + 0.5f);\n    int param_1 = _3771;\n    float4 _3775 = fa_light_texel(param_1);\n    int param_2 = _3771 + 1;\n    float4 _3780 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3783 = _3775.y;\n    if (_3783 > 0.0f)\n    {\n        float _3800 = 1.0f - smoothstep(0.75f * _3783, _3783, length(world - _2640_fa_shadow_eye.xyz));\n        fade = _3800;\n        if (_3800 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3808 = _3775.x;\n    bool _3809 = _3808 > 2.5f;\n    int face = 0;\n    bool _3813 = _3808 > 3.5f;\n    bool _3825;\n    if (!_3813)\n    {\n        bool _3818 = !_3809;\n        bool _3824;\n        if (_3818)\n        {\n            _3824 = _3808 > 1.5f;\n        }\n        else\n        {\n            _3824 = _3818;\n        }\n        _3825 = _3824;\n    }\n    else\n    {\n        _3825 = _3813;\n    }\n    if (_3825)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3839 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3845 = sqrt(1.0f - (_3839 * _3839));\n    int _3850 = int(_3775.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3809)\n    {\n        int param_4 = _3771 + 2;\n        float4 _3869 = fa_light_texel(param_4);\n        int param_5 = (_3771 + 3) + face;\n        float4 _3876 = fa_light_texel(param_5);\n        if (_3876.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3887 = world - lpos;\n        float3 axis;\n        if (_3813)\n        {\n            int param_6 = face;\n            float3 param_7 = _3887;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3845;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3771 + 4;\n            float3 _3917 = fa_light_texel(param_12).xyz;\n            int param_13 = _3771 + 5;\n            float3 _3923 = fa_light_texel(param_13).xyz;\n            int param_14 = _3771 + 6;\n            float3 _3929 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3887, _3917), dot(_3887, _3923), dot(_3887, _3929));\n            float3 _3949 = float3(dot(n, _3917), dot(n, _3923), dot(n, _3929));\n            axis = _3949;\n            dq = _3949 * _3845;\n        }\n        planes = _3869.xy;\n        bool _3959 = q.z < _3869.x;\n        bool _3968;\n        if (!_3959)\n        {\n            _3968 = q.z > planes.y;\n        }\n        else\n        {\n            _3968 = _3959;\n        }\n        bool _3981;\n        if (!_3968)\n        {\n            _3981 = abs(q.x) > (_3869.w * q.z);\n        }\n        else\n        {\n            _3981 = _3968;\n        }\n        bool _3994;\n        if (!_3981)\n        {\n            _3994 = abs(q.y) > (_3869.w * q.z);\n        }\n        else\n        {\n            _3994 = _3981;\n        }\n        if (_3994)\n        {\n            return 1.0f;\n        }\n        float _4001 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3780.xy, min(sqrt(1.0f - (_4001 * _4001)) / max(abs(dot(n, _3887)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3876.xy, _3869.w, 0.0f);\n        int _4074 = clamp(int(floor(log2(max(max((_2640_fa_vsm_sel.x * dot(world - _2640_fa_shadow_eye.xyz, _2640_fa_shadow_fwd.xyz)) + _2640_fa_vsm_sel.y, 0.0f) / max(_3869.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3780.z)), int(_3876.z + 0.5f), 5);\n        own = _4074;\n        bool _4079 = (_3850 == 2) && (_4074 < 5);\n        wide = _4079;\n        tries = _4079 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4088 = (_3771 + 2) + (face * 6);\n        int param_15 = _4088;\n        int param_16 = _4088 + 1;\n        int param_17 = _4088 + 3;\n        float4 _4102 = fa_light_texel(param_17);\n        int param_18 = _4088 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4088 + 5;\n        float4 _4111 = fa_light_texel(param_19);\n        float _4123 = _4111.x * max(dot(_4102, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4140 = clamp(dot(n, _4102.xyz), -1.0f, 1.0f);\n        float _4159 = min(sqrt(1.0f - (_4140 * _4140)) / max(abs(dot(n, world - lpos)) / max(dot(_4102, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4162 = _3780.y;\n        float _4164;\n        if (_4162 > 0.0f)\n        {\n            _4164 = _4162;\n        }\n        else\n        {\n            _4164 = 1.5f * _4123;\n        }\n        float4 _4184 = float4(world + (n * (_4164 * _3845)), 1.0f);\n        float _4188 = dot(_4102, _4184);\n        if (_4188 < _4111.y)\n        {\n            return 1.0f;\n        }\n        float2 _4205 = float2(dot(fa_light_texel(param_15), _4184), dot(fa_light_texel(param_16), _4184)) / _4188.xx;\n        uv = _4205;\n        bool _4210 = _4205.x < rect.x;\n        bool _4219;\n        if (!_4210)\n        {\n            _4219 = uv.x > rect.z;\n        }\n        else\n        {\n            _4219 = _4210;\n        }\n        bool _4228;\n        if (!_4219)\n        {\n            _4228 = uv.y < rect.y;\n        }\n        else\n        {\n            _4228 = _4219;\n        }\n        bool _4237;\n        if (!_4228)\n        {\n            _4237 = uv.y > rect.w;\n        }\n        else\n        {\n            _4237 = _4228;\n        }\n        if (_4237)\n        {\n            return 1.0f;\n        }\n        float _4243 = _3780.x;\n        float _4245;\n        if (_4243 > 0.0f)\n        {\n            _4245 = _4243;\n        }\n        else\n        {\n            _4245 = 1.5f * _4123;\n        }\n        z = float4(_4188 - (_4245 * (1.0f + (0.5f * _4159))), _4123, (_4123 * min(_4159, 3.0f)) * 0.5f, 0.0f);\n        planes = _4111.yz;\n    }\n    float s = -1.0f;\n    int _4285;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4317;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3809)\n        {\n            if (wide)\n            {\n                _4285 = min((own + 2), 5);\n            }\n            else\n            {\n                _4285 = own;\n            }\n            int param_20 = _4285;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4306 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4306;\n            if (_4306 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4317 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4317 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3850;\n        float param_37 = _3775.w;\n        float param_38 = _4317;\n        float _4360 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4360 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4360;\n        if (_3809)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4380;\n    if (s < 0.0f)\n    {\n        _4380 = 1.0f;\n    }\n    else\n    {\n        _4380 = lerp(1.0f, s, fade);\n    }\n    return _4380;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5278 = _776_fa_ct_b.w > 0.5f;\n    bool _5284;\n    if (_5278)\n    {\n        _5284 = _776_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5284 = _5278;\n    }\n    bool _5290;\n    if (_5284)\n    {\n        _5290 = _2640_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5290 = _5284;\n    }\n    if (_5290)\n    {\n        int param = (int(_2640_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5302 = fa_light_texel(param);\n        float _5303 = _5302.z;\n        if (_5303 > 0.5f)\n        {\n            traced = true;\n            float _5316 = dot(_776_fa_ct_fwd.xyz, world) + _776_fa_ct_fwd.w;\n            float _5322 = ((0.00200000009499490261077880859375f * _5316) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5328 = float4(world, 1.0f);\n            float _5333 = dot(_776_fa_ct_vpw, _5328);\n            if (_5333 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5350 = float2(dot(_776_fa_ct_vpx, _5328), dot(_776_fa_ct_vpy, _5328)) / _5333.xx;\n                float _5355 = (_5350.x * 0.5f) + 0.5f;\n                float _5359;\n                if (_776_fa_ct_a.y > 0.5f)\n                {\n                    _5359 = (_5350.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5359 = 0.5f - (_5350.y * 0.5f);\n                }\n                bool _5375 = _5355 >= 0.0f;\n                bool _5381;\n                if (_5375)\n                {\n                    _5381 = _5355 < 1.0f;\n                }\n                else\n                {\n                    _5381 = _5375;\n                }\n                bool _5387;\n                if (_5381)\n                {\n                    _5387 = _5359 >= 0.0f;\n                }\n                else\n                {\n                    _5387 = _5381;\n                }\n                bool _5393;\n                if (_5387)\n                {\n                    _5393 = _5359 < 1.0f;\n                }\n                else\n                {\n                    _5393 = _5387;\n                }\n                if (_5393)\n                {\n                    int2 _5400 = int2(_776_fa_ct_a.zw);\n                    int2 _5411 = clamp(int2(float2(_5355, _5359) * _776_fa_ct_a.zw), int2(0, 0), _5400 - int2(1, 1));\n                    float _5415;\n                    if (_5303 < 1.5f)\n                    {\n                        _5415 = 1.0f;\n                    }\n                    else\n                    {\n                        _5415 = (_5303 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5430 = fa_screen_tex.Load(int3(_5411, 0));\n                    bool _5433 = _5430.w > 0.5f;\n                    bool _5443;\n                    if (_5433)\n                    {\n                        _5443 = abs(_5316 - _5430.x) <= _5322;\n                    }\n                    else\n                    {\n                        _5443 = _5433;\n                    }\n                    if (_5443)\n                    {\n                        best = mod(floor(_5430.z / _5415), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5411 + int2(-1, -1);\n                        int2 param_2 = _5400;\n                        float param_3 = _5316;\n                        float param_4 = _5322;\n                        float param_5 = _5415;\n                        float param_6 = best;\n                        float _5468 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5468;\n                        int2 param_7 = _5411 + int2(0, -1);\n                        int2 param_8 = _5400;\n                        float param_9 = _5316;\n                        float param_10 = _5322;\n                        float param_11 = _5415;\n                        float param_12 = _5468;\n                        float _5483 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5483;\n                        int2 param_13 = _5411 + int2(1, -1);\n                        int2 param_14 = _5400;\n                        float param_15 = _5316;\n                        float param_16 = _5322;\n                        float param_17 = _5415;\n                        float param_18 = _5483;\n                        float _5498 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5498;\n                        int2 param_19 = _5411 + int2(-1, 0);\n                        int2 param_20 = _5400;\n                        float param_21 = _5316;\n                        float param_22 = _5322;\n                        float param_23 = _5415;\n                        float param_24 = _5498;\n                        float _5513 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5513;\n                        int2 param_25 = _5411 + int2(1, 0);\n                        int2 param_26 = _5400;\n                        float param_27 = _5316;\n                        float param_28 = _5322;\n                        float param_29 = _5415;\n                        float param_30 = _5513;\n                        float _5528 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5528;\n                        int2 param_31 = _5411 + int2(-1, 1);\n                        int2 param_32 = _5400;\n                        float param_33 = _5316;\n                        float param_34 = _5322;\n                        float param_35 = _5415;\n                        float param_36 = _5528;\n                        float _5543 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5543;\n                        int2 param_37 = _5411 + int2(0, 1);\n                        int2 param_38 = _5400;\n                        float param_39 = _5316;\n                        float param_40 = _5322;\n                        float param_41 = _5415;\n                        float param_42 = _5543;\n                        float _5558 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5558;\n                        int2 param_43 = _5411 + int2(1, 1);\n                        int2 param_44 = _5400;\n                        float param_45 = _5316;\n                        float param_46 = _5322;\n                        float param_47 = _5415;\n                        float param_48 = _5558;\n                        float _5573 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5573;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5576 = !traced;\n    bool _5583;\n    if (!_5576)\n    {\n        _5583 = _776_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5583 = _5576;\n    }\n    if (_5583)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5596 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5596;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7728 = _776_fa_ct_a.x < 0.5f;\n    bool _7735;\n    if (!_7728)\n    {\n        _7735 = _2640_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7735 = _7728;\n    }\n    if (_7735)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2640_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7748 = fa_light_texel(param);\n    float _7749 = _7748.y;\n    float len = _7749;\n    if (_7749 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7759 = _776_fa_stereo_px.x > 0.0f;\n    bool _7767;\n    if (_7759)\n    {\n        _7767 = gl_FragCoord.x >= _776_fa_stereo_px.x;\n    }\n    else\n    {\n        _7767 = _7759;\n    }\n    float4 _7768;\n    if (_7767)\n    {\n        _7768 = _776_fa_camera_pos_r;\n    }\n    else\n    {\n        _7768 = _776_fa_camera_pos;\n    }\n    float _7779 = length(world - _7768.xyz);\n    float _7788 = 1.0f - smoothstep(0.5f * _776_fa_ct_b.x, _776_fa_ct_b.x, _7779);\n    if (_7788 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7794 = len;\n    float _7797 = min(_7794, 0.89999997615814208984375f * dist);\n    len = _7797;\n    float _7802 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7779);\n    float _7807 = _7802 + (0.5f * _7797);\n    float3 _7813 = world + (gn * _7802);\n    float _7815 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7876;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7830 = (float(k) + _7815) * 0.083333335816860198974609375f;\n        float3 _7838 = _7813 + (l * (_7830 * len));\n        float4 _7844 = float4(_7838, 1.0f);\n        float _7849 = dot(_776_fa_ct_vpw, _7844);\n        if (_7849 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7867 = float2(dot(_776_fa_ct_vpx, _7844), dot(_776_fa_ct_vpy, _7844)) / _7849.xx;\n        float _7871 = _7867.x * 0.5f;\n        float _7872 = _7871 + 0.5f;\n        if (_776_fa_ct_a.y > 0.5f)\n        {\n            _7876 = (_7867.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7876 = 0.5f - (_7867.y * 0.5f);\n        }\n        bool _7892 = _7872 < 0.0f;\n        bool _7899;\n        if (!_7892)\n        {\n            _7899 = _7872 >= 1.0f;\n        }\n        else\n        {\n            _7899 = _7892;\n        }\n        bool _7906;\n        if (!_7899)\n        {\n            _7906 = _7876 < 0.0f;\n        }\n        else\n        {\n            _7906 = _7899;\n        }\n        bool _7913;\n        if (!_7906)\n        {\n            _7913 = _7876 >= 1.0f;\n        }\n        else\n        {\n            _7913 = _7906;\n        }\n        if (_7913)\n        {\n            break;\n        }\n        float4 _7937 = fa_screen_tex.Load(int3(clamp(int2(float2(_7872, _7876) * _776_fa_ct_a.zw), int2(0, 0), int2(_776_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7937.w < 0.5f)\n        {\n            continue;\n        }\n        float _7955 = (dot(_776_fa_ct_fwd.xyz, _7838) + _776_fa_ct_fwd.w) - _7937.x;\n        if ((_7955 > _7802) && (_7955 < _7807))\n        {\n            occ = max(occ, (1.0f - (_7830 * _7830)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7872, 0.5f - _7871), min(_7876, 1.0f - _7876))));\n        }\n    }\n    return 1.0f - (occ * _7788);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8616 = fa_baked_keep(param);\n    if (_8616 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14265 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14265;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8642 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14267 = _8642.color;\n    float _14268 = _8642.attenuation;\n    float _14269 = _8642.shadow;\n    bool _8646 = shadow_always || fa_light_is_area;\n    bool _8653;\n    if (!_8646)\n    {\n        _8653 = _2640_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8653 = _8646;\n    }\n    bool _8662;\n    if (!_8653)\n    {\n        _8662 = dot(seen, _8642.direction) > 0.0f;\n    }\n    else\n    {\n        _8662 = _8653;\n    }\n    bool _8671;\n    if (!_8662)\n    {\n        _8671 = dot(coat, _8642.direction) > 0.0f;\n    }\n    else\n    {\n        _8671 = _8662;\n    }\n    bool _8678;\n    if (_8671)\n    {\n        _8678 = _8642.type == 0;\n    }\n    else\n    {\n        _8678 = _8671;\n    }\n    if (_8678 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8642.direction;\n        float _8689 = fa_shadow_factor(param_5, param_6);\n        _14269 = _8689;\n        _14267 *= _8689;\n    }\n    else\n    {\n        bool _8704;\n        if (_8671)\n        {\n            _8704 = _8642.type != 0;\n        }\n        else\n        {\n            _8704 = _8671;\n        }\n        bool _8710;\n        if (_8704)\n        {\n            _8710 = _14268 > 0.0f;\n        }\n        else\n        {\n            _8710 = _8704;\n        }\n        if (_8710)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8642.direction;\n            float _8729 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14269 = _8729;\n            _14267 *= _8729;\n        }\n    }\n    bool _8743;\n    if (_8671)\n    {\n        _8743 = _776_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8743 = _8671;\n    }\n    bool _8749;\n    if (_8743)\n    {\n        _8749 = _14268 > 0.0f;\n    }\n    else\n    {\n        _8749 = _8743;\n    }\n    if (_8749)\n    {\n        float _8756;\n        if (_8642.type == 0)\n        {\n            _8756 = 1000000000.0f;\n        }\n        else\n        {\n            _8756 = _8642._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8642.direction;\n        float param_18 = _8756;\n        float _8774 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14269 *= _8774;\n        _14267 *= _8774;\n    }\n    float _8787 = _14268;\n    float _8788 = _8787 * _8616;\n    _14268 = _8788;\n    float3 _8792 = _14267;\n    float3 _8793 = _8792 * _8616;\n    _14267 = _8793;\n    LightSample _14284 = { _8642.direction, _8793, _8788, _14269, _8642._distance, _8642.type };\n    return _14284;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8864 = v - (n * dot(v, n));\n    float3 t = _8864;\n    float _8868 = dot(_8864, _8864);\n    float l2 = _8868;\n    if (_8868 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8878;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8878 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8878 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8878;\n        l2 = dot(_8878, _8878);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9265;\n    if ((j == 0) || (j == 7))\n    {\n        _9265 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9275;\n        if ((j == 3) || (j == 4))\n        {\n            _9275 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9275 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9265 = _9275;\n    }\n    float _9296;\n    if ((j == 1) || (j == 2))\n    {\n        _9296 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9305;\n        if ((j == 5) || (j == 6))\n        {\n            _9305 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9305 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9296 = _9305;\n    }\n    return (pc + (ex * _9265)) + (ey * _9296);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8913 = dot(a, a);\n    float _8917 = dot(b, b);\n    if ((_8913 < 1.0000000195414813782625560981111e-24f) || (_8917 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8931 = a * rsqrt(_8913);\n    float3 _8936 = b * rsqrt(_8917);\n    float _8940 = dot(_8931, _8936);\n    float _8943 = abs(_8940);\n    float g = (((((((((((0.0416471660137176513671875f * _8943) - 0.1924748718738555908203125f) * _8943) + 0.4179156124591827392578125f) * _8943) - 0.616057217121124267578125f) * _8943) + 0.777722418308258056640625f) * _8943) - 0.999542415142059326171875f) * _8943) + 1.570791721343994140625f;\n    if (_8940 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8940 * _8940), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8931, _8936) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9000 = a.z > 0.0f;\n    bool _9004 = b.z > 0.0f;\n    if (_9000 && _9004)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9000 != _9004)\n        {\n            float3 _9039 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9039.z = 0.0f;\n            if (_9000)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9039;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9039;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9039;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9039;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9088 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9114 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9140 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9166 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9088;\n    float3 param_1 = _9114;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9114;\n    float3 param_7 = _9140;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9140;\n    float3 param_13 = _9166;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9166;\n    float3 param_19 = _9088;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9334 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9352;\n    for (int k = 0; k < (2 * _9334); k++)\n    {\n        bool _9349 = k >= _9334;\n        if (_9349)\n        {\n            _9352 = k - _9334;\n        }\n        else\n        {\n            _9352 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9334 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9398 = 2 * _9352;\n            int param_4 = _9398 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9398 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9398 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9435 = _9349.xxxx;\n        float4 param_16 = float4(_9435.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9435.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9435.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9435.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9446 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9349)\n        {\n            float2 _14591 = sum;\n            _14591.y = _14591.y + _9446;\n            sum = _14591;\n        }\n        else\n        {\n            float2 _14594 = sum;\n            _14594.x = _14594.x + _9446;\n            sum = _14594;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9470 = fa_light_base(param);\n    int param_1 = _9470;\n    int param_2 = _9470 + 1;\n    int param_3 = _9470 + 2;\n    int param_4 = _9470 + 4;\n    float4 _9492 = fa_light_texel(param_4);\n    int param_5 = _9470 + 5;\n    float4 _9497 = fa_light_texel(param_5);\n    int param_6 = _9470 + 6;\n    float4 _9502 = fa_light_texel(param_6);\n    float _9503 = _9502.w;\n    float3 _9508 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9510 = _9503 < 1.5f;\n    bool _9517;\n    if (_9510)\n    {\n        _9517 = dot(normalize(fa_light_texel(param_3).xyz), _9508) >= 0.0f;\n    }\n    else\n    {\n        _9517 = _9510;\n    }\n    if (_9517)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9526 = (_9503 > 0.5f) && _9510;\n    float _9530 = _9526 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9533 = _9492.xyz;\n    float _9535 = _9492.w;\n    float3 _9541 = _9497.xyz;\n    float _9543 = _9497.w;\n    float3 up = _9541 * (_9543 * _9530);\n    float _9549;\n    if (_9526)\n    {\n        _9549 = (3.1415927410125732421875f * _9535) * _9535;\n    }\n    else\n    {\n        _9549 = (4.0f * _9535) * _9543;\n    }\n    if (_9503 > 1.5f)\n    {\n        float3 _9575 = cross(_9533, -_9508);\n        float3 perp = _9575;\n        float _9579 = dot(_9575, _9575);\n        float3 _9582;\n        if (_9579 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9582 = perp * rsqrt(_9579);\n        }\n        else\n        {\n            _9582 = _9541;\n        }\n        perp = _9582;\n        up = _9582 * _9543;\n    }\n    float _9603 = max(_9549, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9613 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9613;\n    float3 param_10 = n;\n    float3 param_11 = _9508;\n    float3 param_12 = _9613;\n    float3 param_13 = n;\n    float3 param_14 = _9533 * (_9535 * _9530);\n    float3 param_15 = _9613;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9644 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9644;\n    float2 param_21 = _9644 + float2(64.0f, 0.0f);\n    float4 _9654 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9503;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9666 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9666.x) + (((f0 * _9654.x) + ((f90.xxx - f0) * _9654.y)) * _9666.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9508, _9508)) + _9603) / _9603) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7339 = 1.0f / alpha;\n    return ((2.0f + _7339) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7339)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7374 = max(dot(L.nc, l), 0.0f);\n    float _7380 = max(dot(L.nc, h), 0.0f);\n    float _7389 = ((_7380 * _7380) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7389) * _7389)) * (0.5f / max(lerp((2.0f * _7374) * L.coat_ndv, _7374 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7374)) * _7374;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9703;\n    if (L.sheen_on)\n    {\n        _9703 = L.sheen_scale;\n    }\n    else\n    {\n        _9703 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9703);\n    float3 _9716 = normalize(l + v);\n    int param = li;\n    float3 _9727 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9736 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9716), 0.0f);\n        float param_3 = _9736;\n        float param_4 = ndv;\n        result += ((L.sheen * _9727) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9736)) * _9736) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9716;\n        float param_8 = max(dot(v, _9716), 0.0f);\n        result += (_9727 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7242 = tdh / at;\n    float _7246 = bdh / ab;\n    float _7258 = ((_7242 * _7242) + (_7246 * _7246)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7258) * _7258);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7442 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7446 = max(_7442 * 0.25f, 1.0f);\n    float _7468 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7472 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7468) * pow(sqrt(max(1.0f - (_7468 * _7468), 0.0f)), _7442)) * (_7442 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7472) * pow(sqrt(max(1.0f - (_7472 * _7472), 0.0f)), _7446)) * (_7446 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7519 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7532 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7598 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7598) * _7598);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7532 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7519);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7532;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7532 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7519, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7519));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6506 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6509 = _6506.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6509 * _6509, exp2((-9.27999973297119140625f) * ndv)) * _6509) + _6506.y)) + _6506.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5941 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5948 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5955 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5961 = dot(bx.xyz, d);\n    float _5965 = dot(by.xyz, d);\n    float _5969 = dot(bz.xyz, d);\n    float _5975;\n    if (_5961 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5975 = (1.0f - _5941) / _5961;\n    }\n    else\n    {\n        float _5989;\n        if (_5961 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5989 = ((-1.0f) - _5941) / _5961;\n        }\n        else\n        {\n            _5989 = 1000000015047466219876688855040.0f;\n        }\n        _5975 = _5989;\n    }\n    float tx = _5975;\n    float _6006;\n    if (_5965 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6006 = (1.0f - _5948) / _5965;\n    }\n    else\n    {\n        float _6019;\n        if (_5965 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6019 = ((-1.0f) - _5948) / _5965;\n        }\n        else\n        {\n            _6019 = 1000000015047466219876688855040.0f;\n        }\n        _6006 = _6019;\n    }\n    float ty = _6006;\n    float _6035;\n    if (_5969 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6035 = (1.0f - _5955) / _5969;\n    }\n    else\n    {\n        float _6048;\n        if (_5969 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6048 = ((-1.0f) - _5955) / _5969;\n        }\n        else\n        {\n            _6048 = 1000000015047466219876688855040.0f;\n        }\n        _6035 = _6048;\n    }\n    float _6060 = tx;\n    float _6063 = (_6060 > 0.0f) ? _6060 : 1000000015047466219876688855040.0f;\n    tx = _6063;\n    float _6064 = ty;\n    float _6067 = (_6064 > 0.0f) ? _6064 : 1000000015047466219876688855040.0f;\n    ty = _6067;\n    float _6077 = min(_6063, min(_6067, (_6035 > 0.0f) ? _6035 : 1000000015047466219876688855040.0f));\n    if (_6077 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6093 = (fa_world_pos + (d * _6077)) - posw.xyz;\n    float3 _6098;\n    if (dot(_6093, _6093) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6098 = normalize(_6093);\n    }\n    else\n    {\n        _6098 = d;\n    }\n    return _6098;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5774;\n    if (lv == 0)\n    {\n        _5774 = 0.0f;\n    }\n    else\n    {\n        _5774 = res + 2.0f;\n    }\n    float _5784;\n    if (lv == 0)\n    {\n        _5784 = 0.0f;\n    }\n    else\n    {\n        _5784 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5774, _5784)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5830;\n    if (res > 64.5f)\n    {\n        _5830 = 5.0f;\n    }\n    else\n    {\n        _5830 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5845 = clamp(rough, 0.0f, 1.0f) * (_5830 - 1.0f);\n    int _5852 = int(min(floor(_5845), _5830 - 2.0f));\n    float _5857 = _5845 - float(_5852);\n    float3 param = d;\n    float2 _5861 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5852;\n    float2 param_4 = _5861;\n    float3 _5871 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5857 < 0.00200000009499490261077880859375f)\n    {\n        return _5871;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5852 + 1;\n    float2 param_8 = _5861;\n    return lerp(_5871, fa_probe_level(param_5, param_6, param_7, param_8), _5857.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6124 = (1.0f - _776_fa_rpa_tile.w) - _776_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6128 = _6124 > 0.0005000000237487256526947021484375f;\n    bool _6134;\n    if (_6128)\n    {\n        _6134 = _776_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6134 = _6128;\n    }\n    if (_6134)\n    {\n        float _6140 = rough * rough;\n        float _6169 = 0.60000002384185791015625f * _6140;\n        outc = lerp(lerp(_776_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_776_fa_env_horizon.xyz, _776_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6140)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6169, 0.0500000007450580596923828125f + _6169, d.y).xxx), ((_776_fa_env_sky.xyz + _776_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6140 * 0.60000002384185791015625f).xxx) * _6124;\n    }\n    float4 _6233;\n    float4 _6254;\n    float4 _6268;\n    float4 _6282;\n    float4 _6296;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _776_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6124;\n        bool _6223;\n        if (_6128)\n        {\n            _6223 = _776_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6223 = _6128;\n        }\n        bool run = _6223;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6233 = _776_fa_rpa_tile;\n            }\n            else\n            {\n                _6233 = _776_fa_rpb_tile;\n            }\n            origin = _6233.xy;\n            res = _6233.z;\n            wgt = _6233.w;\n            run = _6233.w > 0.0f;\n            if (t == 1)\n            {\n                _6254 = _776_fa_rpa_pos;\n            }\n            else\n            {\n                _6254 = _776_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6268 = _776_fa_rpa_bx;\n            }\n            else\n            {\n                _6268 = _776_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6282 = _776_fa_rpa_by;\n            }\n            else\n            {\n                _6282 = _776_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6296 = _776_fa_rpa_bz;\n            }\n            else\n            {\n                _6296 = _776_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6254;\n                float4 param_2 = _6268;\n                float4 param_3 = _6282;\n                float4 param_4 = _6296;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7062 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7062, _7062) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7062), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7090;\n            if (L.aniso >= 0.0f)\n            {\n                _7090 = L.b;\n            }\n            else\n            {\n                _7090 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7090, v), _7090), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7121 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7121.x) + (L.f90.xxx * _7121.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7191 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7191.x) + _7191.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _12558 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_12558 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _12558);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_776_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_776_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8058 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8062 = fa_xm_origin(param_1);\n    float2 _8068 = (uv * _8058) - 0.5f.xx;\n    float2 _8071 = frac(_8068);\n    float2 _8074 = floor(_8068);\n    float2 param_2 = _8058;\n    float2 param_3 = _8062;\n    float2 param_4 = _8074;\n    float2 param_5 = _8058;\n    float2 param_6 = _8062;\n    float2 param_7 = _8074 + float2(1.0f, 0.0f);\n    float2 param_8 = _8058;\n    float2 param_9 = _8062;\n    float2 param_10 = _8074 + float2(0.0f, 1.0f);\n    float2 param_11 = _8058;\n    float2 param_12 = _8062;\n    float2 param_13 = _8074 + 1.0f.xx;\n    float3 _8116 = _8071.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8116), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8116), _8071.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8135 = max(_776_fa_tr_b.w - 1.0f, 0.0f);\n    float _8139 = clamp(lod, 0.0f, _8135);\n    int _8143 = int(floor(_8139));\n    int param = _8143;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8153 = float(_8143);\n    float _8154 = _8139 - _8153;\n    bool _8156 = _8154 > 0.001000000047497451305389404296875f;\n    bool _8163;\n    if (_8156)\n    {\n        _8163 = _8153 < _8135;\n    }\n    else\n    {\n        _8163 = _8156;\n    }\n    if (_8163)\n    {\n        int param_2 = _8143 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8154.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8189 = fa_env_brdf(param, param_1);\n    float3 _8213 = ((1.0f.xxx - clamp((f0 * _8189.x) + (f90.xxx * _8189.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8213;\n    float _8219 = max(s.thickness, 0.0f);\n    bool _8224 = _8219 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8224)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8219);\n    }\n    bool _8249 = _776_fa_tr_a.w > 1.5f;\n    bool _8255;\n    if (_8249)\n    {\n        _8255 = _776_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8255 = _8249;\n    }\n    bool _8262;\n    if (!_8255)\n    {\n        _8262 = _776_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8262 = _8255;\n    }\n    if (_8262)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8277 = float4(fa_world_pos, 1.0f);\n    float _8282 = dot(_776_fa_ct_vpw, _8277);\n    float2 uv0 = 0.5f.xx;\n    if (_8282 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8300 = float2(dot(_776_fa_ct_vpx, _8277), dot(_776_fa_ct_vpy, _8277)) / _8282.xx;\n        float _8308;\n        if (_776_fa_ct_a.y > 0.5f)\n        {\n            _8308 = (_8300.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8308 = 0.5f - (_8300.y * 0.5f);\n        }\n        uv0 = float2((_8300.x * 0.5f) + 0.5f, _8308);\n    }\n    if (_776_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8329 = fa_xm_size(param_2);\n        float2 _8337 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8329);\n        if (fa_screen_tex.Load(int3(int2(_8337), 0)).w > 0.5f)\n        {\n            int _8357 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8380 = abs(dx) > _8357;\n                    bool _8388;\n                    if (!_8380)\n                    {\n                        _8388 = abs(dy) > _8357;\n                    }\n                    else\n                    {\n                        _8388 = _8380;\n                    }\n                    if (_8388)\n                    {\n                        continue;\n                    }\n                    float4 _8409 = fa_screen_tex.Load(int3(int2(clamp(_8337 + float2(float(dx), float(dy)), 0.0f.xx, _8329 - 1.0f.xx)), 0));\n                    if (_8409.w > 0.5f)\n                    {\n                        acc += _8409.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8213 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8224)\n    {\n        float4 _8457 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8219), 1.0f);\n        float _8462 = dot(_776_fa_ct_vpw, _8457);\n        uv = 0.5f.xx;\n        if (_8462 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8479 = float2(dot(_776_fa_ct_vpx, _8457), dot(_776_fa_ct_vpy, _8457)) / _8462.xx;\n            float _8487;\n            if (_776_fa_ct_a.y > 0.5f)\n            {\n                _8487 = (_8479.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8487 = 0.5f - (_8479.y * 0.5f);\n            }\n            uv = float2((_8479.x * 0.5f) + 0.5f, _8487);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_776_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2640_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2640_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4924 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4927;\n            if (_4924 == 0)\n            {\n                _4927 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4935;\n                if (_4924 == 1)\n                {\n                    _4935 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4943;\n                    if (_4924 == 2)\n                    {\n                        _4943 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4951;\n                        if (_4924 == 3)\n                        {\n                            _4951 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4961 = (_4924 == 4).xxx;\n                            _4951 = float3(_4961.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4961.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4961.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4943 = _4951;\n                    }\n                    _4935 = _4943;\n                }\n                _4927 = _4935;\n            }\n            paint = lerp(_4927, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4983 = int(_2640_fa_shadow_cfg.x + 0.5f);\n    float _4993 = dot(world - _2640_fa_shadow_eye.xyz, _2640_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4996 = _4983 > 0;\n    bool _5005;\n    if (_4996)\n    {\n        int param = _4983 - 1;\n        _5005 = _4993 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5005 = _4996;\n    }\n    if (_5005)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5009 = _4983 > 1;\n        bool _5016;\n        if (_5009)\n        {\n            _5016 = _4993 > _2640_fa_shadow_split.x;\n        }\n        else\n        {\n            _5016 = _5009;\n        }\n        if (_5016)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5020 = _4983 > 2;\n        bool _5027;\n        if (_5020)\n        {\n            _5027 = _4993 > _2640_fa_shadow_split.y;\n        }\n        else\n        {\n            _5027 = _5020;\n        }\n        if (_5027)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5031 = _4983 > 3;\n        bool _5038;\n        if (_5031)\n        {\n            _5038 = _4993 > _2640_fa_shadow_split.z;\n        }\n        else\n        {\n            _5038 = _5031;\n        }\n        if (_5038)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_776_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _12610 = int(fa_pv_info.x + 0.5f);\n    float3 _12614;\n    if (_12610 == 0)\n    {\n        _12614 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _12621;\n        if (_12610 == 1)\n        {\n            _12621 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _12631 = (_12610 == 2).xxx;\n            _12621 = float3(_12631.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _12631.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _12631.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _12614 = _12621;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _12614 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9883 = int2(frag) & int2(3, 3);\n    int _9886 = _9883.x;\n    int _9889 = _9883.y;\n    int _9890 = _9889 & 1;\n    int _9903 = _9889 >> 1;\n    return (float((4 * ((2 * ((_9886 & 1) ^ _9890)) + _9890)) + ((2 * ((_9886 >> 1) ^ _9903)) + _9903)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9926 = _776_fa_retro.z > 0.5f;\n    if (_9926)\n    {\n        float3 param = c;\n        float3 _9931 = fa_linear_to_srgb(param);\n        c = _9931;\n    }\n    float _9936 = exp2(_776_fa_retro.x) - 1.0f;\n    float _9941;\n    if (_776_fa_retro.y > 0.5f)\n    {\n        float _9951;\n        if (gl_FragCoord.x >= _776_fa_stereo_px.x)\n        {\n            _9951 = _776_fa_stereo_px.x;\n        }\n        else\n        {\n            _9951 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9951, 0.0f);\n        _9941 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9941 = 0.5f;\n    }\n    c = floor((c * _9936) + _9941.xxx) / _9936.xxx;\n    if (_9926)\n    {\n        float3 param_2 = c;\n        float3 _9981 = fa_srgb_to_linear(param_2);\n        c = _9981;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13788 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13788 = -_13788;\n    }\n    float2 param = fa_uv;\n    float2 _12863 = fa_retro_uv(param);\n    bool _12870 = _776_fa_stereo_px.x > 0.0f;\n    bool _12878;\n    if (_12870)\n    {\n        _12878 = gl_FragCoord.x >= _776_fa_stereo_px.x;\n    }\n    else\n    {\n        _12878 = _12870;\n    }\n    float4 _12879;\n    if (_12878)\n    {\n        _12879 = _776_fa_camera_pos_r;\n    }\n    else\n    {\n        _12879 = _776_fa_camera_pos;\n    }\n    float3 _12891 = normalize(_12879.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13801 = { fa_world_pos, _13788, fa_world_tangent, _12863, fa_vertex_color, _12891, gl_FrontFacing };\n    SurfaceInput param_2 = _13801;\n    Surface _12899 = fa_standard_surface(param_2);\n    float3 _13819 = _12899.albedo;\n    float _13820 = _12899.alpha;\n    float3 _13821 = _12899.normal;\n    float _13822 = _12899.metallic;\n    float _13823 = _12899.roughness;\n    float _13824 = _12899.occlusion;\n    float3 _13825 = _12899.emission;\n    float _13826 = _12899.clearcoat;\n    float _13827 = _12899.clearcoat_roughness;\n    float3 _13828 = _12899.sheen_color;\n    float _13829 = _12899.sheen_roughness;\n    float _13830 = _12899.anisotropy;\n    float _13831 = _12899.anisotropy_rotation;\n    float _13832 = _12899.specular;\n    float _13833 = _12899.ior;\n    float3 _13834 = _12899.specular_color;\n    float _13835 = _12899.transmission;\n    float _13836 = _12899.thickness;\n    float3 _13837 = _12899.attenuation_color;\n    float _13838 = _12899.attenuation_distance;\n    float _13839 = _12899.hair;\n    float _13840 = _12899.hair_shift;\n    float _13841 = _12899.hair_secondary_shift;\n    float3 _13842 = _12899.hair_secondary_color;\n    float _13843 = _12899.hair_wrap;\n    float2 _13844 = _12899.hair_flow;\n    SurfaceInput _13809 = { fa_world_pos, _13788, fa_world_tangent, _12863, fa_vertex_color, _12891, gl_FrontFacing };\n    SurfaceInput param_3 = _13809;\n    Surface param_4 = _12899;\n    surface(param_3, param_4);\n    _13819 = param_4.albedo;\n    _13820 = param_4.alpha;\n    _13821 = param_4.normal;\n    _13822 = param_4.metallic;\n    _13823 = param_4.roughness;\n    _13824 = param_4.occlusion;\n    _13825 = param_4.emission;\n    _13826 = param_4.clearcoat;\n    _13827 = param_4.clearcoat_roughness;\n    _13828 = param_4.sheen_color;\n    _13829 = param_4.sheen_roughness;\n    _13830 = param_4.anisotropy;\n    _13831 = param_4.anisotropy_rotation;\n    _13832 = param_4.specular;\n    _13833 = param_4.ior;\n    _13834 = param_4.specular_color;\n    _13835 = param_4.transmission;\n    _13836 = param_4.thickness;\n    _13837 = param_4.attenuation_color;\n    _13838 = param_4.attenuation_distance;\n    _13839 = param_4.hair;\n    _13840 = param_4.hair_shift;\n    _13841 = param_4.hair_secondary_shift;\n    _13842 = param_4.hair_secondary_color;\n    _13843 = param_4.hair_wrap;\n    _13844 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13788;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13819 = param_7;\n    _13821 = param_8;\n    if (_776_fa_emissive.w < 0.5f)\n    {\n        Surface _13950 = { _13819, _13820, _13821, _13822, _13823, _13824, _13825, _13826, _13827, _13828, _13829, _13830, _13831, _13832, _13833, _13834, _13835, _13836, _13837, _13838, _13839, _13840, _13841, _13842, _13843, _13844 };\n        Surface param_9 = _13950;\n        float3 param_10 = _13788;\n        fa_apply_weather(param_9, param_10);\n        _13819 = param_9.albedo;\n        _13820 = param_9.alpha;\n        _13821 = param_9.normal;\n        _13822 = param_9.metallic;\n        _13823 = param_9.roughness;\n        _13824 = param_9.occlusion;\n        _13825 = param_9.emission;\n        _13826 = param_9.clearcoat;\n        _13827 = param_9.clearcoat_roughness;\n        _13828 = param_9.sheen_color;\n        _13829 = param_9.sheen_roughness;\n        _13830 = param_9.anisotropy;\n        _13831 = param_9.anisotropy_rotation;\n        _13832 = param_9.specular;\n        _13833 = param_9.ior;\n        _13834 = param_9.specular_color;\n        _13835 = param_9.transmission;\n        _13836 = param_9.thickness;\n        _13837 = param_9.attenuation_color;\n        _13838 = param_9.attenuation_distance;\n        _13839 = param_9.hair;\n        _13840 = param_9.hair_shift;\n        _13841 = param_9.hair_secondary_shift;\n        _13842 = param_9.hair_secondary_color;\n        _13843 = param_9.hair_wrap;\n        _13844 = param_9.hair_flow;\n    }\n    float param_11 = _13820;\n    float _12938 = fa_alpha_clip(param_11);\n    _13820 = _12938;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_776_fa_emissive.w > 0.5f)\n    {\n        result = _13819;\n    }\n    else\n    {\n        float3 _12957 = normalize(_13821);\n        bool _12963 = _776_fa_gi_px.z > 0.5f;\n        bool _12969;\n        if (_12963)\n        {\n            _12969 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _12969 = _12963;\n        }\n        if (_12969)\n        {\n            float3 param_12 = _12957;\n            float3 param_13 = _12891;\n            fa_pv_apply(param_12, param_13);\n        }\n        float _12980 = clamp(_13822, 0.0f, 1.0f);\n        float _12984 = clamp(_13823, 0.0500000007450580596923828125f, 1.0f);\n        float _12988 = _12984 * _12984;\n        float _12992 = _12988 * _12988;\n        float _12997 = max(dot(_12957, _12891), 9.9999997473787516355514526367188e-05f);\n        float _13003 = 1.0f - _12980;\n        float _13004 = clamp(_13835, 0.0f, 1.0f) * _13003;\n        float3 _13013 = (_13819 * _13003) * (1.0f - _13004);\n        float3 _13020 = lerp(0.039999999105930328369140625f.xxx, _13819, _12980.xxx);\n        float3 f0 = _13020;\n        SurfaceInput _13817 = { fa_world_pos, _13788, fa_world_tangent, _12863, fa_vertex_color, _12891, gl_FrontFacing };\n        SurfaceInput param_14 = _13817;\n        Surface _14003 = { _13819, _13820, _13821, _13822, _13823, _13824, _13825, _13826, _13827, _13828, _13829, _13830, _13831, _13832, _13833, _13834, _13835, _13836, _13837, _13838, _13839, _13840, _13841, _13842, _13843, _13844 };\n        Surface param_15 = _14003;\n        float3 param_16 = _12957;\n        float3 param_17 = _12891;\n        float param_18 = _12980;\n        float param_19 = _12984;\n        float3 param_20 = _13020;\n        FaLayers _13036 = fa_layers_setup(param_14, param_15, param_16, param_17, param_18, param_19, param_20);\n        f0 = param_20;\n        float3 param_21 = _12957;\n        float3 lit = (fa_indirect_diffuse(param_21) * _13013) * _13824;\n        if (_13036.on)\n        {\n            lit *= _13036.base_scale;\n        }\n        int _13058 = fa_cl_ndir + fa_cl_local;\n        float3 _13111;\n        float _13182;\n        for (int ln = 0; ln < _13058; ln++)\n        {\n            int param_22 = ln;\n            int _13071 = fa_cl_light(param_22);\n            int param_23 = _13071;\n            if (fa_baked_keep(param_23) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _13788;\n            bool _13084 = _776_fa_leaf_a.x > 0.0f;\n            bool _13091;\n            if (_13084)\n            {\n                int param_24 = _13071;\n                _13091 = fa_light_type(param_24) < 2.5f;\n            }\n            else\n            {\n                _13091 = _13084;\n            }\n            if (_13091)\n            {\n                int param_25 = _13071;\n                float3 param_26 = fa_world_pos;\n                float3 param_27 = _13788;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _13110;\n            if (_13036.on)\n            {\n                _13110 = _13036.coat > 0.0f;\n            }\n            else\n            {\n                _13110 = _13036.on;\n            }\n            if (_13110)\n            {\n                _13111 = _13036.nc;\n            }\n            else\n            {\n                _13111 = _12957;\n            }\n            bool _13131;\n            if (!_13084)\n            {\n                _13131 = _13036.on && _13036.hair_on;\n            }\n            else\n            {\n                _13131 = _13084;\n            }\n            int param_28 = _13071;\n            float3 param_29 = fa_world_pos;\n            float3 param_30 = sgn;\n            float3 param_31 = _12957;\n            float3 param_32 = _13111;\n            bool param_33 = _13131;\n            LightSample _13146 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _13153 = dot(_12957, _13146.direction);\n            float _13154 = max(_13153, 0.0f);\n            float _13160 = _13146.attenuation * _13146.shadow;\n            float3 _13165 = normalize(_13146.direction + _12891);\n            float _13170 = max(dot(_12957, _13165), 0.0f);\n            float _13175 = max(dot(_12891, _13165), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_13036.on)\n                {\n                    _13182 = _13036.f90;\n                }\n                else\n                {\n                    _13182 = 1.0f;\n                }\n                int param_34 = _13071;\n                float3 param_35 = fa_world_pos;\n                float3 param_36 = _12957;\n                float3 param_37 = _12891;\n                float3 param_38 = _13013;\n                float3 param_39 = f0;\n                float param_40 = _13182;\n                float param_41 = _12984;\n                float param_42 = _12997;\n                float param_43 = _13160;\n                float3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_13036.on)\n                {\n                    FaLayers param_44 = _13036;\n                    float3 param_45 = area;\n                    int param_46 = _13071;\n                    float3 param_47 = _12957;\n                    float3 param_48 = _12891;\n                    float3 param_49 = _13146.direction;\n                    float param_50 = _12997;\n                    float param_51 = _13160;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_13036.on)\n                {\n                    FaLayers param_52 = _13036;\n                    float3 param_53 = _13013;\n                    float3 param_54 = f0;\n                    float3 param_55 = _12957;\n                    float3 param_56 = _12891;\n                    float3 param_57 = _13146.direction;\n                    float3 param_58 = _13165;\n                    float param_59 = _13154;\n                    float param_60 = _12997;\n                    float param_61 = _13170;\n                    float param_62 = _13175;\n                    float param_63 = _12988;\n                    float param_64 = _12992;\n                    int param_65 = _13071;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _13160));\n                }\n                else\n                {\n                    float _13284 = ((_13170 * _13170) * (_12992 - 1.0f)) + 1.0f;\n                    int param_66 = _13071;\n                    lit += (((_13013 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13175, 5.0f))) * (((_12992 / ((3.1415927410125732421875f * _13284) * _13284)) * (0.5f / max(lerp((2.0f * _13154) * _12997, _13154 + _12997, _12988), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13154))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_13154 * _13160));\n                }\n            }\n            if (_13084 && (!fa_light_is_area))\n            {\n                float _13352 = clamp(-_13153, 0.0f, 1.0f);\n                if (_13352 > 0.0f)\n                {\n                    int param_67 = _13071;\n                    lit += (((_13013 * _776_fa_leaf_b.xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_13160 * _13352) * pow(clamp(dot(_12891, -_13146.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _776_fa_leaf_a.y)) * _776_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_68 = _13036;\n        float3 param_69 = _12957;\n        float3 param_70 = _12891;\n        float3 param_71 = f0;\n        float param_72 = _12984;\n        float param_73 = _13824;\n        float3 param_74 = _12957;\n        float param_75 = _12984;\n        lit += (fa_layers_ibl(param_68, param_69, param_70, param_71, param_72, param_73) * fa_pv_reflect(param_74, param_75));\n        if (_13004 > 0.0f)\n        {\n            float _13419;\n            if (_13036.on)\n            {\n                _13419 = _13036.f90;\n            }\n            else\n            {\n                _13419 = 1.0f;\n            }\n            float _13427;\n            if (_13036.on)\n            {\n                _13427 = _13036.base_scale;\n            }\n            else\n            {\n                _13427 = 1.0f;\n            }\n            Surface _14030 = { _13819, _13820, _13821, _13822, _13823, _13824, _13825, _13826, _13827, _13828, _13829, _13830, _13831, _13832, _13833, _13834, _13835, _13836, _13837, _13838, _13839, _13840, _13841, _13842, _13843, _13844 };\n            Surface param_76 = _14030;\n            float3 param_77 = _12957;\n            float3 param_78 = _12891;\n            float param_79 = _12984;\n            float3 param_80 = f0;\n            float param_81 = _13419;\n            float param_82 = _13427;\n            float param_83 = _13004;\n            float param_84 = fa_tr_blend;\n            float3 _13451 = fa_transmitted(param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83, param_84);\n            fa_tr_blend = param_84;\n            lit += _13451;\n        }\n        result = lit;\n    }\n    float3 _13458 = result;\n    float3 _13459 = _13458 + _13825;\n    result = _13459;\n    float3 param_85 = _13459;\n    float3 param_86 = fa_world_pos;\n    float3 _13465 = fa_shadow_debug(param_85, param_86);\n    result = _13465;\n    float3 param_87 = _13465;\n    result = fa_pv_debug(param_87);\n    bool _13471 = _776_fa_fog.w > 0.0f;\n    bool _13478;\n    if (!_13471)\n    {\n        _13478 = _776_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13478 = _13471;\n    }\n    if (_13478)\n    {\n        bool _13494;\n        if (_12870)\n        {\n            _13494 = gl_FragCoord.x >= _776_fa_stereo_px.x;\n        }\n        else\n        {\n            _13494 = _12870;\n        }\n        float4 _13495;\n        if (_13494)\n        {\n            _13495 = _776_fa_camera_pos_r;\n        }\n        else\n        {\n            _13495 = _776_fa_camera_pos;\n        }\n        float3 _13505 = fa_world_pos - _13495.xyz;\n        float _13511 = dot(_13505, _776_fa_fog_c.xyz);\n        bool _13515 = _776_fa_fog_c.w > 0.5f;\n        float _13516;\n        if (_13515)\n        {\n            _13516 = _13511;\n        }\n        else\n        {\n            _13516 = length(_13505);\n        }\n        float _13528 = _13516 - _776_fa_fog_b.x;\n        if (_13528 > 0.0f)\n        {\n            float _13537 = _776_fa_fog.w * _13528;\n            float tau = _13537 * _13537;\n            if (_776_fa_fog_b.y > 0.0f)\n            {\n                float _13553;\n                if (_13515)\n                {\n                    _13553 = fa_world_pos.y - (_776_fa_fog_c.y * _13511);\n                }\n                else\n                {\n                    bool _13573;\n                    if (_12870)\n                    {\n                        _13573 = gl_FragCoord.x >= _776_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13573 = _12870;\n                    }\n                    float4 _13574;\n                    if (_13573)\n                    {\n                        _13574 = _776_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13574 = _776_fa_camera_pos;\n                    }\n                    _13553 = _13574.y;\n                }\n                float _13593 = lerp(_13553, fa_world_pos.y, clamp(_776_fa_fog_b.x / _13516, 0.0f, 1.0f));\n                float _13597 = fa_world_pos.y - _13593;\n                float _13602 = _13593 - _776_fa_fog_b.z;\n                float _13607 = fa_world_pos.y - _776_fa_fog_b.z;\n                bool _13610 = _13602 <= 0.0f;\n                bool _13611 = !_13610;\n                bool _13617;\n                if (_13611)\n                {\n                    _13617 = _776_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13617 = _13610;\n                }\n                float _13618;\n                if (_13617)\n                {\n                    _13618 = _776_fa_fog_b.y;\n                }\n                else\n                {\n                    _13618 = _776_fa_fog_b.y * exp(-min(_776_fa_fog_b.w * _13602, 80.0f));\n                }\n                bool _13645;\n                if (_13611)\n                {\n                    _13645 = _776_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13645 = _13610;\n                }\n                float _13646;\n                if (_13645)\n                {\n                    _13646 = _776_fa_fog_b.y * _13602;\n                }\n                else\n                {\n                    _13646 = (_776_fa_fog_b.y * (1.0f - exp(-min(_776_fa_fog_b.w * _13602, 80.0f)))) / _776_fa_fog_b.w;\n                }\n                bool _13671 = _13607 <= 0.0f;\n                bool _13678;\n                if (!_13671)\n                {\n                    _13678 = _776_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13678 = _13671;\n                }\n                float _13679;\n                if (_13678)\n                {\n                    _13679 = _776_fa_fog_b.y * _13607;\n                }\n                else\n                {\n                    _13679 = (_776_fa_fog_b.y * (1.0f - exp(-min(_776_fa_fog_b.w * _13607, 80.0f)))) / _776_fa_fog_b.w;\n                }\n                float _13706;\n                if (abs(_13597) < 0.001000000047497451305389404296875f)\n                {\n                    _13706 = _13618;\n                }\n                else\n                {\n                    _13706 = (_13679 - _13646) / _13597;\n                }\n                tau += (_13528 * max(_13706, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_776_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13516 - _776_fa_retro_b.x) / max(_776_fa_retro_b.y - _776_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _776_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13759 = 1.0f - fa_tr_blend;\n        result /= _13759.xxx;\n        _13820 *= _13759;\n    }\n    if (_776_fa_retro.x > 0.0f)\n    {\n        float3 param_88 = result;\n        float3 _13776 = fa_retro_depth(param_88);\n        result = _13776;\n    }\n    fa_frag_color = float4(result, _13820);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_776",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2640",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9805",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_776",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2640",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9805",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_776",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2640",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9805",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_776",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2640",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9805",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _159_fa_camera_pos : packoffset(c0);\n    float4 _159_fa_ambient : packoffset(c1);\n    float4 _159_fa_base_color : packoffset(c2);\n    float4 _159_fa_emissive : packoffset(c3);\n    float4 _159_fa_model_emissive : packoffset(c4);\n    float4 _159_fa_pbr : packoffset(c5);\n    float4 _159_fa_maps : packoffset(c6);\n    float4 _159_fa_fog : packoffset(c7);\n    float4 _159_fa_fog_b : packoffset(c8);\n    float4 _159_fa_fog_c : packoffset(c9);\n    float4 _159_fa_counts : packoffset(c10);\n    float4 _159_fa_env_sky : packoffset(c11);\n    float4 _159_fa_env_horizon : packoffset(c12);\n    float4 _159_fa_time : packoffset(c13);\n    float4 _159_fa_cl_vpx : packoffset(c14);\n    float4 _159_fa_cl_vpy : packoffset(c15);\n    float4 _159_fa_cl_vpw : packoffset(c16);\n    float4 _159_fa_cl_fwd : packoffset(c17);\n    float4 _159_fa_cl_grid : packoffset(c18);\n    float4 _159_fa_cl_info : packoffset(c19);\n    float4 _159_fa_layers_a : packoffset(c20);\n    float4 _159_fa_layers_b : packoffset(c21);\n    float4 _159_fa_layers_c : packoffset(c22);\n    float4 _159_fa_layers_d : packoffset(c23);\n    float4 _159_fa_ct_a : packoffset(c24);\n    float4 _159_fa_ct_b : packoffset(c25);\n    float4 _159_fa_ct_vpx : packoffset(c26);\n    float4 _159_fa_ct_vpy : packoffset(c27);\n    float4 _159_fa_ct_vpw : packoffset(c28);\n    float4 _159_fa_ct_fwd : packoffset(c29);\n    float4 _159_fa_tr_a : packoffset(c30);\n    float4 _159_fa_tr_b : packoffset(c31);\n    float4 _159_fa_probe_sh[9] : packoffset(c32);\n    float4 _159_fa_atlas : packoffset(c41);\n    float4 _159_fa_rpa_tile : packoffset(c42);\n    float4 _159_fa_rpa_pos : packoffset(c43);\n    float4 _159_fa_rpa_bx : packoffset(c44);\n    float4 _159_fa_rpa_by : packoffset(c45);\n    float4 _159_fa_rpa_bz : packoffset(c46);\n    float4 _159_fa_rpb_tile : packoffset(c47);\n    float4 _159_fa_rpb_pos : packoffset(c48);\n    float4 _159_fa_rpb_bx : packoffset(c49);\n    float4 _159_fa_rpb_by : packoffset(c50);\n    float4 _159_fa_rpb_bz : packoffset(c51);\n    float4 _159_fa_gi : packoffset(c52);\n    float4 _159_fa_gi_px : packoffset(c53);\n    float4 _159_fa_retro : packoffset(c54);\n    float4 _159_fa_retro_b : packoffset(c55);\n    float4 _159_fa_layers_e : packoffset(c56);\n    float4 _159_fa_layers_f : packoffset(c57);\n    float4 _159_fa_leaf_a : packoffset(c58);\n    float4 _159_fa_leaf_b : packoffset(c59);\n    float4 _159_fa_weather : packoffset(c60);\n    float4 _159_fa_weather2 : packoffset(c61);\n    float4 _159_fa_weather3 : packoffset(c62);\n    float4 _159_fa_weather4 : packoffset(c63);\n    float4 _159_fa_camera_pos_r : packoffset(c64);\n    float4 _159_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _232_alphaCutoff : packoffset(c0);\n    float _232_fa_pad0 : packoffset(c0.y);\n    float _232_fa_pad1 : packoffset(c0.z);\n    float _232_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _308;\n    if (_159_fa_retro_b.z > 0.5f)\n    {\n        _308 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _308 = uv;\n    }\n    return _308;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _291 = fa_linear_to_srgb(param);\n        c = _291;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _300 = fa_srgb_to_linear(param_1);\n            c = _300;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _80;\n    if (i.front_facing)\n    {\n        _80 = i.world_normal;\n    }\n    else\n    {\n        _80 = -i.world_normal;\n    }\n    float3 _105 = normalize(i.world_tangent.xyz - (_80 * dot(_80, i.world_tangent.xyz)));\n    float3 _133 = normalize(((_105 * m.x) + ((cross(_80, _105) * i.world_tangent.w) * m.y)) + (_80 * m.z));\n    float3 _136;\n    if (i.front_facing)\n    {\n        _136 = _133;\n    }\n    else\n    {\n        _136 = -_133;\n    }\n    return _136;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w);\n    float param = _159_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _352 = fa_tex_fix(param_2, param_3);\n    float4 _1067 = base_t;\n    _1067.x = _352.x;\n    _1067.y = _352.y;\n    _1067.z = _352.z;\n    base_t = _1067;\n    float4 _368 = (_1067 * _159_fa_base_color) * i.vertex_color;\n    float3 _1010 = i.world_normal;\n    float2 _1033 = 0.0f.xx;\n    if (_159_fa_maps.z > 0.5f)\n    {\n        float param_4 = _159_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _406 = fa_tex_fix(param_6, param_7);\n        float3 m = (_406 * 2.0f) - 1.0f.xxx;\n        bool _413 = _159_fa_layers_f.w > 0.5f;\n        bool _420;\n        if (_413)\n        {\n            _420 = _159_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _420 = _413;\n        }\n        if (_420)\n        {\n            _1033 = m.xy;\n        }\n        else\n        {\n            float3 _429 = m;\n            float2 _431 = _429.xy * _159_fa_maps.x;\n            float3 _1075 = _429;\n            _1075.x = _431.x;\n            _1075.y = _431.y;\n            m = _1075;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1075;\n            _1010 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w);\n    float param_10 = _159_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _462 = fa_tex_fix(param_12, param_13);\n    float4 _1078 = mrt;\n    _1078.x = _462.x;\n    _1078.y = _462.y;\n    _1078.z = _462.z;\n    mrt = _1078;\n    float4 _494 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w);\n    float param_14 = _159_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _494.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _506 = fa_tex_fix(param_16, param_17);\n    float param_18 = _159_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _159_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _538 = fa_tex_fix(param_20, param_21);\n    float _1015 = _159_fa_layers_a.x;\n    float _1016 = _159_fa_layers_a.y;\n    float _1019 = _159_fa_layers_a.z;\n    float _1018 = _159_fa_layers_b.w;\n    float _1021 = _159_fa_layers_c.x;\n    if (_159_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_159_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1015 *= _506.y;\n            _1016 *= _506.z;\n            _1018 *= _494.w;\n        }\n        if (_159_fa_layers_c.z > 1.5f)\n        {\n            _1019 *= mrt.x;\n            _1021 *= mrt.w;\n        }\n    }\n    Surface _1060 = { _368.xyz, _368.w, _1010, clamp(_159_fa_pbr.x * _462.z, 0.0f, 1.0f), clamp(_159_fa_pbr.y * _462.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_159_fa_maps.y * (_506.x - 1.0f)), _159_fa_emissive.xyz + (_159_fa_model_emissive.xyz * _538), _1015, _1016, _159_fa_layers_b.xyz, _1018, _1019, _159_fa_layers_a.w, _1021, _159_fa_layers_c.y, _159_fa_layers_d.xyz, _159_fa_tr_a.x, _159_fa_tr_a.y, _159_fa_tr_b.xyz, _159_fa_tr_a.z, _159_fa_layers_e.x, _159_fa_layers_e.y, _159_fa_layers_e.z, _159_fa_layers_f.xyz, _159_fa_layers_e.w, _1033 };\n    return _1060;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _232_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _165;\n    if (gl_FragCoord.x >= _159_fa_stereo_px.x)\n    {\n        _165 = _159_fa_stereo_px.x;\n    }\n    else\n    {\n        _165 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_165, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_159_fa_gi.w != 0.0f)\n    {\n        float _193 = fa_dither_noise();\n        bool _196;\n        if (_159_fa_gi.w > 0.0f)\n        {\n            _196 = _193 >= _159_fa_gi.w;\n        }\n        else\n        {\n            _196 = _193 < (-_159_fa_gi.w);\n        }\n        if (_196)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _881 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _881 = -_881;\n    }\n    float2 param = fa_uv;\n    float2 _708 = fa_retro_uv(param);\n    bool _715 = _159_fa_stereo_px.x > 0.0f;\n    bool _723;\n    if (_715)\n    {\n        _723 = gl_FragCoord.x >= _159_fa_stereo_px.x;\n    }\n    else\n    {\n        _723 = _715;\n    }\n    float4 _724;\n    if (_723)\n    {\n        _724 = _159_fa_camera_pos_r;\n    }\n    else\n    {\n        _724 = _159_fa_camera_pos;\n    }\n    float3 _737 = normalize(_724.xyz - fa_world_pos);\n    SurfaceInput _894 = { fa_world_pos, _881, fa_world_tangent, _708, fa_vertex_color, _737, gl_FrontFacing };\n    SurfaceInput param_1 = _894;\n    Surface _742 = fa_standard_surface(param_1);\n    float3 _905 = _742.normal;\n    SurfaceInput _902 = { fa_world_pos, _881, fa_world_tangent, _708, fa_vertex_color, _737, gl_FrontFacing };\n    SurfaceInput param_2 = _902;\n    Surface param_3 = _742;\n    surface(param_2, param_3);\n    _905 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _752 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _758 = normalize(_905);\n    float3 _773 = normalize(float3(dot(fa_pre_r0, _758), dot(fa_pre_r1, _758), dot(fa_pre_r2, _758)));\n    float _785 = _773.z;\n    float2 e = _773.xy / ((abs(_773.x) + abs(_773.y)) + abs(_785)).xx;\n    if (_785 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _828 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _835;\n    if (_828)\n    {\n        _835 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _835 = _828;\n    }\n    if (_835)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_159",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_232",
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
          },
          {
            "slot": 5,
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_159",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_232",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_159",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_232",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_159",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_232",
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
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n    float4 _162_fa_wind_a : packoffset(c14);\n    float4 _162_fa_wind_b : packoffset(c15);\n    row_major float4x4 _162_fa_view_proj_r : packoffset(c16);\n    float4 _162_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _330 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _330;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _313 = _264.world_pos;\n    fa_world_pos = _313;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mul(float4(_313, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _232_fa_camera_pos : packoffset(c0);\n    float4 _232_fa_ambient : packoffset(c1);\n    float4 _232_fa_base_color : packoffset(c2);\n    float4 _232_fa_emissive : packoffset(c3);\n    float4 _232_fa_model_emissive : packoffset(c4);\n    float4 _232_fa_pbr : packoffset(c5);\n    float4 _232_fa_maps : packoffset(c6);\n    float4 _232_fa_fog : packoffset(c7);\n    float4 _232_fa_fog_b : packoffset(c8);\n    float4 _232_fa_fog_c : packoffset(c9);\n    float4 _232_fa_counts : packoffset(c10);\n    float4 _232_fa_env_sky : packoffset(c11);\n    float4 _232_fa_env_horizon : packoffset(c12);\n    float4 _232_fa_time : packoffset(c13);\n    float4 _232_fa_cl_vpx : packoffset(c14);\n    float4 _232_fa_cl_vpy : packoffset(c15);\n    float4 _232_fa_cl_vpw : packoffset(c16);\n    float4 _232_fa_cl_fwd : packoffset(c17);\n    float4 _232_fa_cl_grid : packoffset(c18);\n    float4 _232_fa_cl_info : packoffset(c19);\n    float4 _232_fa_layers_a : packoffset(c20);\n    float4 _232_fa_layers_b : packoffset(c21);\n    float4 _232_fa_layers_c : packoffset(c22);\n    float4 _232_fa_layers_d : packoffset(c23);\n    float4 _232_fa_ct_a : packoffset(c24);\n    float4 _232_fa_ct_b : packoffset(c25);\n    float4 _232_fa_ct_vpx : packoffset(c26);\n    float4 _232_fa_ct_vpy : packoffset(c27);\n    float4 _232_fa_ct_vpw : packoffset(c28);\n    float4 _232_fa_ct_fwd : packoffset(c29);\n    float4 _232_fa_tr_a : packoffset(c30);\n    float4 _232_fa_tr_b : packoffset(c31);\n    float4 _232_fa_probe_sh[9] : packoffset(c32);\n    float4 _232_fa_atlas : packoffset(c41);\n    float4 _232_fa_rpa_tile : packoffset(c42);\n    float4 _232_fa_rpa_pos : packoffset(c43);\n    float4 _232_fa_rpa_bx : packoffset(c44);\n    float4 _232_fa_rpa_by : packoffset(c45);\n    float4 _232_fa_rpa_bz : packoffset(c46);\n    float4 _232_fa_rpb_tile : packoffset(c47);\n    float4 _232_fa_rpb_pos : packoffset(c48);\n    float4 _232_fa_rpb_bx : packoffset(c49);\n    float4 _232_fa_rpb_by : packoffset(c50);\n    float4 _232_fa_rpb_bz : packoffset(c51);\n    float4 _232_fa_gi : packoffset(c52);\n    float4 _232_fa_gi_px : packoffset(c53);\n    float4 _232_fa_retro : packoffset(c54);\n    float4 _232_fa_retro_b : packoffset(c55);\n    float4 _232_fa_layers_e : packoffset(c56);\n    float4 _232_fa_layers_f : packoffset(c57);\n    float4 _232_fa_leaf_a : packoffset(c58);\n    float4 _232_fa_leaf_b : packoffset(c59);\n    float4 _232_fa_weather : packoffset(c60);\n    float4 _232_fa_weather2 : packoffset(c61);\n    float4 _232_fa_weather3 : packoffset(c62);\n    float4 _232_fa_weather4 : packoffset(c63);\n    float4 _232_fa_camera_pos_r : packoffset(c64);\n    float4 _232_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _642_alphaCutoff : packoffset(c0);\n    float _642_fa_pad0 : packoffset(c0.y);\n    float _642_fa_pad1 : packoffset(c0.z);\n    float _642_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _197 = fa_linear_to_srgb(param);\n        c = _197;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _206 = fa_srgb_to_linear(param_1);\n            c = _206;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _64;\n    if (i.front_facing)\n    {\n        _64 = i.world_normal;\n    }\n    else\n    {\n        _64 = -i.world_normal;\n    }\n    float3 _89 = normalize(i.world_tangent.xyz - (_64 * dot(_64, i.world_tangent.xyz)));\n    float3 _117 = normalize(((_89 * m.x) + ((cross(_64, _89) * i.world_tangent.w) * m.y)) + (_64 * m.z));\n    float3 _120;\n    if (i.front_facing)\n    {\n        _120 = _117;\n    }\n    else\n    {\n        _120 = -_117;\n    }\n    return _120;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w);\n    float param = _232_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _248 = fa_tex_fix(param_2, param_3);\n    float4 _843 = base_t;\n    _843.x = _248.x;\n    _843.y = _248.y;\n    _843.z = _248.z;\n    base_t = _843;\n    float4 _264 = (_843 * _232_fa_base_color) * i.vertex_color;\n    float3 _792 = i.world_normal;\n    float2 _815 = 0.0f.xx;\n    if (_232_fa_maps.z > 0.5f)\n    {\n        float param_4 = _232_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _303 = fa_tex_fix(param_6, param_7);\n        float3 m = (_303 * 2.0f) - 1.0f.xxx;\n        bool _310 = _232_fa_layers_f.w > 0.5f;\n        bool _317;\n        if (_310)\n        {\n            _317 = _232_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _317 = _310;\n        }\n        if (_317)\n        {\n            _815 = m.xy;\n        }\n        else\n        {\n            float3 _326 = m;\n            float2 _328 = _326.xy * _232_fa_maps.x;\n            float3 _851 = _326;\n            _851.x = _328.x;\n            _851.y = _328.y;\n            m = _851;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _851;\n            _792 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w);\n    float param_10 = _232_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _359 = fa_tex_fix(param_12, param_13);\n    float4 _854 = mrt;\n    _854.x = _359.x;\n    _854.y = _359.y;\n    _854.z = _359.z;\n    mrt = _854;\n    float4 _391 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w);\n    float param_14 = _232_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _391.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _403 = fa_tex_fix(param_16, param_17);\n    float param_18 = _232_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _232_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _435 = fa_tex_fix(param_20, param_21);\n    float _797 = _232_fa_layers_a.x;\n    float _798 = _232_fa_layers_a.y;\n    float _801 = _232_fa_layers_a.z;\n    float _800 = _232_fa_layers_b.w;\n    float _803 = _232_fa_layers_c.x;\n    if (_232_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_232_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _797 *= _403.y;\n            _798 *= _403.z;\n            _800 *= _391.w;\n        }\n        if (_232_fa_layers_c.z > 1.5f)\n        {\n            _801 *= mrt.x;\n            _803 *= mrt.w;\n        }\n    }\n    Surface _842 = { _264.xyz, _264.w, _792, clamp(_232_fa_pbr.x * _359.z, 0.0f, 1.0f), clamp(_232_fa_pbr.y * _359.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_232_fa_maps.y * (_403.x - 1.0f)), _232_fa_emissive.xyz + (_232_fa_model_emissive.xyz * _435), _797, _798, _232_fa_layers_b.xyz, _800, _801, _232_fa_layers_a.w, _803, _232_fa_layers_c.y, _232_fa_layers_d.xyz, _232_fa_tr_a.x, _232_fa_tr_a.y, _232_fa_tr_b.xyz, _232_fa_tr_a.z, _232_fa_layers_e.x, _232_fa_layers_e.y, _232_fa_layers_e.z, _232_fa_layers_f.xyz, _232_fa_layers_e.w, _815 };\n    return _842;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _663 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _663 = -_663;\n    }\n    bool _602 = _232_fa_stereo_px.x > 0.0f;\n    bool _612;\n    if (_602)\n    {\n        _612 = gl_FragCoord.x >= _232_fa_stereo_px.x;\n    }\n    else\n    {\n        _612 = _602;\n    }\n    float4 _613;\n    if (_612)\n    {\n        _613 = _232_fa_camera_pos_r;\n    }\n    else\n    {\n        _613 = _232_fa_camera_pos;\n    }\n    float3 _626 = normalize(_613.xyz - fa_world_pos);\n    SurfaceInput _676 = { fa_world_pos, _663, fa_world_tangent, fa_uv, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param = _676;\n    SurfaceInput _684 = { fa_world_pos, _663, fa_world_tangent, fa_uv, fa_vertex_color, _626, gl_FrontFacing };\n    SurfaceInput param_1 = _684;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < _642_alphaCutoff)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_232",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_642",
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
          },
          {
            "slot": 5,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _192_fa_view_proj : packoffset(c0);\n    row_major float4x4 _192_fa_light_vp : packoffset(c4);\n    float4 _192_fa_uv_scale : packoffset(c8);\n    float4 _192_fa_time : packoffset(c9);\n    float4 _192_fa_lm_so : packoffset(c10);\n    float4 _192_fa_retro : packoffset(c11);\n    float4 _192_fa_weather : packoffset(c12);\n    float4 _192_fa_weather2 : packoffset(c13);\n    float4 _192_fa_wind_a : packoffset(c14);\n    float4 _192_fa_wind_b : packoffset(c15);\n    row_major float4x4 _192_fa_view_proj_r : packoffset(c16);\n    float4 _192_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _257_fa_skin_info : packoffset(c0);\n    float4 _257_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(_257_fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexIndex >= _290)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexIndex) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _642 = { mul(float4(position, 1.0f), model).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _642;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _625 = _580.world_pos;\n    fa_world_pos = _625;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mul(float4(_625, 1.0f), _192_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_232",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_642",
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
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _181_fa_view_proj : packoffset(c0);\n    row_major float4x4 _181_fa_light_vp : packoffset(c4);\n    float4 _181_fa_uv_scale : packoffset(c8);\n    float4 _181_fa_time : packoffset(c9);\n    float4 _181_fa_lm_so : packoffset(c10);\n    float4 _181_fa_retro : packoffset(c11);\n    float4 _181_fa_weather : packoffset(c12);\n    float4 _181_fa_weather2 : packoffset(c13);\n    float4 _181_fa_wind_a : packoffset(c14);\n    float4 _181_fa_wind_b : packoffset(c15);\n    row_major float4x4 _181_fa_view_proj_r : packoffset(c16);\n    float4 _181_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _268_fa_skin_info : packoffset(c0);\n    float4 _268_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_268_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _282 = int(_268_fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = asfloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0f) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0f)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0f))\n        {\n            float4 _415 = total.xxxx;\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _628 = { mul(float4(position, 1.0f), model).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _628;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_543, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _611 = _566.world_pos;\n    fa_world_pos = _611;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    gl_Position = mul(float4(_611, 1.0f), _181_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_232",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_642",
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
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _207_fa_view_proj : packoffset(c0);\n    row_major float4x4 _207_fa_light_vp : packoffset(c4);\n    float4 _207_fa_uv_scale : packoffset(c8);\n    float4 _207_fa_time : packoffset(c9);\n    float4 _207_fa_lm_so : packoffset(c10);\n    float4 _207_fa_retro : packoffset(c11);\n    float4 _207_fa_weather : packoffset(c12);\n    float4 _207_fa_weather2 : packoffset(c13);\n    float4 _207_fa_wind_a : packoffset(c14);\n    float4 _207_fa_wind_b : packoffset(c15);\n    row_major float4x4 _207_fa_view_proj_r : packoffset(c16);\n    float4 _207_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _294_fa_skin_info : packoffset(c0);\n    float4 _294_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_294_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _308 = int(_294_fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = asfloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0f) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0f)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0f))\n        {\n            float4 _441 = total.xxxx;\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(_294_fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexIndex >= _549)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexIndex) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _911 = { mul(float4(position, 1.0f), model).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _911;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_810, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _894 = _849.world_pos;\n    fa_world_pos = _894;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    gl_Position = mul(float4(_894, 1.0f), _207_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_232",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_642",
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
    }
  }
}
