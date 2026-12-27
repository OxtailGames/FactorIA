{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6631[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _790_fa_camera_pos : packoffset(c0);\n    float4 _790_fa_ambient : packoffset(c1);\n    float4 _790_fa_base_color : packoffset(c2);\n    float4 _790_fa_emissive : packoffset(c3);\n    float4 _790_fa_model_emissive : packoffset(c4);\n    float4 _790_fa_pbr : packoffset(c5);\n    float4 _790_fa_maps : packoffset(c6);\n    float4 _790_fa_fog : packoffset(c7);\n    float4 _790_fa_fog_b : packoffset(c8);\n    float4 _790_fa_fog_c : packoffset(c9);\n    float4 _790_fa_counts : packoffset(c10);\n    float4 _790_fa_env_sky : packoffset(c11);\n    float4 _790_fa_env_horizon : packoffset(c12);\n    float4 _790_fa_time : packoffset(c13);\n    float4 _790_fa_cl_vpx : packoffset(c14);\n    float4 _790_fa_cl_vpy : packoffset(c15);\n    float4 _790_fa_cl_vpw : packoffset(c16);\n    float4 _790_fa_cl_fwd : packoffset(c17);\n    float4 _790_fa_cl_grid : packoffset(c18);\n    float4 _790_fa_cl_info : packoffset(c19);\n    float4 _790_fa_layers_a : packoffset(c20);\n    float4 _790_fa_layers_b : packoffset(c21);\n    float4 _790_fa_layers_c : packoffset(c22);\n    float4 _790_fa_layers_d : packoffset(c23);\n    float4 _790_fa_ct_a : packoffset(c24);\n    float4 _790_fa_ct_b : packoffset(c25);\n    float4 _790_fa_ct_vpx : packoffset(c26);\n    float4 _790_fa_ct_vpy : packoffset(c27);\n    float4 _790_fa_ct_vpw : packoffset(c28);\n    float4 _790_fa_ct_fwd : packoffset(c29);\n    float4 _790_fa_tr_a : packoffset(c30);\n    float4 _790_fa_tr_b : packoffset(c31);\n    float4 _790_fa_probe_sh[9] : packoffset(c32);\n    float4 _790_fa_atlas : packoffset(c41);\n    float4 _790_fa_rpa_tile : packoffset(c42);\n    float4 _790_fa_rpa_pos : packoffset(c43);\n    float4 _790_fa_rpa_bx : packoffset(c44);\n    float4 _790_fa_rpa_by : packoffset(c45);\n    float4 _790_fa_rpa_bz : packoffset(c46);\n    float4 _790_fa_rpb_tile : packoffset(c47);\n    float4 _790_fa_rpb_pos : packoffset(c48);\n    float4 _790_fa_rpb_bx : packoffset(c49);\n    float4 _790_fa_rpb_by : packoffset(c50);\n    float4 _790_fa_rpb_bz : packoffset(c51);\n    float4 _790_fa_gi : packoffset(c52);\n    float4 _790_fa_gi_px : packoffset(c53);\n    float4 _790_fa_retro : packoffset(c54);\n    float4 _790_fa_retro_b : packoffset(c55);\n    float4 _790_fa_layers_e : packoffset(c56);\n    float4 _790_fa_layers_f : packoffset(c57);\n    float4 _790_fa_leaf_a : packoffset(c58);\n    float4 _790_fa_leaf_b : packoffset(c59);\n    float4 _790_fa_weather : packoffset(c60);\n    float4 _790_fa_weather2 : packoffset(c61);\n    float4 _790_fa_weather3 : packoffset(c62);\n    float4 _790_fa_weather4 : packoffset(c63);\n    float4 _790_fa_camera_pos_r : packoffset(c64);\n    float4 _790_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2654_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2654_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2654_fa_shadow_info[4] : packoffset(c20);\n    float4 _2654_fa_shadow_split : packoffset(c24);\n    float4 _2654_fa_shadow_cfg : packoffset(c25);\n    float4 _2654_fa_shadow_bias : packoffset(c26);\n    float4 _2654_fa_shadow_eye : packoffset(c27);\n    float4 _2654_fa_shadow_fwd : packoffset(c28);\n    float4 _2654_fa_shadow_lcfg : packoffset(c29);\n    float4 _2654_fa_vsm_win[12] : packoffset(c30);\n    float4 _2654_fa_vsm_ax : packoffset(c42);\n    float4 _2654_fa_vsm_ay : packoffset(c43);\n    float4 _2654_fa_vsm_az : packoffset(c44);\n    float4 _2654_fa_vsm_sel : packoffset(c45);\n    float4 _2654_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _9819_alphaCutoff : packoffset(c0);\n    float _9819_fa_pad0 : packoffset(c0.y);\n    float _9819_fa_pad1 : packoffset(c0.z);\n    float _9819_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> mask : register(t6);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9881;\n    if (_790_fa_retro_b.z > 0.5f)\n    {\n        _9881 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9881 = uv;\n    }\n    return _9881;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1920 = _790_fa_cl_info.x < 0.0f;\n    bool _1927;\n    if (!_1920)\n    {\n        _1927 = _790_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1927 = _1920;\n    }\n    bool _1935;\n    if (!_1927)\n    {\n        _1935 = _790_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1935 = _1927;\n    }\n    bool _1942;\n    if (!_1935)\n    {\n        _1942 = _790_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1942 = _1935;\n    }\n    bool _1949;\n    if (!_1942)\n    {\n        _1949 = _790_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1949 = _1942;\n    }\n    if (_1949)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1959 = float4(world_pos, 1.0f);\n    float _1965 = dot(_790_fa_cl_vpw, _1959);\n    if (!(_1965 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1987 = float2(dot(_790_fa_cl_vpx, _1959), dot(_790_fa_cl_vpy, _1959)) / _1965.xx;\n    int _1991 = int(_790_fa_cl_grid.x);\n    int _1995 = int(_790_fa_cl_grid.y);\n    int param = (int(_790_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_790_fa_cl_fwd.xyz, world_pos) + _790_fa_cl_fwd.w, _790_fa_cl_grid.w) / _790_fa_cl_grid.w) * _790_fa_cl_grid.z)), 0, int(_790_fa_cl_info.y) - 1) * _1995) + clamp(int(floor(((_1987.y * 0.5f) + 0.5f) * _790_fa_cl_grid.y)), 0, _1995 - 1)) * _1991)) + clamp(int(floor(((_1987.x * 0.5f) + 0.5f) * _790_fa_cl_grid.x)), 0, _1991 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2071 = fa_cluster_texel(param);\n    return int2(int(_2071.x), int(_2071.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8576 = dot(_790_fa_ct_fwd.xyz, world_pos) + _790_fa_ct_fwd.w;\n    float _8579 = fwidth(_8576);\n    bool _8582 = _790_fa_ct_b.y > 0.5f;\n    bool _8589;\n    if (!_8582)\n    {\n        _8589 = _790_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8589 = _8582;\n    }\n    if (_8589)\n    {\n        fa_rt_slope = min(1.5f * _8579, 0.100000001490116119384765625f * _8576);\n    }\n    fa_cl_ndir = int(_790_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8604 = fa_cluster_lookup(param);\n    fa_cl_slot = _8604.x;\n    fa_cl_local = _8604.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9865 = fa_linear_to_srgb(param);\n        c = _9865;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9873 = fa_srgb_to_linear(param_1);\n            c = _9873;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _714;\n    if (i.front_facing)\n    {\n        _714 = i.world_normal;\n    }\n    else\n    {\n        _714 = -i.world_normal;\n    }\n    float3 _738 = normalize(i.world_tangent.xyz - (_714 * dot(_714, i.world_tangent.xyz)));\n    float3 _765 = normalize(((_738 * m.x) + ((cross(_714, _738) * i.world_tangent.w) * m.y)) + (_714 * m.z));\n    float3 _768;\n    if (i.front_facing)\n    {\n        _768 = _765;\n    }\n    else\n    {\n        _768 = -_765;\n    }\n    return _768;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _790_fa_env_horizon.w);\n    float param = _790_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10027 = fa_tex_fix(param_2, param_3);\n    float4 _14869 = base_t;\n    _14869.x = _10027.x;\n    _14869.y = _10027.y;\n    _14869.z = _10027.z;\n    base_t = _14869;\n    float4 _10041 = (_14869 * _790_fa_base_color) * i.vertex_color;\n    float3 _14542 = i.world_normal;\n    float2 _14565 = 0.0f.xx;\n    if (_790_fa_maps.z > 0.5f)\n    {\n        float param_4 = _790_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _790_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10076 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10076 * 2.0f) - 1.0f.xxx;\n        bool _10083 = _790_fa_layers_f.w > 0.5f;\n        bool _10090;\n        if (_10083)\n        {\n            _10090 = _790_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10090 = _10083;\n        }\n        if (_10090)\n        {\n            _14565 = m.xy;\n        }\n        else\n        {\n            float3 _10099 = m;\n            float2 _10101 = _10099.xy * _790_fa_maps.x;\n            float3 _14877 = _10099;\n            _14877.x = _10101.x;\n            _14877.y = _10101.y;\n            m = _14877;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14877;\n            _14542 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _790_fa_env_horizon.w);\n    float param_10 = _790_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10131 = fa_tex_fix(param_12, param_13);\n    float4 _14880 = mrt;\n    _14880.x = _10131.x;\n    _14880.y = _10131.y;\n    _14880.z = _10131.z;\n    mrt = _14880;\n    float4 _10161 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _790_fa_env_horizon.w);\n    float param_14 = _790_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10161.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10172 = fa_tex_fix(param_16, param_17);\n    float param_18 = _790_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _790_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10204 = fa_tex_fix(param_20, param_21);\n    float _14547 = _790_fa_layers_a.x;\n    float _14548 = _790_fa_layers_a.y;\n    float _14551 = _790_fa_layers_a.z;\n    float _14550 = _790_fa_layers_b.w;\n    float _14553 = _790_fa_layers_c.x;\n    if (_790_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_790_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14547 *= _10172.y;\n            _14548 *= _10172.z;\n            _14550 *= _10161.w;\n        }\n        if (_790_fa_layers_c.z > 1.5f)\n        {\n            _14551 *= mrt.x;\n            _14553 *= mrt.w;\n        }\n    }\n    Surface _14592 = { _10041.xyz, _10041.w, _14542, clamp(_790_fa_pbr.x * _10131.z, 0.0f, 1.0f), clamp(_790_fa_pbr.y * _10131.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_790_fa_maps.y * (_10172.x - 1.0f)), _790_fa_emissive.xyz + (_790_fa_model_emissive.xyz * _10204), _14547, _14548, _790_fa_layers_b.xyz, _14550, _14551, _790_fa_layers_a.w, _14553, _790_fa_layers_c.y, _790_fa_layers_d.xyz, _790_fa_tr_a.x, _790_fa_tr_a.y, _790_fa_tr_b.xyz, _790_fa_tr_a.z, _790_fa_layers_e.x, _790_fa_layers_e.y, _790_fa_layers_e.z, _790_fa_layers_f.xyz, _790_fa_layers_e.w, _14565 };\n    return _14592;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2151 = rect.zw - rect.xy;\n    float2 _2155 = _2151 * atlas;\n    float2 _2159 = ddx * _2155;\n    float2 _2163 = ddy * _2155;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2151), clamp(0.5f * log2(max(max(dot(_2159, _2159), dot(_2163, _2163)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2196 = _790_fa_counts.y < 0.5f;\n    bool _2203;\n    if (!_2196)\n    {\n        _2203 = _790_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2203 = _2196;\n    }\n    if (_2203)\n    {\n        return;\n    }\n    float3 _2209 = ddx(world_pos);\n    float3 _2212 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2216 = fa_cluster_texel(param);\n    int _2220 = int(_2216.w);\n    if (_2220 < 1)\n    {\n        return;\n    }\n    int _2230 = int(_790_fa_counts.y + 0.5f);\n    int param_1 = _2230;\n    float4 _2234 = fa_light_texel(param_1);\n    float2 _2237 = _2234.yz;\n    int _2241 = int(_2234.w);\n    int param_2 = _2230 + 1;\n    float4 _2246 = fa_light_texel(param_2);\n    float _2247 = _2246.x;\n    int _2253 = int(_790_fa_counts.w + 0.5f) - 1;\n    int _2257 = int(_2216.z);\n    float3 _2522;\n    for (int k = 0; k < _2220; k++)\n    {\n        int _2270 = _2257 + k;\n        int param_3 = _2241 + (_2270 >> 2);\n        int _2287 = (_2230 + 2) + (int(fa_light_texel(param_3)[_2270 & 3]) * 7);\n        int param_4 = _2287 + 6;\n        float4 _2292 = fa_light_texel(param_4);\n        if (((int(_2292.w + 0.5f) >> _2253) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2287;\n        float4 _2307 = fa_light_texel(param_5);\n        int param_6 = _2287 + 1;\n        float4 _2312 = fa_light_texel(param_6);\n        int param_7 = _2287 + 2;\n        float4 _2317 = fa_light_texel(param_7);\n        float3 _2320 = _2307.xyz;\n        float _2325 = dot(_2320, world_pos) + _2307.w;\n        float3 _2327 = _2312.xyz;\n        float _2332 = dot(_2327, world_pos) + _2312.w;\n        float3 _2334 = _2317.xyz;\n        float _2339 = dot(_2334, world_pos) + _2317.w;\n        bool _2344 = abs(_2325) > 0.5f;\n        bool _2352;\n        if (!_2344)\n        {\n            _2352 = abs(_2332) > 0.5f;\n        }\n        else\n        {\n            _2352 = _2344;\n        }\n        bool _2360;\n        if (!_2352)\n        {\n            _2360 = abs(_2339) > 0.5f;\n        }\n        else\n        {\n            _2360 = _2352;\n        }\n        if (_2360)\n        {\n            continue;\n        }\n        float _2375 = clamp(dot(geo_normal, normalize(_2334)) * _2292.z, 0.0f, 1.0f);\n        if (_2375 <= 0.0f)\n        {\n            continue;\n        }\n        float _2395 = (clamp((0.5f - abs(_2339)) * 10.0f, 0.0f, 1.0f) * _2375) * _2292.x;\n        float2 _2403 = float2(_2325 + 0.5f, 0.5f - _2332);\n        float2 _2413 = float2(dot(_2320, _2209), dot(_2327, _2209));\n        float2 _2423 = float2(dot(_2320, _2212), dot(_2327, _2212));\n        int param_8 = _2287 + 5;\n        float4 _2428 = fa_light_texel(param_8);\n        int param_9 = _2287 + 3;\n        float4 _2433 = fa_light_texel(param_9);\n        int param_10 = _2287 + 4;\n        float4 _2438 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2428.xyz;\n        bool _2448 = _2433.z > _2433.x;\n        if (_2448)\n        {\n            float4 param_11 = _2433;\n            float2 param_12 = _2403;\n            float2 param_13 = _2237;\n            float2 param_14 = _2413;\n            float2 param_15 = _2423;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2247 > 0.5f) && (_2247 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2474 = fa_dc_to_linear(param_16);\n                float4 _14643 = tx;\n                _14643.x = _2474.x;\n                _14643.y = _2474.y;\n                _14643.z = _2474.z;\n                tx = _14643;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2395 * tex_a) * _2428.w, 0.0f, 1.0f).xxx);\n        if (_2438.z > _2438.x)\n        {\n            float4 param_17 = _2438;\n            float2 param_18 = _2403;\n            float2 param_19 = _2237;\n            float2 param_20 = _2413;\n            float2 param_21 = _2423;\n            float4 _2518 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2247 > 1.5f)\n            {\n                float3 param_22 = _2518.xyz;\n                float3 _2528 = fa_dc_to_srgb(param_22);\n                _2522 = _2528;\n            }\n            else\n            {\n                _2522 = _2518.xyz;\n            }\n            float3 _2537 = (_2522 * 2.0f) - 1.0f.xxx;\n            float2 _2542 = _2537.xy * _2292.y;\n            float3 _2564 = (normalize(_2320) * _2542.x) + (normalize(_2327) * _2542.y);\n            float3 _2567 = normalize(normal);\n            normal = normalize(lerp(_2567, normalize((_2567 * max(_2537.z, 0.0500000007450580596923828125f)) + (_2564 - (_2567 * dot(_2567, _2564)))), clamp(_2395 * (_2448 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10533 = ix < org.x;\n    bool _10542;\n    if (!_10533)\n    {\n        _10542 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10542 = _10533;\n    }\n    bool _10550;\n    if (!_10542)\n    {\n        _10550 = iz < org.y;\n    }\n    else\n    {\n        _10550 = _10542;\n    }\n    bool _10559;\n    if (!_10550)\n    {\n        _10559 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10559 = _10550;\n    }\n    if (_10559)\n    {\n        return 0.0f;\n    }\n    int _10569 = ((ix & 31) * 32) + (iz & 31);\n    int _10574 = base + (_10569 >> 2);\n    float4 _10585 = fa_light_tex.Load(int3(int2(_10574 & 1023, _10574 >> 10), 0));\n    int _10588 = _10569 & 3;\n    float _10592;\n    if (_10588 == 0)\n    {\n        _10592 = _10585.x;\n    }\n    else\n    {\n        float _10600;\n        if (_10588 == 1)\n        {\n            _10600 = _10585.y;\n        }\n        else\n        {\n            float _10608;\n            if (_10588 == 2)\n            {\n                _10608 = _10585.z;\n            }\n            else\n            {\n                _10608 = _10585.w;\n            }\n            _10600 = _10608;\n        }\n        _10592 = _10600;\n    }\n    return float(y < (_10592 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_790_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10638 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10643 = _10638.xz - 0.5f.xx;\n    float2 _10646 = floor(_10643);\n    float2 _10650 = _10643 - _10646;\n    int _10654 = int(_10646.x);\n    int _10658 = int(_10646.y);\n    int _10662 = int(_790_fa_weather3.x);\n    int2 _10670 = int2(int(_790_fa_weather3.y), int(_790_fa_weather3.z));\n    int param = _10654;\n    int param_1 = _10658;\n    float _10678 = _10638.y;\n    float param_2 = _10678;\n    int param_3 = _10662;\n    int2 param_4 = _10670;\n    int _10686 = _10654 + 1;\n    int param_5 = _10686;\n    int param_6 = _10658;\n    float param_7 = _10678;\n    int param_8 = _10662;\n    int2 param_9 = _10670;\n    int _10700 = _10658 + 1;\n    int param_10 = _10654;\n    int param_11 = _10700;\n    float param_12 = _10678;\n    int param_13 = _10662;\n    int2 param_14 = _10670;\n    int param_15 = _10686;\n    int param_16 = _10700;\n    float param_17 = _10678;\n    int param_18 = _10662;\n    int2 param_19 = _10670;\n    float _10730 = _10650.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10730), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10730), _10650.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _790_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10320 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10330 = _10320 + dot(_10320, _10320.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10330.x + _10330.y) * _10330.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10344 = floor(p);\n    float2 _10347 = frac(p);\n    float2 _10355 = (_10347 * _10347) * (3.0f.xx - (_10347 * 2.0f));\n    float2 _10360 = mod(_10344, period.xx);\n    float2 _10367 = mod(_10344 + 1.0f.xx, period.xx);\n    float2 param = _10360;\n    float2 param_1 = float2(_10367.x, _10360.y);\n    float _10379 = _10355.x;\n    float2 param_2 = float2(_10360.x, _10367.y);\n    float2 param_3 = _10367;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10379), lerp(fa_hash21(param_2), fa_hash21(param_3), _10379), _10355.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10422 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10422 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10430 = xz * 3.0f;\n    float2 _10436 = mod(floor(_10430), 3840.0f.xx);\n    float2 param = _10436 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10454 = frac(_10430) - 0.5f.xx;\n    float2 param_1 = _10436 + 3.0f.xx;\n    float2 param_2 = _10436 + 29.0f.xx;\n    float2 _10472 = _10454 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10436 + 17.0f.xx;\n    float _10484 = frac((_790_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10487 = length(_10472);\n    float _10492 = _10487 - (_10484 * 0.3499999940395355224609375f);\n    return (_10472 / max(_10487, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10492 * 70.0f) * (((1.0f - _10484) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10492)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10454.x), abs(_10454.y))))) * _10422);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10746 = clamp(_790_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10746;\n    float _10750 = clamp(_790_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10750;\n    float _10754 = clamp(_790_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10754;\n    if (((_10746 <= 0.0f) && (_10750 <= 0.0f)) && (_10754 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10772 = 1.0f - fa_shelter(param);\n    float _10774 = wet;\n    float _10775 = _10774 * _10772;\n    wet = _10775;\n    float _10777 = snow;\n    float _10778 = _10777 * _10772;\n    snow = _10778;\n    float _10780 = pud;\n    float _10781 = _10780 * _10772;\n    pud = _10781;\n    if (((_10775 <= 0.0f) && (_10778 <= 0.0f)) && (_10781 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10796 = s.normal;\n    float _10800 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10796).y);\n    float _10803 = s.metallic;\n    float _10805 = 1.0f - clamp(_10803, 0.0f, 1.0f);\n    float _10809 = 1.0f - _10800;\n    float _10810 = wet * _10809;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10810) * _10805));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10810);\n    float _10833 = (0.300000011920928955078125f * _10810) * _10805;\n    if (_10833 > s.clearcoat)\n    {\n        s.clearcoat = _10833;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10846;\n    if (pud > 0.0f)\n    {\n        _10846 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10846 = 0.0f;\n    }\n    if (_10846 > 0.0f)\n    {\n        float2 _10864 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10864 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10864 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10897 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10846) * _10809;\n        if (_10897 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10897.xxx);\n            float _10912 = clamp(_790_fa_weather2.x, 0.0f, 1.0f);\n            if (_10912 > 0.0f)\n            {\n                float2 param_5 = _10864;\n                float param_6 = _10912;\n                float param_7 = fa_footprint;\n                float2 _10924 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10924.x, 0.0f, _10924.y) * _10897);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10897));\n            s.metallic *= (1.0f - _10897);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10897);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10897);\n            s.clearcoat = max(s.clearcoat, _10897);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_790_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10800 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10809;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10800);\n    s.clearcoat *= _10809;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _9819_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _796;\n    if (gl_FragCoord.x >= _790_fa_stereo_px.x)\n    {\n        _796 = _790_fa_stereo_px.x;\n    }\n    else\n    {\n        _796 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_796, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_790_fa_gi.w != 0.0f)\n    {\n        float _824 = fa_dither_noise();\n        bool _827;\n        if (_790_fa_gi.w > 0.0f)\n        {\n            _827 = _824 >= _790_fa_gi.w;\n        }\n        else\n        {\n            _827 = _824 < (-_790_fa_gi.w);\n        }\n        if (_827)\n        {\n            discard;\n        }\n    }\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _11625 = float(3 << rootLevel);\n    float span = _11625;\n    float3 _11631 = floor(rel / _11625.xxx);\n    bool _11634 = any(bool3(_11631.x < 0.0f.xxx.x, _11631.y < 0.0f.xxx.y, _11631.z < 0.0f.xxx.z));\n    bool _11642;\n    if (!_11634)\n    {\n        _11642 = any(bool3(_11631.x >= dims.x, _11631.y >= dims.y, _11631.z >= dims.z));\n    }\n    else\n    {\n        _11642 = _11634;\n    }\n    if (_11642)\n    {\n        return 0;\n    }\n    int _11662 = int((_11631.x + (dims.x * (_11631.y + (dims.y * _11631.z)))) + 0.5f);\n    int param = base + (_11662 / 4);\n    int code = int(fa_light_texel(param)[_11662 & 3]);\n    float3 org = _11631 * span;\n    int _11680 = rootLevel + 2;\n    for (int k = 0; (k < _11680) && (code > 0); k++)\n    {\n        float _11693 = span;\n        float _11694 = _11693 * 0.5f;\n        span = _11694;\n        float3 _11696 = org;\n        float3 _11701 = step(_11696 + _11694.xxx, rel);\n        org = _11696 + (_11701 * _11694);\n        int _11719 = int(((_11701.x + (2.0f * _11701.y)) + (4.0f * _11701.z)) + 0.5f);\n        int param_1 = (base + code) + (_11719 / 4);\n        code = int(fa_light_texel(param_1)[_11719 & 3]);\n    }\n    int _11736;\n    if (code < 0)\n    {\n        _11736 = -code;\n    }\n    else\n    {\n        _11736 = 0;\n    }\n    return _11736;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5775_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5775_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5736 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5739 = _5736.x;\n    float _5741 = _5736.z;\n    float2 e = float2(_5739, _5741);\n    if (_5736.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5741)) * ((_5739 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5739)) * ((_5741 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _11751 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11759 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11767 = fa_light_texel(param_2);\n    float _11771 = max(_11751.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11779 = (fa_world_pos - _11751.xyz) / _11771.xxx;\n    int _11786 = region + int(_11767.x + 0.5f);\n    int param_3 = _11786;\n    float3 param_4 = _11779;\n    float3 param_5 = _11759.xyz;\n    int param_6 = int(_11759.w + 0.5f);\n    int _11800 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11800 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _11814 = _11779 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _11818 = _11786 + _11800;\n    int param_7 = _11818;\n    float4 _11820 = fa_light_texel(param_7);\n    bool _11824 = _11820.x < 0.0f;\n    int _11827;\n    if (_11824)\n    {\n        _11827 = min(int(_11820.y + 0.5f), 8);\n    }\n    else\n    {\n        _11827 = 1;\n    }\n    float _11841 = 0.3257350027561187744140625f * n.y;\n    float _11845 = 0.3257350027561187744140625f * n.z;\n    float _11849 = 0.3257350027561187744140625f * n.x;\n    float _11856 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11863 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11872 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11879 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11892 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _11902 = 8 + int(_11767.w);\n    int _11914;\n    float _12070;\n    float _12083;\n    float _12097;\n    for (int i = 0; i < _11827; i++)\n    {\n        if (_11824)\n        {\n            int param_8 = (_11818 + 1) + (i / 4);\n            _11914 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11914 = _11800;\n        }\n        float4 brick = _11820;\n        if (_11824)\n        {\n            int param_9 = _11786 + _11914;\n            brick = fa_light_texel(param_9);\n        }\n        int _11947 = int(brick.x + 0.5f);\n        int _11950 = _11947 & 15;\n        float _11954 = float(1 << _11950);\n        bool _11957 = !_11824;\n        bool _11963;\n        if (_11957)\n        {\n            _11963 = (_11947 & 16) != 0;\n        }\n        else\n        {\n            _11963 = _11957;\n        }\n        bool _11967 = (_11947 & 32) != 0;\n        float3 spot = _11779;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_11824)\n        {\n            float3 _11976 = spot;\n            float3 _11985 = clamp(_11976, brick.yzw, brick.yzw + (3.0f * _11954).xxx);\n            float _11992 = 1.0f - (length(_11976 - _11985) / _11954);\n            within = _11992;\n            spot = _11985;\n            if (!(_11992 > 0.0f))\n            {\n                continue;\n            }\n            float _12002 = 1.0f - within;\n            pull = within / max(_12002 * _12002, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _11771 * _11954;\n            info.x = float(_11950);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _12029 = (spot - brick.yzw) / _11954.xxx;\n        float3 _12032 = floor(_12029);\n        float3 _12033 = clamp(_12032, 0.0f.xxx, 2.0f.xxx);\n        float3 _12038 = clamp(_12029 - _12033, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _11902; k++)\n        {\n            float _12056 = float(k & 1);\n            float _12060 = float((k >> 1) & 1);\n            float _12064 = float((k >> 2) & 1);\n            if (_12056 > 0.5f)\n            {\n                _12070 = _12038.x;\n            }\n            else\n            {\n                _12070 = 1.0f - _12038.x;\n            }\n            if (_12060 > 0.5f)\n            {\n                _12083 = _12038.y;\n            }\n            else\n            {\n                _12083 = 1.0f - _12038.y;\n            }\n            if (_12064 > 0.5f)\n            {\n                _12097 = _12038.z;\n            }\n            else\n            {\n                _12097 = 1.0f - _12038.z;\n            }\n            float w = (_12070 * _12083) * _12097;\n            float3 _12111 = _12033 + float3(_12056, _12060, _12064);\n            int _12124 = int(((_12111.x + (4.0f * _12111.y)) + (16.0f * _12111.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11786 + _11914) + 1) + (_12124 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12144 = int(blocks[_12124 & 3]);\n            if (_12144 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12144 < 0))\n            {\n                continue;\n            }\n            float2 _12171 = float2(float(_12144 % 102) * 10.0f, 1024.0f + (float(_12144 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_11967)\n            {\n                float2 param_11 = _12171 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _12194 = ((_11814 - (brick.yzw + (_12111 * _11954))) * _11771) - moved;\n            float _12197 = length(_12194);\n            if (_12197 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12206 = _12194 / _12197.xxx;\n                float _12213 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12206, n)) * 0.5f);\n                w *= (_12213 * _12213);\n                if (!_11963)\n                {\n                    float3 param_12 = _12206;\n                    float2 param_13 = (_12171 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _12234 = fa_gi_fetch(param_13);\n                    float _12241 = min(_12197 / _11767.y, 1.0f);\n                    float _12244 = _12234.x;\n                    if (_12241 > _12244)\n                    {\n                        float _12257 = max(_12234.y - (_12244 * _12244), 0.0f);\n                        float _12262 = _12241 - _12244;\n                        float _12271 = _12257 / max(_12257 + (_12262 * _12262), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_12271 * _12271) * _12271);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12171 + float2(0.5f, 10.5f);\n            float4 _12291 = fa_gi_fetch(param_14);\n            float2 param_15 = _12171 + float2(1.5f, 10.5f);\n            float4 _12296 = fa_gi_fetch(param_15);\n            float2 param_16 = _12171 + float2(2.5f, 10.5f);\n            float4 _12301 = fa_gi_fetch(param_16);\n            float2 param_17 = _12171 + float2(3.5f, 10.5f);\n            float4 _12306 = fa_gi_fetch(param_17);\n            float2 param_18 = _12171 + float2(4.5f, 10.5f);\n            float4 _12311 = fa_gi_fetch(param_18);\n            float2 param_19 = _12171 + float2(5.5f, 10.5f);\n            float4 _12316 = fa_gi_fetch(param_19);\n            float2 param_20 = _12171 + float2(6.5f, 10.5f);\n            here += ((((((((((_12291.xyz * 0.2820948064327239990234375f) + (float3(_12291.w, _12296.xy) * _11841)) + (float3(_12296.zw, _12301.x) * _11845)) + (_12301.yzw * _11849)) + (_12306.xyz * _11856)) + (float3(_12306.w, _12311.xy) * _11863)) + (float3(_12311.zw, _12316.x) * _11872)) + (_12316.yzw * _11879)) + (fa_gi_fetch(param_20).xyz * _11892)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12407 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12407 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12407 / total));\n        weights += _12407;\n        if (_11957 || (_12407 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_12032, 1.0f.xxx), 2.0f);\n        }\n        if (_11824 && (_12407 > strongest))\n        {\n            strongest = _12407;\n            spacing = _11771 * _11954;\n            info.x = float(_11950);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _11767.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _12481 = !moving;\n    bool _12488;\n    if (_12481)\n    {\n        _12488 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12488 = _12481;\n    }\n    if (_12488)\n    {\n        return;\n    }\n    float4 _12493 = slot;\n    float _12495 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12493;\n    spacing = _12495;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _12504 = left * layer.w;\n    bool _12507 = !(left > 0.001000000047497451305389404296875f);\n    bool _12514;\n    if (!_12507)\n    {\n        _12514 = !(_12504 > 0.0f);\n    }\n    else\n    {\n        _12514 = _12507;\n    }\n    if (_12514)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12504);\n    left -= _12504;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12532 = int(_790_fa_gi_px.y + 0.5f);\n    int _12537 = int(_790_fa_gi_px.z + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _12537) && (i < 8); i++)\n    {\n        int param = _12532;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12579 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _12579;\n        if (!(_12579.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12537 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6556 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6564 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6567 = int(_6556);\n    int _6570 = int(_6564);\n    float _6580 = _6564 - float(_6570);\n    int _6635 = (_6567 * 9) + _6570;\n    int _6655 = ((_6567 + 1) * 9) + _6570;\n    return lerp(lerp(_6631[_6635], _6631[_6635 + 1], _6580), lerp(_6631[_6655], _6631[_6655 + 1], _6580), _6556 - float(_6567));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14451 = false;\n    float _14452 = 1.0f;\n    float _14453 = 1.0f;\n    float _14454 = 1.0f;\n    float _14455 = 0.0f;\n    float _14456 = 0.0f;\n    float _14457 = 0.0f;\n    float _14458 = 0.0f;\n    float _14460 = 1.0f;\n    bool _14461 = false;\n    float3 _14462 = 0.0f.xxx;\n    float _14463 = 1.0f;\n    float _14464 = 1.0f;\n    float _14465 = 1.0f;\n    float _14466 = 0.0f;\n    float _14467 = 0.0f;\n    float3 _14468 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14469 = float3(0.0f, 0.0f, 1.0f);\n    float _14470 = 1.0f;\n    float _14471 = 1.0f;\n    bool _14472 = false;\n    float _14473 = 0.0f;\n    float3 _14474 = float3(1.0f, 0.0f, 0.0f);\n    float _14475 = 0.0f;\n    float _14476 = 0.0f;\n    float3 _14477 = 1.0f.xxx;\n    float _14478 = 0.0f;\n    float _6714 = clamp(s.specular, 0.0f, 1.0f);\n    float _6718 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6723 = (_6714 != 1.0f) || (_6718 != 1.5f);\n    bool _6731;\n    if (!_6723)\n    {\n        _6731 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6731 = _6723;\n    }\n    if (_6731)\n    {\n        float _6739 = (_6718 - 1.0f) / (_6718 + 1.0f);\n        f0 = lerp(min((_6739 * _6739).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6714, s.albedo, metallic.xxx);\n        _14452 = lerp(_6714, 1.0f, metallic);\n        _14451 = true;\n    }\n    float _6766 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6766 > 0.0f)\n    {\n        float _6774 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14455 = _6766;\n        _14456 = _6774;\n        float _6781 = _6774 * _6774;\n        _14457 = _6781;\n        _14458 = _6781 * _6781;\n        float _6793 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14460 = _6793;\n        _14453 = 1.0f - (_6766 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6793, 0.0f, 1.0f), 5.0f))));\n        _14451 = true;\n    }\n    float3 _6812 = max(s.sheen_color, 0.0f.xxx);\n    float _6821 = max(_6812.x, max(_6812.y, _6812.z));\n    if (_6821 > 0.0f)\n    {\n        float _6829 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14461 = true;\n        _14462 = _6812;\n        _14463 = _6829;\n        _14464 = _6829 * _6829;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6829;\n        float _6846 = fa_sheen_albedo(param, param_1);\n        _14466 = _6846;\n        _14465 = 1.0f - min(_6821 * _6846, 1.0f);\n        _14451 = true;\n    }\n    _14454 = _14453 * _14465;\n    float _6865 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6865 != 0.0f)\n    {\n        float3 _6880 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6880;\n        if (dot(_6880, _6880) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6892 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6892.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6892.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6892.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6896 = t;\n        float3 _6897 = normalize(_6896);\n        t = _6897;\n        float3 _6922 = normalize((_6897 * cos(s.anisotropy_rotation)) + ((cross(n, _6897) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14468 = _6922;\n        _14469 = cross(n, _6922);\n        float _6932 = roughness * roughness;\n        float _6938 = lerp(_6932, 1.0f, _6865 * _6865);\n        bool _6940 = _6865 > 0.0f;\n        _14470 = _6940 ? _6938 : _6932;\n        _14471 = _6940 ? _6932 : _6938;\n        _14467 = _6865;\n        _14451 = true;\n    }\n    float _6957 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6957 > 0.0f)\n    {\n        float3 _6972 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6972;\n        if (dot(_6972, _6972) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6983 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6983.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6983.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6983.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6987 = t_1;\n        float3 _6988 = normalize(_6987);\n        t_1 = _6988;\n        float3 _6997 = cross(n, _6988) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14474 = normalize((t_1 * s.hair_flow.x) + (_6997 * s.hair_flow.y));\n        }\n        else\n        {\n            _14474 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6997 * sin(s.anisotropy_rotation)));\n        }\n        _14472 = true;\n        _14473 = _6957;\n        _14475 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14476 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14477 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14478 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6957;\n        _14451 = true;\n    }\n    FaLayers _14507 = { _14451, _14452, _14453, _14454, _14455, _14456, _14457, _14458, i.world_normal, _14460, _14461, _14462, _14463, _14464, _14465, _14466, _14467, _14468, _14469, _14470, _14471, _14472, _14473, _14474, _14475, _14476, _14477, _14478 };\n    return _14507;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_790_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5716 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5716;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_790_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6368 = (1.0f - _790_fa_rpa_tile.w) - _790_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6373 = _790_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6368 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6373)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _790_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6368;\n            }\n        }\n        else\n        {\n            amb = _790_fa_ambient.xyz * _6368;\n        }\n    }\n    bool _6423 = _790_fa_rpa_tile.w > 0.0f;\n    if (_6423)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _790_fa_rpa_tile.xy;\n            float param_4 = _790_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _790_fa_rpa_tile.w);\n        }\n    }\n    bool _6454 = _790_fa_rpb_tile.w > 0.0f;\n    if (_6454)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _790_fa_rpb_tile.xy;\n            float param_7 = _790_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _790_fa_rpb_tile.w);\n        }\n    }\n    if ((_6373 || _6423) || _6454)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _11012 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _11017 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _11022 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _11027 = fa_light_texel(param_3);\n    bool _11030 = _11027.z < 0.5f;\n    bool _11038;\n    if (!_11030)\n    {\n        _11038 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _11038 = _11030;\n    }\n    if (_11038)\n    {\n        return 0.0f.xxx;\n    }\n    float _11045 = max(_11012.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11048 = _11017.xyz;\n    float3 _11052 = _11012.xyz;\n    float3 _11056 = (fa_world_pos - _11052) / _11045.xxx;\n    float3 _11065 = min(_11056 + 0.5f.xxx, (_11048 - 0.5f.xxx) - _11056);\n    float _11074 = min(_11065.x, min(_11065.y, _11065.z));\n    if (!(_11074 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11089 = _11048 - 1.0f.xxx;\n    float3 _11090 = clamp(_11056, 0.0f.xxx, _11089);\n    float3 _11098 = min(floor(_11090), max(_11048 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11102 = _11090 - _11098;\n    float3 _11113 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _11045));\n    int _11118 = int(_11022.y + 0.5f);\n    float _11123 = 0.3257350027561187744140625f * n.y;\n    float _11127 = 0.3257350027561187744140625f * n.z;\n    float _11131 = 0.3257350027561187744140625f * n.x;\n    float _11138 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11145 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11154 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11161 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11174 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11181 = 8 + int(_11027.w);\n    float _11208;\n    float _11221;\n    float _11235;\n    for (int k = 0; k < _11181; k++)\n    {\n        float _11194 = float(k & 1);\n        float _11198 = float((k >> 1) & 1);\n        float _11202 = float((k >> 2) & 1);\n        if (_11194 > 0.5f)\n        {\n            _11208 = _11102.x;\n        }\n        else\n        {\n            _11208 = 1.0f - _11102.x;\n        }\n        if (_11198 > 0.5f)\n        {\n            _11221 = _11102.y;\n        }\n        else\n        {\n            _11221 = 1.0f - _11102.y;\n        }\n        if (_11202 > 0.5f)\n        {\n            _11235 = _11102.z;\n        }\n        else\n        {\n            _11235 = 1.0f - _11102.z;\n        }\n        float _11245 = (_11208 * _11221) * _11235;\n        if (!(_11245 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11258 = min(_11098 + float3(_11194, _11198, _11202), _11089);\n        int _11278 = int(((_11022.x + _11258.x) + (_11017.x * (_11258.y + (_11017.y * _11258.z)))) + 0.5f);\n        float2 _11292 = float2(float(_11278 % _11118) * 10.0f, 1024.0f + (float(_11278 / _11118) * 11.0f));\n        float2 param_4 = _11292 + float2(9.5f, 10.5f);\n        float4 _11300 = fa_gi_fetch(param_4);\n        bool _11303 = _11300.y < 0.5f;\n        bool _11312;\n        if (!_11303)\n        {\n            _11312 = _11300.x > _11027.y;\n        }\n        else\n        {\n            _11312 = _11303;\n        }\n        if (_11312)\n        {\n            continue;\n        }\n        float3 _11324 = _11113 - (_11052 + (_11258 * _11045));\n        float _11327 = length(_11324);\n        float3 _11333 = _11324 / max(_11327, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11343 = max(9.9999997473787516355514526367188e-05f, (dot(-_11333, n) + 1.0f) * 0.5f);\n        float w = _11245 * (_11343 * _11343);\n        float3 param_5 = _11333;\n        float2 param_6 = (_11292 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11362 = fa_gi_fetch(param_6);\n        float _11369 = _11327 / max(_11022.z, 9.9999997473787516355514526367188e-05f);\n        float _11372 = _11362.x;\n        if (_11369 > _11372)\n        {\n            float _11385 = max(_11362.y - (_11372 * _11372), 0.0f);\n            float _11390 = _11369 - _11372;\n            float _11399 = _11385 / max(_11385 + (_11390 * _11390), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11399 * _11399) * _11399);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11292 + float2(0.5f, 10.5f);\n        float2 param_8 = _11292 + float2(1.5f, 10.5f);\n        float2 param_9 = _11292 + float2(2.5f, 10.5f);\n        float2 param_10 = _11292 + float2(3.5f, 10.5f);\n        float2 param_11 = _11292 + float2(4.5f, 10.5f);\n        float2 param_12 = _11292 + float2(5.5f, 10.5f);\n        float2 param_13 = _11292 + float2(6.5f, 10.5f);\n        float2 param_14 = _11292 + float2(7.5f, 10.5f);\n        float2 param_15 = _11292 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11123)) + (fa_gi_fetch(param_9).xyz * _11127)) + (fa_gi_fetch(param_10).xyz * _11131)) + (fa_gi_fetch(param_11).xyz * _11138)) + (fa_gi_fetch(param_12).xyz * _11145)) + (fa_gi_fetch(param_13).xyz * _11154)) + (fa_gi_fetch(param_14).xyz * _11161)) + (fa_gi_fetch(param_15).xyz * _11174)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11074 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11522;\n    if (_790_fa_gi.z > 0.5f)\n    {\n        _11522 = _11027.x;\n    }\n    else\n    {\n        _11522 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_11022.w * _11522);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11542 = _790_fa_stereo_px.x > 0.0f;\n    bool _11550;\n    if (_11542)\n    {\n        _11550 = gl_FragCoord.x >= _790_fa_stereo_px.x;\n    }\n    else\n    {\n        _11550 = _11542;\n    }\n    float4 _11551;\n    if (_11550)\n    {\n        _11551 = _790_fa_camera_pos_r;\n    }\n    else\n    {\n        _11551 = _790_fa_camera_pos;\n    }\n    float3 _11563 = normalize(_11551.xyz - fa_world_pos);\n    int _11568 = int(_790_fa_gi.x + 0.5f);\n    int _11573 = int(_790_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11573) && (k < 8); k++)\n    {\n        int param = _11568 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11563;\n        float3 _11598 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11603 = param_3 * left;\n        acc += (_11598 * _11603);\n        left -= _11603;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _12916 = 1.0f - fa_pv_cover;\n    float left = _12916;\n    if ((_790_fa_gi.y > 0.5f) && (_12916 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12931 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12931;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_790_fa_gi_px.x > 0.5f)\n    {\n        float4 _12972 = float4(fa_world_pos, 1.0f);\n        float2 _12991 = float2(dot(_790_fa_ct_vpx, _12972), dot(_790_fa_ct_vpy, _12972)) / max(dot(_790_fa_ct_vpw, _12972), 9.9999997473787516355514526367188e-05f).xx;\n        float _13000;\n        if (_790_fa_ct_a.y > 0.5f)\n        {\n            _13000 = (_12991.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _13000 = 0.5f - (_12991.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_12991.x * 0.5f) + 0.5f, _13000) * _790_fa_ct_a.zw), int2(0, 0), int2(_790_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_790_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _790_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_790_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_790_fa_cl_info.x) + int(_790_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_790_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8544;\n    if (fa_lm.z > 0.5f)\n    {\n        _8544 = 0.0f;\n    }\n    else\n    {\n        _8544 = (1.0f - clamp(_790_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8557 = _8544 < 1.0f;\n    bool _8563;\n    if (_8557)\n    {\n        int param = li;\n        _8563 = fa_light_baked(param);\n    }\n    else\n    {\n        _8563 = _8557;\n    }\n    return _8563 ? _8544 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8818 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8824;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8824 = normalize(_8818);\n    }\n    else\n    {\n        _8824 = normalize(_8818 - world_pos);\n    }\n    float3 _8839;\n    if (dot(gn, _8824) < 0.0f)\n    {\n        _8839 = -gn;\n    }\n    else\n    {\n        _8839 = gn;\n    }\n    return _8839;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1033_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1033_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1152 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1165 = (c - (ru * hx)) - p;\n        float3 _1171 = ru * (2.0f * hx);\n        float _1177 = max(dot(_1171, _1171), 9.9999999392252902907785028219223e-09f);\n        float _1181 = dot(_1165, _1171);\n        float t = clamp((-_1181) / _1177, 0.0f, 1.0f);\n        if (_1152)\n        {\n            float _1196 = dot(r, _1171);\n            float _1202 = _1177 - (_1196 * _1196);\n            if (abs(_1202) > (9.9999997473787516355514526367188e-06f * _1177))\n            {\n                t = clamp(((dot(r, _1165) * _1196) - _1181) / _1202, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1165) + (_1171 * t);\n    }\n    float3 q = p;\n    float _1234 = dot(r, axis);\n    bool _1242;\n    if (_1152)\n    {\n        _1242 = abs(_1234) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1242 = _1152;\n    }\n    if (_1242)\n    {\n        float _1252 = dot(c - p, axis) / _1234;\n        if (_1252 > 0.0f)\n        {\n            q = p + (r * _1252);\n        }\n    }\n    float3 _1265 = q - c;\n    float2 xy = float2(dot(_1265, ru), dot(_1265, uu));\n    if (shape > 0.5f)\n    {\n        float _1280 = length(xy);\n        if (_1280 > hx)\n        {\n            xy *= (hx / _1280);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _844 = abs(d);\n    float _846 = _844.x;\n    float _848 = _844.y;\n    bool _849 = _846 >= _848;\n    bool _857;\n    if (_849)\n    {\n        _857 = _846 >= _844.z;\n    }\n    else\n    {\n        _857 = _849;\n    }\n    int _858;\n    if (_857)\n    {\n        _858 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _872;\n        if (_848 >= _844.z)\n        {\n            _872 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _872 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _858 = _872;\n    }\n    return _858;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1072 = dot(d, right);\n    float _1076 = dot(d, up);\n    float _1087;\n    if (((_1072 * _1072) + (_1076 * _1076)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1087 = atan2(_1076, _1072) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1087 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1087 - floor(_1087)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1318 = fa_light_base(param);\n    bool _1322 = _790_fa_ambient.w > 4.5f;\n    int param_1 = _1318;\n    float4 _1326 = fa_light_texel(param_1);\n    int param_2 = _1318 + 1;\n    float4 _1331 = fa_light_texel(param_2);\n    float _1334 = _1331.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1345 = _1322 && (_1334 > 2.5f);\n    fa_light_is_area = _1345;\n    bool _1347 = _1334 < 0.5f;\n    float3 l;\n    if (_1347)\n    {\n        l = normalize(_1326.xyz);\n        if (_1322)\n        {\n            int param_3 = _1318 + 6;\n            float4 _1361 = fa_light_texel(param_3);\n            if (_1361.z > 0.5f)\n            {\n                int param_4 = _1318 + 4;\n                float4 _1371 = fa_light_texel(param_4);\n                int param_5 = _1318 + 5;\n                float4 _1376 = fa_light_texel(param_5);\n                float2 param_6 = _1361.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1371.xyz) * _1371.w, (-dot(world_pos, _1376.xyz)) * _1376.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1406 = _1326.xyz;\n        float3 _1408 = _1406 - world_pos;\n        float3 to_light = _1408;\n        float _1411 = length(_1408);\n        float reach = _1411;\n        bool front = true;\n        if (_1345)\n        {\n            int param_8 = _1318 + 7;\n            reach = max(_1411 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1318 + 4;\n            float4 _1435 = fa_light_texel(param_9);\n            int param_10 = _1318 + 5;\n            float4 _1440 = fa_light_texel(param_10);\n            int param_11 = _1318 + 6;\n            float4 _1445 = fa_light_texel(param_11);\n            float _1446 = _1445.w;\n            int param_12 = _1318 + 2;\n            float3 _1453 = normalize(fa_light_texel(param_12).xyz);\n            bool _1455 = _1446 > 1.5f;\n            bool _1463;\n            if (!_1455)\n            {\n                _1463 = dot(_1453, to_light) < 0.0f;\n            }\n            else\n            {\n                _1463 = _1455;\n            }\n            front = _1463;\n            float3 r = 0.0f.xxx;\n            bool _1468 = _790_fa_stereo_px.x > 0.0f;\n            bool _1476;\n            if (_1468)\n            {\n                _1476 = gl_FragCoord.x >= _790_fa_stereo_px.x;\n            }\n            else\n            {\n                _1476 = _1468;\n            }\n            float4 _1477;\n            if (_1476)\n            {\n                _1477 = _790_fa_camera_pos_r;\n            }\n            else\n            {\n                _1477 = _790_fa_camera_pos;\n            }\n            float3 _1490 = _1477.xyz - world_pos;\n            bool _1494 = dot(n, n) > 0.5f;\n            bool _1502;\n            if (_1494)\n            {\n                _1502 = dot(_1490, _1490) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1502 = _1494;\n            }\n            if (_1502)\n            {\n                r = reflect(-normalize(_1490), normalize(n));\n            }\n            float3 param_13 = _1406;\n            float3 param_14 = _1453;\n            float3 param_15 = _1435.xyz;\n            float3 param_16 = _1440.xyz;\n            float param_17 = _1435.w;\n            float param_18 = _1440.w;\n            float param_19 = _1446;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1538 = length(to_light);\n        dist = _1538;\n        l = to_light / max(_1538, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1552 = reach / max(_1326.w, 0.001000000047497451305389404296875f);\n        float _1558 = clamp(1.0f - (_1552 * _1552), 0.0f, 1.0f);\n        float _1560;\n        if (front)\n        {\n            _1560 = _1558 * _1558;\n        }\n        else\n        {\n            _1560 = 0.0f;\n        }\n        atten = _1560;\n        bool _1571 = _1334 < 2.5f;\n        if ((_1334 > 1.5f) && _1571)\n        {\n            int param_22 = _1318 + 2;\n            float4 _1579 = fa_light_texel(param_22);\n            float _1589 = _1579.w;\n            int param_23 = _1318 + 3;\n            float4 _1594 = fa_light_texel(param_23);\n            float _1595 = _1594.x;\n            float cos_inner = _1595;\n            if (_1595 > 1.5f)\n            {\n                cos_inner = lerp(_1589, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1589, cos_inner, dot(-l, normalize(_1579.xyz)));\n        }\n        if (_1322 && (_1334 < 1.5f))\n        {\n            int param_24 = _1318 + 6;\n            float4 _1619 = fa_light_texel(param_24);\n            if (_1619.z > 0.5f)\n            {\n                float3 _1627 = -to_light;\n                int param_25 = _1318 + 4;\n                int param_26 = _1318 + 5;\n                float3 _1641 = fa_light_texel(param_25).xyz;\n                float3 _1645 = fa_light_texel(param_26).xyz;\n                float3 _1654 = float3(dot(_1627, _1641), dot(_1627, _1645), dot(_1627, cross(_1641, _1645)));\n                float3 param_27 = _1654;\n                int _1658 = fa_cube_face(param_27);\n                int param_28 = _1658;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1685 = float2(dot(_1654, cross(param_29, param_30)), dot(_1654, param_30)) / max(dot(_1654, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1689 = _1658 / 3;\n                float2 param_31 = _1619.xy + (float2(float(_1658 - (_1689 * 3)), float(_1689)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1685.x), 0.5f - (0.5f * _1685.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1318 + 7;\n            float4 _1719 = fa_light_texel(param_33);\n            if (_1719.z > 0.5f)\n            {\n                int param_34 = _1318 + 2;\n                int param_35 = _1318 + 4;\n                int param_36 = _1318 + 5;\n                float2 param_37 = _1719.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1322 && _1571)\n            {\n                int param_42 = _1318 + 6;\n                float4 _1766 = fa_light_texel(param_42);\n                int param_43 = _1318 + 7;\n                float4 _1771 = fa_light_texel(param_43);\n                bool _1774 = _1766.z > 0.5f;\n                bool _1781;\n                if (!_1774)\n                {\n                    _1781 = _1771.z > 0.5f;\n                }\n                else\n                {\n                    _1781 = _1774;\n                }\n                if (_1781)\n                {\n                    int param_44 = _1318 + 2;\n                    float4 _1788 = fa_light_texel(param_44);\n                    float3 _1792 = normalize(_1788.xyz);\n                    int param_45 = _1318 + 4;\n                    float4 _1797 = fa_light_texel(param_45);\n                    int param_46 = _1318 + 5;\n                    float4 _1802 = fa_light_texel(param_46);\n                    if (_1774)\n                    {\n                        float3 _1810 = -to_light;\n                        float _1817 = _1788.w;\n                        float _1833 = 0.5f / max(dot(_1810, _1792) * (sqrt(max(1.0f - (_1817 * _1817), 0.0f)) / max(_1817, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1766.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1810, _1797.xyz) * _1833), 0.5f - (dot(_1810, _1802.xyz) * _1833));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1771.z > 0.5f)\n                    {\n                        float2 param_49 = _1771.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1792;\n                        float3 param_52 = _1797.xyz;\n                        float3 param_53 = _1802.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14439 = _1331.xyz * atten;\n    if (_1322)\n    {\n        _14439 *= fa_light_tint;\n    }\n    int _1902;\n    if (_1347)\n    {\n        _1902 = 0;\n    }\n    else\n    {\n        _1902 = ((_1334 > 1.5f) && (_1334 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14450 = { l, _14439, atten, 1.0f, dist, _1902 };\n    return _14450;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2642;\n    if (i == 0)\n    {\n        _2642 = _2654_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2660;\n        if (i == 1)\n        {\n            _2660 = _2654_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2668;\n            if (i == 2)\n            {\n                _2668 = _2654_fa_shadow_split.z;\n            }\n            else\n            {\n                _2668 = _2654_fa_shadow_split.w;\n            }\n            _2660 = _2668;\n        }\n        _2642 = _2660;\n    }\n    return _2642;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2654_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3111 = fa_vsm_texel(param);\n    int _3114 = entry & 3;\n    float _3117;\n    if (_3114 == 0)\n    {\n        _3117 = _3111.x;\n    }\n    else\n    {\n        float _3125;\n        if (_3114 == 1)\n        {\n            _3125 = _3111.y;\n        }\n        else\n        {\n            float _3133;\n            if (_3114 == 2)\n            {\n                _3133 = _3111.z;\n            }\n            else\n            {\n                _3133 = _3111.w;\n            }\n            _3125 = _3133;\n        }\n        _3117 = _3125;\n    }\n    return _3117;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3160 = 0.125f * exp2(float(level));\n    float _3166 = exp2(float(got - level));\n    float _3189 = _3160 * _3166;\n    return float4(_2654_fa_vsm_win[got].xy + (floor((page + floor(((_2654_fa_vsm_win[level].xy - _2654_fa_vsm_win[got].xy) / _3160.xx) + 0.5f.xx)) / _3166.xx) * _3189), _3189, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3208 = 0.125f * exp2(float(level));\n    float2 _3217 = floor((at - _2654_fa_vsm_win[level].xy) / _3208.xx);\n    float _3219 = _3217.x;\n    bool _3220 = _3219 < 0.0f;\n    bool _3227;\n    if (!_3220)\n    {\n        _3227 = _3217.y < 0.0f;\n    }\n    else\n    {\n        _3227 = _3220;\n    }\n    bool _3234;\n    if (!_3227)\n    {\n        _3234 = _3219 >= 64.0f;\n    }\n    else\n    {\n        _3234 = _3227;\n    }\n    bool _3241;\n    if (!_3234)\n    {\n        _3241 = _3217.y >= 64.0f;\n    }\n    else\n    {\n        _3241 = _3234;\n    }\n    if (_3241)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3257 = (int2(_2654_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3217)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3257.y * 64) + _3257.x;\n    float _3269 = fa_vsm_entry(param, param_1);\n    if (_3269 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3281 = (int(_3269 + 0.5f) >> 14) & 15;\n    if (_3281 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3281;\n        float2 param_4 = _3217;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3269);\n    }\n    return float4(_2654_fa_vsm_win[level].xy + (_3217 * _3208), _3208, _3269);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3318 = int(found.w + 0.5f);\n    int _3326 = (_3318 & 16383) - 1;\n    int _3332 = int(_2654_fa_vsm_az.w + 0.5f);\n    float _3336 = found.z * 0.0078125f;\n    float _3341;\n    if (_2654_fa_shadow_bias.y > 0.0f)\n    {\n        _3341 = _2654_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3341 = found.z * 0.01171875f;\n    }\n    float _3354 = _3341 * b.z;\n    int _3380 = _3326 / _3332;\n    float2 _3391 = float2(float(_3326 - (_3380 * _3332)), float(_3380)) * 136.0f;\n    uv = ((_3391 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3354)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2654_fa_vsm_atlas.xy;\n    rect = float4((_3391 + 0.5f.xx) / _2654_fa_vsm_atlas.xy, (_3391 + 135.5f.xx) / _2654_fa_vsm_atlas.xy);\n    float _3425 = max(_2654_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3430;\n    if (_2654_fa_shadow_bias.x > 0.0f)\n    {\n        _3430 = _2654_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3430 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3354)) - _2654_fa_vsm_ax.w) * _2654_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3430 * (1.0f + (0.5f * b.w))) / _3425), _3336, _3425, ((_3336 * min(b.w, 3.0f)) * 0.5f) / _3425);\n    fa_vsm_fresh = float(_3318 >> 18);\n    return (_3318 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2958 = max(_2654_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2963 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2969 = sqrt(1.0f - (_2963 * _2963));\n    float _2977 = min(_2969 / max(_2963, 0.20000000298023223876953125f), 4.0f);\n    float _2982;\n    if (_2654_fa_shadow_bias.y > 0.0f)\n    {\n        _2982 = _2654_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2982 = 1.5f * _2654_fa_shadow_info[ci].x;\n    }\n    float4 _3007 = mul(float4(world + (n * (_2982 * _2969)), 1.0f), _2654_fa_shadow_mat[ci]);\n    rect = _2654_fa_shadow_rect[ci];\n    uv = _3007.xy;\n    z = 0.0f.xxxx;\n    float _3015 = _3007.x;\n    bool _3018 = _3015 < rect.x;\n    bool _3027;\n    if (!_3018)\n    {\n        _3027 = _3015 > rect.z;\n    }\n    else\n    {\n        _3027 = _3018;\n    }\n    bool _3036;\n    if (!_3027)\n    {\n        _3036 = _3007.y < rect.y;\n    }\n    else\n    {\n        _3036 = _3027;\n    }\n    bool _3045;\n    if (!_3036)\n    {\n        _3045 = _3007.y > rect.w;\n    }\n    else\n    {\n        _3045 = _3036;\n    }\n    bool _3052;\n    if (!_3045)\n    {\n        _3052 = _3007.z > 1.0f;\n    }\n    else\n    {\n        _3052 = _3045;\n    }\n    if (_3052)\n    {\n        return false;\n    }\n    float _3061;\n    if (_2654_fa_shadow_bias.x > 0.0f)\n    {\n        _3061 = _2654_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3061 = 1.5f * _2654_fa_shadow_info[ci].x;\n    }\n    z = float4(_3007.z - ((_3061 * (1.0f + (0.5f * _2977))) / _2958), _2654_fa_shadow_info[ci].x, _2958, ((_2654_fa_shadow_info[ci].x * min(_2977, 3.0f)) * 0.5f) / _2958);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2701 = fa_shadow_depth(param, param_1);\n    float _2705;\n    if (conv.x < 0.5f)\n    {\n        _2705 = _2701;\n    }\n    else\n    {\n        _2705 = (conv.y * conv.z) / (conv.z - (_2701 * (conv.z - conv.y)));\n    }\n    return _2705;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2606;\n    if (gl_FragCoord.x >= _790_fa_stereo_px.x)\n    {\n        _2606 = _790_fa_stereo_px.x;\n    }\n    else\n    {\n        _2606 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2606, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2751 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2757 = float2(cos(_2751), sin(_2751));\n    float2 dir = _2757;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2766;\n        if (k < 0.0f)\n        {\n            _2766 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2766 = k;\n        }\n        float _2789 = clamp((_2766 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2807 = sqrt((float(i) + 0.5f) * 0.0625f) * _2789;\n            float2 param_3 = uv + (dir * (_2654_fa_shadow_bias.zw * _2807));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2821 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2821 < (zr - (_2807 * plane)))\n            {\n                sum += _2821;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2849 = sum / cnt;\n        float _2859;\n        if (k < 0.0f)\n        {\n            _2859 = (-k) / max(_2849, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2859 = k;\n        }\n        fa_shadow_want = ((max(zr - _2849, 0.0f) * unit) * _2859) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2757;\n    }\n    float lit = 0.0f;\n    int _2893 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2893; i_1++)\n    {\n        float _2912 = sqrt((float(i_1) + 0.5f) / float(_2893)) * radius;\n        float2 param_7 = uv + (dir * (_2654_fa_shadow_bias.zw * _2912));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2912 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2893);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_790_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4414 = int(_2654_fa_shadow_cfg.x + 0.5f);\n    if (_4414 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4423 = _2654_fa_shadow_lcfg.y > 0.5f;\n    float _4433 = dot(world - _2654_fa_shadow_eye.xyz, _2654_fa_shadow_fwd.xyz);\n    float _4436;\n    if (_4423)\n    {\n        _4436 = _2654_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4414 - 1;\n        _4436 = fa_shadow_split_at(param);\n    }\n    if (_4433 > _4436)\n    {\n        return 1.0f;\n    }\n    int _4458 = int(_2654_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4423)\n    {\n        int _4475 = int(_2654_fa_vsm_sel.w + 0.5f);\n        float _4490 = log2(max(((_2654_fa_vsm_sel.x * _4433) + _2654_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2654_fa_vsm_sel.z;\n        int _4495 = clamp(int(floor(_4490)), 0, _4475);\n        own = _4495;\n        if (((_2654_fa_shadow_cfg.y > 0.0f) && (_4490 > 0.0f)) && (_4495 < _4475))\n        {\n            t = clamp((frac(_4490) - (1.0f - _2654_fa_shadow_cfg.y)) / _2654_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4520 = (_4458 == 2) && (own < _4475);\n        wide = _4520;\n        int _4522;\n        if (_4520)\n        {\n            _4522 = min((own + 2), _4475);\n        }\n        else\n        {\n            _4522 = own;\n        }\n        m = _4522;\n        end = _4475 + 1;\n        tries = _4475 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4538 = _4414 > 1;\n        bool _4545;\n        if (_4538)\n        {\n            _4545 = _4433 > _2654_fa_shadow_split.x;\n        }\n        else\n        {\n            _4545 = _4538;\n        }\n        if (_4545)\n        {\n            m = 1;\n        }\n        bool _4549 = _4414 > 2;\n        bool _4556;\n        if (_4549)\n        {\n            _4556 = _4433 > _2654_fa_shadow_split.y;\n        }\n        else\n        {\n            _4556 = _4549;\n        }\n        if (_4556)\n        {\n            m = 2;\n        }\n        bool _4560 = _4414 > 3;\n        bool _4567;\n        if (_4560)\n        {\n            _4567 = _4433 > _2654_fa_shadow_split.z;\n        }\n        else\n        {\n            _4567 = _4560;\n        }\n        if (_4567)\n        {\n            m = 3;\n        }\n        int _4571 = min(_4414, 4);\n        end = _4571;\n        tries = _4571;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4423)\n    {\n        pa = float4(dot(world, _2654_fa_vsm_ax.xyz), dot(world, _2654_fa_vsm_ay.xyz), dot(n, _2654_fa_vsm_ax.xyz), dot(n, _2654_fa_vsm_ay.xyz));\n        float _4607 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4613 = sqrt(1.0f - (_4607 * _4607));\n        pb = float4(dot(world, _2654_fa_vsm_az.xyz), dot(n, _2654_fa_vsm_az.xyz), _4613, min(_4613 / max(_4607, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4706;\n    int _4777;\n    float _4805;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4423)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4660 = fa_vsm_page_at(param_1, param_2);\n            float _4662 = _4660.w;\n            bool _4663 = _4662 >= 0.0f;\n            has = _4663;\n            none = (_4662 > (-1.5f)) && (!_4663);\n            if (_4663)\n            {\n                float4 param_3 = _4660;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4683 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4683;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4699 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4699;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4706 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4706 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4458;\n            float param_25 = _2654_fa_shadow_cfg.w;\n            float param_26 = _4706;\n            float _4748 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4748;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4777 = end;\n            }\n            else\n            {\n                _4777 = m + 1;\n            }\n            m = _4777;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4423)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2654_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4805 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4805 = _2654_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4824 = _2654_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4805, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4433 - (fa_shadow_split_at(param_29) - _4824)) / _4824, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4423)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4423)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4873 = max(_2654_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2654_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4433 - (_2654_fa_shadow_split.x - _4873)) / _4873, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4894;\n        if ((found + 1) < _4414)\n        {\n            _4894 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4894 = 1.0f;\n        }\n        s = lerp(s, _4894, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _5066 = _790_fa_ct_b.y > 0.5f;\n    bool _5072;\n    if (_5066)\n    {\n        _5072 = _790_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5072 = _5066;\n    }\n    if (_5072)\n    {\n        float _5086 = dot(_790_fa_ct_fwd.xyz, fa_world_pos) + _790_fa_ct_fwd.w;\n        float4 _5094 = float4(fa_world_pos, 1.0f);\n        float _5100 = dot(_790_fa_ct_vpw, _5094);\n        if (_5100 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5119 = float2(dot(_790_fa_ct_vpx, _5094), dot(_790_fa_ct_vpy, _5094)) / _5100.xx;\n            float _5124 = (_5119.x * 0.5f) + 0.5f;\n            float _5128;\n            if (_790_fa_ct_a.y > 0.5f)\n            {\n                _5128 = (_5119.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5128 = 0.5f - (_5119.y * 0.5f);\n            }\n            bool _5144 = _5124 >= 0.0f;\n            bool _5150;\n            if (_5144)\n            {\n                _5150 = _5124 < 1.0f;\n            }\n            else\n            {\n                _5150 = _5144;\n            }\n            bool _5156;\n            if (_5150)\n            {\n                _5156 = _5128 >= 0.0f;\n            }\n            else\n            {\n                _5156 = _5150;\n            }\n            bool _5162;\n            if (_5156)\n            {\n                _5162 = _5128 < 1.0f;\n            }\n            else\n            {\n                _5162 = _5156;\n            }\n            if (_5162)\n            {\n                float4 _5187 = fa_screen_tex.Load(int3(clamp(int2(float2(_5124, _5128) * _790_fa_ct_a.zw), int2(0, 0), int2(_790_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5190 = _5187.w > 0.5f;\n                bool _5206;\n                if (_5190)\n                {\n                    _5206 = abs(_5086 - _5187.x) <= (((0.00200000009499490261077880859375f * _5086) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5206 = _5190;\n                }\n                if (_5206)\n                {\n                    rt_hit = true;\n                    rt_vis = _5187.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5213 = !rt_hit;\n    bool _5220;\n    if (!_5213)\n    {\n        _5220 = _790_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5220 = _5213;\n    }\n    if (_5220)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5229 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5229;\n    }\n    if (rt_hit)\n    {\n        float _5236;\n        if (_790_fa_ct_b.z > 0.5f)\n        {\n            _5236 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5236 = rt_vis;\n        }\n        return _5236;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5259 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5262 = _5259.w > 0.5f;\n    bool _5272;\n    if (_5262)\n    {\n        _5272 = abs(d - _5259.x) <= tol;\n    }\n    else\n    {\n        _5272 = _5262;\n    }\n    if (_5272)\n    {\n        best = min(best, mod(floor(_5259.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3489 = int(face.y + 0.5f);\n    int _3500 = 32 >> _3489;\n    int _3503 = 32 >> ((want < _3489) ? _3489 : want);\n    int n = _3503;\n    float2 _3515 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3527 = int2(clamp(floor(_3515 * float(_3503)), 0.0f.xx, float(_3503 - 1).xx));\n    int2 page = _3527;\n    int _3545 = (((((_3500 * _3500) - (_3503 * _3503)) * 4) / 3) + (_3527.y * _3503)) + _3527.x;\n    int param = int(face.x + 0.5f) + (_3545 >> 2);\n    float4 _3555 = fa_light_texel(param);\n    int _3558 = _3545 & 3;\n    float _3562;\n    if (_3558 == 0)\n    {\n        _3562 = _3555.x;\n    }\n    else\n    {\n        float _3570;\n        if (_3558 == 1)\n        {\n            _3570 = _3555.y;\n        }\n        else\n        {\n            float _3578;\n            if (_3558 == 2)\n            {\n                _3578 = _3555.z;\n            }\n            else\n            {\n                _3578 = _3555.w;\n            }\n            _3570 = _3578;\n        }\n        _3562 = _3570;\n    }\n    if (_3562 < 0.5f)\n    {\n        return -1;\n    }\n    int _3597 = int(_3562 + 0.5f);\n    int _3601 = (_3597 >> 14) & 15;\n    int _3603 = 32 >> _3601;\n    n = _3603;\n    float _3606 = float(_3603);\n    page = int2(clamp(floor(_3515 * _3606), 0.0f.xx, float(_3603 - 1).xx));\n    int _3618 = (_3597 & 16383) - 1;\n    int _3623 = int(_2654_fa_vsm_az.w + 0.5f);\n    float _3634 = ((2.0f * face.z) * q.z) / (_3606 * 128.0f);\n    float _3639;\n    if (biases.y > 0.0f)\n    {\n        _3639 = biases.y;\n    }\n    else\n    {\n        _3639 = 1.5f * _3634;\n    }\n    float3 _3653 = q + (dq * _3639);\n    float _3661 = _3653.z;\n    int _3681 = _3618 / _3623;\n    float2 _3691 = float2(float(_3618 - (_3681 * _3623)), float(_3681)) * 136.0f;\n    uv = ((_3691 + 4.0f.xx) + clamp(((((_3653.xy / ((2.0f * face.z) * max(_3661, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2654_fa_vsm_atlas.xy;\n    rect = float4((_3691 + 0.5f.xx) / _2654_fa_vsm_atlas.xy, (_3691 + 135.5f.xx) / _2654_fa_vsm_atlas.xy);\n    float _3721;\n    if (biases.x > 0.0f)\n    {\n        _3721 = biases.x;\n    }\n    else\n    {\n        _3721 = 1.5f * _3634;\n    }\n    z = float4(_3661 - (_3721 * (1.0f + (0.5f * biases.z))), _3634, (_3634 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3597 >> 18);\n    return _3601;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3755 = _790_fa_pbr.z < 0.5f;\n    bool _3762;\n    if (!_3755)\n    {\n        _3762 = _2654_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3762 = _3755;\n    }\n    if (_3762)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2654_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3775 = fa_light_texel(param);\n    float _3776 = _3775.x;\n    if (_3776 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3785 = int(_3776 + 0.5f);\n    int param_1 = _3785;\n    float4 _3789 = fa_light_texel(param_1);\n    int param_2 = _3785 + 1;\n    float4 _3794 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3797 = _3789.y;\n    if (_3797 > 0.0f)\n    {\n        float _3814 = 1.0f - smoothstep(0.75f * _3797, _3797, length(world - _2654_fa_shadow_eye.xyz));\n        fade = _3814;\n        if (_3814 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3822 = _3789.x;\n    bool _3823 = _3822 > 2.5f;\n    int face = 0;\n    bool _3827 = _3822 > 3.5f;\n    bool _3839;\n    if (!_3827)\n    {\n        bool _3832 = !_3823;\n        bool _3838;\n        if (_3832)\n        {\n            _3838 = _3822 > 1.5f;\n        }\n        else\n        {\n            _3838 = _3832;\n        }\n        _3839 = _3838;\n    }\n    else\n    {\n        _3839 = _3827;\n    }\n    if (_3839)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3853 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3859 = sqrt(1.0f - (_3853 * _3853));\n    int _3864 = int(_3789.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3823)\n    {\n        int param_4 = _3785 + 2;\n        float4 _3883 = fa_light_texel(param_4);\n        int param_5 = (_3785 + 3) + face;\n        float4 _3890 = fa_light_texel(param_5);\n        if (_3890.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3901 = world - lpos;\n        float3 axis;\n        if (_3827)\n        {\n            int param_6 = face;\n            float3 param_7 = _3901;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3859;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3785 + 4;\n            float3 _3931 = fa_light_texel(param_12).xyz;\n            int param_13 = _3785 + 5;\n            float3 _3937 = fa_light_texel(param_13).xyz;\n            int param_14 = _3785 + 6;\n            float3 _3943 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3901, _3931), dot(_3901, _3937), dot(_3901, _3943));\n            float3 _3963 = float3(dot(n, _3931), dot(n, _3937), dot(n, _3943));\n            axis = _3963;\n            dq = _3963 * _3859;\n        }\n        planes = _3883.xy;\n        bool _3973 = q.z < _3883.x;\n        bool _3982;\n        if (!_3973)\n        {\n            _3982 = q.z > planes.y;\n        }\n        else\n        {\n            _3982 = _3973;\n        }\n        bool _3995;\n        if (!_3982)\n        {\n            _3995 = abs(q.x) > (_3883.w * q.z);\n        }\n        else\n        {\n            _3995 = _3982;\n        }\n        bool _4008;\n        if (!_3995)\n        {\n            _4008 = abs(q.y) > (_3883.w * q.z);\n        }\n        else\n        {\n            _4008 = _3995;\n        }\n        if (_4008)\n        {\n            return 1.0f;\n        }\n        float _4015 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3794.xy, min(sqrt(1.0f - (_4015 * _4015)) / max(abs(dot(n, _3901)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3890.xy, _3883.w, 0.0f);\n        int _4088 = clamp(int(floor(log2(max(max((_2654_fa_vsm_sel.x * dot(world - _2654_fa_shadow_eye.xyz, _2654_fa_shadow_fwd.xyz)) + _2654_fa_vsm_sel.y, 0.0f) / max(_3883.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3794.z)), int(_3890.z + 0.5f), 5);\n        own = _4088;\n        bool _4093 = (_3864 == 2) && (_4088 < 5);\n        wide = _4093;\n        tries = _4093 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4102 = (_3785 + 2) + (face * 6);\n        int param_15 = _4102;\n        int param_16 = _4102 + 1;\n        int param_17 = _4102 + 3;\n        float4 _4116 = fa_light_texel(param_17);\n        int param_18 = _4102 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4102 + 5;\n        float4 _4125 = fa_light_texel(param_19);\n        float _4137 = _4125.x * max(dot(_4116, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4154 = clamp(dot(n, _4116.xyz), -1.0f, 1.0f);\n        float _4173 = min(sqrt(1.0f - (_4154 * _4154)) / max(abs(dot(n, world - lpos)) / max(dot(_4116, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4176 = _3794.y;\n        float _4178;\n        if (_4176 > 0.0f)\n        {\n            _4178 = _4176;\n        }\n        else\n        {\n            _4178 = 1.5f * _4137;\n        }\n        float4 _4198 = float4(world + (n * (_4178 * _3859)), 1.0f);\n        float _4202 = dot(_4116, _4198);\n        if (_4202 < _4125.y)\n        {\n            return 1.0f;\n        }\n        float2 _4219 = float2(dot(fa_light_texel(param_15), _4198), dot(fa_light_texel(param_16), _4198)) / _4202.xx;\n        uv = _4219;\n        bool _4224 = _4219.x < rect.x;\n        bool _4233;\n        if (!_4224)\n        {\n            _4233 = uv.x > rect.z;\n        }\n        else\n        {\n            _4233 = _4224;\n        }\n        bool _4242;\n        if (!_4233)\n        {\n            _4242 = uv.y < rect.y;\n        }\n        else\n        {\n            _4242 = _4233;\n        }\n        bool _4251;\n        if (!_4242)\n        {\n            _4251 = uv.y > rect.w;\n        }\n        else\n        {\n            _4251 = _4242;\n        }\n        if (_4251)\n        {\n            return 1.0f;\n        }\n        float _4257 = _3794.x;\n        float _4259;\n        if (_4257 > 0.0f)\n        {\n            _4259 = _4257;\n        }\n        else\n        {\n            _4259 = 1.5f * _4137;\n        }\n        z = float4(_4202 - (_4259 * (1.0f + (0.5f * _4173))), _4137, (_4137 * min(_4173, 3.0f)) * 0.5f, 0.0f);\n        planes = _4125.yz;\n    }\n    float s = -1.0f;\n    int _4299;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4331;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3823)\n        {\n            if (wide)\n            {\n                _4299 = min((own + 2), 5);\n            }\n            else\n            {\n                _4299 = own;\n            }\n            int param_20 = _4299;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4320 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4320;\n            if (_4320 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4331 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4331 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3864;\n        float param_37 = _3789.w;\n        float param_38 = _4331;\n        float _4374 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4374 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4374;\n        if (_3823)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4394;\n    if (s < 0.0f)\n    {\n        _4394 = 1.0f;\n    }\n    else\n    {\n        _4394 = lerp(1.0f, s, fade);\n    }\n    return _4394;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5292 = _790_fa_ct_b.w > 0.5f;\n    bool _5298;\n    if (_5292)\n    {\n        _5298 = _790_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5298 = _5292;\n    }\n    bool _5304;\n    if (_5298)\n    {\n        _5304 = _2654_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5304 = _5298;\n    }\n    if (_5304)\n    {\n        int param = (int(_2654_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5316 = fa_light_texel(param);\n        float _5317 = _5316.z;\n        if (_5317 > 0.5f)\n        {\n            traced = true;\n            float _5330 = dot(_790_fa_ct_fwd.xyz, world) + _790_fa_ct_fwd.w;\n            float _5336 = ((0.00200000009499490261077880859375f * _5330) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5342 = float4(world, 1.0f);\n            float _5347 = dot(_790_fa_ct_vpw, _5342);\n            if (_5347 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5364 = float2(dot(_790_fa_ct_vpx, _5342), dot(_790_fa_ct_vpy, _5342)) / _5347.xx;\n                float _5369 = (_5364.x * 0.5f) + 0.5f;\n                float _5373;\n                if (_790_fa_ct_a.y > 0.5f)\n                {\n                    _5373 = (_5364.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5373 = 0.5f - (_5364.y * 0.5f);\n                }\n                bool _5389 = _5369 >= 0.0f;\n                bool _5395;\n                if (_5389)\n                {\n                    _5395 = _5369 < 1.0f;\n                }\n                else\n                {\n                    _5395 = _5389;\n                }\n                bool _5401;\n                if (_5395)\n                {\n                    _5401 = _5373 >= 0.0f;\n                }\n                else\n                {\n                    _5401 = _5395;\n                }\n                bool _5407;\n                if (_5401)\n                {\n                    _5407 = _5373 < 1.0f;\n                }\n                else\n                {\n                    _5407 = _5401;\n                }\n                if (_5407)\n                {\n                    int2 _5414 = int2(_790_fa_ct_a.zw);\n                    int2 _5425 = clamp(int2(float2(_5369, _5373) * _790_fa_ct_a.zw), int2(0, 0), _5414 - int2(1, 1));\n                    float _5429;\n                    if (_5317 < 1.5f)\n                    {\n                        _5429 = 1.0f;\n                    }\n                    else\n                    {\n                        _5429 = (_5317 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5444 = fa_screen_tex.Load(int3(_5425, 0));\n                    bool _5447 = _5444.w > 0.5f;\n                    bool _5457;\n                    if (_5447)\n                    {\n                        _5457 = abs(_5330 - _5444.x) <= _5336;\n                    }\n                    else\n                    {\n                        _5457 = _5447;\n                    }\n                    if (_5457)\n                    {\n                        best = mod(floor(_5444.z / _5429), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5425 + int2(-1, -1);\n                        int2 param_2 = _5414;\n                        float param_3 = _5330;\n                        float param_4 = _5336;\n                        float param_5 = _5429;\n                        float param_6 = best;\n                        float _5482 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5482;\n                        int2 param_7 = _5425 + int2(0, -1);\n                        int2 param_8 = _5414;\n                        float param_9 = _5330;\n                        float param_10 = _5336;\n                        float param_11 = _5429;\n                        float param_12 = _5482;\n                        float _5497 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5497;\n                        int2 param_13 = _5425 + int2(1, -1);\n                        int2 param_14 = _5414;\n                        float param_15 = _5330;\n                        float param_16 = _5336;\n                        float param_17 = _5429;\n                        float param_18 = _5497;\n                        float _5512 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5512;\n                        int2 param_19 = _5425 + int2(-1, 0);\n                        int2 param_20 = _5414;\n                        float param_21 = _5330;\n                        float param_22 = _5336;\n                        float param_23 = _5429;\n                        float param_24 = _5512;\n                        float _5527 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5527;\n                        int2 param_25 = _5425 + int2(1, 0);\n                        int2 param_26 = _5414;\n                        float param_27 = _5330;\n                        float param_28 = _5336;\n                        float param_29 = _5429;\n                        float param_30 = _5527;\n                        float _5542 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5542;\n                        int2 param_31 = _5425 + int2(-1, 1);\n                        int2 param_32 = _5414;\n                        float param_33 = _5330;\n                        float param_34 = _5336;\n                        float param_35 = _5429;\n                        float param_36 = _5542;\n                        float _5557 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5557;\n                        int2 param_37 = _5425 + int2(0, 1);\n                        int2 param_38 = _5414;\n                        float param_39 = _5330;\n                        float param_40 = _5336;\n                        float param_41 = _5429;\n                        float param_42 = _5557;\n                        float _5572 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5572;\n                        int2 param_43 = _5425 + int2(1, 1);\n                        int2 param_44 = _5414;\n                        float param_45 = _5330;\n                        float param_46 = _5336;\n                        float param_47 = _5429;\n                        float param_48 = _5572;\n                        float _5587 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5587;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5590 = !traced;\n    bool _5597;\n    if (!_5590)\n    {\n        _5597 = _790_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5597 = _5590;\n    }\n    if (_5597)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5610 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5610;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7742 = _790_fa_ct_a.x < 0.5f;\n    bool _7749;\n    if (!_7742)\n    {\n        _7749 = _2654_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7749 = _7742;\n    }\n    if (_7749)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2654_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7762 = fa_light_texel(param);\n    float _7763 = _7762.y;\n    float len = _7763;\n    if (_7763 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7773 = _790_fa_stereo_px.x > 0.0f;\n    bool _7781;\n    if (_7773)\n    {\n        _7781 = gl_FragCoord.x >= _790_fa_stereo_px.x;\n    }\n    else\n    {\n        _7781 = _7773;\n    }\n    float4 _7782;\n    if (_7781)\n    {\n        _7782 = _790_fa_camera_pos_r;\n    }\n    else\n    {\n        _7782 = _790_fa_camera_pos;\n    }\n    float _7793 = length(world - _7782.xyz);\n    float _7802 = 1.0f - smoothstep(0.5f * _790_fa_ct_b.x, _790_fa_ct_b.x, _7793);\n    if (_7802 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7808 = len;\n    float _7811 = min(_7808, 0.89999997615814208984375f * dist);\n    len = _7811;\n    float _7816 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7793);\n    float _7821 = _7816 + (0.5f * _7811);\n    float3 _7827 = world + (gn * _7816);\n    float _7829 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7890;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7844 = (float(k) + _7829) * 0.083333335816860198974609375f;\n        float3 _7852 = _7827 + (l * (_7844 * len));\n        float4 _7858 = float4(_7852, 1.0f);\n        float _7863 = dot(_790_fa_ct_vpw, _7858);\n        if (_7863 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7881 = float2(dot(_790_fa_ct_vpx, _7858), dot(_790_fa_ct_vpy, _7858)) / _7863.xx;\n        float _7885 = _7881.x * 0.5f;\n        float _7886 = _7885 + 0.5f;\n        if (_790_fa_ct_a.y > 0.5f)\n        {\n            _7890 = (_7881.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7890 = 0.5f - (_7881.y * 0.5f);\n        }\n        bool _7906 = _7886 < 0.0f;\n        bool _7913;\n        if (!_7906)\n        {\n            _7913 = _7886 >= 1.0f;\n        }\n        else\n        {\n            _7913 = _7906;\n        }\n        bool _7920;\n        if (!_7913)\n        {\n            _7920 = _7890 < 0.0f;\n        }\n        else\n        {\n            _7920 = _7913;\n        }\n        bool _7927;\n        if (!_7920)\n        {\n            _7927 = _7890 >= 1.0f;\n        }\n        else\n        {\n            _7927 = _7920;\n        }\n        if (_7927)\n        {\n            break;\n        }\n        float4 _7951 = fa_screen_tex.Load(int3(clamp(int2(float2(_7886, _7890) * _790_fa_ct_a.zw), int2(0, 0), int2(_790_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7951.w < 0.5f)\n        {\n            continue;\n        }\n        float _7969 = (dot(_790_fa_ct_fwd.xyz, _7852) + _790_fa_ct_fwd.w) - _7951.x;\n        if ((_7969 > _7816) && (_7969 < _7821))\n        {\n            occ = max(occ, (1.0f - (_7844 * _7844)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7886, 0.5f - _7885), min(_7890, 1.0f - _7890))));\n        }\n    }\n    return 1.0f - (occ * _7802);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8630 = fa_baked_keep(param);\n    if (_8630 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14520 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14520;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8656 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14522 = _8656.color;\n    float _14523 = _8656.attenuation;\n    float _14524 = _8656.shadow;\n    bool _8660 = shadow_always || fa_light_is_area;\n    bool _8667;\n    if (!_8660)\n    {\n        _8667 = _2654_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8667 = _8660;\n    }\n    bool _8676;\n    if (!_8667)\n    {\n        _8676 = dot(seen, _8656.direction) > 0.0f;\n    }\n    else\n    {\n        _8676 = _8667;\n    }\n    bool _8685;\n    if (!_8676)\n    {\n        _8685 = dot(coat, _8656.direction) > 0.0f;\n    }\n    else\n    {\n        _8685 = _8676;\n    }\n    bool _8692;\n    if (_8685)\n    {\n        _8692 = _8656.type == 0;\n    }\n    else\n    {\n        _8692 = _8685;\n    }\n    if (_8692 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8656.direction;\n        float _8703 = fa_shadow_factor(param_5, param_6);\n        _14524 = _8703;\n        _14522 *= _8703;\n    }\n    else\n    {\n        bool _8718;\n        if (_8685)\n        {\n            _8718 = _8656.type != 0;\n        }\n        else\n        {\n            _8718 = _8685;\n        }\n        bool _8724;\n        if (_8718)\n        {\n            _8724 = _14523 > 0.0f;\n        }\n        else\n        {\n            _8724 = _8718;\n        }\n        if (_8724)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8656.direction;\n            float _8743 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14524 = _8743;\n            _14522 *= _8743;\n        }\n    }\n    bool _8757;\n    if (_8685)\n    {\n        _8757 = _790_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8757 = _8685;\n    }\n    bool _8763;\n    if (_8757)\n    {\n        _8763 = _14523 > 0.0f;\n    }\n    else\n    {\n        _8763 = _8757;\n    }\n    if (_8763)\n    {\n        float _8770;\n        if (_8656.type == 0)\n        {\n            _8770 = 1000000000.0f;\n        }\n        else\n        {\n            _8770 = _8656._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8656.direction;\n        float param_18 = _8770;\n        float _8788 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14524 *= _8788;\n        _14522 *= _8788;\n    }\n    float _8801 = _14523;\n    float _8802 = _8801 * _8630;\n    _14523 = _8802;\n    float3 _8806 = _14522;\n    float3 _8807 = _8806 * _8630;\n    _14522 = _8807;\n    LightSample _14539 = { _8656.direction, _8807, _8802, _14524, _8656._distance, _8656.type };\n    return _14539;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8878 = v - (n * dot(v, n));\n    float3 t = _8878;\n    float _8882 = dot(_8878, _8878);\n    float l2 = _8882;\n    if (_8882 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8892;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8892 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8892 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8892;\n        l2 = dot(_8892, _8892);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9279;\n    if ((j == 0) || (j == 7))\n    {\n        _9279 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9289;\n        if ((j == 3) || (j == 4))\n        {\n            _9289 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9289 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9279 = _9289;\n    }\n    float _9310;\n    if ((j == 1) || (j == 2))\n    {\n        _9310 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9319;\n        if ((j == 5) || (j == 6))\n        {\n            _9319 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9319 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9310 = _9319;\n    }\n    return (pc + (ex * _9279)) + (ey * _9310);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8927 = dot(a, a);\n    float _8931 = dot(b, b);\n    if ((_8927 < 1.0000000195414813782625560981111e-24f) || (_8931 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8945 = a * rsqrt(_8927);\n    float3 _8950 = b * rsqrt(_8931);\n    float _8954 = dot(_8945, _8950);\n    float _8957 = abs(_8954);\n    float g = (((((((((((0.0416471660137176513671875f * _8957) - 0.1924748718738555908203125f) * _8957) + 0.4179156124591827392578125f) * _8957) - 0.616057217121124267578125f) * _8957) + 0.777722418308258056640625f) * _8957) - 0.999542415142059326171875f) * _8957) + 1.570791721343994140625f;\n    if (_8954 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8954 * _8954), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8945, _8950) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9014 = a.z > 0.0f;\n    bool _9018 = b.z > 0.0f;\n    if (_9014 && _9018)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9014 != _9018)\n        {\n            float3 _9053 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9053.z = 0.0f;\n            if (_9014)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9053;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9053;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9053;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9053;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9102 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9128 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9154 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9180 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9102;\n    float3 param_1 = _9128;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9128;\n    float3 param_7 = _9154;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9154;\n    float3 param_13 = _9180;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9180;\n    float3 param_19 = _9102;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9348 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9366;\n    for (int k = 0; k < (2 * _9348); k++)\n    {\n        bool _9363 = k >= _9348;\n        if (_9363)\n        {\n            _9366 = k - _9348;\n        }\n        else\n        {\n            _9366 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9348 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9412 = 2 * _9366;\n            int param_4 = _9412 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9412 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9412 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9449 = _9363.xxxx;\n        float4 param_16 = float4(_9449.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9449.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9449.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9449.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9460 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9363)\n        {\n            float2 _14846 = sum;\n            _14846.y = _14846.y + _9460;\n            sum = _14846;\n        }\n        else\n        {\n            float2 _14849 = sum;\n            _14849.x = _14849.x + _9460;\n            sum = _14849;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9484 = fa_light_base(param);\n    int param_1 = _9484;\n    int param_2 = _9484 + 1;\n    int param_3 = _9484 + 2;\n    int param_4 = _9484 + 4;\n    float4 _9506 = fa_light_texel(param_4);\n    int param_5 = _9484 + 5;\n    float4 _9511 = fa_light_texel(param_5);\n    int param_6 = _9484 + 6;\n    float4 _9516 = fa_light_texel(param_6);\n    float _9517 = _9516.w;\n    float3 _9522 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9524 = _9517 < 1.5f;\n    bool _9531;\n    if (_9524)\n    {\n        _9531 = dot(normalize(fa_light_texel(param_3).xyz), _9522) >= 0.0f;\n    }\n    else\n    {\n        _9531 = _9524;\n    }\n    if (_9531)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9540 = (_9517 > 0.5f) && _9524;\n    float _9544 = _9540 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9547 = _9506.xyz;\n    float _9549 = _9506.w;\n    float3 _9555 = _9511.xyz;\n    float _9557 = _9511.w;\n    float3 up = _9555 * (_9557 * _9544);\n    float _9563;\n    if (_9540)\n    {\n        _9563 = (3.1415927410125732421875f * _9549) * _9549;\n    }\n    else\n    {\n        _9563 = (4.0f * _9549) * _9557;\n    }\n    if (_9517 > 1.5f)\n    {\n        float3 _9589 = cross(_9547, -_9522);\n        float3 perp = _9589;\n        float _9593 = dot(_9589, _9589);\n        float3 _9596;\n        if (_9593 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9596 = perp * rsqrt(_9593);\n        }\n        else\n        {\n            _9596 = _9555;\n        }\n        perp = _9596;\n        up = _9596 * _9557;\n    }\n    float _9617 = max(_9563, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9627 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9627;\n    float3 param_10 = n;\n    float3 param_11 = _9522;\n    float3 param_12 = _9627;\n    float3 param_13 = n;\n    float3 param_14 = _9547 * (_9549 * _9544);\n    float3 param_15 = _9627;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9658 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9658;\n    float2 param_21 = _9658 + float2(64.0f, 0.0f);\n    float4 _9668 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9517;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9680 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9680.x) + (((f0 * _9668.x) + ((f90.xxx - f0) * _9668.y)) * _9680.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9522, _9522)) + _9617) / _9617) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7353 = 1.0f / alpha;\n    return ((2.0f + _7353) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7353)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7388 = max(dot(L.nc, l), 0.0f);\n    float _7394 = max(dot(L.nc, h), 0.0f);\n    float _7403 = ((_7394 * _7394) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7403) * _7403)) * (0.5f / max(lerp((2.0f * _7388) * L.coat_ndv, _7388 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7388)) * _7388;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9717;\n    if (L.sheen_on)\n    {\n        _9717 = L.sheen_scale;\n    }\n    else\n    {\n        _9717 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9717);\n    float3 _9730 = normalize(l + v);\n    int param = li;\n    float3 _9741 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9750 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9730), 0.0f);\n        float param_3 = _9750;\n        float param_4 = ndv;\n        result += ((L.sheen * _9741) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9750)) * _9750) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9730;\n        float param_8 = max(dot(v, _9730), 0.0f);\n        result += (_9741 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7256 = tdh / at;\n    float _7260 = bdh / ab;\n    float _7272 = ((_7256 * _7256) + (_7260 * _7260)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7272) * _7272);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7456 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7460 = max(_7456 * 0.25f, 1.0f);\n    float _7482 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7486 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7482) * pow(sqrt(max(1.0f - (_7482 * _7482), 0.0f)), _7456)) * (_7456 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7486) * pow(sqrt(max(1.0f - (_7486 * _7486), 0.0f)), _7460)) * (_7460 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7533 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7546 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7612 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7612) * _7612);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7546 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7533);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7546;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7546 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7533, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7533));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6520 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6523 = _6520.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6523 * _6523, exp2((-9.27999973297119140625f) * ndv)) * _6523) + _6520.y)) + _6520.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5955 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5962 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5969 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5975 = dot(bx.xyz, d);\n    float _5979 = dot(by.xyz, d);\n    float _5983 = dot(bz.xyz, d);\n    float _5989;\n    if (_5975 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5989 = (1.0f - _5955) / _5975;\n    }\n    else\n    {\n        float _6003;\n        if (_5975 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6003 = ((-1.0f) - _5955) / _5975;\n        }\n        else\n        {\n            _6003 = 1000000015047466219876688855040.0f;\n        }\n        _5989 = _6003;\n    }\n    float tx = _5989;\n    float _6020;\n    if (_5979 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6020 = (1.0f - _5962) / _5979;\n    }\n    else\n    {\n        float _6033;\n        if (_5979 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6033 = ((-1.0f) - _5962) / _5979;\n        }\n        else\n        {\n            _6033 = 1000000015047466219876688855040.0f;\n        }\n        _6020 = _6033;\n    }\n    float ty = _6020;\n    float _6049;\n    if (_5983 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6049 = (1.0f - _5969) / _5983;\n    }\n    else\n    {\n        float _6062;\n        if (_5983 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6062 = ((-1.0f) - _5969) / _5983;\n        }\n        else\n        {\n            _6062 = 1000000015047466219876688855040.0f;\n        }\n        _6049 = _6062;\n    }\n    float _6074 = tx;\n    float _6077 = (_6074 > 0.0f) ? _6074 : 1000000015047466219876688855040.0f;\n    tx = _6077;\n    float _6078 = ty;\n    float _6081 = (_6078 > 0.0f) ? _6078 : 1000000015047466219876688855040.0f;\n    ty = _6081;\n    float _6091 = min(_6077, min(_6081, (_6049 > 0.0f) ? _6049 : 1000000015047466219876688855040.0f));\n    if (_6091 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6107 = (fa_world_pos + (d * _6091)) - posw.xyz;\n    float3 _6112;\n    if (dot(_6107, _6107) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6112 = normalize(_6107);\n    }\n    else\n    {\n        _6112 = d;\n    }\n    return _6112;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5788;\n    if (lv == 0)\n    {\n        _5788 = 0.0f;\n    }\n    else\n    {\n        _5788 = res + 2.0f;\n    }\n    float _5798;\n    if (lv == 0)\n    {\n        _5798 = 0.0f;\n    }\n    else\n    {\n        _5798 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5788, _5798)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5844;\n    if (res > 64.5f)\n    {\n        _5844 = 5.0f;\n    }\n    else\n    {\n        _5844 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5859 = clamp(rough, 0.0f, 1.0f) * (_5844 - 1.0f);\n    int _5866 = int(min(floor(_5859), _5844 - 2.0f));\n    float _5871 = _5859 - float(_5866);\n    float3 param = d;\n    float2 _5875 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5866;\n    float2 param_4 = _5875;\n    float3 _5885 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5871 < 0.00200000009499490261077880859375f)\n    {\n        return _5885;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5866 + 1;\n    float2 param_8 = _5875;\n    return lerp(_5885, fa_probe_level(param_5, param_6, param_7, param_8), _5871.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6138 = (1.0f - _790_fa_rpa_tile.w) - _790_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6142 = _6138 > 0.0005000000237487256526947021484375f;\n    bool _6148;\n    if (_6142)\n    {\n        _6148 = _790_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6148 = _6142;\n    }\n    if (_6148)\n    {\n        float _6154 = rough * rough;\n        float _6183 = 0.60000002384185791015625f * _6154;\n        outc = lerp(lerp(_790_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_790_fa_env_horizon.xyz, _790_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6154)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6183, 0.0500000007450580596923828125f + _6183, d.y).xxx), ((_790_fa_env_sky.xyz + _790_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6154 * 0.60000002384185791015625f).xxx) * _6138;\n    }\n    float4 _6247;\n    float4 _6268;\n    float4 _6282;\n    float4 _6296;\n    float4 _6310;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _790_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6138;\n        bool _6237;\n        if (_6142)\n        {\n            _6237 = _790_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6237 = _6142;\n        }\n        bool run = _6237;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6247 = _790_fa_rpa_tile;\n            }\n            else\n            {\n                _6247 = _790_fa_rpb_tile;\n            }\n            origin = _6247.xy;\n            res = _6247.z;\n            wgt = _6247.w;\n            run = _6247.w > 0.0f;\n            if (t == 1)\n            {\n                _6268 = _790_fa_rpa_pos;\n            }\n            else\n            {\n                _6268 = _790_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6282 = _790_fa_rpa_bx;\n            }\n            else\n            {\n                _6282 = _790_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6296 = _790_fa_rpa_by;\n            }\n            else\n            {\n                _6296 = _790_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6310 = _790_fa_rpa_bz;\n            }\n            else\n            {\n                _6310 = _790_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6268;\n                float4 param_2 = _6282;\n                float4 param_3 = _6296;\n                float4 param_4 = _6310;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7076 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7076, _7076) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7076), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7104;\n            if (L.aniso >= 0.0f)\n            {\n                _7104 = L.b;\n            }\n            else\n            {\n                _7104 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7104, v), _7104), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7135 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7135.x) + (L.f90.xxx * _7135.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7205 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7205.x) + _7205.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _12813 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_12813 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _12813);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_790_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_790_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8072 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8076 = fa_xm_origin(param_1);\n    float2 _8082 = (uv * _8072) - 0.5f.xx;\n    float2 _8085 = frac(_8082);\n    float2 _8088 = floor(_8082);\n    float2 param_2 = _8072;\n    float2 param_3 = _8076;\n    float2 param_4 = _8088;\n    float2 param_5 = _8072;\n    float2 param_6 = _8076;\n    float2 param_7 = _8088 + float2(1.0f, 0.0f);\n    float2 param_8 = _8072;\n    float2 param_9 = _8076;\n    float2 param_10 = _8088 + float2(0.0f, 1.0f);\n    float2 param_11 = _8072;\n    float2 param_12 = _8076;\n    float2 param_13 = _8088 + 1.0f.xx;\n    float3 _8130 = _8085.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8130), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8130), _8085.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8149 = max(_790_fa_tr_b.w - 1.0f, 0.0f);\n    float _8153 = clamp(lod, 0.0f, _8149);\n    int _8157 = int(floor(_8153));\n    int param = _8157;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8167 = float(_8157);\n    float _8168 = _8153 - _8167;\n    bool _8170 = _8168 > 0.001000000047497451305389404296875f;\n    bool _8177;\n    if (_8170)\n    {\n        _8177 = _8167 < _8149;\n    }\n    else\n    {\n        _8177 = _8170;\n    }\n    if (_8177)\n    {\n        int param_2 = _8157 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8168.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8203 = fa_env_brdf(param, param_1);\n    float3 _8227 = ((1.0f.xxx - clamp((f0 * _8203.x) + (f90.xxx * _8203.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8227;\n    float _8233 = max(s.thickness, 0.0f);\n    bool _8238 = _8233 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8238)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8233);\n    }\n    bool _8263 = _790_fa_tr_a.w > 1.5f;\n    bool _8269;\n    if (_8263)\n    {\n        _8269 = _790_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8269 = _8263;\n    }\n    bool _8276;\n    if (!_8269)\n    {\n        _8276 = _790_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8276 = _8269;\n    }\n    if (_8276)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8291 = float4(fa_world_pos, 1.0f);\n    float _8296 = dot(_790_fa_ct_vpw, _8291);\n    float2 uv0 = 0.5f.xx;\n    if (_8296 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8314 = float2(dot(_790_fa_ct_vpx, _8291), dot(_790_fa_ct_vpy, _8291)) / _8296.xx;\n        float _8322;\n        if (_790_fa_ct_a.y > 0.5f)\n        {\n            _8322 = (_8314.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8322 = 0.5f - (_8314.y * 0.5f);\n        }\n        uv0 = float2((_8314.x * 0.5f) + 0.5f, _8322);\n    }\n    if (_790_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8343 = fa_xm_size(param_2);\n        float2 _8351 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8343);\n        if (fa_screen_tex.Load(int3(int2(_8351), 0)).w > 0.5f)\n        {\n            int _8371 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8394 = abs(dx) > _8371;\n                    bool _8402;\n                    if (!_8394)\n                    {\n                        _8402 = abs(dy) > _8371;\n                    }\n                    else\n                    {\n                        _8402 = _8394;\n                    }\n                    if (_8402)\n                    {\n                        continue;\n                    }\n                    float4 _8423 = fa_screen_tex.Load(int3(int2(clamp(_8351 + float2(float(dx), float(dy)), 0.0f.xx, _8343 - 1.0f.xx)), 0));\n                    if (_8423.w > 0.5f)\n                    {\n                        acc += _8423.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8227 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8238)\n    {\n        float4 _8471 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8233), 1.0f);\n        float _8476 = dot(_790_fa_ct_vpw, _8471);\n        uv = 0.5f.xx;\n        if (_8476 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8493 = float2(dot(_790_fa_ct_vpx, _8471), dot(_790_fa_ct_vpy, _8471)) / _8476.xx;\n            float _8501;\n            if (_790_fa_ct_a.y > 0.5f)\n            {\n                _8501 = (_8493.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8501 = 0.5f - (_8493.y * 0.5f);\n            }\n            uv = float2((_8493.x * 0.5f) + 0.5f, _8501);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_790_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2654_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2654_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4938 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4941;\n            if (_4938 == 0)\n            {\n                _4941 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4949;\n                if (_4938 == 1)\n                {\n                    _4949 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4957;\n                    if (_4938 == 2)\n                    {\n                        _4957 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4965;\n                        if (_4938 == 3)\n                        {\n                            _4965 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4975 = (_4938 == 4).xxx;\n                            _4965 = float3(_4975.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4975.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4975.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4957 = _4965;\n                    }\n                    _4949 = _4957;\n                }\n                _4941 = _4949;\n            }\n            paint = lerp(_4941, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4997 = int(_2654_fa_shadow_cfg.x + 0.5f);\n    float _5007 = dot(world - _2654_fa_shadow_eye.xyz, _2654_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5010 = _4997 > 0;\n    bool _5019;\n    if (_5010)\n    {\n        int param = _4997 - 1;\n        _5019 = _5007 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5019 = _5010;\n    }\n    if (_5019)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5023 = _4997 > 1;\n        bool _5030;\n        if (_5023)\n        {\n            _5030 = _5007 > _2654_fa_shadow_split.x;\n        }\n        else\n        {\n            _5030 = _5023;\n        }\n        if (_5030)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5034 = _4997 > 2;\n        bool _5041;\n        if (_5034)\n        {\n            _5041 = _5007 > _2654_fa_shadow_split.y;\n        }\n        else\n        {\n            _5041 = _5034;\n        }\n        if (_5041)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5045 = _4997 > 3;\n        bool _5052;\n        if (_5045)\n        {\n            _5052 = _5007 > _2654_fa_shadow_split.z;\n        }\n        else\n        {\n            _5052 = _5045;\n        }\n        if (_5052)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_790_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _12865 = int(fa_pv_info.x + 0.5f);\n    float3 _12869;\n    if (_12865 == 0)\n    {\n        _12869 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _12876;\n        if (_12865 == 1)\n        {\n            _12876 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _12886 = (_12865 == 2).xxx;\n            _12876 = float3(_12886.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _12886.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _12886.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _12869 = _12876;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _12869 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9897 = int2(frag) & int2(3, 3);\n    int _9900 = _9897.x;\n    int _9903 = _9897.y;\n    int _9904 = _9903 & 1;\n    int _9917 = _9903 >> 1;\n    return (float((4 * ((2 * ((_9900 & 1) ^ _9904)) + _9904)) + ((2 * ((_9900 >> 1) ^ _9917)) + _9917)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9940 = _790_fa_retro.z > 0.5f;\n    if (_9940)\n    {\n        float3 param = c;\n        float3 _9945 = fa_linear_to_srgb(param);\n        c = _9945;\n    }\n    float _9950 = exp2(_790_fa_retro.x) - 1.0f;\n    float _9955;\n    if (_790_fa_retro.y > 0.5f)\n    {\n        float _9965;\n        if (gl_FragCoord.x >= _790_fa_stereo_px.x)\n        {\n            _9965 = _790_fa_stereo_px.x;\n        }\n        else\n        {\n            _9965 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9965, 0.0f);\n        _9955 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9955 = 0.5f;\n    }\n    c = floor((c * _9950) + _9955.xxx) / _9950.xxx;\n    if (_9940)\n    {\n        float3 param_2 = c;\n        float3 _9995 = fa_srgb_to_linear(param_2);\n        c = _9995;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _14043 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _14043 = -_14043;\n    }\n    float2 param = fa_uv;\n    float2 _13118 = fa_retro_uv(param);\n    bool _13125 = _790_fa_stereo_px.x > 0.0f;\n    bool _13133;\n    if (_13125)\n    {\n        _13133 = gl_FragCoord.x >= _790_fa_stereo_px.x;\n    }\n    else\n    {\n        _13133 = _13125;\n    }\n    float4 _13134;\n    if (_13133)\n    {\n        _13134 = _790_fa_camera_pos_r;\n    }\n    else\n    {\n        _13134 = _790_fa_camera_pos;\n    }\n    float3 _13146 = normalize(_13134.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _14056 = { fa_world_pos, _14043, fa_world_tangent, _13118, fa_vertex_color, _13146, gl_FrontFacing };\n    SurfaceInput param_2 = _14056;\n    Surface _13154 = fa_standard_surface(param_2);\n    float3 _14074 = _13154.albedo;\n    float _14075 = _13154.alpha;\n    float3 _14076 = _13154.normal;\n    float _14077 = _13154.metallic;\n    float _14078 = _13154.roughness;\n    float _14079 = _13154.occlusion;\n    float3 _14080 = _13154.emission;\n    float _14081 = _13154.clearcoat;\n    float _14082 = _13154.clearcoat_roughness;\n    float3 _14083 = _13154.sheen_color;\n    float _14084 = _13154.sheen_roughness;\n    float _14085 = _13154.anisotropy;\n    float _14086 = _13154.anisotropy_rotation;\n    float _14087 = _13154.specular;\n    float _14088 = _13154.ior;\n    float3 _14089 = _13154.specular_color;\n    float _14090 = _13154.transmission;\n    float _14091 = _13154.thickness;\n    float3 _14092 = _13154.attenuation_color;\n    float _14093 = _13154.attenuation_distance;\n    float _14094 = _13154.hair;\n    float _14095 = _13154.hair_shift;\n    float _14096 = _13154.hair_secondary_shift;\n    float3 _14097 = _13154.hair_secondary_color;\n    float _14098 = _13154.hair_wrap;\n    float2 _14099 = _13154.hair_flow;\n    SurfaceInput _14064 = { fa_world_pos, _14043, fa_world_tangent, _13118, fa_vertex_color, _13146, gl_FrontFacing };\n    SurfaceInput param_3 = _14064;\n    Surface param_4 = _13154;\n    surface(param_3, param_4);\n    _14074 = param_4.albedo;\n    _14075 = param_4.alpha;\n    _14076 = param_4.normal;\n    _14077 = param_4.metallic;\n    _14078 = param_4.roughness;\n    _14079 = param_4.occlusion;\n    _14080 = param_4.emission;\n    _14081 = param_4.clearcoat;\n    _14082 = param_4.clearcoat_roughness;\n    _14083 = param_4.sheen_color;\n    _14084 = param_4.sheen_roughness;\n    _14085 = param_4.anisotropy;\n    _14086 = param_4.anisotropy_rotation;\n    _14087 = param_4.specular;\n    _14088 = param_4.ior;\n    _14089 = param_4.specular_color;\n    _14090 = param_4.transmission;\n    _14091 = param_4.thickness;\n    _14092 = param_4.attenuation_color;\n    _14093 = param_4.attenuation_distance;\n    _14094 = param_4.hair;\n    _14095 = param_4.hair_shift;\n    _14096 = param_4.hair_secondary_shift;\n    _14097 = param_4.hair_secondary_color;\n    _14098 = param_4.hair_wrap;\n    _14099 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _14043;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _14074 = param_7;\n    _14076 = param_8;\n    if (_790_fa_emissive.w < 0.5f)\n    {\n        Surface _14205 = { _14074, _14075, _14076, _14077, _14078, _14079, _14080, _14081, _14082, _14083, _14084, _14085, _14086, _14087, _14088, _14089, _14090, _14091, _14092, _14093, _14094, _14095, _14096, _14097, _14098, _14099 };\n        Surface param_9 = _14205;\n        float3 param_10 = _14043;\n        fa_apply_weather(param_9, param_10);\n        _14074 = param_9.albedo;\n        _14075 = param_9.alpha;\n        _14076 = param_9.normal;\n        _14077 = param_9.metallic;\n        _14078 = param_9.roughness;\n        _14079 = param_9.occlusion;\n        _14080 = param_9.emission;\n        _14081 = param_9.clearcoat;\n        _14082 = param_9.clearcoat_roughness;\n        _14083 = param_9.sheen_color;\n        _14084 = param_9.sheen_roughness;\n        _14085 = param_9.anisotropy;\n        _14086 = param_9.anisotropy_rotation;\n        _14087 = param_9.specular;\n        _14088 = param_9.ior;\n        _14089 = param_9.specular_color;\n        _14090 = param_9.transmission;\n        _14091 = param_9.thickness;\n        _14092 = param_9.attenuation_color;\n        _14093 = param_9.attenuation_distance;\n        _14094 = param_9.hair;\n        _14095 = param_9.hair_shift;\n        _14096 = param_9.hair_secondary_shift;\n        _14097 = param_9.hair_secondary_color;\n        _14098 = param_9.hair_wrap;\n        _14099 = param_9.hair_flow;\n    }\n    float param_11 = _14075;\n    float _13193 = fa_alpha_clip(param_11);\n    _14075 = _13193;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_790_fa_emissive.w > 0.5f)\n    {\n        result = _14074;\n    }\n    else\n    {\n        float3 _13212 = normalize(_14076);\n        bool _13218 = _790_fa_gi_px.z > 0.5f;\n        bool _13224;\n        if (_13218)\n        {\n            _13224 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _13224 = _13218;\n        }\n        if (_13224)\n        {\n            float3 param_12 = _13212;\n            float3 param_13 = _13146;\n            fa_pv_apply(param_12, param_13);\n        }\n        float _13235 = clamp(_14077, 0.0f, 1.0f);\n        float _13239 = clamp(_14078, 0.0500000007450580596923828125f, 1.0f);\n        float _13243 = _13239 * _13239;\n        float _13247 = _13243 * _13243;\n        float _13252 = max(dot(_13212, _13146), 9.9999997473787516355514526367188e-05f);\n        float _13258 = 1.0f - _13235;\n        float _13259 = clamp(_14090, 0.0f, 1.0f) * _13258;\n        float3 _13268 = (_14074 * _13258) * (1.0f - _13259);\n        float3 _13275 = lerp(0.039999999105930328369140625f.xxx, _14074, _13235.xxx);\n        float3 f0 = _13275;\n        SurfaceInput _14072 = { fa_world_pos, _14043, fa_world_tangent, _13118, fa_vertex_color, _13146, gl_FrontFacing };\n        SurfaceInput param_14 = _14072;\n        Surface _14258 = { _14074, _14075, _14076, _14077, _14078, _14079, _14080, _14081, _14082, _14083, _14084, _14085, _14086, _14087, _14088, _14089, _14090, _14091, _14092, _14093, _14094, _14095, _14096, _14097, _14098, _14099 };\n        Surface param_15 = _14258;\n        float3 param_16 = _13212;\n        float3 param_17 = _13146;\n        float param_18 = _13235;\n        float param_19 = _13239;\n        float3 param_20 = _13275;\n        FaLayers _13291 = fa_layers_setup(param_14, param_15, param_16, param_17, param_18, param_19, param_20);\n        f0 = param_20;\n        float3 param_21 = _13212;\n        float3 lit = (fa_indirect_diffuse(param_21) * _13268) * _14079;\n        if (_13291.on)\n        {\n            lit *= _13291.base_scale;\n        }\n        int _13313 = fa_cl_ndir + fa_cl_local;\n        float3 _13366;\n        float _13437;\n        for (int ln = 0; ln < _13313; ln++)\n        {\n            int param_22 = ln;\n            int _13326 = fa_cl_light(param_22);\n            int param_23 = _13326;\n            if (fa_baked_keep(param_23) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _14043;\n            bool _13339 = _790_fa_leaf_a.x > 0.0f;\n            bool _13346;\n            if (_13339)\n            {\n                int param_24 = _13326;\n                _13346 = fa_light_type(param_24) < 2.5f;\n            }\n            else\n            {\n                _13346 = _13339;\n            }\n            if (_13346)\n            {\n                int param_25 = _13326;\n                float3 param_26 = fa_world_pos;\n                float3 param_27 = _14043;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _13365;\n            if (_13291.on)\n            {\n                _13365 = _13291.coat > 0.0f;\n            }\n            else\n            {\n                _13365 = _13291.on;\n            }\n            if (_13365)\n            {\n                _13366 = _13291.nc;\n            }\n            else\n            {\n                _13366 = _13212;\n            }\n            bool _13386;\n            if (!_13339)\n            {\n                _13386 = _13291.on && _13291.hair_on;\n            }\n            else\n            {\n                _13386 = _13339;\n            }\n            int param_28 = _13326;\n            float3 param_29 = fa_world_pos;\n            float3 param_30 = sgn;\n            float3 param_31 = _13212;\n            float3 param_32 = _13366;\n            bool param_33 = _13386;\n            LightSample _13401 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _13408 = dot(_13212, _13401.direction);\n            float _13409 = max(_13408, 0.0f);\n            float _13415 = _13401.attenuation * _13401.shadow;\n            float3 _13420 = normalize(_13401.direction + _13146);\n            float _13425 = max(dot(_13212, _13420), 0.0f);\n            float _13430 = max(dot(_13146, _13420), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_13291.on)\n                {\n                    _13437 = _13291.f90;\n                }\n                else\n                {\n                    _13437 = 1.0f;\n                }\n                int param_34 = _13326;\n                float3 param_35 = fa_world_pos;\n                float3 param_36 = _13212;\n                float3 param_37 = _13146;\n                float3 param_38 = _13268;\n                float3 param_39 = f0;\n                float param_40 = _13437;\n                float param_41 = _13239;\n                float param_42 = _13252;\n                float param_43 = _13415;\n                float3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_13291.on)\n                {\n                    FaLayers param_44 = _13291;\n                    float3 param_45 = area;\n                    int param_46 = _13326;\n                    float3 param_47 = _13212;\n                    float3 param_48 = _13146;\n                    float3 param_49 = _13401.direction;\n                    float param_50 = _13252;\n                    float param_51 = _13415;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_13291.on)\n                {\n                    FaLayers param_52 = _13291;\n                    float3 param_53 = _13268;\n                    float3 param_54 = f0;\n                    float3 param_55 = _13212;\n                    float3 param_56 = _13146;\n                    float3 param_57 = _13401.direction;\n                    float3 param_58 = _13420;\n                    float param_59 = _13409;\n                    float param_60 = _13252;\n                    float param_61 = _13425;\n                    float param_62 = _13430;\n                    float param_63 = _13243;\n                    float param_64 = _13247;\n                    int param_65 = _13326;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _13415));\n                }\n                else\n                {\n                    float _13539 = ((_13425 * _13425) * (_13247 - 1.0f)) + 1.0f;\n                    int param_66 = _13326;\n                    lit += (((_13268 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13430, 5.0f))) * (((_13247 / ((3.1415927410125732421875f * _13539) * _13539)) * (0.5f / max(lerp((2.0f * _13409) * _13252, _13409 + _13252, _13243), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13409))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_13409 * _13415));\n                }\n            }\n            if (_13339 && (!fa_light_is_area))\n            {\n                float _13607 = clamp(-_13408, 0.0f, 1.0f);\n                if (_13607 > 0.0f)\n                {\n                    int param_67 = _13326;\n                    lit += (((_13268 * _790_fa_leaf_b.xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_13415 * _13607) * pow(clamp(dot(_13146, -_13401.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _790_fa_leaf_a.y)) * _790_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_68 = _13291;\n        float3 param_69 = _13212;\n        float3 param_70 = _13146;\n        float3 param_71 = f0;\n        float param_72 = _13239;\n        float param_73 = _14079;\n        float3 param_74 = _13212;\n        float param_75 = _13239;\n        lit += (fa_layers_ibl(param_68, param_69, param_70, param_71, param_72, param_73) * fa_pv_reflect(param_74, param_75));\n        if (_13259 > 0.0f)\n        {\n            float _13674;\n            if (_13291.on)\n            {\n                _13674 = _13291.f90;\n            }\n            else\n            {\n                _13674 = 1.0f;\n            }\n            float _13682;\n            if (_13291.on)\n            {\n                _13682 = _13291.base_scale;\n            }\n            else\n            {\n                _13682 = 1.0f;\n            }\n            Surface _14285 = { _14074, _14075, _14076, _14077, _14078, _14079, _14080, _14081, _14082, _14083, _14084, _14085, _14086, _14087, _14088, _14089, _14090, _14091, _14092, _14093, _14094, _14095, _14096, _14097, _14098, _14099 };\n            Surface param_76 = _14285;\n            float3 param_77 = _13212;\n            float3 param_78 = _13146;\n            float param_79 = _13239;\n            float3 param_80 = f0;\n            float param_81 = _13674;\n            float param_82 = _13682;\n            float param_83 = _13259;\n            float param_84 = fa_tr_blend;\n            float3 _13706 = fa_transmitted(param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83, param_84);\n            fa_tr_blend = param_84;\n            lit += _13706;\n        }\n        result = lit;\n    }\n    float3 _13713 = result;\n    float3 _13714 = _13713 + _14080;\n    result = _13714;\n    float3 param_85 = _13714;\n    float3 param_86 = fa_world_pos;\n    float3 _13720 = fa_shadow_debug(param_85, param_86);\n    result = _13720;\n    float3 param_87 = _13720;\n    result = fa_pv_debug(param_87);\n    bool _13726 = _790_fa_fog.w > 0.0f;\n    bool _13733;\n    if (!_13726)\n    {\n        _13733 = _790_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13733 = _13726;\n    }\n    if (_13733)\n    {\n        bool _13749;\n        if (_13125)\n        {\n            _13749 = gl_FragCoord.x >= _790_fa_stereo_px.x;\n        }\n        else\n        {\n            _13749 = _13125;\n        }\n        float4 _13750;\n        if (_13749)\n        {\n            _13750 = _790_fa_camera_pos_r;\n        }\n        else\n        {\n            _13750 = _790_fa_camera_pos;\n        }\n        float3 _13760 = fa_world_pos - _13750.xyz;\n        float _13766 = dot(_13760, _790_fa_fog_c.xyz);\n        bool _13770 = _790_fa_fog_c.w > 0.5f;\n        float _13771;\n        if (_13770)\n        {\n            _13771 = _13766;\n        }\n        else\n        {\n            _13771 = length(_13760);\n        }\n        float _13783 = _13771 - _790_fa_fog_b.x;\n        if (_13783 > 0.0f)\n        {\n            float _13792 = _790_fa_fog.w * _13783;\n            float tau = _13792 * _13792;\n            if (_790_fa_fog_b.y > 0.0f)\n            {\n                float _13808;\n                if (_13770)\n                {\n                    _13808 = fa_world_pos.y - (_790_fa_fog_c.y * _13766);\n                }\n                else\n                {\n                    bool _13828;\n                    if (_13125)\n                    {\n                        _13828 = gl_FragCoord.x >= _790_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13828 = _13125;\n                    }\n                    float4 _13829;\n                    if (_13828)\n                    {\n                        _13829 = _790_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13829 = _790_fa_camera_pos;\n                    }\n                    _13808 = _13829.y;\n                }\n                float _13848 = lerp(_13808, fa_world_pos.y, clamp(_790_fa_fog_b.x / _13771, 0.0f, 1.0f));\n                float _13852 = fa_world_pos.y - _13848;\n                float _13857 = _13848 - _790_fa_fog_b.z;\n                float _13862 = fa_world_pos.y - _790_fa_fog_b.z;\n                bool _13865 = _13857 <= 0.0f;\n                bool _13866 = !_13865;\n                bool _13872;\n                if (_13866)\n                {\n                    _13872 = _790_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13872 = _13865;\n                }\n                float _13873;\n                if (_13872)\n                {\n                    _13873 = _790_fa_fog_b.y;\n                }\n                else\n                {\n                    _13873 = _790_fa_fog_b.y * exp(-min(_790_fa_fog_b.w * _13857, 80.0f));\n                }\n                bool _13900;\n                if (_13866)\n                {\n                    _13900 = _790_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13900 = _13865;\n                }\n                float _13901;\n                if (_13900)\n                {\n                    _13901 = _790_fa_fog_b.y * _13857;\n                }\n                else\n                {\n                    _13901 = (_790_fa_fog_b.y * (1.0f - exp(-min(_790_fa_fog_b.w * _13857, 80.0f)))) / _790_fa_fog_b.w;\n                }\n                bool _13926 = _13862 <= 0.0f;\n                bool _13933;\n                if (!_13926)\n                {\n                    _13933 = _790_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13933 = _13926;\n                }\n                float _13934;\n                if (_13933)\n                {\n                    _13934 = _790_fa_fog_b.y * _13862;\n                }\n                else\n                {\n                    _13934 = (_790_fa_fog_b.y * (1.0f - exp(-min(_790_fa_fog_b.w * _13862, 80.0f)))) / _790_fa_fog_b.w;\n                }\n                float _13961;\n                if (abs(_13852) < 0.001000000047497451305389404296875f)\n                {\n                    _13961 = _13873;\n                }\n                else\n                {\n                    _13961 = (_13934 - _13901) / _13852;\n                }\n                tau += (_13783 * max(_13961, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_790_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13771 - _790_fa_retro_b.x) / max(_790_fa_retro_b.y - _790_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _790_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _14014 = 1.0f - fa_tr_blend;\n        result /= _14014.xxx;\n        _14075 *= _14014;\n    }\n    if (_790_fa_retro.x > 0.0f)\n    {\n        float3 param_88 = result;\n        float3 _14031 = fa_retro_depth(param_88);\n        result = _14031;\n    }\n    fa_frag_color = float4(result, _14075);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_790",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2654",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9819",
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
            "inst_name": "_790",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2654",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9819",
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
            "inst_name": "_790",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2654",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9819",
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
            "inst_name": "_790",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2654",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9819",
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
