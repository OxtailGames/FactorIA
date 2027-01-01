{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6943[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _1091_fa_camera_pos : packoffset(c0);\n    float4 _1091_fa_ambient : packoffset(c1);\n    float4 _1091_fa_base_color : packoffset(c2);\n    float4 _1091_fa_emissive : packoffset(c3);\n    float4 _1091_fa_model_emissive : packoffset(c4);\n    float4 _1091_fa_pbr : packoffset(c5);\n    float4 _1091_fa_maps : packoffset(c6);\n    float4 _1091_fa_fog : packoffset(c7);\n    float4 _1091_fa_fog_b : packoffset(c8);\n    float4 _1091_fa_fog_c : packoffset(c9);\n    float4 _1091_fa_counts : packoffset(c10);\n    float4 _1091_fa_env_sky : packoffset(c11);\n    float4 _1091_fa_env_horizon : packoffset(c12);\n    float4 _1091_fa_time : packoffset(c13);\n    float4 _1091_fa_cl_vpx : packoffset(c14);\n    float4 _1091_fa_cl_vpy : packoffset(c15);\n    float4 _1091_fa_cl_vpw : packoffset(c16);\n    float4 _1091_fa_cl_fwd : packoffset(c17);\n    float4 _1091_fa_cl_grid : packoffset(c18);\n    float4 _1091_fa_cl_info : packoffset(c19);\n    float4 _1091_fa_layers_a : packoffset(c20);\n    float4 _1091_fa_layers_b : packoffset(c21);\n    float4 _1091_fa_layers_c : packoffset(c22);\n    float4 _1091_fa_layers_d : packoffset(c23);\n    float4 _1091_fa_ct_a : packoffset(c24);\n    float4 _1091_fa_ct_b : packoffset(c25);\n    float4 _1091_fa_ct_vpx : packoffset(c26);\n    float4 _1091_fa_ct_vpy : packoffset(c27);\n    float4 _1091_fa_ct_vpw : packoffset(c28);\n    float4 _1091_fa_ct_fwd : packoffset(c29);\n    float4 _1091_fa_tr_a : packoffset(c30);\n    float4 _1091_fa_tr_b : packoffset(c31);\n    float4 _1091_fa_probe_sh[9] : packoffset(c32);\n    float4 _1091_fa_atlas : packoffset(c41);\n    float4 _1091_fa_rpa_tile : packoffset(c42);\n    float4 _1091_fa_rpa_pos : packoffset(c43);\n    float4 _1091_fa_rpa_bx : packoffset(c44);\n    float4 _1091_fa_rpa_by : packoffset(c45);\n    float4 _1091_fa_rpa_bz : packoffset(c46);\n    float4 _1091_fa_rpb_tile : packoffset(c47);\n    float4 _1091_fa_rpb_pos : packoffset(c48);\n    float4 _1091_fa_rpb_bx : packoffset(c49);\n    float4 _1091_fa_rpb_by : packoffset(c50);\n    float4 _1091_fa_rpb_bz : packoffset(c51);\n    float4 _1091_fa_gi : packoffset(c52);\n    float4 _1091_fa_gi_px : packoffset(c53);\n    float4 _1091_fa_pv : packoffset(c54);\n    float4 _1091_fa_retro : packoffset(c55);\n    float4 _1091_fa_retro_b : packoffset(c56);\n    float4 _1091_fa_layers_e : packoffset(c57);\n    float4 _1091_fa_layers_f : packoffset(c58);\n    float4 _1091_fa_leaf_a : packoffset(c59);\n    float4 _1091_fa_leaf_b : packoffset(c60);\n    float4 _1091_fa_weather : packoffset(c61);\n    float4 _1091_fa_weather2 : packoffset(c62);\n    float4 _1091_fa_vt[5] : packoffset(c63);\n    float4 _1091_fa_weather3 : packoffset(c68);\n    float4 _1091_fa_weather4 : packoffset(c69);\n    float4 _1091_fa_camera_pos_r : packoffset(c70);\n    float4 _1091_fa_stereo_px : packoffset(c71);\n    float4 _1091_fa_fg0 : packoffset(c72);\n    float4 _1091_fa_fg1 : packoffset(c73);\n    float4 _1091_fa_fg_rect : packoffset(c74);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2881_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2881_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2881_fa_shadow_info[4] : packoffset(c20);\n    float4 _2881_fa_shadow_split : packoffset(c24);\n    float4 _2881_fa_shadow_cfg : packoffset(c25);\n    float4 _2881_fa_shadow_bias : packoffset(c26);\n    float4 _2881_fa_shadow_eye : packoffset(c27);\n    float4 _2881_fa_shadow_fwd : packoffset(c28);\n    float4 _2881_fa_shadow_lcfg : packoffset(c29);\n    float4 _2881_fa_vsm_win[12] : packoffset(c30);\n    float4 _2881_fa_vsm_ax : packoffset(c42);\n    float4 _2881_fa_vsm_ay : packoffset(c43);\n    float4 _2881_fa_vsm_az : packoffset(c44);\n    float4 _2881_fa_vsm_sel : packoffset(c45);\n    float4 _2881_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_screen_tex : register(t11);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_tex : register(t7);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8653;\n    if (_1091_fa_retro_b.z > 0.5f)\n    {\n        _8653 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8653 = uv;\n    }\n    return _8653;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _2144 = _1091_fa_cl_info.x < 0.0f;\n    bool _2151;\n    if (!_2144)\n    {\n        _2151 = _1091_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _2151 = _2144;\n    }\n    bool _2159;\n    if (!_2151)\n    {\n        _2159 = _1091_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _2159 = _2151;\n    }\n    bool _2166;\n    if (!_2159)\n    {\n        _2166 = _1091_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _2166 = _2159;\n    }\n    bool _2173;\n    if (!_2166)\n    {\n        _2173 = _1091_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _2173 = _2166;\n    }\n    if (_2173)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _2182 = float4(world_pos, 1.0f);\n    float _2188 = dot(_1091_fa_cl_vpw, _2182);\n    if (!(_2188 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2210 = float2(dot(_1091_fa_cl_vpx, _2182), dot(_1091_fa_cl_vpy, _2182)) / _2188.xx;\n    int _2214 = int(_1091_fa_cl_grid.x);\n    int _2218 = int(_1091_fa_cl_grid.y);\n    int param = (int(_1091_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_1091_fa_cl_fwd.xyz, world_pos) + _1091_fa_cl_fwd.w, _1091_fa_cl_grid.w) / _1091_fa_cl_grid.w) * _1091_fa_cl_grid.z)), 0, int(_1091_fa_cl_info.y) - 1) * _2218) + clamp(int(floor(((_2210.y * 0.5f) + 0.5f) * _1091_fa_cl_grid.y)), 0, _2218 - 1)) * _2214)) + clamp(int(floor(((_2210.x * 0.5f) + 0.5f) * _1091_fa_cl_grid.x)), 0, _2214 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2294 = fa_cluster_texel(param);\n    return int2(int(_2294.x), int(_2294.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7964 = dot(_1091_fa_ct_fwd.xyz, world_pos) + _1091_fa_ct_fwd.w;\n    float _7967 = fwidth(_7964);\n    bool _7970 = _1091_fa_ct_b.y > 0.5f;\n    bool _7977;\n    if (!_7970)\n    {\n        _7977 = _1091_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7977 = _7970;\n    }\n    if (_7977)\n    {\n        fa_rt_slope = min(1.5f * _7967, 0.100000001490116119384765625f * _7964);\n    }\n    fa_cl_ndir = int(_1091_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7992 = fa_cluster_lookup(param);\n    fa_cl_slot = _7992.x;\n    fa_cl_local = _7992.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _8232;\n    if (info.x < 0.0f)\n    {\n        _8232 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _8232 = info.x;\n    }\n    int _8243 = int(_8232);\n    int param = _8243 + (level >> 1);\n    float4 _8250 = fa_vt_texel(param);\n    float2 _8255;\n    if ((level & 1) == 0)\n    {\n        _8255 = _8250.xy;\n    }\n    else\n    {\n        _8255 = _8250.zw;\n    }\n    float2 _8273 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _8276 = frac(uv);\n    float2 _8290 = min(floor((_8276 * _8273) * 0.0078125f.xx), ceil(_8273 * 0.0078125f.xx) - 1.0f.xx);\n    int _8306 = (int(_8255.x) + (int(_8290.y) * int(_8255.y))) + int(_8290.x);\n    int param_1 = (_8243 + 8) + (_8306 >> 2);\n    float4 _8314 = fa_vt_texel(param_1);\n    int _8317 = _8306 & 3;\n    float _8321;\n    if (_8317 == 0)\n    {\n        _8321 = _8314.x;\n    }\n    else\n    {\n        float _8329;\n        if (_8317 == 1)\n        {\n            _8329 = _8314.y;\n        }\n        else\n        {\n            float _8337;\n            if (_8317 == 2)\n            {\n                _8337 = _8314.z;\n            }\n            else\n            {\n                _8337 = _8314.w;\n            }\n            _8329 = _8337;\n        }\n        _8321 = _8329;\n    }\n    float _8351 = max(_8321 - 1.0f, 0.0f);\n    float _8355 = floor(_8351 * 0.000244140625f);\n    float _8360 = _8351 - (_8355 * 4096.0f);\n    float _8364 = floor(_8360 * 0.015625f);\n    float2 _8380 = max(floor(info.yz * exp2(-_8355)), 1.0f.xx);\n    return float4((((float2(_8360 - (_8364 * 64.0f), _8364) * 136.0f) + 4.0f.xx) + clamp((_8276 * _8380) - (min(floor(_8290 * exp2(float(level) - _8355)), ceil(_8380 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _8380 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _8433 = dx * info.yz;\n    float2 _8438 = dy * info.yz;\n    float _8442 = dot(_8433, _8433);\n    float _8446 = dot(_8438, _8438);\n    float _8467 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _8476 = clamp((0.5f * log2(max(max(min(_8442, _8446), max(_8442, _8446) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _8467);\n    float _8479 = floor(_8476);\n    weight = _8476 - _8479;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_8479);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_8479 + 1.0f, _8467));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _8506 = dx * tap.zw;\n    float2 _8511 = dy * tap.zw;\n    float _8519 = max(length(_8506), length(_8511)) * side;\n    float _8523;\n    if (_8519 > 4.0f)\n    {\n        _8523 = 4.0f / _8519;\n    }\n    else\n    {\n        _8523 = 1.0f;\n    }\n    return float4(_8506 * _8523, _8511 * _8523);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _8565 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _8571 = min(_8565, 128.0f.xx - _8565);\n    float3 _8584 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _8592 = (min(_8571.x, _8571.y) < 2.0f).xxx;\n    return float4(float3(_8592.x ? 0.0f.xxx.x : _8584.x, _8592.y ? 0.0f.xxx.y : _8584.y, _8592.z ? 0.0f.xxx.z : _8584.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8637 = fa_linear_to_srgb(param);\n        c = _8637;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8645 = fa_srgb_to_linear(param_1);\n            c = _8645;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _903;\n    if (i.front_facing)\n    {\n        _903 = i.world_normal;\n    }\n    else\n    {\n        _903 = -i.world_normal;\n    }\n    float3 _926 = normalize(i.world_tangent.xyz - (_903 * dot(_903, i.world_tangent.xyz)));\n    float3 _949 = normalize(((_926 * m.x) + ((cross(_903, _926) * i.world_tangent.w) * m.y)) + (_903 * m.z));\n    float3 _952;\n    if (i.front_facing)\n    {\n        _952 = _949;\n    }\n    else\n    {\n        _952 = -_949;\n    }\n    return _952;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _8782 = ddx(i.uv);\n    float2 _8786 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_1091_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _1091_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8782;\n        float2 param_3 = _8786;\n        float param_4 = _1091_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _8782;\n        float2 param_9 = _8786;\n        float4 param_10 = param_5;\n        float param_11 = _1091_fa_vt[0].w;\n        float4 _8826 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8782;\n        float2 param_13 = _8786;\n        float4 param_14 = param_6;\n        float param_15 = _1091_fa_vt[0].w;\n        float4 _8837 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _8826.xy, _8826.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _8837.xy, _8837.zw), param_7.xxxx);\n        if (_1091_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _1091_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _1091_fa_env_horizon.w);\n    }\n    float param_19 = _1091_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8896 = fa_tex_fix(param_21, param_22);\n    float4 _14425 = base_t;\n    _14425.x = _8896.x;\n    _14425.y = _8896.y;\n    _14425.z = _8896.z;\n    base_t = _14425;\n    float4 _8910 = (_14425 * _1091_fa_base_color) * i.vertex_color;\n    float3 _14098 = i.world_normal;\n    float2 _14121 = 0.0f.xx;\n    if (_1091_fa_maps.z > 0.5f)\n    {\n        float2 _8930 = ddx(i.uv);\n        float2 _8934 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_1091_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _1091_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8930;\n            float2 param_26 = _8934;\n            float param_27 = _1091_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _8930;\n            float2 param_32 = _8934;\n            float4 param_33 = param_28;\n            float param_34 = _1091_fa_vt[1].w;\n            float4 _8973 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8930;\n            float2 param_36 = _8934;\n            float4 param_37 = param_29;\n            float param_38 = _1091_fa_vt[1].w;\n            float4 _8984 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _8973.xy, _8973.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _8984.xy, _8984.zw), param_30.xxxx);\n            if (_1091_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _1091_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _1091_fa_env_horizon.w);\n        }\n        float param_42 = _1091_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _9043 = fa_tex_fix(param_44, param_45);\n        float3 m = (_9043 * 2.0f) - 1.0f.xxx;\n        bool _9050 = _1091_fa_layers_f.w > 0.5f;\n        bool _9057;\n        if (_9050)\n        {\n            _9057 = _1091_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _9057 = _9050;\n        }\n        if (_9057)\n        {\n            _14121 = m.xy;\n        }\n        else\n        {\n            float3 _9066 = m;\n            float2 _9068 = _9066.xy * _1091_fa_maps.x;\n            float3 _14434 = _9066;\n            _14434.x = _9068.x;\n            _14434.y = _9068.y;\n            m = _14434;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _14434;\n            _14098 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _9082 = ddx(i.uv);\n    float2 _9086 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_1091_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _1091_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _9082;\n        float2 param_51 = _9086;\n        float param_52 = _1091_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _9082;\n        float2 param_57 = _9086;\n        float4 param_58 = param_53;\n        float param_59 = _1091_fa_vt[2].w;\n        float4 _9125 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _9082;\n        float2 param_61 = _9086;\n        float4 param_62 = param_54;\n        float param_63 = _1091_fa_vt[2].w;\n        float4 _9136 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _9125.xy, _9125.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _9136.xy, _9136.zw), param_55.xxxx);\n        if (_1091_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _1091_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _1091_fa_env_horizon.w);\n    }\n    float param_67 = _1091_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _9194 = fa_tex_fix(param_69, param_70);\n    float4 _14438 = mrt;\n    _14438.x = _9194.x;\n    _14438.y = _9194.y;\n    _14438.z = _9194.z;\n    mrt = _14438;\n    float2 _9218 = ddx(i.uv);\n    float2 _9222 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_1091_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _1091_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _9218;\n        float2 param_74 = _9222;\n        float param_75 = _1091_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _9218;\n        float2 param_80 = _9222;\n        float4 param_81 = param_76;\n        float param_82 = _1091_fa_vt[3].w;\n        float4 _9261 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _9218;\n        float2 param_84 = _9222;\n        float4 param_85 = param_77;\n        float param_86 = _1091_fa_vt[3].w;\n        float4 _9272 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _9261.xy, _9261.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _9272.xy, _9272.zw), param_78.xxxx);\n        if (_1091_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _1091_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _1091_fa_env_horizon.w);\n    }\n    float param_90 = _1091_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _9331 = fa_tex_fix(param_92, param_93);\n    float2 _9343 = ddx(i.uv);\n    float2 _9347 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_1091_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _1091_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _9343;\n        float2 param_97 = _9347;\n        float param_98 = _1091_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _9343;\n        float2 param_103 = _9347;\n        float4 param_104 = param_99;\n        float param_105 = _1091_fa_vt[4].w;\n        float4 _9386 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _9343;\n        float2 param_107 = _9347;\n        float4 param_108 = param_100;\n        float param_109 = _1091_fa_vt[4].w;\n        float4 _9397 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _9386.xy, _9386.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _9397.xy, _9397.zw), param_101.xxxx);\n        if (_1091_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _1091_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _1091_fa_env_horizon.w);\n    }\n    if (_1091_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _1091_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _9467 = fa_tex_fix(param_115, param_116);\n    float _14103 = _1091_fa_layers_a.x;\n    float _14104 = _1091_fa_layers_a.y;\n    float _14107 = _1091_fa_layers_a.z;\n    float _14106 = _1091_fa_layers_b.w;\n    float _14109 = _1091_fa_layers_c.x;\n    if (_1091_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_1091_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14103 *= _9331.y;\n            _14104 *= _9331.z;\n            _14106 *= occ_t.w;\n        }\n        if (_1091_fa_layers_c.z > 1.5f)\n        {\n            _14107 *= mrt.x;\n            _14109 *= mrt.w;\n        }\n    }\n    Surface _14148 = { _8910.xyz, _8910.w, _14098, clamp(_1091_fa_pbr.x * _9194.z, 0.0f, 1.0f), clamp(_1091_fa_pbr.y * _9194.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_1091_fa_maps.y * (_9331.x - 1.0f)), _1091_fa_emissive.xyz + (_1091_fa_model_emissive.xyz * _9467), _14103, _14104, _1091_fa_layers_b.xyz, _14106, _14107, _1091_fa_layers_a.w, _14109, _1091_fa_layers_c.y, _1091_fa_layers_d.xyz, _1091_fa_tr_a.x, _1091_fa_tr_a.y, _1091_fa_tr_b.xyz, _1091_fa_tr_a.z, _1091_fa_layers_e.x, _1091_fa_layers_e.y, _1091_fa_layers_e.z, _1091_fa_layers_f.xyz, _1091_fa_layers_e.w, _14121 };\n    return _14148;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _12328 = fa_light_texel(param);\n    float2 _12333;\n    if ((level & 1) == 0)\n    {\n        _12333 = _12328.xy;\n    }\n    else\n    {\n        _12333 = _12328.zw;\n    }\n    float2 _12351 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _12365 = min(floor((uv * _12351) * 0.0078125f.xx), ceil(_12351 * 0.0078125f.xx) - 1.0f.xx);\n    int _12381 = (int(_12333.x) + (int(_12365.y) * int(_12333.y))) + int(_12365.x);\n    int param_1 = (base_levels + 8) + (_12381 >> 2);\n    float4 _12389 = fa_light_texel(param_1);\n    int _12392 = _12381 & 3;\n    float _12396;\n    if (_12392 == 0)\n    {\n        _12396 = _12389.x;\n    }\n    else\n    {\n        float _12404;\n        if (_12392 == 1)\n        {\n            _12404 = _12389.y;\n        }\n        else\n        {\n            float _12412;\n            if (_12392 == 2)\n            {\n                _12412 = _12389.z;\n            }\n            else\n            {\n                _12412 = _12389.w;\n            }\n            _12404 = _12412;\n        }\n        _12396 = _12404;\n    }\n    float _12426 = max(_12396 - 1.0f, 0.0f);\n    float _12430 = floor(_12426 * 0.000244140625f);\n    float _12435 = _12426 - (_12430 * 4096.0f);\n    float _12439 = floor(_12435 * 0.015625f);\n    float2 _12455 = max(floor(g0.yz * exp2(-_12430)), 1.0f.xx);\n    return float4(((float2(_12435 - (_12439 * 64.0f), _12439) * 136.0f) + 4.0f.xx) + clamp((uv * _12455) - (min(floor(_12365 * exp2(float(level) - _12430)), ceil(_12455 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _12455);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _12502 = int(_1091_fa_retro_b.w + 0.5f);\n    int param = _12502 - 1;\n    float4 _12507 = fa_light_texel(param);\n    int param_1 = _12502;\n    float4 _12512 = fa_light_texel(param_1);\n    int param_2 = _12502 + 1;\n    float4 _12517 = fa_light_texel(param_2);\n    int param_3 = _12502 + 2;\n    float4 _12522 = fa_light_texel(param_3);\n    int param_4 = _12502 + 3;\n    float4 _12527 = fa_light_texel(param_4);\n    int param_5 = _12502 + 4;\n    float4 _12532 = fa_light_texel(param_5);\n    float4 _12538 = float4(world, 1.0f);\n    float _12545 = dot(_12512, _12538);\n    float3 _12552 = ddx(world);\n    float3 _12555 = ddy(world);\n    float2 _12560 = _12527.xy;\n    float2 _12563 = (float3(dot(_12507, _12538), _12545, dot(_12517, _12538)).xz * _12560) + 0.5f.xx;\n    bool _12567 = any(bool2(_12563.x < 0.0f.xx.x, _12563.y < 0.0f.xx.y));\n    bool _12574;\n    if (!_12567)\n    {\n        _12574 = any(bool2(_12563.x > 1.0f.xx.x, _12563.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _12574 = _12567;\n    }\n    if (_12574)\n    {\n        return;\n    }\n    float3 _12580 = _12507.xyz;\n    float3 _12584 = _12517.xyz;\n    float2 _12592 = _12522.yz;\n    float2 _12593 = (float2(dot(_12580, _12552), dot(_12584, _12552)) * _12560) * _12592;\n    float2 _12609 = (float2(dot(_12580, _12555), dot(_12584, _12555)) * _12560) * _12592;\n    float _12613 = dot(_12593, _12593);\n    float _12617 = dot(_12609, _12609);\n    float4 param_6 = _12522;\n    int param_7 = int(_12522.x + 0.5f);\n    float2 param_8 = _12563;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_12613, _12617), max(_12613, _12617) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _12527.z - 1.0f));\n    float4 _12650 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _12655 = _12650.xy - 0.5f.xx;\n    float2 _12658 = floor(_12655);\n    int2 _12659 = int2(_12658);\n    float2 _12670 = _12655 - _12658;\n    float4 _12677 = fa_emissive_tex.Load(int3(_12659, 0));\n    float4 _12685 = fa_emissive_tex.Load(int3(_12659 + int2(1, 0), 0));\n    float4 _12693 = fa_emissive_tex.Load(int3(_12659 + int2(0, 1), 0));\n    float4 _12701 = fa_emissive_tex.Load(int3(_12659 + int2(1, 1), 0));\n    int2 _12708 = _12659 + int2(int(_12522.w + 0.5f), 0);\n    float4 _12710 = fa_emissive_tex.Load(int3(_12708, 0));\n    float4 _12720 = fa_emissive_tex.Load(int3(_12708 + int2(1, 0), 0));\n    float4 _12730 = fa_emissive_tex.Load(int3(_12708 + int2(0, 1), 0));\n    float4 _12740 = fa_emissive_tex.Load(int3(_12708 + int2(1, 1), 0));\n    float _12751 = ((_12677.w * 65280.0f) + (_12710.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12760 = ((_12685.w * 65280.0f) + (_12720.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12769 = ((_12693.w * 65280.0f) + (_12730.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12778 = ((_12701.w * 65280.0f) + (_12740.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12785 = _12670.x;\n    float _12793 = _12670.y;\n    float _12796 = _12532.y;\n    float _12811 = 1.0f - smoothstep(0.0f, _1091_fa_leaf_b.w, (_12545 - (_12532.x + (lerp(lerp(_12751, _12760, _12785), lerp(_12769, _12778, _12785), _12793) * _12796))) * _12532.z);\n    if (_12811 <= 0.0f)\n    {\n        return;\n    }\n    float4 _12822 = _12785.xxxx;\n    float4 _12832 = _12793.xxxx;\n    float4 _12833 = lerp(lerp(_12677, _12685, _12822), lerp(_12693, _12701, _12822), _12832);\n    float4 _12850 = lerp(lerp(_12710, _12720, _12822), lerp(_12730, _12740, _12822), _12832);\n    float2 _12860 = 1.0f.xx / max(_12560 * _12650.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _12898 = (_12850.xy * 2.0f) - 1.0f.xx;\n    float3 _12918 = (normalize(float3(-((lerp(_12760 - _12751, _12778 - _12769, _12793) * _12796) / _12860.x), 1.0f, -((lerp(_12769 - _12751, _12778 - _12760, _12785) * _12796) / _12860.y))) * sqrt(max(1.0f - dot(_12898, _12898), 0.0f))) + float3(_12898.x, 0.0f, _12898.y);\n    float3 _12943;\n    if (_12527.w > 0.5f)\n    {\n        float3 param_10 = _12833.xyz;\n        float param_11 = 1.0f;\n        float3 _12950 = fa_tex_fix(param_10, param_11);\n        _12943 = _12950;\n    }\n    else\n    {\n        _12943 = _12833.xyz;\n    }\n    float3 _12956 = _12811.xxx;\n    s.albedo = lerp(s.albedo, _12943, _12956);\n    s.normal = normalize(lerp(s.normal, normalize(((_12580 * _12918.x) + (_12512.xyz * _12918.y)) + (_12584 * _12918.z)), _12956));\n    s.roughness = lerp(s.roughness, _12850.z, _12811);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2374 = rect.zw - rect.xy;\n    float2 _2378 = _2374 * atlas;\n    float2 _2382 = ddx * _2378;\n    float2 _2386 = ddy * _2378;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2374), clamp(0.5f * log2(max(max(dot(_2382, _2382), dot(_2386, _2386)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2419 = _1091_fa_counts.y < 0.5f;\n    bool _2426;\n    if (!_2419)\n    {\n        _2426 = _1091_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2426 = _2419;\n    }\n    if (_2426)\n    {\n        return;\n    }\n    float3 _2432 = ddx(world_pos);\n    float3 _2435 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2439 = fa_cluster_texel(param);\n    int _2443 = int(_2439.w);\n    if (_2443 < 1)\n    {\n        return;\n    }\n    int _2453 = int(_1091_fa_counts.y + 0.5f);\n    int param_1 = _2453;\n    float4 _2457 = fa_light_texel(param_1);\n    float2 _2460 = _2457.yz;\n    int _2464 = int(_2457.w);\n    int param_2 = _2453 + 1;\n    float4 _2469 = fa_light_texel(param_2);\n    float _2470 = _2469.x;\n    int _2476 = int(_1091_fa_counts.w + 0.5f) - 1;\n    int _2480 = int(_2439.z);\n    float3 _2745;\n    for (int k = 0; k < _2443; k++)\n    {\n        int _2493 = _2480 + k;\n        int param_3 = _2464 + (_2493 >> 2);\n        int _2510 = (_2453 + 2) + (int(fa_light_texel(param_3)[_2493 & 3]) * 7);\n        int param_4 = _2510 + 6;\n        float4 _2515 = fa_light_texel(param_4);\n        if (((int(_2515.w + 0.5f) >> _2476) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2510;\n        float4 _2530 = fa_light_texel(param_5);\n        int param_6 = _2510 + 1;\n        float4 _2535 = fa_light_texel(param_6);\n        int param_7 = _2510 + 2;\n        float4 _2540 = fa_light_texel(param_7);\n        float3 _2543 = _2530.xyz;\n        float _2548 = dot(_2543, world_pos) + _2530.w;\n        float3 _2550 = _2535.xyz;\n        float _2555 = dot(_2550, world_pos) + _2535.w;\n        float3 _2557 = _2540.xyz;\n        float _2562 = dot(_2557, world_pos) + _2540.w;\n        bool _2567 = abs(_2548) > 0.5f;\n        bool _2575;\n        if (!_2567)\n        {\n            _2575 = abs(_2555) > 0.5f;\n        }\n        else\n        {\n            _2575 = _2567;\n        }\n        bool _2583;\n        if (!_2575)\n        {\n            _2583 = abs(_2562) > 0.5f;\n        }\n        else\n        {\n            _2583 = _2575;\n        }\n        if (_2583)\n        {\n            continue;\n        }\n        float _2598 = clamp(dot(geo_normal, normalize(_2557)) * _2515.z, 0.0f, 1.0f);\n        if (_2598 <= 0.0f)\n        {\n            continue;\n        }\n        float _2618 = (clamp((0.5f - abs(_2562)) * 10.0f, 0.0f, 1.0f) * _2598) * _2515.x;\n        float2 _2626 = float2(_2548 + 0.5f, 0.5f - _2555);\n        float2 _2636 = float2(dot(_2543, _2432), dot(_2550, _2432));\n        float2 _2646 = float2(dot(_2543, _2435), dot(_2550, _2435));\n        int param_8 = _2510 + 5;\n        float4 _2651 = fa_light_texel(param_8);\n        int param_9 = _2510 + 3;\n        float4 _2656 = fa_light_texel(param_9);\n        int param_10 = _2510 + 4;\n        float4 _2661 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2651.xyz;\n        bool _2671 = _2656.z > _2656.x;\n        if (_2671)\n        {\n            float4 param_11 = _2656;\n            float2 param_12 = _2626;\n            float2 param_13 = _2460;\n            float2 param_14 = _2636;\n            float2 param_15 = _2646;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2470 > 0.5f) && (_2470 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2697 = fa_dc_to_linear(param_16);\n                float4 _14217 = tx;\n                _14217.x = _2697.x;\n                _14217.y = _2697.y;\n                _14217.z = _2697.z;\n                tx = _14217;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2618 * tex_a) * _2651.w, 0.0f, 1.0f).xxx);\n        if (_2661.z > _2661.x)\n        {\n            float4 param_17 = _2661;\n            float2 param_18 = _2626;\n            float2 param_19 = _2460;\n            float2 param_20 = _2636;\n            float2 param_21 = _2646;\n            float4 _2741 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2470 > 1.5f)\n            {\n                float3 param_22 = _2741.xyz;\n                float3 _2751 = fa_dc_to_srgb(param_22);\n                _2745 = _2751;\n            }\n            else\n            {\n                _2745 = _2741.xyz;\n            }\n            float3 _2760 = (_2745 * 2.0f) - 1.0f.xxx;\n            float2 _2765 = _2760.xy * _2515.y;\n            float3 _2787 = (normalize(_2543) * _2765.x) + (normalize(_2550) * _2765.y);\n            float3 _2790 = normalize(normal);\n            normal = normalize(lerp(_2790, normalize((_2790 * max(_2760.z, 0.0500000007450580596923828125f)) + (_2787 - (_2790 * dot(_2790, _2787)))), clamp(_2618 * (_2671 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9798 = ix < org.x;\n    bool _9807;\n    if (!_9798)\n    {\n        _9807 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9807 = _9798;\n    }\n    bool _9815;\n    if (!_9807)\n    {\n        _9815 = iz < org.y;\n    }\n    else\n    {\n        _9815 = _9807;\n    }\n    bool _9824;\n    if (!_9815)\n    {\n        _9824 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9824 = _9815;\n    }\n    if (_9824)\n    {\n        return 0.0f;\n    }\n    int _9834 = ((ix & 31) * 32) + (iz & 31);\n    int _9839 = base + (_9834 >> 2);\n    float4 _9850 = fa_light_tex.Load(int3(int2(_9839 & 1023, _9839 >> 10), 0));\n    int _9853 = _9834 & 3;\n    float _9857;\n    if (_9853 == 0)\n    {\n        _9857 = _9850.x;\n    }\n    else\n    {\n        float _9865;\n        if (_9853 == 1)\n        {\n            _9865 = _9850.y;\n        }\n        else\n        {\n            float _9873;\n            if (_9853 == 2)\n            {\n                _9873 = _9850.z;\n            }\n            else\n            {\n                _9873 = _9850.w;\n            }\n            _9865 = _9873;\n        }\n        _9857 = _9865;\n    }\n    return float(y < (_9857 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_1091_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9903 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9908 = _9903.xz - 0.5f.xx;\n    float2 _9911 = floor(_9908);\n    float2 _9915 = _9908 - _9911;\n    int _9919 = int(_9911.x);\n    int _9923 = int(_9911.y);\n    int _9927 = int(_1091_fa_weather3.x);\n    int2 _9935 = int2(int(_1091_fa_weather3.y), int(_1091_fa_weather3.z));\n    int param = _9919;\n    int param_1 = _9923;\n    float _9943 = _9903.y;\n    float param_2 = _9943;\n    int param_3 = _9927;\n    int2 param_4 = _9935;\n    int _9951 = _9919 + 1;\n    int param_5 = _9951;\n    int param_6 = _9923;\n    float param_7 = _9943;\n    int param_8 = _9927;\n    int2 param_9 = _9935;\n    int _9965 = _9923 + 1;\n    int param_10 = _9919;\n    int param_11 = _9965;\n    float param_12 = _9943;\n    int param_13 = _9927;\n    int2 param_14 = _9935;\n    int param_15 = _9951;\n    int param_16 = _9965;\n    float param_17 = _9943;\n    int param_18 = _9927;\n    int2 param_19 = _9935;\n    float _9995 = _9915.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9995), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9995), _9915.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _1091_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9585 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9595 = _9585 + dot(_9585, _9585.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9595.x + _9595.y) * _9595.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9609 = floor(p);\n    float2 _9612 = frac(p);\n    float2 _9620 = (_9612 * _9612) * (3.0f.xx - (_9612 * 2.0f));\n    float2 _9625 = mod(_9609, period.xx);\n    float2 _9632 = mod(_9609 + 1.0f.xx, period.xx);\n    float2 param = _9625;\n    float2 param_1 = float2(_9632.x, _9625.y);\n    float _9644 = _9620.x;\n    float2 param_2 = float2(_9625.x, _9632.y);\n    float2 param_3 = _9632;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9644), lerp(fa_hash21(param_2), fa_hash21(param_3), _9644), _9620.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9687 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9687 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9695 = xz * 3.0f;\n    float2 _9701 = mod(floor(_9695), 3840.0f.xx);\n    float2 param = _9701 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9719 = frac(_9695) - 0.5f.xx;\n    float2 param_1 = _9701 + 3.0f.xx;\n    float2 param_2 = _9701 + 29.0f.xx;\n    float2 _9737 = _9719 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9701 + 17.0f.xx;\n    float _9749 = frac((_1091_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9752 = length(_9737);\n    float _9757 = _9752 - (_9749 * 0.3499999940395355224609375f);\n    return (_9737 / max(_9752, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9757 * 70.0f) * (((1.0f - _9749) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9757)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9719.x), abs(_9719.y))))) * _9687);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10011 = clamp(_1091_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10011;\n    float _10015 = clamp(_1091_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10015;\n    float _10019 = clamp(_1091_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10019;\n    if (((_10011 <= 0.0f) && (_10015 <= 0.0f)) && (_10019 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10037 = 1.0f - fa_shelter(param);\n    float _10039 = wet;\n    float _10040 = _10039 * _10037;\n    wet = _10040;\n    float _10042 = snow;\n    float _10043 = _10042 * _10037;\n    snow = _10043;\n    float _10045 = pud;\n    float _10046 = _10045 * _10037;\n    pud = _10046;\n    if (((_10040 <= 0.0f) && (_10043 <= 0.0f)) && (_10046 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10061 = s.normal;\n    float _10065 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10061).y);\n    float _10068 = s.metallic;\n    float _10070 = 1.0f - clamp(_10068, 0.0f, 1.0f);\n    float _10074 = 1.0f - _10065;\n    float _10075 = wet * _10074;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10075) * _10070));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10075);\n    float _10098 = (0.300000011920928955078125f * _10075) * _10070;\n    if (_10098 > s.clearcoat)\n    {\n        s.clearcoat = _10098;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10111;\n    if (pud > 0.0f)\n    {\n        _10111 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10111 = 0.0f;\n    }\n    if (_10111 > 0.0f)\n    {\n        float2 _10129 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10129 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10129 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10162 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10111) * _10074;\n        if (_10162 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10162.xxx);\n            float _10177 = clamp(_1091_fa_weather2.x, 0.0f, 1.0f);\n            if (_10177 > 0.0f)\n            {\n                float2 param_5 = _10129;\n                float param_6 = _10177;\n                float param_7 = fa_footprint;\n                float2 _10189 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10189.x, 0.0f, _10189.y) * _10162);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10162));\n            s.metallic *= (1.0f - _10162);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10162);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10162);\n            s.clearcoat = max(s.clearcoat, _10162);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_1091_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10065 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10074;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10065);\n    s.clearcoat *= _10074;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _10893 = float(3 << rootLevel);\n    float span = _10893;\n    float3 _10899 = floor(rel / _10893.xxx);\n    bool _10902 = any(bool3(_10899.x < 0.0f.xxx.x, _10899.y < 0.0f.xxx.y, _10899.z < 0.0f.xxx.z));\n    bool _10910;\n    if (!_10902)\n    {\n        _10910 = any(bool3(_10899.x >= dims.x, _10899.y >= dims.y, _10899.z >= dims.z));\n    }\n    else\n    {\n        _10910 = _10902;\n    }\n    if (_10910)\n    {\n        return 0;\n    }\n    int _10930 = int((_10899.x + (dims.x * (_10899.y + (dims.y * _10899.z)))) + 0.5f);\n    int param = base + (_10930 / 4);\n    int code = int(fa_light_texel(param)[_10930 & 3]);\n    float3 org = _10899 * span;\n    int _10948 = rootLevel + 2;\n    for (int k = 0; (k < _10948) && (code > 0); k++)\n    {\n        float _10961 = span;\n        float _10962 = _10961 * 0.5f;\n        span = _10962;\n        float3 _10964 = org;\n        float3 _10969 = step(_10964 + _10962.xxx, rel);\n        org = _10964 + (_10969 * _10962);\n        int _10987 = int(((_10969.x + (2.0f * _10969.y)) + (4.0f * _10969.z)) + 0.5f);\n        int param_1 = (base + code) + (_10987 / 4);\n        code = int(fa_light_texel(param_1)[_10987 & 3]);\n    }\n    int _11004;\n    if (code < 0)\n    {\n        _11004 = -code;\n    }\n    else\n    {\n        _11004 = 0;\n    }\n    return _11004;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6087_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6087_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6048 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6051 = _6048.x;\n    float _6053 = _6048.z;\n    float2 e = float2(_6051, _6053);\n    if (_6048.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6053)) * ((_6051 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6051)) * ((_6053 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _11019 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11027 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11035 = fa_light_texel(param_2);\n    float _11039 = max(_11019.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11047 = (fa_world_pos - _11019.xyz) / _11039.xxx;\n    int _11054 = region + int(_11035.x + 0.5f);\n    int param_3 = _11054;\n    float3 param_4 = _11047;\n    float3 param_5 = _11027.xyz;\n    int param_6 = int(_11027.w + 0.5f);\n    int _11068 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11068 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _11082 = _11047 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _11086 = _11054 + _11068;\n    int param_7 = _11086;\n    float4 _11088 = fa_light_texel(param_7);\n    bool _11092 = _11088.x < 0.0f;\n    int _11095;\n    if (_11092)\n    {\n        _11095 = min(int(_11088.y + 0.5f), 8);\n    }\n    else\n    {\n        _11095 = 1;\n    }\n    float _11109 = 0.3257350027561187744140625f * n.y;\n    float _11113 = 0.3257350027561187744140625f * n.z;\n    float _11117 = 0.3257350027561187744140625f * n.x;\n    float _11124 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11131 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11140 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11147 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11160 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _11170 = 8 + int(_11035.w);\n    int _11182;\n    float _11338;\n    float _11351;\n    float _11365;\n    for (int i = 0; i < _11095; i++)\n    {\n        if (_11092)\n        {\n            int param_8 = (_11086 + 1) + (i / 4);\n            _11182 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11182 = _11068;\n        }\n        float4 brick = _11088;\n        if (_11092)\n        {\n            int param_9 = _11054 + _11182;\n            brick = fa_light_texel(param_9);\n        }\n        int _11215 = int(brick.x + 0.5f);\n        int _11218 = _11215 & 15;\n        float _11222 = float(1 << _11218);\n        bool _11225 = !_11092;\n        bool _11231;\n        if (_11225)\n        {\n            _11231 = (_11215 & 16) != 0;\n        }\n        else\n        {\n            _11231 = _11225;\n        }\n        bool _11235 = (_11215 & 32) != 0;\n        float3 spot = _11047;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_11092)\n        {\n            float3 _11244 = spot;\n            float3 _11253 = clamp(_11244, brick.yzw, brick.yzw + (3.0f * _11222).xxx);\n            float _11260 = 1.0f - (length(_11244 - _11253) / _11222);\n            within = _11260;\n            spot = _11253;\n            if (!(_11260 > 0.0f))\n            {\n                continue;\n            }\n            float _11270 = 1.0f - within;\n            pull = within / max(_11270 * _11270, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _11039 * _11222;\n            info.x = float(_11218);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _11297 = (spot - brick.yzw) / _11222.xxx;\n        float3 _11300 = floor(_11297);\n        float3 _11301 = clamp(_11300, 0.0f.xxx, 2.0f.xxx);\n        float3 _11306 = clamp(_11297 - _11301, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _11170; k++)\n        {\n            float _11324 = float(k & 1);\n            float _11328 = float((k >> 1) & 1);\n            float _11332 = float((k >> 2) & 1);\n            if (_11324 > 0.5f)\n            {\n                _11338 = _11306.x;\n            }\n            else\n            {\n                _11338 = 1.0f - _11306.x;\n            }\n            if (_11328 > 0.5f)\n            {\n                _11351 = _11306.y;\n            }\n            else\n            {\n                _11351 = 1.0f - _11306.y;\n            }\n            if (_11332 > 0.5f)\n            {\n                _11365 = _11306.z;\n            }\n            else\n            {\n                _11365 = 1.0f - _11306.z;\n            }\n            float w = (_11338 * _11351) * _11365;\n            float3 _11379 = _11301 + float3(_11324, _11328, _11332);\n            int _11392 = int(((_11379.x + (4.0f * _11379.y)) + (16.0f * _11379.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11054 + _11182) + 1) + (_11392 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _11412 = int(blocks[_11392 & 3]);\n            if (_11412 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_11412 < 0))\n            {\n                continue;\n            }\n            float2 _11439 = float2(float(_11412 % 102) * 10.0f, 1024.0f + (float(_11412 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_11235)\n            {\n                float2 param_11 = _11439 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _11462 = ((_11082 - (brick.yzw + (_11379 * _11222))) * _11039) - moved;\n            float _11465 = length(_11462);\n            if (_11465 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _11474 = _11462 / _11465.xxx;\n                float _11481 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_11474, n)) * 0.5f);\n                w *= (_11481 * _11481);\n                if (!_11231)\n                {\n                    float3 param_12 = _11474;\n                    float2 param_13 = (_11439 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _11502 = fa_gi_fetch(param_13);\n                    float _11509 = min(_11465 / _11035.y, 1.0f);\n                    float _11512 = _11502.x;\n                    if (_11509 > _11512)\n                    {\n                        float _11525 = max(_11502.y - (_11512 * _11512), 0.0f);\n                        float _11530 = _11509 - _11512;\n                        float _11539 = _11525 / max(_11525 + (_11530 * _11530), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_11539 * _11539) * _11539);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _11439 + float2(0.5f, 10.5f);\n            float4 _11559 = fa_gi_fetch(param_14);\n            float2 param_15 = _11439 + float2(1.5f, 10.5f);\n            float4 _11564 = fa_gi_fetch(param_15);\n            float2 param_16 = _11439 + float2(2.5f, 10.5f);\n            float4 _11569 = fa_gi_fetch(param_16);\n            float2 param_17 = _11439 + float2(3.5f, 10.5f);\n            float4 _11574 = fa_gi_fetch(param_17);\n            float2 param_18 = _11439 + float2(4.5f, 10.5f);\n            float4 _11579 = fa_gi_fetch(param_18);\n            float2 param_19 = _11439 + float2(5.5f, 10.5f);\n            float4 _11584 = fa_gi_fetch(param_19);\n            float2 param_20 = _11439 + float2(6.5f, 10.5f);\n            here += ((((((((((_11559.xyz * 0.2820948064327239990234375f) + (float3(_11559.w, _11564.xy) * _11109)) + (float3(_11564.zw, _11569.x) * _11113)) + (_11569.yzw * _11117)) + (_11574.xyz * _11124)) + (float3(_11574.w, _11579.xy) * _11131)) + (float3(_11579.zw, _11584.x) * _11140)) + (_11584.yzw * _11147)) + (fa_gi_fetch(param_20).xyz * _11160)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _11675 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_11675 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_11675 / total));\n        weights += _11675;\n        if (_11225 || (_11675 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11300, 1.0f.xxx), 2.0f);\n        }\n        if (_11092 && (_11675 > strongest))\n        {\n            strongest = _11675;\n            spacing = _11039 * _11222;\n            info.x = float(_11218);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _11035.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _11749 = !moving;\n    bool _11756;\n    if (_11749)\n    {\n        _11756 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11756 = _11749;\n    }\n    if (_11756)\n    {\n        return;\n    }\n    float4 _11761 = slot;\n    float _11763 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11761;\n    spacing = _11763;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _11772 = left * layer.w;\n    bool _11775 = !(left > 0.001000000047497451305389404296875f);\n    bool _11782;\n    if (!_11775)\n    {\n        _11782 = !(_11772 > 0.0f);\n    }\n    else\n    {\n        _11782 = _11775;\n    }\n    if (_11782)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11772);\n    left -= _11772;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _11800 = int(_1091_fa_pv.x + 0.5f);\n    int _11805 = int(_1091_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _11805) && (i < 8); i++)\n    {\n        int param = _11800;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _11847 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _11847;\n        if (!(_11847.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11805 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_1091_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6028 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6028;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_1091_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6680 = (1.0f - _1091_fa_rpa_tile.w) - _1091_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6685 = _1091_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6680 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6685)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1091_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6680;\n            }\n        }\n        else\n        {\n            amb = _1091_fa_ambient.xyz * _6680;\n        }\n    }\n    bool _6735 = _1091_fa_rpa_tile.w > 0.0f;\n    if (_6735)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1091_fa_rpa_tile.xy;\n            float param_4 = _1091_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _1091_fa_rpa_tile.w);\n        }\n    }\n    bool _6766 = _1091_fa_rpb_tile.w > 0.0f;\n    if (_6766)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1091_fa_rpb_tile.xy;\n            float param_7 = _1091_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _1091_fa_rpb_tile.w);\n        }\n    }\n    if ((_6685 || _6735) || _6766)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10278 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10283 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10288 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10293 = fa_light_texel(param_3);\n    bool _10296 = _10293.z < 0.5f;\n    bool _10304;\n    if (!_10296)\n    {\n        _10304 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10304 = _10296;\n    }\n    if (_10304)\n    {\n        return 0.0f.xxx;\n    }\n    float _10311 = max(_10278.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10314 = _10283.xyz;\n    float3 _10318 = _10278.xyz;\n    float3 _10322 = (fa_world_pos - _10318) / _10311.xxx;\n    float3 _10331 = min(_10322 + 0.5f.xxx, (_10314 - 0.5f.xxx) - _10322);\n    float _10340 = min(_10331.x, min(_10331.y, _10331.z));\n    if (!(_10340 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10355 = _10314 - 1.0f.xxx;\n    float3 _10356 = clamp(_10322, 0.0f.xxx, _10355);\n    float3 _10364 = min(floor(_10356), max(_10314 - 2.0f.xxx, 0.0f.xxx));\n    float3 _10368 = _10356 - _10364;\n    float3 _10379 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10311));\n    int _10384 = int(_10288.y + 0.5f);\n    float _10389 = 0.3257350027561187744140625f * n.y;\n    float _10393 = 0.3257350027561187744140625f * n.z;\n    float _10397 = 0.3257350027561187744140625f * n.x;\n    float _10404 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10411 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10420 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10427 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10440 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _10447 = 8 + int(_10293.w);\n    float _10474;\n    float _10487;\n    float _10501;\n    for (int k = 0; k < _10447; k++)\n    {\n        float _10460 = float(k & 1);\n        float _10464 = float((k >> 1) & 1);\n        float _10468 = float((k >> 2) & 1);\n        if (_10460 > 0.5f)\n        {\n            _10474 = _10368.x;\n        }\n        else\n        {\n            _10474 = 1.0f - _10368.x;\n        }\n        if (_10464 > 0.5f)\n        {\n            _10487 = _10368.y;\n        }\n        else\n        {\n            _10487 = 1.0f - _10368.y;\n        }\n        if (_10468 > 0.5f)\n        {\n            _10501 = _10368.z;\n        }\n        else\n        {\n            _10501 = 1.0f - _10368.z;\n        }\n        float _10511 = (_10474 * _10487) * _10501;\n        if (!(_10511 > 0.0f))\n        {\n            continue;\n        }\n        float3 _10524 = min(_10364 + float3(_10460, _10464, _10468), _10355);\n        int _10544 = int(((_10288.x + _10524.x) + (_10283.x * (_10524.y + (_10283.y * _10524.z)))) + 0.5f);\n        float2 _10558 = float2(float(_10544 % _10384) * 10.0f, 1024.0f + (float(_10544 / _10384) * 11.0f));\n        float2 param_4 = _10558 + float2(9.5f, 10.5f);\n        float4 _10566 = fa_gi_fetch(param_4);\n        bool _10569 = _10566.y < 0.5f;\n        bool _10578;\n        if (!_10569)\n        {\n            _10578 = _10566.x > _10293.y;\n        }\n        else\n        {\n            _10578 = _10569;\n        }\n        if (_10578)\n        {\n            continue;\n        }\n        float3 _10590 = _10379 - (_10318 + (_10524 * _10311));\n        float _10593 = length(_10590);\n        float3 _10599 = _10590 / max(_10593, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10609 = max(9.9999997473787516355514526367188e-05f, (dot(-_10599, n) + 1.0f) * 0.5f);\n        float w = _10511 * (_10609 * _10609);\n        float3 param_5 = _10599;\n        float2 param_6 = (_10558 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10628 = fa_gi_fetch(param_6);\n        float _10635 = _10593 / max(_10288.z, 9.9999997473787516355514526367188e-05f);\n        float _10638 = _10628.x;\n        if (_10635 > _10638)\n        {\n            float _10651 = max(_10628.y - (_10638 * _10638), 0.0f);\n            float _10656 = _10635 - _10638;\n            float _10665 = _10651 / max(_10651 + (_10656 * _10656), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10665 * _10665) * _10665);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10558 + float2(0.5f, 10.5f);\n        float2 param_8 = _10558 + float2(1.5f, 10.5f);\n        float2 param_9 = _10558 + float2(2.5f, 10.5f);\n        float2 param_10 = _10558 + float2(3.5f, 10.5f);\n        float2 param_11 = _10558 + float2(4.5f, 10.5f);\n        float2 param_12 = _10558 + float2(5.5f, 10.5f);\n        float2 param_13 = _10558 + float2(6.5f, 10.5f);\n        float2 param_14 = _10558 + float2(7.5f, 10.5f);\n        float2 param_15 = _10558 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _10389)) + (fa_gi_fetch(param_9).xyz * _10393)) + (fa_gi_fetch(param_10).xyz * _10397)) + (fa_gi_fetch(param_11).xyz * _10404)) + (fa_gi_fetch(param_12).xyz * _10411)) + (fa_gi_fetch(param_13).xyz * _10420)) + (fa_gi_fetch(param_14).xyz * _10427)) + (fa_gi_fetch(param_15).xyz * _10440)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10340 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10790;\n    if (_1091_fa_gi.z > 0.5f)\n    {\n        _10790 = _10293.x;\n    }\n    else\n    {\n        _10790 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10288.w * _10790);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _10810 = _1091_fa_stereo_px.x > 0.0f;\n    bool _10818;\n    if (_10810)\n    {\n        _10818 = gl_FragCoord.x >= _1091_fa_stereo_px.x;\n    }\n    else\n    {\n        _10818 = _10810;\n    }\n    float4 _10819;\n    if (_10818)\n    {\n        _10819 = _1091_fa_camera_pos_r;\n    }\n    else\n    {\n        _10819 = _1091_fa_camera_pos;\n    }\n    float3 _10831 = normalize(_10819.xyz - fa_world_pos);\n    int _10836 = int(_1091_fa_gi.x + 0.5f);\n    int _10841 = int(_1091_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10841) && (k < 8); k++)\n    {\n        int param = _10836 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10831;\n        float3 _10866 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10871 = param_3 * left;\n        acc += (_10866 * _10871);\n        left -= _10871;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _12147 = 1.0f - fa_pv_cover;\n    float left = _12147;\n    if ((_1091_fa_gi.y > 0.5f) && (_12147 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12162 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12162;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_1091_fa_gi_px.x > 0.5f)\n    {\n        float4 _12203 = float4(fa_world_pos, 1.0f);\n        float2 _12222 = float2(dot(_1091_fa_ct_vpx, _12203), dot(_1091_fa_ct_vpy, _12203)) / max(dot(_1091_fa_ct_vpw, _12203), 9.9999997473787516355514526367188e-05f).xx;\n        float _12231;\n        if (_1091_fa_ct_a.y > 0.5f)\n        {\n            _12231 = (_12222.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12231 = 0.5f - (_12222.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_12222.x * 0.5f) + 0.5f, _12231) * _1091_fa_ct_a.zw), int2(0, 0), int2(_1091_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_1091_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1091_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_1091_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6868 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6876 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6879 = int(_6868);\n    int _6882 = int(_6876);\n    float _6892 = _6876 - float(_6882);\n    int _6947 = (_6879 * 9) + _6882;\n    int _6967 = ((_6879 + 1) * 9) + _6882;\n    return lerp(lerp(_6943[_6947], _6943[_6947 + 1], _6892), lerp(_6943[_6967], _6943[_6967 + 1], _6892), _6868 - float(_6879));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13922 = false;\n    float _13923 = 1.0f;\n    float _13924 = 1.0f;\n    float _13925 = 1.0f;\n    float _13926 = 0.0f;\n    float _13927 = 0.0f;\n    float _13928 = 0.0f;\n    float _13929 = 0.0f;\n    float _13931 = 1.0f;\n    bool _13932 = false;\n    float3 _13933 = 0.0f.xxx;\n    float _13934 = 1.0f;\n    float _13935 = 1.0f;\n    float _13936 = 1.0f;\n    float _13937 = 0.0f;\n    float _13938 = 0.0f;\n    float3 _13939 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13940 = float3(0.0f, 0.0f, 1.0f);\n    float _13941 = 1.0f;\n    float _13942 = 1.0f;\n    bool _13943 = false;\n    float _13944 = 0.0f;\n    float3 _13945 = float3(1.0f, 0.0f, 0.0f);\n    float _13946 = 0.0f;\n    float _13947 = 0.0f;\n    float3 _13948 = 1.0f.xxx;\n    float _13949 = 0.0f;\n    float _7026 = clamp(s.specular, 0.0f, 1.0f);\n    float _7030 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7035 = (_7026 != 1.0f) || (_7030 != 1.5f);\n    bool _7043;\n    if (!_7035)\n    {\n        _7043 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7043 = _7035;\n    }\n    if (_7043)\n    {\n        float _7051 = (_7030 - 1.0f) / (_7030 + 1.0f);\n        f0 = lerp(min((_7051 * _7051).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7026, s.albedo, metallic.xxx);\n        _13923 = lerp(_7026, 1.0f, metallic);\n        _13922 = true;\n    }\n    float _7078 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7078 > 0.0f)\n    {\n        float _7086 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13926 = _7078;\n        _13927 = _7086;\n        float _7093 = _7086 * _7086;\n        _13928 = _7093;\n        _13929 = _7093 * _7093;\n        float _7105 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13931 = _7105;\n        _13924 = 1.0f - (_7078 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7105, 0.0f, 1.0f), 5.0f))));\n        _13922 = true;\n    }\n    float3 _7124 = max(s.sheen_color, 0.0f.xxx);\n    float _7133 = max(_7124.x, max(_7124.y, _7124.z));\n    if (_7133 > 0.0f)\n    {\n        float _7141 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13932 = true;\n        _13933 = _7124;\n        _13934 = _7141;\n        _13935 = _7141 * _7141;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7141;\n        float _7158 = fa_sheen_albedo(param, param_1);\n        _13937 = _7158;\n        _13936 = 1.0f - min(_7133 * _7158, 1.0f);\n        _13922 = true;\n    }\n    _13925 = _13924 * _13936;\n    float _7177 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7177 != 0.0f)\n    {\n        float3 _7192 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7192;\n        if (dot(_7192, _7192) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7204 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7204.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7204.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7204.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7208 = t;\n        float3 _7209 = normalize(_7208);\n        t = _7209;\n        float3 _7234 = normalize((_7209 * cos(s.anisotropy_rotation)) + ((cross(n, _7209) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13939 = _7234;\n        _13940 = cross(n, _7234);\n        float _7244 = roughness * roughness;\n        float _7250 = lerp(_7244, 1.0f, _7177 * _7177);\n        bool _7252 = _7177 > 0.0f;\n        _13941 = _7252 ? _7250 : _7244;\n        _13942 = _7252 ? _7244 : _7250;\n        _13938 = _7177;\n        _13922 = true;\n    }\n    float _7269 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7269 > 0.0f)\n    {\n        float3 _7284 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7284;\n        if (dot(_7284, _7284) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7295 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7295.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7295.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7295.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7299 = t_1;\n        float3 _7300 = normalize(_7299);\n        t_1 = _7300;\n        float3 _7309 = cross(n, _7300) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13945 = normalize((t_1 * s.hair_flow.x) + (_7309 * s.hair_flow.y));\n        }\n        else\n        {\n            _13945 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7309 * sin(s.anisotropy_rotation)));\n        }\n        _13943 = true;\n        _13944 = _7269;\n        _13946 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13947 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13948 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13949 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7269;\n        _13922 = true;\n    }\n    FaLayers _13978 = { _13922, _13923, _13924, _13925, _13926, _13927, _13928, _13929, i.world_normal, _13931, _13932, _13933, _13934, _13935, _13936, _13937, _13938, _13939, _13940, _13941, _13942, _13943, _13944, _13945, _13946, _13947, _13948, _13949 };\n    return _13978;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6832 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6835 = _6832.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6835 * _6835, exp2((-9.27999973297119140625f) * ndv)) * _6835) + _6832.y)) + _6832.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6267 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6274 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6281 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6287 = dot(bx.xyz, d);\n    float _6291 = dot(by.xyz, d);\n    float _6295 = dot(bz.xyz, d);\n    float _6301;\n    if (_6287 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6301 = (1.0f - _6267) / _6287;\n    }\n    else\n    {\n        float _6315;\n        if (_6287 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6315 = ((-1.0f) - _6267) / _6287;\n        }\n        else\n        {\n            _6315 = 1000000015047466219876688855040.0f;\n        }\n        _6301 = _6315;\n    }\n    float tx = _6301;\n    float _6332;\n    if (_6291 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6332 = (1.0f - _6274) / _6291;\n    }\n    else\n    {\n        float _6345;\n        if (_6291 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6345 = ((-1.0f) - _6274) / _6291;\n        }\n        else\n        {\n            _6345 = 1000000015047466219876688855040.0f;\n        }\n        _6332 = _6345;\n    }\n    float ty = _6332;\n    float _6361;\n    if (_6295 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6361 = (1.0f - _6281) / _6295;\n    }\n    else\n    {\n        float _6374;\n        if (_6295 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6374 = ((-1.0f) - _6281) / _6295;\n        }\n        else\n        {\n            _6374 = 1000000015047466219876688855040.0f;\n        }\n        _6361 = _6374;\n    }\n    float _6386 = tx;\n    float _6389 = (_6386 > 0.0f) ? _6386 : 1000000015047466219876688855040.0f;\n    tx = _6389;\n    float _6390 = ty;\n    float _6393 = (_6390 > 0.0f) ? _6390 : 1000000015047466219876688855040.0f;\n    ty = _6393;\n    float _6403 = min(_6389, min(_6393, (_6361 > 0.0f) ? _6361 : 1000000015047466219876688855040.0f));\n    if (_6403 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6419 = (fa_world_pos + (d * _6403)) - posw.xyz;\n    float3 _6424;\n    if (dot(_6419, _6419) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6424 = normalize(_6419);\n    }\n    else\n    {\n        _6424 = d;\n    }\n    return _6424;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6100;\n    if (lv == 0)\n    {\n        _6100 = 0.0f;\n    }\n    else\n    {\n        _6100 = res + 2.0f;\n    }\n    float _6110;\n    if (lv == 0)\n    {\n        _6110 = 0.0f;\n    }\n    else\n    {\n        _6110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6100, _6110)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6156;\n    if (res > 64.5f)\n    {\n        _6156 = 5.0f;\n    }\n    else\n    {\n        _6156 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6171 = clamp(rough, 0.0f, 1.0f) * (_6156 - 1.0f);\n    int _6178 = int(min(floor(_6171), _6156 - 2.0f));\n    float _6183 = _6171 - float(_6178);\n    float3 param = d;\n    float2 _6187 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6178;\n    float2 param_4 = _6187;\n    float3 _6197 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6183 < 0.00200000009499490261077880859375f)\n    {\n        return _6197;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6178 + 1;\n    float2 param_8 = _6187;\n    return lerp(_6197, fa_probe_level(param_5, param_6, param_7, param_8), _6183.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6450 = (1.0f - _1091_fa_rpa_tile.w) - _1091_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6454 = _6450 > 0.0005000000237487256526947021484375f;\n    bool _6460;\n    if (_6454)\n    {\n        _6460 = _1091_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6460 = _6454;\n    }\n    if (_6460)\n    {\n        float _6466 = rough * rough;\n        float _6495 = 0.60000002384185791015625f * _6466;\n        outc = lerp(lerp(_1091_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_1091_fa_env_horizon.xyz, _1091_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6466)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6495, 0.0500000007450580596923828125f + _6495, d.y).xxx), ((_1091_fa_env_sky.xyz + _1091_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6466 * 0.60000002384185791015625f).xxx) * _6450;\n    }\n    float4 _6559;\n    float4 _6580;\n    float4 _6594;\n    float4 _6608;\n    float4 _6622;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1091_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6450;\n        bool _6549;\n        if (_6454)\n        {\n            _6549 = _1091_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6549 = _6454;\n        }\n        bool run = _6549;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6559 = _1091_fa_rpa_tile;\n            }\n            else\n            {\n                _6559 = _1091_fa_rpb_tile;\n            }\n            origin = _6559.xy;\n            res = _6559.z;\n            wgt = _6559.w;\n            run = _6559.w > 0.0f;\n            if (t == 1)\n            {\n                _6580 = _1091_fa_rpa_pos;\n            }\n            else\n            {\n                _6580 = _1091_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6594 = _1091_fa_rpa_bx;\n            }\n            else\n            {\n                _6594 = _1091_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6608 = _1091_fa_rpa_by;\n            }\n            else\n            {\n                _6608 = _1091_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6622 = _1091_fa_rpa_bz;\n            }\n            else\n            {\n                _6622 = _1091_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6580;\n                float4 param_2 = _6594;\n                float4 param_3 = _6608;\n                float4 param_4 = _6622;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7388 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7388, _7388) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7388), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7416;\n            if (L.aniso >= 0.0f)\n            {\n                _7416 = L.b;\n            }\n            else\n            {\n                _7416 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7416, v), _7416), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7447 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7447.x) + (L.f90.xxx * _7447.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7517 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7517.x) + _7517.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7568 = clamp(s.metallic, 0.0f, 1.0f);\n    float _7572 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _7583 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7583;\n    float3 param_3 = i.view_dir;\n    float param_4 = _7568;\n    float param_5 = _7572;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _7568.xxx);\n    FaLayers _7600 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7600;\n    float3 param_8 = _7583;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _7572;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_1091_fa_cl_info.x) + int(_1091_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_1091_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7894;\n    if (fa_lm.z > 0.5f)\n    {\n        _7894 = 0.0f;\n    }\n    else\n    {\n        _7894 = (1.0f - clamp(_1091_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7910 = _1091_fa_gi_px.y > 0.5f;\n    if ((_7894 >= 1.0f) && (!_7910))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7925 = fa_light_texel(param_1);\n    bool _7940;\n    if (_7910)\n    {\n        _7940 = (int(_7925.y + 0.5f) & (int(_1091_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7940 = _7910;\n    }\n    if (_7940)\n    {\n        return 0.0f;\n    }\n    bool _7945 = _7894 < 1.0f;\n    bool _7951;\n    if (_7945)\n    {\n        _7951 = _7925.w > 0.5f;\n    }\n    else\n    {\n        _7951 = _7945;\n    }\n    return _7951 ? _7894 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1338 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1351 = (c - (ru * hx)) - p;\n        float3 _1357 = ru * (2.0f * hx);\n        float _1363 = max(dot(_1357, _1357), 9.9999999392252902907785028219223e-09f);\n        float _1367 = dot(_1351, _1357);\n        float t = clamp((-_1367) / _1363, 0.0f, 1.0f);\n        if (_1338)\n        {\n            float _1382 = dot(r, _1357);\n            float _1388 = _1363 - (_1382 * _1382);\n            if (abs(_1388) > (9.9999997473787516355514526367188e-06f * _1363))\n            {\n                t = clamp(((dot(r, _1351) * _1382) - _1367) / _1388, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1351) + (_1357 * t);\n    }\n    float3 q = p;\n    float _1420 = dot(r, axis);\n    bool _1427;\n    if (_1338)\n    {\n        _1427 = abs(_1420) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1427 = _1338;\n    }\n    if (_1427)\n    {\n        float _1437 = dot(c - p, axis) / _1420;\n        if (_1437 > 0.0f)\n        {\n            q = p + (r * _1437);\n        }\n    }\n    float3 _1450 = q - c;\n    float2 xy = float2(dot(_1450, ru), dot(_1450, uu));\n    if (shape > 0.5f)\n    {\n        float _1465 = length(xy);\n        if (_1465 > hx)\n        {\n            xy *= (hx / _1465);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1133_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1133_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1258 = dot(d, right);\n    float _1262 = dot(d, up);\n    float _1273;\n    if (((_1258 * _1258) + (_1262 * _1262)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1273 = atan2(_1262, _1258) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1273 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1273 - floor(_1273)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _964 = abs(d);\n    float _966 = _964.x;\n    float _968 = _964.y;\n    bool _969 = _966 >= _968;\n    bool _977;\n    if (_969)\n    {\n        _977 = _966 >= _964.z;\n    }\n    else\n    {\n        _977 = _969;\n    }\n    int _978;\n    if (_977)\n    {\n        _978 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _991;\n        if (_968 >= _964.z)\n        {\n            _991 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _991 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _978 = _991;\n    }\n    return _978;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat3 fa_cloud_shadow(float4 e, float2 centre, float3 p, float3 l)\n{\n    float2 _1184 = ((p.xz - ((l.xz / max(l.y, 0.07999999821186065673828125f).xx) * p.y)) * float2(e.w, -e.w)) + 0.5f.xx;\n    float2 _1197 = abs(_1184 - ((centre * float2(e.w, -e.w)) + 0.5f.xx));\n    float _1203 = floor(e.z * 0.000244140625f);\n    float2 param = float2(e.z - (_1203 * 4096.0f), _1203);\n    float2 param_1 = frac(_1184);\n    return lerp(lerp(fa_cookie_sample(param, param_1), e.x.xxx, clamp((max(_1197.x, _1197.y) - 0.4199999868869781494140625f) * 12.5f, 0.0f, 1.0f).xxx), 1.0f.xxx, clamp((p.y - e.y) * 0.0024999999441206455230712890625f, 0.0f, 1.0f).xxx);\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1503 = fa_light_base(param);\n    bool _1507 = _1091_fa_ambient.w > 4.5f;\n    int param_1 = _1503;\n    float4 _1511 = fa_light_texel(param_1);\n    int param_2 = _1503 + 1;\n    float4 _1516 = fa_light_texel(param_2);\n    float _1519 = _1516.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1529 = _1507 && (_1519 > 2.5f);\n    fa_light_is_area = _1529;\n    bool _1531 = _1519 < 0.5f;\n    float3 l;\n    if (_1531)\n    {\n        l = normalize(_1511.xyz);\n        if (_1507)\n        {\n            int param_3 = _1503 + 6;\n            float4 _1545 = fa_light_texel(param_3);\n            float _1547 = _1545.z;\n            if (_1547 > 0.5f)\n            {\n                int param_4 = _1503 + 4;\n                float4 _1555 = fa_light_texel(param_4);\n                int param_5 = _1503 + 5;\n                float4 _1560 = fa_light_texel(param_5);\n                bool _1581 = _1547 < 1.5f;\n                bool _1588;\n                if (!_1581)\n                {\n                    _1588 = _1547 > 2.5f;\n                }\n                else\n                {\n                    _1588 = _1581;\n                }\n                if (_1588)\n                {\n                    float2 param_6 = _1545.xy;\n                    float2 param_7 = frac(float2(dot(world_pos, _1555.xyz) * _1555.w, (-dot(world_pos, _1560.xyz)) * _1560.w) + 0.5f.xx);\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1547 > 1.5f)\n                {\n                    int param_8 = _1503 + 7;\n                    int param_9 = _1503 + 2;\n                    float4 param_10 = fa_light_texel(param_8);\n                    float2 param_11 = float2(_1545.w, fa_light_texel(param_9).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1628 = _1511.xyz;\n        float3 _1630 = _1628 - world_pos;\n        float3 to_light = _1630;\n        float _1633 = length(_1630);\n        float reach = _1633;\n        bool front = true;\n        if (_1529)\n        {\n            int param_14 = _1503 + 7;\n            reach = max(_1633 - fa_light_texel(param_14).w, 0.0f);\n            int param_15 = _1503 + 4;\n            float4 _1656 = fa_light_texel(param_15);\n            int param_16 = _1503 + 5;\n            float4 _1661 = fa_light_texel(param_16);\n            int param_17 = _1503 + 6;\n            float4 _1666 = fa_light_texel(param_17);\n            float _1667 = _1666.w;\n            int param_18 = _1503 + 2;\n            float3 _1674 = normalize(fa_light_texel(param_18).xyz);\n            bool _1676 = _1667 > 1.5f;\n            bool _1684;\n            if (!_1676)\n            {\n                _1684 = dot(_1674, to_light) < 0.0f;\n            }\n            else\n            {\n                _1684 = _1676;\n            }\n            front = _1684;\n            float3 r = 0.0f.xxx;\n            bool _1690 = _1091_fa_stereo_px.x > 0.0f;\n            bool _1701;\n            if (_1690)\n            {\n                _1701 = gl_FragCoord.x >= _1091_fa_stereo_px.x;\n            }\n            else\n            {\n                _1701 = _1690;\n            }\n            float4 _1702;\n            if (_1701)\n            {\n                _1702 = _1091_fa_camera_pos_r;\n            }\n            else\n            {\n                _1702 = _1091_fa_camera_pos;\n            }\n            float3 _1715 = _1702.xyz - world_pos;\n            bool _1719 = dot(n, n) > 0.5f;\n            bool _1727;\n            if (_1719)\n            {\n                _1727 = dot(_1715, _1715) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1727 = _1719;\n            }\n            if (_1727)\n            {\n                r = reflect(-normalize(_1715), normalize(n));\n            }\n            float3 param_19 = _1628;\n            float3 param_20 = _1674;\n            float3 param_21 = _1656.xyz;\n            float3 param_22 = _1661.xyz;\n            float param_23 = _1656.w;\n            float param_24 = _1661.w;\n            float param_25 = _1667;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1763 = length(to_light);\n        dist = _1763;\n        l = to_light / max(_1763, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1777 = reach / max(_1511.w, 0.001000000047497451305389404296875f);\n        float _1783 = clamp(1.0f - (_1777 * _1777), 0.0f, 1.0f);\n        float _1785;\n        if (front)\n        {\n            _1785 = _1783 * _1783;\n        }\n        else\n        {\n            _1785 = 0.0f;\n        }\n        atten = _1785;\n        bool _1796 = _1519 < 2.5f;\n        if ((_1519 > 1.5f) && _1796)\n        {\n            int param_28 = _1503 + 2;\n            float4 _1804 = fa_light_texel(param_28);\n            float _1814 = _1804.w;\n            int param_29 = _1503 + 3;\n            float4 _1819 = fa_light_texel(param_29);\n            float _1820 = _1819.x;\n            float cos_inner = _1820;\n            if (_1820 > 1.5f)\n            {\n                cos_inner = lerp(_1814, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1814, cos_inner, dot(-l, normalize(_1804.xyz)));\n        }\n        if (_1507 && (_1519 < 1.5f))\n        {\n            int param_30 = _1503 + 6;\n            float4 _1844 = fa_light_texel(param_30);\n            if (_1844.z > 0.5f)\n            {\n                float3 _1852 = -to_light;\n                int param_31 = _1503 + 4;\n                int param_32 = _1503 + 5;\n                float3 _1866 = fa_light_texel(param_31).xyz;\n                float3 _1870 = fa_light_texel(param_32).xyz;\n                float3 _1879 = float3(dot(_1852, _1866), dot(_1852, _1870), dot(_1852, cross(_1866, _1870)));\n                float3 param_33 = _1879;\n                int _1883 = fa_cube_face(param_33);\n                int param_34 = _1883;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _1910 = float2(dot(_1879, cross(param_35, param_36)), dot(_1879, param_36)) / max(dot(_1879, param_35), 9.9999997473787516355514526367188e-05f).xx;\n                int _1914 = _1883 / 3;\n                float2 param_37 = _1844.xy + (float2(float(_1883 - (_1914 * 3)), float(_1914)) * 256.0f);\n                float2 param_38 = float2(0.5f + (0.5f * _1910.x), 0.5f - (0.5f * _1910.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1503 + 7;\n            float4 _1944 = fa_light_texel(param_39);\n            if (_1944.z > 0.5f)\n            {\n                int param_40 = _1503 + 2;\n                int param_41 = _1503 + 4;\n                int param_42 = _1503 + 5;\n                float2 param_43 = _1944.xy;\n                float3 param_44 = -l;\n                float3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                float3 param_46 = fa_light_texel(param_41).xyz;\n                float3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1507 && _1796)\n            {\n                int param_48 = _1503 + 6;\n                float4 _1991 = fa_light_texel(param_48);\n                int param_49 = _1503 + 7;\n                float4 _1996 = fa_light_texel(param_49);\n                bool _1999 = _1991.z > 0.5f;\n                bool _2006;\n                if (!_1999)\n                {\n                    _2006 = _1996.z > 0.5f;\n                }\n                else\n                {\n                    _2006 = _1999;\n                }\n                if (_2006)\n                {\n                    int param_50 = _1503 + 2;\n                    float4 _2013 = fa_light_texel(param_50);\n                    float3 _2017 = normalize(_2013.xyz);\n                    int param_51 = _1503 + 4;\n                    float4 _2022 = fa_light_texel(param_51);\n                    int param_52 = _1503 + 5;\n                    float4 _2027 = fa_light_texel(param_52);\n                    if (_1999)\n                    {\n                        float3 _2035 = -to_light;\n                        float _2042 = _2013.w;\n                        float _2058 = 0.5f / max(dot(_2035, _2017) * (sqrt(max(1.0f - (_2042 * _2042), 0.0f)) / max(_2042, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_53 = _1991.xy;\n                        float2 param_54 = float2(0.5f + (dot(_2035, _2022.xyz) * _2058), 0.5f - (dot(_2035, _2027.xyz) * _2058));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1996.z > 0.5f)\n                    {\n                        float2 param_55 = _1996.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2017;\n                        float3 param_58 = _2022.xyz;\n                        float3 param_59 = _2027.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13910 = _1516.xyz * atten;\n    if (_1507)\n    {\n        _13910 *= fa_light_tint;\n    }\n    int _2126;\n    if (_1531)\n    {\n        _2126 = 0;\n    }\n    else\n    {\n        _2126 = ((_1519 > 1.5f) && (_1519 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13921 = { l, _13910, atten, 1.0f, dist, _2126 };\n    return _13921;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5518 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5525 = fa_screen_tex.Load(int3(_5518, 0));\n    bool _5528 = _5525.w > 0.5f;\n    bool _5538;\n    if (_5528)\n    {\n        _5538 = abs(d - _5525.x) <= tol;\n    }\n    else\n    {\n        _5538 = _5528;\n    }\n    if (_5538)\n    {\n        best = min(best, mod(floor(_5525.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5518;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3715 = int(face.y + 0.5f);\n    int _3726 = 32 >> _3715;\n    int _3729 = 32 >> ((want < _3715) ? _3715 : want);\n    int n = _3729;\n    float2 _3741 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3753 = int2(clamp(floor(_3741 * float(_3729)), 0.0f.xx, float(_3729 - 1).xx));\n    int2 page = _3753;\n    int _3771 = (((((_3726 * _3726) - (_3729 * _3729)) * 4) / 3) + (_3753.y * _3729)) + _3753.x;\n    int param = int(face.x + 0.5f) + (_3771 >> 2);\n    float4 _3781 = fa_light_texel(param);\n    int _3784 = _3771 & 3;\n    float _3788;\n    if (_3784 == 0)\n    {\n        _3788 = _3781.x;\n    }\n    else\n    {\n        float _3796;\n        if (_3784 == 1)\n        {\n            _3796 = _3781.y;\n        }\n        else\n        {\n            float _3804;\n            if (_3784 == 2)\n            {\n                _3804 = _3781.z;\n            }\n            else\n            {\n                _3804 = _3781.w;\n            }\n            _3796 = _3804;\n        }\n        _3788 = _3796;\n    }\n    if (_3788 < 0.5f)\n    {\n        return -1;\n    }\n    int _3823 = int(_3788 + 0.5f);\n    int _3827 = (_3823 >> 14) & 15;\n    int _3829 = 32 >> _3827;\n    n = _3829;\n    float _3832 = float(_3829);\n    page = int2(clamp(floor(_3741 * _3832), 0.0f.xx, float(_3829 - 1).xx));\n    int _3844 = (_3823 & 16383) - 1;\n    int _3849 = int(_2881_fa_vsm_az.w + 0.5f);\n    float _3860 = ((2.0f * face.z) * q.z) / (_3832 * 128.0f);\n    float _3865;\n    if (biases.y > 0.0f)\n    {\n        _3865 = biases.y;\n    }\n    else\n    {\n        _3865 = 1.5f * _3860;\n    }\n    float3 _3879 = q + (dq * _3865);\n    float _3887 = _3879.z;\n    int _3907 = _3844 / _3849;\n    float2 _3917 = float2(float(_3844 - (_3907 * _3849)), float(_3907)) * 136.0f;\n    uv = ((_3917 + 4.0f.xx) + clamp(((((_3879.xy / ((2.0f * face.z) * max(_3887, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2881_fa_vsm_atlas.xy;\n    rect = float4((_3917 + 0.5f.xx) / _2881_fa_vsm_atlas.xy, (_3917 + 135.5f.xx) / _2881_fa_vsm_atlas.xy);\n    float _3947;\n    if (biases.x > 0.0f)\n    {\n        _3947 = biases.x;\n    }\n    else\n    {\n        _3947 = 1.5f * _3860;\n    }\n    z = float4(_3887 - (_3947 * (1.0f + (0.5f * biases.z))), _3860, (_3860 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3823 >> 18);\n    return _3827;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2928 = fa_shadow_depth(param, param_1);\n    float _2932;\n    if (conv.x < 0.5f)\n    {\n        _2932 = _2928;\n    }\n    else\n    {\n        _2932 = (conv.y * conv.z) / (conv.z - (_2928 * (conv.z - conv.y)));\n    }\n    return _2932;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2830;\n    if (gl_FragCoord.x >= _1091_fa_stereo_px.x)\n    {\n        _2830 = _1091_fa_stereo_px.x;\n    }\n    else\n    {\n        _2830 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2830, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2978 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2984 = float2(cos(_2978), sin(_2978));\n    float2 dir = _2984;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2993;\n        if (k < 0.0f)\n        {\n            _2993 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2993 = k;\n        }\n        float _3016 = clamp((_2993 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3034 = sqrt((float(i) + 0.5f) * 0.0625f) * _3016;\n            float2 param_3 = uv + (dir * (_2881_fa_shadow_bias.zw * _3034));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3048 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3048 < (zr - (_3034 * plane)))\n            {\n                sum += _3048;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _3076 = sum / cnt;\n        float _3086;\n        if (k < 0.0f)\n        {\n            _3086 = (-k) / max(_3076, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _3086 = k;\n        }\n        fa_shadow_want = ((max(zr - _3076, 0.0f) * unit) * _3086) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2984;\n    }\n    float lit = 0.0f;\n    int _3120 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3120; i_1++)\n    {\n        float _3139 = sqrt((float(i_1) + 0.5f) / float(_3120)) * radius;\n        float2 param_7 = uv + (dir * (_2881_fa_shadow_bias.zw * _3139));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3139 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3120);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3981 = _1091_fa_pbr.z < 0.5f;\n    bool _3988;\n    if (!_3981)\n    {\n        _3988 = _2881_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3988 = _3981;\n    }\n    if (_3988)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2881_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4001 = fa_light_texel(param);\n    float _4002 = _4001.x;\n    if (_4002 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _4011 = int(_4002 + 0.5f);\n    int param_1 = _4011;\n    float4 _4015 = fa_light_texel(param_1);\n    int param_2 = _4011 + 1;\n    float4 _4020 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _4023 = _4015.y;\n    if (_4023 > 0.0f)\n    {\n        float _4040 = 1.0f - smoothstep(0.75f * _4023, _4023, length(world - _2881_fa_shadow_eye.xyz));\n        fade = _4040;\n        if (_4040 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _4048 = _4015.x;\n    bool _4049 = _4048 > 2.5f;\n    int face = 0;\n    bool _4053 = _4048 > 3.5f;\n    bool _4065;\n    if (!_4053)\n    {\n        bool _4058 = !_4049;\n        bool _4064;\n        if (_4058)\n        {\n            _4064 = _4048 > 1.5f;\n        }\n        else\n        {\n            _4064 = _4058;\n        }\n        _4065 = _4064;\n    }\n    else\n    {\n        _4065 = _4053;\n    }\n    if (_4065)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4079 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _4085 = sqrt(1.0f - (_4079 * _4079));\n    int _4090 = int(_4015.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4049)\n    {\n        int param_4 = _4011 + 2;\n        float4 _4109 = fa_light_texel(param_4);\n        int param_5 = (_4011 + 3) + face;\n        float4 _4116 = fa_light_texel(param_5);\n        if (_4116.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _4127 = world - lpos;\n        float3 axis;\n        if (_4053)\n        {\n            int param_6 = face;\n            float3 param_7 = _4127;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4085;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4011 + 4;\n            float3 _4157 = fa_light_texel(param_12).xyz;\n            int param_13 = _4011 + 5;\n            float3 _4163 = fa_light_texel(param_13).xyz;\n            int param_14 = _4011 + 6;\n            float3 _4169 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_4127, _4157), dot(_4127, _4163), dot(_4127, _4169));\n            float3 _4189 = float3(dot(n, _4157), dot(n, _4163), dot(n, _4169));\n            axis = _4189;\n            dq = _4189 * _4085;\n        }\n        planes = _4109.xy;\n        bool _4199 = q.z < _4109.x;\n        bool _4208;\n        if (!_4199)\n        {\n            _4208 = q.z > planes.y;\n        }\n        else\n        {\n            _4208 = _4199;\n        }\n        bool _4221;\n        if (!_4208)\n        {\n            _4221 = abs(q.x) > (_4109.w * q.z);\n        }\n        else\n        {\n            _4221 = _4208;\n        }\n        bool _4234;\n        if (!_4221)\n        {\n            _4234 = abs(q.y) > (_4109.w * q.z);\n        }\n        else\n        {\n            _4234 = _4221;\n        }\n        if (_4234)\n        {\n            return 1.0f;\n        }\n        float _4241 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_4020.xy, min(sqrt(1.0f - (_4241 * _4241)) / max(abs(dot(n, _4127)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_4116.xy, _4109.w, 0.0f);\n        int _4314 = clamp(int(floor(log2(max(max((_2881_fa_vsm_sel.x * dot(world - _2881_fa_shadow_eye.xyz, _2881_fa_shadow_fwd.xyz)) + _2881_fa_vsm_sel.y, 0.0f) / max(_4109.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _4020.z)), int(_4116.z + 0.5f), 5);\n        own = _4314;\n        bool _4319 = (_4090 == 2) && (_4314 < 5);\n        wide = _4319;\n        tries = _4319 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4328 = (_4011 + 2) + (face * 6);\n        int param_15 = _4328;\n        int param_16 = _4328 + 1;\n        int param_17 = _4328 + 3;\n        float4 _4342 = fa_light_texel(param_17);\n        int param_18 = _4328 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4328 + 5;\n        float4 _4351 = fa_light_texel(param_19);\n        float _4363 = _4351.x * max(dot(_4342, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4380 = clamp(dot(n, _4342.xyz), -1.0f, 1.0f);\n        float _4399 = min(sqrt(1.0f - (_4380 * _4380)) / max(abs(dot(n, world - lpos)) / max(dot(_4342, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4402 = _4020.y;\n        float _4404;\n        if (_4402 > 0.0f)\n        {\n            _4404 = _4402;\n        }\n        else\n        {\n            _4404 = 1.5f * _4363;\n        }\n        float4 _4424 = float4(world + (n * (_4404 * _4085)), 1.0f);\n        float _4428 = dot(_4342, _4424);\n        if (_4428 < _4351.y)\n        {\n            return 1.0f;\n        }\n        float2 _4445 = float2(dot(fa_light_texel(param_15), _4424), dot(fa_light_texel(param_16), _4424)) / _4428.xx;\n        uv = _4445;\n        bool _4450 = _4445.x < rect.x;\n        bool _4459;\n        if (!_4450)\n        {\n            _4459 = uv.x > rect.z;\n        }\n        else\n        {\n            _4459 = _4450;\n        }\n        bool _4468;\n        if (!_4459)\n        {\n            _4468 = uv.y < rect.y;\n        }\n        else\n        {\n            _4468 = _4459;\n        }\n        bool _4477;\n        if (!_4468)\n        {\n            _4477 = uv.y > rect.w;\n        }\n        else\n        {\n            _4477 = _4468;\n        }\n        if (_4477)\n        {\n            return 1.0f;\n        }\n        float _4483 = _4020.x;\n        float _4485;\n        if (_4483 > 0.0f)\n        {\n            _4485 = _4483;\n        }\n        else\n        {\n            _4485 = 1.5f * _4363;\n        }\n        z = float4(_4428 - (_4485 * (1.0f + (0.5f * _4399))), _4363, (_4363 * min(_4399, 3.0f)) * 0.5f, 0.0f);\n        planes = _4351.yz;\n    }\n    float s = -1.0f;\n    int _4525;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4557;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4049)\n        {\n            if (wide)\n            {\n                _4525 = min((own + 2), 5);\n            }\n            else\n            {\n                _4525 = own;\n            }\n            int param_20 = _4525;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4546 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4546;\n            if (_4546 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4557 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4557 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _4090;\n        float param_37 = _4015.w;\n        float param_38 = _4557;\n        float _4600 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4600 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4600;\n        if (_4049)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4620;\n    if (s < 0.0f)\n    {\n        _4620 = 1.0f;\n    }\n    else\n    {\n        _4620 = lerp(1.0f, s, fade);\n    }\n    return _4620;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5558 = _1091_fa_ct_b.w > 0.5f;\n    bool _5564;\n    if (_5558)\n    {\n        _5564 = _1091_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5564 = _5558;\n    }\n    bool _5570;\n    if (_5564)\n    {\n        _5570 = _2881_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5570 = _5564;\n    }\n    if (_5570)\n    {\n        int param = (int(_2881_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5582 = fa_light_texel(param);\n        float _5583 = _5582.z;\n        if (_5583 > 0.5f)\n        {\n            traced = true;\n            float _5596 = dot(_1091_fa_ct_fwd.xyz, world) + _1091_fa_ct_fwd.w;\n            float _5601 = fa_rt_slope;\n            float _5602 = ((0.00200000009499490261077880859375f * _5596) + 0.00999999977648258209228515625f) + _5601;\n            float4 _5608 = float4(world, 1.0f);\n            float _5613 = dot(_1091_fa_ct_vpw, _5608);\n            if (_5613 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5630 = float2(dot(_1091_fa_ct_vpx, _5608), dot(_1091_fa_ct_vpy, _5608)) / _5613.xx;\n                float _5635 = (_5630.x * 0.5f) + 0.5f;\n                float _5639;\n                if (_1091_fa_ct_a.y > 0.5f)\n                {\n                    _5639 = (_5630.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5639 = 0.5f - (_5630.y * 0.5f);\n                }\n                bool _5655 = _5635 >= 0.0f;\n                bool _5661;\n                if (_5655)\n                {\n                    _5661 = _5635 < 1.0f;\n                }\n                else\n                {\n                    _5661 = _5655;\n                }\n                bool _5667;\n                if (_5661)\n                {\n                    _5667 = _5639 >= 0.0f;\n                }\n                else\n                {\n                    _5667 = _5661;\n                }\n                bool _5673;\n                if (_5667)\n                {\n                    _5673 = _5639 < 1.0f;\n                }\n                else\n                {\n                    _5673 = _5667;\n                }\n                if (_5673)\n                {\n                    int2 _5680 = int2(_1091_fa_ct_a.zw);\n                    int2 _5691 = clamp(int2(float2(_5635, _5639) * _1091_fa_ct_a.zw), int2(0, 0), _5680 - int2(1, 1));\n                    bool _5694 = _5583 < 1.5f;\n                    float _5695;\n                    if (_5694)\n                    {\n                        _5695 = 1.0f;\n                    }\n                    else\n                    {\n                        _5695 = (_5583 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5709 = fa_screen_tex.Load(int3(_5691, 0));\n                    bool _5712 = _5709.w > 0.5f;\n                    bool _5722;\n                    if (_5712)\n                    {\n                        _5722 = abs(_5596 - _5709.x) <= _5602;\n                    }\n                    else\n                    {\n                        _5722 = _5712;\n                    }\n                    if (_5722)\n                    {\n                        best = mod(floor(_5709.z / _5695), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5691;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5691 + int2(-1, -1);\n                        int2 param_2 = _5680;\n                        float param_3 = _5596;\n                        float param_4 = _5602;\n                        float param_5 = _5695;\n                        float param_6 = best;\n                        float _5747 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5747;\n                        int2 param_7 = _5691 + int2(0, -1);\n                        int2 param_8 = _5680;\n                        float param_9 = _5596;\n                        float param_10 = _5602;\n                        float param_11 = _5695;\n                        float param_12 = _5747;\n                        float _5762 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5762;\n                        int2 param_13 = _5691 + int2(1, -1);\n                        int2 param_14 = _5680;\n                        float param_15 = _5596;\n                        float param_16 = _5602;\n                        float param_17 = _5695;\n                        float param_18 = _5762;\n                        float _5777 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5777;\n                        int2 param_19 = _5691 + int2(-1, 0);\n                        int2 param_20 = _5680;\n                        float param_21 = _5596;\n                        float param_22 = _5602;\n                        float param_23 = _5695;\n                        float param_24 = _5777;\n                        float _5792 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5792;\n                        int2 param_25 = _5691 + int2(1, 0);\n                        int2 param_26 = _5680;\n                        float param_27 = _5596;\n                        float param_28 = _5602;\n                        float param_29 = _5695;\n                        float param_30 = _5792;\n                        float _5807 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5807;\n                        int2 param_31 = _5691 + int2(-1, 1);\n                        int2 param_32 = _5680;\n                        float param_33 = _5596;\n                        float param_34 = _5602;\n                        float param_35 = _5695;\n                        float param_36 = _5807;\n                        float _5822 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5822;\n                        int2 param_37 = _5691 + int2(0, 1);\n                        int2 param_38 = _5680;\n                        float param_39 = _5596;\n                        float param_40 = _5602;\n                        float param_41 = _5695;\n                        float param_42 = _5822;\n                        float _5837 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5837;\n                        int2 param_43 = _5691 + int2(1, 1);\n                        int2 param_44 = _5680;\n                        float param_45 = _5596;\n                        float param_46 = _5602;\n                        float param_47 = _5695;\n                        float param_48 = _5837;\n                        float _5852 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5852;\n                    }\n                    if ((_1091_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5871 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5680.x, 0), 0));\n                        float _5875;\n                        if (_5694)\n                        {\n                            _5875 = _5871.y;\n                        }\n                        else\n                        {\n                            float _5883;\n                            if (_5583 < 2.5f)\n                            {\n                                _5883 = _5871.z;\n                            }\n                            else\n                            {\n                                _5883 = _5871.w;\n                            }\n                            _5875 = _5883;\n                        }\n                        if (_5875 < 16777214.0f)\n                        {\n                            float param_49 = _5875;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5902 = !traced;\n    bool _5909;\n    if (!_5902)\n    {\n        _5909 = _1091_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5909 = _5902;\n    }\n    if (_5909)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5922 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5922;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2869;\n    if (i == 0)\n    {\n        _2869 = _2881_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2887;\n        if (i == 1)\n        {\n            _2887 = _2881_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2895;\n            if (i == 2)\n            {\n                _2895 = _2881_fa_shadow_split.z;\n            }\n            else\n            {\n                _2895 = _2881_fa_shadow_split.w;\n            }\n            _2887 = _2895;\n        }\n        _2869 = _2887;\n    }\n    return _2869;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _3185 = max(_2881_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _3190 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3196 = sqrt(1.0f - (_3190 * _3190));\n    float _3204 = min(_3196 / max(_3190, 0.20000000298023223876953125f), 4.0f);\n    float _3209;\n    if (_2881_fa_shadow_bias.y > 0.0f)\n    {\n        _3209 = _2881_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3209 = 1.5f * _2881_fa_shadow_info[ci].x;\n    }\n    float4 _3234 = mul(float4(world + (n * (_3209 * _3196)), 1.0f), _2881_fa_shadow_mat[ci]);\n    rect = _2881_fa_shadow_rect[ci];\n    uv = _3234.xy;\n    z = 0.0f.xxxx;\n    float _3242 = _3234.x;\n    bool _3245 = _3242 < rect.x;\n    bool _3254;\n    if (!_3245)\n    {\n        _3254 = _3242 > rect.z;\n    }\n    else\n    {\n        _3254 = _3245;\n    }\n    bool _3263;\n    if (!_3254)\n    {\n        _3263 = _3234.y < rect.y;\n    }\n    else\n    {\n        _3263 = _3254;\n    }\n    bool _3272;\n    if (!_3263)\n    {\n        _3272 = _3234.y > rect.w;\n    }\n    else\n    {\n        _3272 = _3263;\n    }\n    bool _3279;\n    if (!_3272)\n    {\n        _3279 = _3234.z > 1.0f;\n    }\n    else\n    {\n        _3279 = _3272;\n    }\n    if (_3279)\n    {\n        return false;\n    }\n    float _3288;\n    if (_2881_fa_shadow_bias.x > 0.0f)\n    {\n        _3288 = _2881_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3288 = 1.5f * _2881_fa_shadow_info[ci].x;\n    }\n    z = float4(_3234.z - ((_3288 * (1.0f + (0.5f * _3204))) / _3185), _2881_fa_shadow_info[ci].x, _3185, ((_2881_fa_shadow_info[ci].x * min(_3204, 3.0f)) * 0.5f) / _3185);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2881_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3338 = fa_vsm_texel(param);\n    int _3341 = entry & 3;\n    float _3344;\n    if (_3341 == 0)\n    {\n        _3344 = _3338.x;\n    }\n    else\n    {\n        float _3352;\n        if (_3341 == 1)\n        {\n            _3352 = _3338.y;\n        }\n        else\n        {\n            float _3360;\n            if (_3341 == 2)\n            {\n                _3360 = _3338.z;\n            }\n            else\n            {\n                _3360 = _3338.w;\n            }\n            _3352 = _3360;\n        }\n        _3344 = _3352;\n    }\n    return _3344;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3387 = 0.125f * exp2(float(level));\n    float _3393 = exp2(float(got - level));\n    float _3416 = _3387 * _3393;\n    return float4(_2881_fa_vsm_win[got].xy + (floor((page + floor(((_2881_fa_vsm_win[level].xy - _2881_fa_vsm_win[got].xy) / _3387.xx) + 0.5f.xx)) / _3393.xx) * _3416), _3416, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3435 = 0.125f * exp2(float(level));\n    float2 _3444 = floor((at - _2881_fa_vsm_win[level].xy) / _3435.xx);\n    float _3446 = _3444.x;\n    bool _3447 = _3446 < 0.0f;\n    bool _3454;\n    if (!_3447)\n    {\n        _3454 = _3444.y < 0.0f;\n    }\n    else\n    {\n        _3454 = _3447;\n    }\n    bool _3461;\n    if (!_3454)\n    {\n        _3461 = _3446 >= 64.0f;\n    }\n    else\n    {\n        _3461 = _3454;\n    }\n    bool _3468;\n    if (!_3461)\n    {\n        _3468 = _3444.y >= 64.0f;\n    }\n    else\n    {\n        _3468 = _3461;\n    }\n    if (_3468)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3484 = (int2(_2881_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3444)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3484.y * 64) + _3484.x;\n    float _3496 = fa_vsm_entry(param, param_1);\n    if (_3496 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3508 = (int(_3496 + 0.5f) >> 14) & 15;\n    if (_3508 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3508;\n        float2 param_4 = _3444;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3496);\n    }\n    return float4(_2881_fa_vsm_win[level].xy + (_3444 * _3435), _3435, _3496);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3545 = int(found.w + 0.5f);\n    int _3553 = (_3545 & 16383) - 1;\n    int _3559 = int(_2881_fa_vsm_az.w + 0.5f);\n    float _3563 = found.z * 0.0078125f;\n    float _3568;\n    if (_2881_fa_shadow_bias.y > 0.0f)\n    {\n        _3568 = _2881_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3568 = found.z * 0.01171875f;\n    }\n    float _3581 = _3568 * b.z;\n    int _3607 = _3553 / _3559;\n    float2 _3618 = float2(float(_3553 - (_3607 * _3559)), float(_3607)) * 136.0f;\n    uv = ((_3618 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3581)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2881_fa_vsm_atlas.xy;\n    rect = float4((_3618 + 0.5f.xx) / _2881_fa_vsm_atlas.xy, (_3618 + 135.5f.xx) / _2881_fa_vsm_atlas.xy);\n    float _3652 = max(_2881_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3657;\n    if (_2881_fa_shadow_bias.x > 0.0f)\n    {\n        _3657 = _2881_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3657 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3581)) - _2881_fa_vsm_ax.w) * _2881_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3657 * (1.0f + (0.5f * b.w))) / _3652), _3563, _3652, ((_3563 * min(b.w, 3.0f)) * 0.5f) / _3652);\n    fa_vsm_fresh = float(_3545 >> 18);\n    return (_3545 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_1091_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4640 = int(_2881_fa_shadow_cfg.x + 0.5f);\n    if (_4640 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4649 = _2881_fa_shadow_lcfg.y > 0.5f;\n    float _4659 = dot(world - _2881_fa_shadow_eye.xyz, _2881_fa_shadow_fwd.xyz);\n    float _4662;\n    if (_4649)\n    {\n        _4662 = _2881_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4640 - 1;\n        _4662 = fa_shadow_split_at(param);\n    }\n    if (_4659 > _4662)\n    {\n        return 1.0f;\n    }\n    int _4684 = int(_2881_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4649)\n    {\n        int _4701 = int(_2881_fa_vsm_sel.w + 0.5f);\n        float _4716 = log2(max(((_2881_fa_vsm_sel.x * _4659) + _2881_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2881_fa_vsm_sel.z;\n        int _4721 = clamp(int(floor(_4716)), 0, _4701);\n        own = _4721;\n        if (((_2881_fa_shadow_cfg.y > 0.0f) && (_4716 > 0.0f)) && (_4721 < _4701))\n        {\n            t = clamp((frac(_4716) - (1.0f - _2881_fa_shadow_cfg.y)) / _2881_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4746 = (_4684 == 2) && (own < _4701);\n        wide = _4746;\n        int _4748;\n        if (_4746)\n        {\n            _4748 = min((own + 2), _4701);\n        }\n        else\n        {\n            _4748 = own;\n        }\n        m = _4748;\n        end = _4701 + 1;\n        tries = _4701 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4764 = _4640 > 1;\n        bool _4771;\n        if (_4764)\n        {\n            _4771 = _4659 > _2881_fa_shadow_split.x;\n        }\n        else\n        {\n            _4771 = _4764;\n        }\n        if (_4771)\n        {\n            m = 1;\n        }\n        bool _4775 = _4640 > 2;\n        bool _4782;\n        if (_4775)\n        {\n            _4782 = _4659 > _2881_fa_shadow_split.y;\n        }\n        else\n        {\n            _4782 = _4775;\n        }\n        if (_4782)\n        {\n            m = 2;\n        }\n        bool _4786 = _4640 > 3;\n        bool _4793;\n        if (_4786)\n        {\n            _4793 = _4659 > _2881_fa_shadow_split.z;\n        }\n        else\n        {\n            _4793 = _4786;\n        }\n        if (_4793)\n        {\n            m = 3;\n        }\n        int _4797 = min(_4640, 4);\n        end = _4797;\n        tries = _4797;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4649)\n    {\n        pa = float4(dot(world, _2881_fa_vsm_ax.xyz), dot(world, _2881_fa_vsm_ay.xyz), dot(n, _2881_fa_vsm_ax.xyz), dot(n, _2881_fa_vsm_ay.xyz));\n        float _4833 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4839 = sqrt(1.0f - (_4833 * _4833));\n        pb = float4(dot(world, _2881_fa_vsm_az.xyz), dot(n, _2881_fa_vsm_az.xyz), _4839, min(_4839 / max(_4833, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4932;\n    int _5003;\n    float _5031;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4649)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4886 = fa_vsm_page_at(param_1, param_2);\n            float _4888 = _4886.w;\n            bool _4889 = _4888 >= 0.0f;\n            has = _4889;\n            none = (_4888 > (-1.5f)) && (!_4889);\n            if (_4889)\n            {\n                float4 param_3 = _4886;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4909 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4909;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4925 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4925;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4932 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4932 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4684;\n            float param_25 = _2881_fa_shadow_cfg.w;\n            float param_26 = _4932;\n            float _4974 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4974;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _5003 = end;\n            }\n            else\n            {\n                _5003 = m + 1;\n            }\n            m = _5003;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4649)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2881_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5031 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5031 = _2881_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5050 = _2881_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _5031, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4659 - (fa_shadow_split_at(param_29) - _5050)) / _5050, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4649)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4649)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _5099 = max(_2881_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2881_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4659 - (_2881_fa_shadow_split.x - _5099)) / _5099, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _5120;\n        if ((found + 1) < _4640)\n        {\n            _5120 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _5120 = 1.0f;\n        }\n        s = lerp(s, _5120, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5310 = _1091_fa_ct_b.y > 0.5f;\n    bool _5316;\n    if (_5310)\n    {\n        _5316 = _1091_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5316 = _5310;\n    }\n    if (_5316)\n    {\n        float _5330 = dot(_1091_fa_ct_fwd.xyz, fa_world_pos) + _1091_fa_ct_fwd.w;\n        float4 _5338 = float4(fa_world_pos, 1.0f);\n        float _5344 = dot(_1091_fa_ct_vpw, _5338);\n        if (_5344 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5363 = float2(dot(_1091_fa_ct_vpx, _5338), dot(_1091_fa_ct_vpy, _5338)) / _5344.xx;\n            float _5368 = (_5363.x * 0.5f) + 0.5f;\n            float _5372;\n            if (_1091_fa_ct_a.y > 0.5f)\n            {\n                _5372 = (_5363.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5372 = 0.5f - (_5363.y * 0.5f);\n            }\n            bool _5388 = _5368 >= 0.0f;\n            bool _5394;\n            if (_5388)\n            {\n                _5394 = _5368 < 1.0f;\n            }\n            else\n            {\n                _5394 = _5388;\n            }\n            bool _5400;\n            if (_5394)\n            {\n                _5400 = _5372 >= 0.0f;\n            }\n            else\n            {\n                _5400 = _5394;\n            }\n            bool _5406;\n            if (_5400)\n            {\n                _5406 = _5372 < 1.0f;\n            }\n            else\n            {\n                _5406 = _5400;\n            }\n            if (_5406)\n            {\n                int2 _5422 = clamp(int2(float2(_5368, _5372) * _1091_fa_ct_a.zw), int2(0, 0), int2(_1091_fa_ct_a.zw) - int2(1, 1));\n                float4 _5429 = fa_screen_tex.Load(int3(_5422, 0));\n                bool _5432 = _5429.w > 0.5f;\n                bool _5448;\n                if (_5432)\n                {\n                    _5448 = abs(_5330 - _5429.x) <= (((0.00200000009499490261077880859375f * _5330) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5448 = _5432;\n                }\n                if (_5448)\n                {\n                    rt_hit = true;\n                    rt_vis = _5429.y;\n                    if (_1091_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5468 = fa_screen_tex.Load(int3(_5422 + int2(int(_1091_fa_ct_a.z), 0), 0));\n                        float _5469 = _5468.x;\n                        if (_5469 < 16777214.0f)\n                        {\n                            float param = _5469;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5482 = _1091_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5482)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5495 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5495;\n    }\n    if (rt_hit)\n    {\n        float _5500;\n        if (_5482)\n        {\n            _5500 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5500 = rt_vis;\n        }\n        return _5500;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7621 = _1091_fa_ct_a.x < 0.5f;\n    bool _7628;\n    if (!_7621)\n    {\n        _7628 = _2881_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7628 = _7621;\n    }\n    if (_7628)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2881_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7641 = fa_light_texel(param);\n    float _7642 = _7641.y;\n    float len = _7642;\n    if (_7642 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7652 = _1091_fa_stereo_px.x > 0.0f;\n    bool _7660;\n    if (_7652)\n    {\n        _7660 = gl_FragCoord.x >= _1091_fa_stereo_px.x;\n    }\n    else\n    {\n        _7660 = _7652;\n    }\n    float4 _7661;\n    if (_7660)\n    {\n        _7661 = _1091_fa_camera_pos_r;\n    }\n    else\n    {\n        _7661 = _1091_fa_camera_pos;\n    }\n    float _7672 = length(world - _7661.xyz);\n    float _7681 = 1.0f - smoothstep(0.5f * _1091_fa_ct_b.x, _1091_fa_ct_b.x, _7672);\n    if (_7681 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7687 = len;\n    float _7690 = min(_7687, 0.89999997615814208984375f * dist);\n    len = _7690;\n    float _7695 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7672);\n    float _7700 = _7695 + (0.5f * _7690);\n    float3 _7706 = world + (gn * _7695);\n    float _7708 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7769;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7723 = (float(k) + _7708) * 0.083333335816860198974609375f;\n        float3 _7731 = _7706 + (l * (_7723 * len));\n        float4 _7737 = float4(_7731, 1.0f);\n        float _7742 = dot(_1091_fa_ct_vpw, _7737);\n        if (_7742 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7760 = float2(dot(_1091_fa_ct_vpx, _7737), dot(_1091_fa_ct_vpy, _7737)) / _7742.xx;\n        float _7764 = _7760.x * 0.5f;\n        float _7765 = _7764 + 0.5f;\n        if (_1091_fa_ct_a.y > 0.5f)\n        {\n            _7769 = (_7760.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7769 = 0.5f - (_7760.y * 0.5f);\n        }\n        bool _7785 = _7765 < 0.0f;\n        bool _7792;\n        if (!_7785)\n        {\n            _7792 = _7765 >= 1.0f;\n        }\n        else\n        {\n            _7792 = _7785;\n        }\n        bool _7799;\n        if (!_7792)\n        {\n            _7799 = _7769 < 0.0f;\n        }\n        else\n        {\n            _7799 = _7792;\n        }\n        bool _7806;\n        if (!_7799)\n        {\n            _7806 = _7769 >= 1.0f;\n        }\n        else\n        {\n            _7806 = _7799;\n        }\n        if (_7806)\n        {\n            break;\n        }\n        float4 _7830 = fa_screen_tex.Load(int3(clamp(int2(float2(_7765, _7769) * _1091_fa_ct_a.zw), int2(0, 0), int2(_1091_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7830.w < 0.5f)\n        {\n            continue;\n        }\n        float _7848 = (dot(_1091_fa_ct_fwd.xyz, _7731) + _1091_fa_ct_fwd.w) - _7830.x;\n        if ((_7848 > _7695) && (_7848 < _7700))\n        {\n            occ = max(occ, (1.0f - (_7723 * _7723)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7765, 0.5f - _7764), min(_7769, 1.0f - _7769))));\n        }\n    }\n    return 1.0f - (occ * _7681);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8018 = fa_baked_keep(param);\n    if (_8018 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14076 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14076;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8044 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14078 = _8044.color;\n    float _14079 = _8044.attenuation;\n    float _14080 = _8044.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _8048 = shadow_always || fa_light_is_area;\n    bool _8055;\n    if (!_8048)\n    {\n        _8055 = _2881_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8055 = _8048;\n    }\n    bool _8064;\n    if (!_8055)\n    {\n        _8064 = dot(seen, _8044.direction) > 0.0f;\n    }\n    else\n    {\n        _8064 = _8055;\n    }\n    bool _8073;\n    if (!_8064)\n    {\n        _8073 = dot(coat, _8044.direction) > 0.0f;\n    }\n    else\n    {\n        _8073 = _8064;\n    }\n    bool _8080;\n    if (_8073)\n    {\n        _8080 = _8044.type == 0;\n    }\n    else\n    {\n        _8080 = _8073;\n    }\n    if (_8080 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8044.direction;\n        float _8091 = fa_shadow_factor(param_5, param_6);\n        _14080 = _8091;\n        _14078 = (_14078 * _8091) * fa_rt_tint;\n    }\n    else\n    {\n        bool _8108;\n        if (_8073)\n        {\n            _8108 = _8044.type != 0;\n        }\n        else\n        {\n            _8108 = _8073;\n        }\n        bool _8114;\n        if (_8108)\n        {\n            _8114 = _14079 > 0.0f;\n        }\n        else\n        {\n            _8114 = _8108;\n        }\n        if (_8114)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8044.direction;\n            float _8133 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14080 = _8133;\n            _14078 = (_14078 * _8133) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _8152;\n    if (_8073)\n    {\n        _8152 = _1091_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8152 = _8073;\n    }\n    bool _8158;\n    if (_8152)\n    {\n        _8158 = _14079 > 0.0f;\n    }\n    else\n    {\n        _8158 = _8152;\n    }\n    if (_8158)\n    {\n        float _8165;\n        if (_8044.type == 0)\n        {\n            _8165 = 1000000000.0f;\n        }\n        else\n        {\n            _8165 = _8044._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8044.direction;\n        float param_18 = _8165;\n        float _8183 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14080 *= _8183;\n        _14078 *= _8183;\n    }\n    float _8196 = _14079;\n    float _8197 = _8196 * _8018;\n    _14079 = _8197;\n    float3 _8201 = _14078;\n    float3 _8202 = _8201 * _8018;\n    _14078 = _8202;\n    LightSample _14095 = { _8044.direction, _8202, _8197, _14080, _8044._distance, _8044.type };\n    return _14095;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2881_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2881_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _5164 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5167;\n            if (_5164 == 0)\n            {\n                _5167 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _5175;\n                if (_5164 == 1)\n                {\n                    _5175 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _5183;\n                    if (_5164 == 2)\n                    {\n                        _5183 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _5191;\n                        if (_5164 == 3)\n                        {\n                            _5191 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _5201 = (_5164 == 4).xxx;\n                            _5191 = float3(_5201.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _5201.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _5201.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _5183 = _5191;\n                    }\n                    _5175 = _5183;\n                }\n                _5167 = _5175;\n            }\n            paint = lerp(_5167, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5223 = int(_2881_fa_shadow_cfg.x + 0.5f);\n    float _5233 = dot(world - _2881_fa_shadow_eye.xyz, _2881_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5236 = _5223 > 0;\n    bool _5245;\n    if (_5236)\n    {\n        int param = _5223 - 1;\n        _5245 = _5233 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5245 = _5236;\n    }\n    if (_5245)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5249 = _5223 > 1;\n        bool _5256;\n        if (_5249)\n        {\n            _5256 = _5233 > _2881_fa_shadow_split.x;\n        }\n        else\n        {\n            _5256 = _5249;\n        }\n        if (_5256)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5260 = _5223 > 2;\n        bool _5267;\n        if (_5260)\n        {\n            _5267 = _5233 > _2881_fa_shadow_split.y;\n        }\n        else\n        {\n            _5267 = _5260;\n        }\n        if (_5267)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5271 = _5223 > 3;\n        bool _5278;\n        if (_5271)\n        {\n            _5278 = _5233 > _2881_fa_shadow_split.z;\n        }\n        else\n        {\n            _5278 = _5271;\n        }\n        if (_5278)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_1091_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _12096 = int(fa_pv_info.x + 0.5f);\n    float3 _12100;\n    if (_12096 == 0)\n    {\n        _12100 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _12107;\n        if (_12096 == 1)\n        {\n            _12107 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _12117 = (_12096 == 2).xxx;\n            _12107 = float3(_12117.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _12117.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _12117.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _12100 = _12107;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _12100 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _614 = int(g0.w);\n    float2 _628 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _631 = int2(_628);\n    int2 _642 = min((_631 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _647 = _628 - float2(_631);\n    int2 _673 = int2((k - ((k / _614) * _614)) * int(g0.x), ((k / _614) * int(g0.y)) + int(g1.w));\n    float4 _704 = _647.x.xxxx;\n    return lerp(lerp(fa_screen_tex.Load(int3(_673 + _631, 0)), fa_screen_tex.Load(int3(_673 + int2(_642.x, _631.y), 0)), _704), lerp(fa_screen_tex.Load(int3(_673 + int2(_631.x, _642.y), 0)), fa_screen_tex.Load(int3(_673 + _642, 0)), _704), _647.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _750 = clamp(r, 0.0f, g1.y);\n    float _755;\n    if (_750 < g1.x)\n    {\n        _755 = _750 / g1.x;\n    }\n    else\n    {\n        _755 = 1.0f + (((g0.z - 1.0f) * log(_750 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _780 = g0.z - 1.0f;\n    int _782 = int(clamp(floor(_755), 0.0f, _780));\n    float _786;\n    if (_782 == 0)\n    {\n        _786 = 0.0f;\n    }\n    else\n    {\n        _786 = g1.x * exp((g1.z * float(_782 - 1)) / _780);\n    }\n    float _824 = clamp((_750 - _786) / max((g1.x * exp((g1.z * float(_782)) / _780)) - _786, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_782 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _782 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _782;\n    float2 param_7 = s;\n    float4 _850 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _853 = _850.w;\n    float _857 = max(_853 - lo.w, 0.0f);\n    float _861;\n    if (_857 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _865 = -_857;\n        _861 = (1.0f - exp(_865 * _824)) / (1.0f - exp(_865));\n    }\n    else\n    {\n        _861 = _824;\n    }\n    return float4(lerp(lo.xyz, _850.xyz, _861.xxx), exp(-lerp(lo.w, _853, _824)));\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8669 = int2(frag) & int2(3, 3);\n    int _8672 = _8669.x;\n    int _8675 = _8669.y;\n    int _8676 = _8675 & 1;\n    int _8689 = _8675 >> 1;\n    return (float((4 * ((2 * ((_8672 & 1) ^ _8676)) + _8676)) + ((2 * ((_8672 >> 1) ^ _8689)) + _8689)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8712 = _1091_fa_retro.z > 0.5f;\n    if (_8712)\n    {\n        float3 param = c;\n        float3 _8717 = fa_linear_to_srgb(param);\n        c = _8717;\n    }\n    float _8722 = exp2(_1091_fa_retro.x) - 1.0f;\n    float _8727;\n    if (_1091_fa_retro.y > 0.5f)\n    {\n        float _8737;\n        if (gl_FragCoord.x >= _1091_fa_stereo_px.x)\n        {\n            _8737 = _1091_fa_stereo_px.x;\n        }\n        else\n        {\n            _8737 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8737, 0.0f);\n        _8727 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8727 = 0.5f;\n    }\n    c = floor((c * _8722) + _8727.xxx) / _8722.xxx;\n    if (_8712)\n    {\n        float3 param_2 = c;\n        float3 _8767 = fa_srgb_to_linear(param_2);\n        c = _8767;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13586 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13586 = -_13586;\n    }\n    float2 param = fa_uv;\n    float2 _13003 = fa_retro_uv(param);\n    bool _13010 = _1091_fa_stereo_px.x > 0.0f;\n    bool _13018;\n    if (_13010)\n    {\n        _13018 = gl_FragCoord.x >= _1091_fa_stereo_px.x;\n    }\n    else\n    {\n        _13018 = _13010;\n    }\n    float4 _13019;\n    if (_13018)\n    {\n        _13019 = _1091_fa_camera_pos_r;\n    }\n    else\n    {\n        _13019 = _1091_fa_camera_pos;\n    }\n    float3 _13031 = normalize(_13019.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13599 = { fa_world_pos, _13586, fa_world_tangent, _13003, fa_vertex_color, _13031, gl_FrontFacing };\n    SurfaceInput param_2 = _13599;\n    Surface _13039 = fa_standard_surface(param_2);\n    float3 _13625 = _13039.albedo;\n    float _13626 = _13039.alpha;\n    float3 _13627 = _13039.normal;\n    float _13628 = _13039.metallic;\n    float _13629 = _13039.roughness;\n    float _13630 = _13039.occlusion;\n    float3 _13631 = _13039.emission;\n    float _13632 = _13039.clearcoat;\n    float _13633 = _13039.clearcoat_roughness;\n    float3 _13634 = _13039.sheen_color;\n    float _13635 = _13039.sheen_roughness;\n    float _13636 = _13039.anisotropy;\n    float _13637 = _13039.anisotropy_rotation;\n    float _13638 = _13039.specular;\n    float _13639 = _13039.ior;\n    float3 _13640 = _13039.specular_color;\n    float _13641 = _13039.transmission;\n    float _13642 = _13039.thickness;\n    float3 _13643 = _13039.attenuation_color;\n    float _13644 = _13039.attenuation_distance;\n    float _13645 = _13039.hair;\n    float _13646 = _13039.hair_shift;\n    float _13647 = _13039.hair_secondary_shift;\n    float3 _13648 = _13039.hair_secondary_color;\n    float _13649 = _13039.hair_wrap;\n    float2 _13650 = _13039.hair_flow;\n    SurfaceInput _13607 = { fa_world_pos, _13586, fa_world_tangent, _13003, fa_vertex_color, _13031, gl_FrontFacing };\n    SurfaceInput param_3 = _13607;\n    Surface param_4 = _13039;\n    surface(param_3, param_4);\n    _13625 = param_4.albedo;\n    _13626 = param_4.alpha;\n    _13627 = param_4.normal;\n    _13628 = param_4.metallic;\n    _13629 = param_4.roughness;\n    _13630 = param_4.occlusion;\n    _13631 = param_4.emission;\n    _13632 = param_4.clearcoat;\n    _13633 = param_4.clearcoat_roughness;\n    _13634 = param_4.sheen_color;\n    _13635 = param_4.sheen_roughness;\n    _13636 = param_4.anisotropy;\n    _13637 = param_4.anisotropy_rotation;\n    _13638 = param_4.specular;\n    _13639 = param_4.ior;\n    _13640 = param_4.specular_color;\n    _13641 = param_4.transmission;\n    _13642 = param_4.thickness;\n    _13643 = param_4.attenuation_color;\n    _13644 = param_4.attenuation_distance;\n    _13645 = param_4.hair;\n    _13646 = param_4.hair_shift;\n    _13647 = param_4.hair_secondary_shift;\n    _13648 = param_4.hair_secondary_color;\n    _13649 = param_4.hair_wrap;\n    _13650 = param_4.hair_flow;\n    if (_1091_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _13756 = { _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650 };\n        Surface param_6 = _13756;\n        fa_ground_blend(param_5, param_6);\n        _13625 = param_6.albedo;\n        _13626 = param_6.alpha;\n        _13627 = param_6.normal;\n        _13628 = param_6.metallic;\n        _13629 = param_6.roughness;\n        _13630 = param_6.occlusion;\n        _13631 = param_6.emission;\n        _13632 = param_6.clearcoat;\n        _13633 = param_6.clearcoat_roughness;\n        _13634 = param_6.sheen_color;\n        _13635 = param_6.sheen_roughness;\n        _13636 = param_6.anisotropy;\n        _13637 = param_6.anisotropy_rotation;\n        _13638 = param_6.specular;\n        _13639 = param_6.ior;\n        _13640 = param_6.specular_color;\n        _13641 = param_6.transmission;\n        _13642 = param_6.thickness;\n        _13643 = param_6.attenuation_color;\n        _13644 = param_6.attenuation_distance;\n        _13645 = param_6.hair;\n        _13646 = param_6.hair_shift;\n        _13647 = param_6.hair_secondary_shift;\n        _13648 = param_6.hair_secondary_color;\n        _13649 = param_6.hair_wrap;\n        _13650 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _13586;\n    float3 param_9 = _13625;\n    float3 param_10 = _13627;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _13625 = param_9;\n    _13627 = param_10;\n    if (_1091_fa_emissive.w < 0.5f)\n    {\n        Surface _13809 = { _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650 };\n        Surface param_11 = _13809;\n        float3 param_12 = _13586;\n        fa_apply_weather(param_11, param_12);\n        _13625 = param_11.albedo;\n        _13626 = param_11.alpha;\n        _13627 = param_11.normal;\n        _13628 = param_11.metallic;\n        _13629 = param_11.roughness;\n        _13630 = param_11.occlusion;\n        _13631 = param_11.emission;\n        _13632 = param_11.clearcoat;\n        _13633 = param_11.clearcoat_roughness;\n        _13634 = param_11.sheen_color;\n        _13635 = param_11.sheen_roughness;\n        _13636 = param_11.anisotropy;\n        _13637 = param_11.anisotropy_rotation;\n        _13638 = param_11.specular;\n        _13639 = param_11.ior;\n        _13640 = param_11.specular_color;\n        _13641 = param_11.transmission;\n        _13642 = param_11.thickness;\n        _13643 = param_11.attenuation_color;\n        _13644 = param_11.attenuation_distance;\n        _13645 = param_11.hair;\n        _13646 = param_11.hair_shift;\n        _13647 = param_11.hair_secondary_shift;\n        _13648 = param_11.hair_secondary_color;\n        _13649 = param_11.hair_wrap;\n        _13650 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_1091_fa_emissive.w > 0.5f)\n    {\n        result = _13625;\n    }\n    else\n    {\n        float3 _13102 = _13627;\n        float3 _13103 = normalize(_13102);\n        bool _13109 = _1091_fa_pv.y > 0.5f;\n        bool _13115;\n        if (_13109)\n        {\n            _13115 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _13115 = _13109;\n        }\n        if (_13115)\n        {\n            float3 param_13 = _13103;\n            float3 param_14 = _13031;\n            fa_pv_apply(param_13, param_14);\n        }\n        _13627 = _13103;\n        float3 param_15 = _13103;\n        SurfaceInput _13615 = { fa_world_pos, _13586, fa_world_tangent, _13003, fa_vertex_color, _13031, gl_FrontFacing };\n        SurfaceInput param_16 = _13615;\n        Surface _13862 = { _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650 };\n        Surface param_17 = _13862;\n        float3 param_18 = fa_indirect_diffuse(param_15);\n        float3 lit = ambient(param_16, param_17, param_18);\n        int _13138 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _13138; ln++)\n        {\n            int param_19 = ln;\n            int _13151 = fa_cl_light(param_19);\n            int param_20 = _13151;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _13151;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _13586;\n            float3 param_24 = _13586;\n            float3 param_25 = _13586;\n            bool param_26 = true;\n            LightSample _13172 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput _13623 = { fa_world_pos, _13586, fa_world_tangent, _13003, fa_vertex_color, _13031, gl_FrontFacing };\n            SurfaceInput param_27 = _13623;\n            Surface _13889 = { _13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650 };\n            Surface param_28 = _13889;\n            LightSample param_29 = _13172;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    float3 _13187 = result;\n    float3 _13188 = _13187 + _13631;\n    result = _13188;\n    float3 param_30 = _13188;\n    float3 param_31 = fa_world_pos;\n    float3 _13194 = fa_shadow_debug(param_30, param_31);\n    result = _13194;\n    float3 param_32 = _13194;\n    result = fa_pv_debug(param_32);\n    bool _13200 = _1091_fa_fog.w > 0.0f;\n    bool _13207;\n    if (!_13200)\n    {\n        _13207 = _1091_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13207 = _13200;\n    }\n    if (_13207)\n    {\n        bool _13223;\n        if (_13010)\n        {\n            _13223 = gl_FragCoord.x >= _1091_fa_stereo_px.x;\n        }\n        else\n        {\n            _13223 = _13010;\n        }\n        float4 _13224;\n        if (_13223)\n        {\n            _13224 = _1091_fa_camera_pos_r;\n        }\n        else\n        {\n            _13224 = _1091_fa_camera_pos;\n        }\n        float3 _13234 = fa_world_pos - _13224.xyz;\n        float _13240 = dot(_13234, _1091_fa_fog_c.xyz);\n        bool _13244 = _1091_fa_fog_c.w > 0.5f;\n        float _13245;\n        if (_13244)\n        {\n            _13245 = _13240;\n        }\n        else\n        {\n            _13245 = length(_13234);\n        }\n        float _13257 = _13245 - _1091_fa_fog_b.x;\n        if (_13257 > 0.0f)\n        {\n            float _13266 = _1091_fa_fog.w * _13257;\n            float tau = _13266 * _13266;\n            if (_1091_fa_fog_b.y > 0.0f)\n            {\n                float _13282;\n                if (_13244)\n                {\n                    _13282 = fa_world_pos.y - (_1091_fa_fog_c.y * _13240);\n                }\n                else\n                {\n                    bool _13302;\n                    if (_13010)\n                    {\n                        _13302 = gl_FragCoord.x >= _1091_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13302 = _13010;\n                    }\n                    float4 _13303;\n                    if (_13302)\n                    {\n                        _13303 = _1091_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13303 = _1091_fa_camera_pos;\n                    }\n                    _13282 = _13303.y;\n                }\n                float _13322 = lerp(_13282, fa_world_pos.y, clamp(_1091_fa_fog_b.x / _13245, 0.0f, 1.0f));\n                float _13326 = fa_world_pos.y - _13322;\n                float _13331 = _13322 - _1091_fa_fog_b.z;\n                float _13336 = fa_world_pos.y - _1091_fa_fog_b.z;\n                bool _13339 = _13331 <= 0.0f;\n                bool _13340 = !_13339;\n                bool _13346;\n                if (_13340)\n                {\n                    _13346 = _1091_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13346 = _13339;\n                }\n                float _13347;\n                if (_13346)\n                {\n                    _13347 = _1091_fa_fog_b.y;\n                }\n                else\n                {\n                    _13347 = _1091_fa_fog_b.y * exp(-min(_1091_fa_fog_b.w * _13331, 80.0f));\n                }\n                bool _13374;\n                if (_13340)\n                {\n                    _13374 = _1091_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13374 = _13339;\n                }\n                float _13375;\n                if (_13374)\n                {\n                    _13375 = _1091_fa_fog_b.y * _13331;\n                }\n                else\n                {\n                    _13375 = (_1091_fa_fog_b.y * (1.0f - exp(-min(_1091_fa_fog_b.w * _13331, 80.0f)))) / _1091_fa_fog_b.w;\n                }\n                bool _13400 = _13336 <= 0.0f;\n                bool _13407;\n                if (!_13400)\n                {\n                    _13407 = _1091_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13407 = _13400;\n                }\n                float _13408;\n                if (_13407)\n                {\n                    _13408 = _1091_fa_fog_b.y * _13336;\n                }\n                else\n                {\n                    _13408 = (_1091_fa_fog_b.y * (1.0f - exp(-min(_1091_fa_fog_b.w * _13336, 80.0f)))) / _1091_fa_fog_b.w;\n                }\n                float _13435;\n                if (abs(_13326) < 0.001000000047497451305389404296875f)\n                {\n                    _13435 = _13347;\n                }\n                else\n                {\n                    _13435 = (_13408 - _13375) / _13326;\n                }\n                tau += (_13257 * max(_13435, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_1091_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13245 - _1091_fa_retro_b.x) / max(_1091_fa_retro_b.y - _1091_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _1091_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_1091_fa_fg0.x > 0.0f)\n    {\n        bool _13529;\n        if (_13010)\n        {\n            _13529 = gl_FragCoord.x >= _1091_fa_stereo_px.x;\n        }\n        else\n        {\n            _13529 = _13010;\n        }\n        float4 _13530;\n        if (_13529)\n        {\n            _13530 = _1091_fa_camera_pos_r;\n        }\n        else\n        {\n            _13530 = _1091_fa_camera_pos;\n        }\n        float4 param_33 = _1091_fa_fg0;\n        float4 param_34 = _1091_fa_fg1;\n        float2 param_35 = (gl_FragCoord.xy - _1091_fa_fg_rect.xy) * _1091_fa_fg_rect.zw;\n        float param_36 = length(fa_world_pos - _13530.xyz);\n        float4 _13550 = fa_fog_read(param_33, param_34, param_35, param_36);\n        result = (((result - fa_fog_behind) * _13550.w) + (_13550.xyz * clamp(1.0f - fa_fog_behind_k, 0.0f, 1.0f))) + fa_fog_behind;\n    }\n    if (_1091_fa_retro.x > 0.0f)\n    {\n        float3 param_37 = result;\n        float3 _13573 = fa_retro_depth(param_37);\n        result = _13573;\n    }\n    fa_frag_color = float4(result, _13626);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1091",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2881",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1091",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2881",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1091",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2881",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1091",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2881",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _655_fa_camera_pos : packoffset(c0);\n    float4 _655_fa_ambient : packoffset(c1);\n    float4 _655_fa_base_color : packoffset(c2);\n    float4 _655_fa_emissive : packoffset(c3);\n    float4 _655_fa_model_emissive : packoffset(c4);\n    float4 _655_fa_pbr : packoffset(c5);\n    float4 _655_fa_maps : packoffset(c6);\n    float4 _655_fa_fog : packoffset(c7);\n    float4 _655_fa_fog_b : packoffset(c8);\n    float4 _655_fa_fog_c : packoffset(c9);\n    float4 _655_fa_counts : packoffset(c10);\n    float4 _655_fa_env_sky : packoffset(c11);\n    float4 _655_fa_env_horizon : packoffset(c12);\n    float4 _655_fa_time : packoffset(c13);\n    float4 _655_fa_cl_vpx : packoffset(c14);\n    float4 _655_fa_cl_vpy : packoffset(c15);\n    float4 _655_fa_cl_vpw : packoffset(c16);\n    float4 _655_fa_cl_fwd : packoffset(c17);\n    float4 _655_fa_cl_grid : packoffset(c18);\n    float4 _655_fa_cl_info : packoffset(c19);\n    float4 _655_fa_layers_a : packoffset(c20);\n    float4 _655_fa_layers_b : packoffset(c21);\n    float4 _655_fa_layers_c : packoffset(c22);\n    float4 _655_fa_layers_d : packoffset(c23);\n    float4 _655_fa_ct_a : packoffset(c24);\n    float4 _655_fa_ct_b : packoffset(c25);\n    float4 _655_fa_ct_vpx : packoffset(c26);\n    float4 _655_fa_ct_vpy : packoffset(c27);\n    float4 _655_fa_ct_vpw : packoffset(c28);\n    float4 _655_fa_ct_fwd : packoffset(c29);\n    float4 _655_fa_tr_a : packoffset(c30);\n    float4 _655_fa_tr_b : packoffset(c31);\n    float4 _655_fa_probe_sh[9] : packoffset(c32);\n    float4 _655_fa_atlas : packoffset(c41);\n    float4 _655_fa_rpa_tile : packoffset(c42);\n    float4 _655_fa_rpa_pos : packoffset(c43);\n    float4 _655_fa_rpa_bx : packoffset(c44);\n    float4 _655_fa_rpa_by : packoffset(c45);\n    float4 _655_fa_rpa_bz : packoffset(c46);\n    float4 _655_fa_rpb_tile : packoffset(c47);\n    float4 _655_fa_rpb_pos : packoffset(c48);\n    float4 _655_fa_rpb_bx : packoffset(c49);\n    float4 _655_fa_rpb_by : packoffset(c50);\n    float4 _655_fa_rpb_bz : packoffset(c51);\n    float4 _655_fa_gi : packoffset(c52);\n    float4 _655_fa_gi_px : packoffset(c53);\n    float4 _655_fa_pv : packoffset(c54);\n    float4 _655_fa_retro : packoffset(c55);\n    float4 _655_fa_retro_b : packoffset(c56);\n    float4 _655_fa_layers_e : packoffset(c57);\n    float4 _655_fa_layers_f : packoffset(c58);\n    float4 _655_fa_leaf_a : packoffset(c59);\n    float4 _655_fa_leaf_b : packoffset(c60);\n    float4 _655_fa_weather : packoffset(c61);\n    float4 _655_fa_weather2 : packoffset(c62);\n    float4 _655_fa_vt[5] : packoffset(c63);\n    float4 _655_fa_weather3 : packoffset(c68);\n    float4 _655_fa_weather4 : packoffset(c69);\n    float4 _655_fa_camera_pos_r : packoffset(c70);\n    float4 _655_fa_stereo_px : packoffset(c71);\n    float4 _655_fa_fg0 : packoffset(c72);\n    float4 _655_fa_fg1 : packoffset(c73);\n    float4 _655_fa_fg_rect : packoffset(c74);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _661;\n    if (_655_fa_retro_b.z > 0.5f)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _202;\n    if (info.x < 0.0f)\n    {\n        _202 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level >> 1);\n    float4 _221 = fa_vt_texel(param);\n    float2 _226;\n    if ((level & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    float2 _245 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _248 = frac(uv);\n    float2 _263 = min(floor((_248 * _245) * 0.0078125f.xx), ceil(_245 * 0.0078125f.xx) - 1.0f.xx);\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    float4 _288 = fa_vt_texel(param_1);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = max(_296 - 1.0f, 0.0f);\n    float _331 = floor(_326 * 0.000244140625f);\n    float _336 = _326 - (_331 * 4096.0f);\n    float _341 = floor(_336 * 0.015625f);\n    float2 _357 = max(floor(info.yz * exp2(-_331)), 1.0f.xx);\n    return float4((((float2(_336 - (_341 * 64.0f), _341) * 136.0f) + 4.0f.xx) + clamp((_248 * _357) - (min(floor(_263 * exp2(float(level) - _331)), ceil(_357 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _357 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _414 = dx * info.yz;\n    float2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _460 = clamp((0.5f * log2(max(max(min(_423, _427), max(_423, _427) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_463 + 1.0f, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _490 = dx * tap.zw;\n    float2 _495 = dy * tap.zw;\n    float _503 = max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0f)\n    {\n        _507 = 4.0f / _503;\n    }\n    else\n    {\n        _507 = 1.0f;\n    }\n    return float4(_490 * _507, _495 * _507);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _549 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _555 = min(_549, 128.0f.xx - _549);\n    float3 _570 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _580 = (min(_555.x, _555.y) < 2.0f).xxx;\n    return float4(float3(_580.x ? 0.0f.xxx.x : _570.x, _580.y ? 0.0f.xxx.y : _570.y, _580.z ? 0.0f.xxx.z : _570.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _688 = ddx(i.uv);\n    float2 _692 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_655_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _655_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _688;\n        float2 param_3 = _692;\n        float param_4 = _655_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _688;\n        float2 param_9 = _692;\n        float4 param_10 = param_5;\n        float param_11 = _655_fa_vt[0].w;\n        float4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _688;\n        float2 param_13 = _692;\n        float4 param_14 = param_6;\n        float param_15 = _655_fa_vt[0].w;\n        float4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _734.xy, _734.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _745.xy, _745.zw), param_7.xxxx);\n        if (_655_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _655_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    }\n    float param_19 = _655_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _804 = fa_tex_fix(param_21, param_22);\n    float4 _1961 = base_t;\n    _1961.x = _804.x;\n    _1961.y = _804.y;\n    _1961.z = _804.z;\n    base_t = _1961;\n    float4 _819 = (_1961 * _655_fa_base_color) * i.vertex_color;\n    float3 _1893 = i.world_normal;\n    float2 _1916 = 0.0f.xx;\n    if (_655_fa_maps.z > 0.5f)\n    {\n        float2 _841 = ddx(i.uv);\n        float2 _845 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_655_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _655_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _841;\n            float2 param_26 = _845;\n            float param_27 = _655_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _841;\n            float2 param_32 = _845;\n            float4 param_33 = param_28;\n            float param_34 = _655_fa_vt[1].w;\n            float4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _841;\n            float2 param_36 = _845;\n            float4 param_37 = param_29;\n            float param_38 = _655_fa_vt[1].w;\n            float4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _884.xy, _884.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _895.xy, _895.zw), param_30.xxxx);\n            if (_655_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _655_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n        }\n        float param_42 = _655_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _954 = fa_tex_fix(param_44, param_45);\n        float3 m = (_954 * 2.0f) - 1.0f.xxx;\n        bool _961 = _655_fa_layers_f.w > 0.5f;\n        bool _968;\n        if (_961)\n        {\n            _968 = _655_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1916 = m.xy;\n        }\n        else\n        {\n            float3 _977 = m;\n            float2 _979 = _977.xy * _655_fa_maps.x;\n            float3 _1970 = _977;\n            _1970.x = _979.x;\n            _1970.y = _979.y;\n            m = _1970;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1970;\n            _1893 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _993 = ddx(i.uv);\n    float2 _997 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_655_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _655_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _993;\n        float2 param_51 = _997;\n        float param_52 = _655_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _993;\n        float2 param_57 = _997;\n        float4 param_58 = param_53;\n        float param_59 = _655_fa_vt[2].w;\n        float4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _993;\n        float2 param_61 = _997;\n        float4 param_62 = param_54;\n        float param_63 = _655_fa_vt[2].w;\n        float4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1036.xy, _1036.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1047.xy, _1047.zw), param_55.xxxx);\n        if (_655_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _655_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    }\n    float param_67 = _655_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1105 = fa_tex_fix(param_69, param_70);\n    float4 _1974 = mrt;\n    _1974.x = _1105.x;\n    _1974.y = _1105.y;\n    _1974.z = _1105.z;\n    mrt = _1974;\n    float2 _1131 = ddx(i.uv);\n    float2 _1135 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_655_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _655_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1131;\n        float2 param_74 = _1135;\n        float param_75 = _655_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1131;\n        float2 param_80 = _1135;\n        float4 param_81 = param_76;\n        float param_82 = _655_fa_vt[3].w;\n        float4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1131;\n        float2 param_84 = _1135;\n        float4 param_85 = param_77;\n        float param_86 = _655_fa_vt[3].w;\n        float4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1174.xy, _1174.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1185.xy, _1185.zw), param_78.xxxx);\n        if (_655_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _655_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    }\n    float param_90 = _655_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1245 = fa_tex_fix(param_92, param_93);\n    float2 _1257 = ddx(i.uv);\n    float2 _1261 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_655_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _655_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1257;\n        float2 param_97 = _1261;\n        float param_98 = _655_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1257;\n        float2 param_103 = _1261;\n        float4 param_104 = param_99;\n        float param_105 = _655_fa_vt[4].w;\n        float4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1257;\n        float2 param_107 = _1261;\n        float4 param_108 = param_100;\n        float param_109 = _655_fa_vt[4].w;\n        float4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1300.xy, _1300.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1311.xy, _1311.zw), param_101.xxxx);\n        if (_655_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _655_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _655_fa_env_horizon.w);\n    }\n    if (_655_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _655_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1898 = _655_fa_layers_a.x;\n    float _1899 = _655_fa_layers_a.y;\n    float _1902 = _655_fa_layers_a.z;\n    float _1901 = _655_fa_layers_b.w;\n    float _1904 = _655_fa_layers_c.x;\n    if (_655_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_655_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1898 *= _1245.y;\n            _1899 *= _1245.z;\n            _1901 *= occ_t.w;\n        }\n        if (_655_fa_layers_c.z > 1.5f)\n        {\n            _1902 *= mrt.x;\n            _1904 *= mrt.w;\n        }\n    }\n    Surface _1943 = { _819.xyz, _819.w, _1893, clamp(_655_fa_pbr.x * _1105.z, 0.0f, 1.0f), clamp(_655_fa_pbr.y * _1105.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_655_fa_maps.y * (_1245.x - 1.0f)), _655_fa_emissive.xyz + (_655_fa_model_emissive.xyz * _1381), _1898, _1899, _655_fa_layers_b.xyz, _1901, _1902, _655_fa_layers_a.w, _1904, _655_fa_layers_c.y, _655_fa_layers_d.xyz, _655_fa_tr_a.x, _655_fa_tr_a.y, _655_fa_tr_b.xyz, _655_fa_tr_a.z, _655_fa_layers_e.x, _655_fa_layers_e.y, _655_fa_layers_e.z, _655_fa_layers_f.xyz, _655_fa_layers_e.w, _1916 };\n    return _1943;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1764 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1764 = -_1764;\n    }\n    float2 param = fa_uv;\n    float2 _1549 = fa_retro_uv(param);\n    bool _1557 = _655_fa_stereo_px.x > 0.0f;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= _655_fa_stereo_px.x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    float4 _1566;\n    if (_1565)\n    {\n        _1566 = _655_fa_camera_pos_r;\n    }\n    else\n    {\n        _1566 = _655_fa_camera_pos;\n    }\n    float3 _1579 = normalize(_1566.xyz - fa_world_pos);\n    SurfaceInput _1777 = { fa_world_pos, _1764, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing };\n    SurfaceInput param_1 = _1777;\n    SurfaceInput _1785 = { fa_world_pos, _1764, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing };\n    SurfaceInput param_2 = _1785;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1594 = normalize(param_3.normal);\n    float3 _1609 = normalize(float3(dot(fa_pre_r0, _1594), dot(fa_pre_r1, _1594), dot(fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    float2 e = _1609.xy / ((abs(_1609.x) + abs(_1609.y)) + abs(_1621)).xx;\n    if (_1621 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1664 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
