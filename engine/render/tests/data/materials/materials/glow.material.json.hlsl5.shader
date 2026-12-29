{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
  "slang": "hlsl5",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7064[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _970_fa_camera_pos : packoffset(c0);\n    float4 _970_fa_ambient : packoffset(c1);\n    float4 _970_fa_base_color : packoffset(c2);\n    float4 _970_fa_emissive : packoffset(c3);\n    float4 _970_fa_model_emissive : packoffset(c4);\n    float4 _970_fa_pbr : packoffset(c5);\n    float4 _970_fa_maps : packoffset(c6);\n    float4 _970_fa_fog : packoffset(c7);\n    float4 _970_fa_fog_b : packoffset(c8);\n    float4 _970_fa_fog_c : packoffset(c9);\n    float4 _970_fa_counts : packoffset(c10);\n    float4 _970_fa_env_sky : packoffset(c11);\n    float4 _970_fa_env_horizon : packoffset(c12);\n    float4 _970_fa_time : packoffset(c13);\n    float4 _970_fa_cl_vpx : packoffset(c14);\n    float4 _970_fa_cl_vpy : packoffset(c15);\n    float4 _970_fa_cl_vpw : packoffset(c16);\n    float4 _970_fa_cl_fwd : packoffset(c17);\n    float4 _970_fa_cl_grid : packoffset(c18);\n    float4 _970_fa_cl_info : packoffset(c19);\n    float4 _970_fa_layers_a : packoffset(c20);\n    float4 _970_fa_layers_b : packoffset(c21);\n    float4 _970_fa_layers_c : packoffset(c22);\n    float4 _970_fa_layers_d : packoffset(c23);\n    float4 _970_fa_ct_a : packoffset(c24);\n    float4 _970_fa_ct_b : packoffset(c25);\n    float4 _970_fa_ct_vpx : packoffset(c26);\n    float4 _970_fa_ct_vpy : packoffset(c27);\n    float4 _970_fa_ct_vpw : packoffset(c28);\n    float4 _970_fa_ct_fwd : packoffset(c29);\n    float4 _970_fa_tr_a : packoffset(c30);\n    float4 _970_fa_tr_b : packoffset(c31);\n    float4 _970_fa_probe_sh[9] : packoffset(c32);\n    float4 _970_fa_atlas : packoffset(c41);\n    float4 _970_fa_rpa_tile : packoffset(c42);\n    float4 _970_fa_rpa_pos : packoffset(c43);\n    float4 _970_fa_rpa_bx : packoffset(c44);\n    float4 _970_fa_rpa_by : packoffset(c45);\n    float4 _970_fa_rpa_bz : packoffset(c46);\n    float4 _970_fa_rpb_tile : packoffset(c47);\n    float4 _970_fa_rpb_pos : packoffset(c48);\n    float4 _970_fa_rpb_bx : packoffset(c49);\n    float4 _970_fa_rpb_by : packoffset(c50);\n    float4 _970_fa_rpb_bz : packoffset(c51);\n    float4 _970_fa_gi : packoffset(c52);\n    float4 _970_fa_gi_px : packoffset(c53);\n    float4 _970_fa_pv : packoffset(c54);\n    float4 _970_fa_retro : packoffset(c55);\n    float4 _970_fa_retro_b : packoffset(c56);\n    float4 _970_fa_layers_e : packoffset(c57);\n    float4 _970_fa_layers_f : packoffset(c58);\n    float4 _970_fa_leaf_a : packoffset(c59);\n    float4 _970_fa_leaf_b : packoffset(c60);\n    float4 _970_fa_weather : packoffset(c61);\n    float4 _970_fa_weather2 : packoffset(c62);\n    float4 _970_fa_vt[5] : packoffset(c63);\n    float4 _970_fa_weather3 : packoffset(c68);\n    float4 _970_fa_weather4 : packoffset(c69);\n    float4 _970_fa_camera_pos_r : packoffset(c70);\n    float4 _970_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2666_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2666_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2666_fa_shadow_info[4] : packoffset(c20);\n    float4 _2666_fa_shadow_split : packoffset(c24);\n    float4 _2666_fa_shadow_cfg : packoffset(c25);\n    float4 _2666_fa_shadow_bias : packoffset(c26);\n    float4 _2666_fa_shadow_eye : packoffset(c27);\n    float4 _2666_fa_shadow_fwd : packoffset(c28);\n    float4 _2666_fa_shadow_lcfg : packoffset(c29);\n    float4 _2666_fa_vsm_win[12] : packoffset(c30);\n    float4 _2666_fa_vsm_ax : packoffset(c42);\n    float4 _2666_fa_vsm_ay : packoffset(c43);\n    float4 _2666_fa_vsm_az : packoffset(c44);\n    float4 _2666_fa_vsm_sel : packoffset(c45);\n    float4 _2666_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _10284_glow : packoffset(c0);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10733;\n    if (_970_fa_retro_b.z > 0.5f)\n    {\n        _10733 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10733 = uv;\n    }\n    return _10733;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1928 = _970_fa_cl_info.x < 0.0f;\n    bool _1935;\n    if (!_1928)\n    {\n        _1935 = _970_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1935 = _1928;\n    }\n    bool _1943;\n    if (!_1935)\n    {\n        _1943 = _970_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1943 = _1935;\n    }\n    bool _1950;\n    if (!_1943)\n    {\n        _1950 = _970_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1950 = _1943;\n    }\n    bool _1957;\n    if (!_1950)\n    {\n        _1957 = _970_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1957 = _1950;\n    }\n    if (_1957)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1967 = float4(world_pos, 1.0f);\n    float _1973 = dot(_970_fa_cl_vpw, _1967);\n    if (!(_1973 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1995 = float2(dot(_970_fa_cl_vpx, _1967), dot(_970_fa_cl_vpy, _1967)) / _1973.xx;\n    int _1999 = int(_970_fa_cl_grid.x);\n    int _2003 = int(_970_fa_cl_grid.y);\n    int param = (int(_970_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_970_fa_cl_fwd.xyz, world_pos) + _970_fa_cl_fwd.w, _970_fa_cl_grid.w) / _970_fa_cl_grid.w) * _970_fa_cl_grid.z)), 0, int(_970_fa_cl_info.y) - 1) * _2003) + clamp(int(floor(((_1995.y * 0.5f) + 0.5f) * _970_fa_cl_grid.y)), 0, _2003 - 1)) * _1999)) + clamp(int(floor(((_1995.x * 0.5f) + 0.5f) * _970_fa_cl_grid.x)), 0, _1999 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2079 = fa_cluster_texel(param);\n    return int2(int(_2079.x), int(_2079.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9046 = dot(_970_fa_ct_fwd.xyz, world_pos) + _970_fa_ct_fwd.w;\n    float _9049 = fwidth(_9046);\n    bool _9052 = _970_fa_ct_b.y > 0.5f;\n    bool _9059;\n    if (!_9052)\n    {\n        _9059 = _970_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9059 = _9052;\n    }\n    if (_9059)\n    {\n        fa_rt_slope = min(1.5f * _9049, 0.100000001490116119384765625f * _9046);\n    }\n    fa_cl_ndir = int(_970_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9074 = fa_cluster_lookup(param);\n    fa_cl_slot = _9074.x;\n    fa_cl_local = _9074.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10311;\n    if (info.x < 0.0f)\n    {\n        _10311 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10311 = info.x;\n    }\n    int _10322 = int(_10311);\n    int param = _10322 + (level >> 1);\n    float4 _10329 = fa_vt_texel(param);\n    float2 _10334;\n    if ((level & 1) == 0)\n    {\n        _10334 = _10329.xy;\n    }\n    else\n    {\n        _10334 = _10329.zw;\n    }\n    float2 _10352 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10355 = frac(uv);\n    float2 _10369 = min(floor((_10355 * _10352) * 0.0078125f.xx), ceil(_10352 * 0.0078125f.xx) - 1.0f.xx);\n    int _10385 = (int(_10334.x) + (int(_10369.y) * int(_10334.y))) + int(_10369.x);\n    int param_1 = (_10322 + 8) + (_10385 >> 2);\n    float4 _10393 = fa_vt_texel(param_1);\n    int _10396 = _10385 & 3;\n    float _10400;\n    if (_10396 == 0)\n    {\n        _10400 = _10393.x;\n    }\n    else\n    {\n        float _10408;\n        if (_10396 == 1)\n        {\n            _10408 = _10393.y;\n        }\n        else\n        {\n            float _10416;\n            if (_10396 == 2)\n            {\n                _10416 = _10393.z;\n            }\n            else\n            {\n                _10416 = _10393.w;\n            }\n            _10408 = _10416;\n        }\n        _10400 = _10408;\n    }\n    float _10430 = max(_10400 - 1.0f, 0.0f);\n    float _10435 = floor(_10430 * 0.000244140625f);\n    float _10440 = _10430 - (_10435 * 4096.0f);\n    float _10444 = floor(_10440 * 0.015625f);\n    float2 _10460 = max(floor(info.yz * exp2(-_10435)), 1.0f.xx);\n    return float4((((float2(_10440 - (_10444 * 64.0f), _10444) * 136.0f) + 4.0f.xx) + clamp((_10355 * _10460) - (min(floor(_10369 * exp2(float(level) - _10435)), ceil(_10460 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10460 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10513 = dx * info.yz;\n    float2 _10518 = dy * info.yz;\n    float _10522 = dot(_10513, _10513);\n    float _10526 = dot(_10518, _10518);\n    float _10547 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10556 = clamp((0.5f * log2(max(max(min(_10522, _10526), max(_10522, _10526) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10547);\n    float _10559 = floor(_10556);\n    weight = _10556 - _10559;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10559);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10559 + 1.0f, _10547));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10586 = dx * tap.zw;\n    float2 _10591 = dy * tap.zw;\n    float _10599 = max(length(_10586), length(_10591)) * side;\n    float _10603;\n    if (_10599 > 4.0f)\n    {\n        _10603 = 4.0f / _10599;\n    }\n    else\n    {\n        _10603 = 1.0f;\n    }\n    return float4(_10586 * _10603, _10591 * _10603);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10645 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10651 = min(_10645, 128.0f.xx - _10645);\n    float3 _10664 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10672 = (min(_10651.x, _10651.y) < 2.0f).xxx;\n    return float4(float3(_10672.x ? 0.0f.xxx.x : _10664.x, _10672.y ? 0.0f.xxx.y : _10664.y, _10672.z ? 0.0f.xxx.z : _10664.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10717 = fa_linear_to_srgb(param);\n        c = _10717;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10725 = fa_srgb_to_linear(param_1);\n            c = _10725;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _777;\n    if (i.front_facing)\n    {\n        _777 = i.world_normal;\n    }\n    else\n    {\n        _777 = -i.world_normal;\n    }\n    float3 _801 = normalize(i.world_tangent.xyz - (_777 * dot(_777, i.world_tangent.xyz)));\n    float3 _828 = normalize(((_801 * m.x) + ((cross(_777, _801) * i.world_tangent.w) * m.y)) + (_777 * m.z));\n    float3 _831;\n    if (i.front_facing)\n    {\n        _831 = _828;\n    }\n    else\n    {\n        _831 = -_828;\n    }\n    return _831;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10862 = ddx(i.uv);\n    float2 _10866 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_970_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _970_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10862;\n        float2 param_3 = _10866;\n        float param_4 = _970_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10862;\n        float2 param_9 = _10866;\n        float4 param_10 = param_5;\n        float param_11 = _970_fa_vt[0].w;\n        float4 _10906 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10862;\n        float2 param_13 = _10866;\n        float4 param_14 = param_6;\n        float param_15 = _970_fa_vt[0].w;\n        float4 _10917 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10906.xy, _10906.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10917.xy, _10917.zw), param_7.xxxx);\n        if (_970_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _970_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    float param_19 = _970_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10976 = fa_tex_fix(param_21, param_22);\n    float4 _16990 = base_t;\n    _16990.x = _10976.x;\n    _16990.y = _10976.y;\n    _16990.z = _10976.z;\n    base_t = _16990;\n    float4 _10990 = (_16990 * _970_fa_base_color) * i.vertex_color;\n    float3 _16639 = i.world_normal;\n    float2 _16662 = 0.0f.xx;\n    if (_970_fa_maps.z > 0.5f)\n    {\n        float2 _11010 = ddx(i.uv);\n        float2 _11014 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_970_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _970_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11010;\n            float2 param_26 = _11014;\n            float param_27 = _970_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _11010;\n            float2 param_32 = _11014;\n            float4 param_33 = param_28;\n            float param_34 = _970_fa_vt[1].w;\n            float4 _11053 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11010;\n            float2 param_36 = _11014;\n            float4 param_37 = param_29;\n            float param_38 = _970_fa_vt[1].w;\n            float4 _11064 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11053.xy, _11053.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11064.xy, _11064.zw), param_30.xxxx);\n            if (_970_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _970_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n        }\n        float param_42 = _970_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11123 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11123 * 2.0f) - 1.0f.xxx;\n        bool _11130 = _970_fa_layers_f.w > 0.5f;\n        bool _11137;\n        if (_11130)\n        {\n            _11137 = _970_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11137 = _11130;\n        }\n        if (_11137)\n        {\n            _16662 = m.xy;\n        }\n        else\n        {\n            float3 _11146 = m;\n            float2 _11148 = _11146.xy * _970_fa_maps.x;\n            float3 _16999 = _11146;\n            _16999.x = _11148.x;\n            _16999.y = _11148.y;\n            m = _16999;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _16999;\n            _16639 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11162 = ddx(i.uv);\n    float2 _11166 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_970_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _970_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11162;\n        float2 param_51 = _11166;\n        float param_52 = _970_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11162;\n        float2 param_57 = _11166;\n        float4 param_58 = param_53;\n        float param_59 = _970_fa_vt[2].w;\n        float4 _11205 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11162;\n        float2 param_61 = _11166;\n        float4 param_62 = param_54;\n        float param_63 = _970_fa_vt[2].w;\n        float4 _11216 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11205.xy, _11205.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11216.xy, _11216.zw), param_55.xxxx);\n        if (_970_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _970_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    float param_67 = _970_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11274 = fa_tex_fix(param_69, param_70);\n    float4 _17003 = mrt;\n    _17003.x = _11274.x;\n    _17003.y = _11274.y;\n    _17003.z = _11274.z;\n    mrt = _17003;\n    float2 _11298 = ddx(i.uv);\n    float2 _11302 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_970_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _970_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11298;\n        float2 param_74 = _11302;\n        float param_75 = _970_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11298;\n        float2 param_80 = _11302;\n        float4 param_81 = param_76;\n        float param_82 = _970_fa_vt[3].w;\n        float4 _11341 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11298;\n        float2 param_84 = _11302;\n        float4 param_85 = param_77;\n        float param_86 = _970_fa_vt[3].w;\n        float4 _11352 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11341.xy, _11341.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11352.xy, _11352.zw), param_78.xxxx);\n        if (_970_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _970_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    float param_90 = _970_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11411 = fa_tex_fix(param_92, param_93);\n    float2 _11423 = ddx(i.uv);\n    float2 _11427 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_970_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _970_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11423;\n        float2 param_97 = _11427;\n        float param_98 = _970_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11423;\n        float2 param_103 = _11427;\n        float4 param_104 = param_99;\n        float param_105 = _970_fa_vt[4].w;\n        float4 _11466 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11423;\n        float2 param_107 = _11427;\n        float4 param_108 = param_100;\n        float param_109 = _970_fa_vt[4].w;\n        float4 _11477 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11466.xy, _11466.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11477.xy, _11477.zw), param_101.xxxx);\n        if (_970_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _970_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    if (_970_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _970_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11547 = fa_tex_fix(param_115, param_116);\n    float _16644 = _970_fa_layers_a.x;\n    float _16645 = _970_fa_layers_a.y;\n    float _16648 = _970_fa_layers_a.z;\n    float _16647 = _970_fa_layers_b.w;\n    float _16650 = _970_fa_layers_c.x;\n    if (_970_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_970_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _16644 *= _11411.y;\n            _16645 *= _11411.z;\n            _16647 *= occ_t.w;\n        }\n        if (_970_fa_layers_c.z > 1.5f)\n        {\n            _16648 *= mrt.x;\n            _16650 *= mrt.w;\n        }\n    }\n    Surface _16689 = { _10990.xyz, _10990.w, _16639, clamp(_970_fa_pbr.x * _11274.z, 0.0f, 1.0f), clamp(_970_fa_pbr.y * _11274.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_970_fa_maps.y * (_11411.x - 1.0f)), _970_fa_emissive.xyz + (_970_fa_model_emissive.xyz * _11547), _16644, _16645, _970_fa_layers_b.xyz, _16647, _16648, _970_fa_layers_a.w, _16650, _970_fa_layers_c.y, _970_fa_layers_d.xyz, _970_fa_tr_a.x, _970_fa_tr_a.y, _970_fa_tr_b.xyz, _970_fa_tr_a.z, _970_fa_layers_e.x, _970_fa_layers_e.y, _970_fa_layers_e.z, _970_fa_layers_f.xyz, _970_fa_layers_e.w, _16662 };\n    return _16689;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_10284_glow.xyz * _10284_glow.w);\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _14441 = fa_light_texel(param);\n    float2 _14446;\n    if ((level & 1) == 0)\n    {\n        _14446 = _14441.xy;\n    }\n    else\n    {\n        _14446 = _14441.zw;\n    }\n    float2 _14464 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _14478 = min(floor((uv * _14464) * 0.0078125f.xx), ceil(_14464 * 0.0078125f.xx) - 1.0f.xx);\n    int _14494 = (int(_14446.x) + (int(_14478.y) * int(_14446.y))) + int(_14478.x);\n    int param_1 = (base_levels + 8) + (_14494 >> 2);\n    float4 _14502 = fa_light_texel(param_1);\n    int _14505 = _14494 & 3;\n    float _14509;\n    if (_14505 == 0)\n    {\n        _14509 = _14502.x;\n    }\n    else\n    {\n        float _14517;\n        if (_14505 == 1)\n        {\n            _14517 = _14502.y;\n        }\n        else\n        {\n            float _14525;\n            if (_14505 == 2)\n            {\n                _14525 = _14502.z;\n            }\n            else\n            {\n                _14525 = _14502.w;\n            }\n            _14517 = _14525;\n        }\n        _14509 = _14517;\n    }\n    float _14539 = max(_14509 - 1.0f, 0.0f);\n    float _14543 = floor(_14539 * 0.000244140625f);\n    float _14548 = _14539 - (_14543 * 4096.0f);\n    float _14552 = floor(_14548 * 0.015625f);\n    float2 _14568 = max(floor(g0.yz * exp2(-_14543)), 1.0f.xx);\n    return float4(((float2(_14548 - (_14552 * 64.0f), _14552) * 136.0f) + 4.0f.xx) + clamp((uv * _14568) - (min(floor(_14478 * exp2(float(level) - _14543)), ceil(_14568 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _14568);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _14615 = int(_970_fa_retro_b.w + 0.5f);\n    int param = _14615 - 1;\n    float4 _14620 = fa_light_texel(param);\n    int param_1 = _14615;\n    float4 _14625 = fa_light_texel(param_1);\n    int param_2 = _14615 + 1;\n    float4 _14630 = fa_light_texel(param_2);\n    int param_3 = _14615 + 2;\n    float4 _14635 = fa_light_texel(param_3);\n    int param_4 = _14615 + 3;\n    float4 _14640 = fa_light_texel(param_4);\n    int param_5 = _14615 + 4;\n    float4 _14645 = fa_light_texel(param_5);\n    float4 _14651 = float4(world, 1.0f);\n    float _14658 = dot(_14625, _14651);\n    float3 _14665 = ddx(world);\n    float3 _14668 = ddy(world);\n    float2 _14673 = _14640.xy;\n    float2 _14676 = (float3(dot(_14620, _14651), _14658, dot(_14630, _14651)).xz * _14673) + 0.5f.xx;\n    bool _14680 = any(bool2(_14676.x < 0.0f.xx.x, _14676.y < 0.0f.xx.y));\n    bool _14687;\n    if (!_14680)\n    {\n        _14687 = any(bool2(_14676.x > 1.0f.xx.x, _14676.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _14687 = _14680;\n    }\n    if (_14687)\n    {\n        return;\n    }\n    float3 _14693 = _14620.xyz;\n    float3 _14697 = _14630.xyz;\n    float2 _14705 = _14635.yz;\n    float2 _14706 = (float2(dot(_14693, _14665), dot(_14697, _14665)) * _14673) * _14705;\n    float2 _14722 = (float2(dot(_14693, _14668), dot(_14697, _14668)) * _14673) * _14705;\n    float _14726 = dot(_14706, _14706);\n    float _14730 = dot(_14722, _14722);\n    float4 param_6 = _14635;\n    int param_7 = int(_14635.x + 0.5f);\n    float2 param_8 = _14676;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_14726, _14730), max(_14726, _14730) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _14640.z - 1.0f));\n    float4 _14763 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _14768 = _14763.xy - 0.5f.xx;\n    float2 _14771 = floor(_14768);\n    int2 _14772 = int2(_14771);\n    float2 _14783 = _14768 - _14771;\n    float4 _14790 = fa_emissive_tex.Load(int3(_14772, 0));\n    float4 _14798 = fa_emissive_tex.Load(int3(_14772 + int2(1, 0), 0));\n    float4 _14806 = fa_emissive_tex.Load(int3(_14772 + int2(0, 1), 0));\n    float4 _14814 = fa_emissive_tex.Load(int3(_14772 + int2(1, 1), 0));\n    int2 _14821 = _14772 + int2(int(_14635.w + 0.5f), 0);\n    float4 _14823 = fa_emissive_tex.Load(int3(_14821, 0));\n    float4 _14833 = fa_emissive_tex.Load(int3(_14821 + int2(1, 0), 0));\n    float4 _14843 = fa_emissive_tex.Load(int3(_14821 + int2(0, 1), 0));\n    float4 _14853 = fa_emissive_tex.Load(int3(_14821 + int2(1, 1), 0));\n    float _14864 = ((_14790.w * 65280.0f) + (_14823.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14873 = ((_14798.w * 65280.0f) + (_14833.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14882 = ((_14806.w * 65280.0f) + (_14843.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14891 = ((_14814.w * 65280.0f) + (_14853.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14898 = _14783.x;\n    float _14906 = _14783.y;\n    float _14909 = _14645.y;\n    float _14924 = 1.0f - smoothstep(0.0f, _970_fa_leaf_b.w, (_14658 - (_14645.x + (lerp(lerp(_14864, _14873, _14898), lerp(_14882, _14891, _14898), _14906) * _14909))) * _14645.z);\n    if (_14924 <= 0.0f)\n    {\n        return;\n    }\n    float4 _14935 = _14898.xxxx;\n    float4 _14945 = _14906.xxxx;\n    float4 _14946 = lerp(lerp(_14790, _14798, _14935), lerp(_14806, _14814, _14935), _14945);\n    float4 _14963 = lerp(lerp(_14823, _14833, _14935), lerp(_14843, _14853, _14935), _14945);\n    float2 _14973 = 1.0f.xx / max(_14673 * _14763.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _15011 = (_14963.xy * 2.0f) - 1.0f.xx;\n    float3 _15031 = (normalize(float3(-((lerp(_14873 - _14864, _14891 - _14882, _14906) * _14909) / _14973.x), 1.0f, -((lerp(_14882 - _14864, _14891 - _14873, _14898) * _14909) / _14973.y))) * sqrt(max(1.0f - dot(_15011, _15011), 0.0f))) + float3(_15011.x, 0.0f, _15011.y);\n    float3 _15056;\n    if (_14640.w > 0.5f)\n    {\n        float3 param_10 = _14946.xyz;\n        float param_11 = 1.0f;\n        float3 _15063 = fa_tex_fix(param_10, param_11);\n        _15056 = _15063;\n    }\n    else\n    {\n        _15056 = _14946.xyz;\n    }\n    float3 _15069 = _14924.xxx;\n    s.albedo = lerp(s.albedo, _15056, _15069);\n    s.normal = normalize(lerp(s.normal, normalize(((_14693 * _15031.x) + (_14625.xyz * _15031.y)) + (_14697 * _15031.z)), _15069));\n    s.roughness = lerp(s.roughness, _14963.z, _14924);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2159 = rect.zw - rect.xy;\n    float2 _2163 = _2159 * atlas;\n    float2 _2167 = ddx * _2163;\n    float2 _2171 = ddy * _2163;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2159), clamp(0.5f * log2(max(max(dot(_2167, _2167), dot(_2171, _2171)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2204 = _970_fa_counts.y < 0.5f;\n    bool _2211;\n    if (!_2204)\n    {\n        _2211 = _970_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2211 = _2204;\n    }\n    if (_2211)\n    {\n        return;\n    }\n    float3 _2217 = ddx(world_pos);\n    float3 _2220 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2224 = fa_cluster_texel(param);\n    int _2228 = int(_2224.w);\n    if (_2228 < 1)\n    {\n        return;\n    }\n    int _2238 = int(_970_fa_counts.y + 0.5f);\n    int param_1 = _2238;\n    float4 _2242 = fa_light_texel(param_1);\n    float2 _2245 = _2242.yz;\n    int _2249 = int(_2242.w);\n    int param_2 = _2238 + 1;\n    float4 _2254 = fa_light_texel(param_2);\n    float _2255 = _2254.x;\n    int _2261 = int(_970_fa_counts.w + 0.5f) - 1;\n    int _2265 = int(_2224.z);\n    float3 _2530;\n    for (int k = 0; k < _2228; k++)\n    {\n        int _2278 = _2265 + k;\n        int param_3 = _2249 + (_2278 >> 2);\n        int _2295 = (_2238 + 2) + (int(fa_light_texel(param_3)[_2278 & 3]) * 7);\n        int param_4 = _2295 + 6;\n        float4 _2300 = fa_light_texel(param_4);\n        if (((int(_2300.w + 0.5f) >> _2261) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2295;\n        float4 _2315 = fa_light_texel(param_5);\n        int param_6 = _2295 + 1;\n        float4 _2320 = fa_light_texel(param_6);\n        int param_7 = _2295 + 2;\n        float4 _2325 = fa_light_texel(param_7);\n        float3 _2328 = _2315.xyz;\n        float _2333 = dot(_2328, world_pos) + _2315.w;\n        float3 _2335 = _2320.xyz;\n        float _2340 = dot(_2335, world_pos) + _2320.w;\n        float3 _2342 = _2325.xyz;\n        float _2347 = dot(_2342, world_pos) + _2325.w;\n        bool _2352 = abs(_2333) > 0.5f;\n        bool _2360;\n        if (!_2352)\n        {\n            _2360 = abs(_2340) > 0.5f;\n        }\n        else\n        {\n            _2360 = _2352;\n        }\n        bool _2368;\n        if (!_2360)\n        {\n            _2368 = abs(_2347) > 0.5f;\n        }\n        else\n        {\n            _2368 = _2360;\n        }\n        if (_2368)\n        {\n            continue;\n        }\n        float _2383 = clamp(dot(geo_normal, normalize(_2342)) * _2300.z, 0.0f, 1.0f);\n        if (_2383 <= 0.0f)\n        {\n            continue;\n        }\n        float _2403 = (clamp((0.5f - abs(_2347)) * 10.0f, 0.0f, 1.0f) * _2383) * _2300.x;\n        float2 _2411 = float2(_2333 + 0.5f, 0.5f - _2340);\n        float2 _2421 = float2(dot(_2328, _2217), dot(_2335, _2217));\n        float2 _2431 = float2(dot(_2328, _2220), dot(_2335, _2220));\n        int param_8 = _2295 + 5;\n        float4 _2436 = fa_light_texel(param_8);\n        int param_9 = _2295 + 3;\n        float4 _2441 = fa_light_texel(param_9);\n        int param_10 = _2295 + 4;\n        float4 _2446 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2436.xyz;\n        bool _2456 = _2441.z > _2441.x;\n        if (_2456)\n        {\n            float4 param_11 = _2441;\n            float2 param_12 = _2411;\n            float2 param_13 = _2245;\n            float2 param_14 = _2421;\n            float2 param_15 = _2431;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2255 > 0.5f) && (_2255 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2482 = fa_dc_to_linear(param_16);\n                float4 _16740 = tx;\n                _16740.x = _2482.x;\n                _16740.y = _2482.y;\n                _16740.z = _2482.z;\n                tx = _16740;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2403 * tex_a) * _2436.w, 0.0f, 1.0f).xxx);\n        if (_2446.z > _2446.x)\n        {\n            float4 param_17 = _2446;\n            float2 param_18 = _2411;\n            float2 param_19 = _2245;\n            float2 param_20 = _2421;\n            float2 param_21 = _2431;\n            float4 _2526 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2255 > 1.5f)\n            {\n                float3 param_22 = _2526.xyz;\n                float3 _2536 = fa_dc_to_srgb(param_22);\n                _2530 = _2536;\n            }\n            else\n            {\n                _2530 = _2526.xyz;\n            }\n            float3 _2545 = (_2530 * 2.0f) - 1.0f.xxx;\n            float2 _2550 = _2545.xy * _2300.y;\n            float3 _2572 = (normalize(_2328) * _2550.x) + (normalize(_2335) * _2550.y);\n            float3 _2575 = normalize(normal);\n            normal = normalize(lerp(_2575, normalize((_2575 * max(_2545.z, 0.0500000007450580596923828125f)) + (_2572 - (_2575 * dot(_2575, _2572)))), clamp(_2403 * (_2456 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11876 = ix < org.x;\n    bool _11885;\n    if (!_11876)\n    {\n        _11885 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11885 = _11876;\n    }\n    bool _11893;\n    if (!_11885)\n    {\n        _11893 = iz < org.y;\n    }\n    else\n    {\n        _11893 = _11885;\n    }\n    bool _11902;\n    if (!_11893)\n    {\n        _11902 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11902 = _11893;\n    }\n    if (_11902)\n    {\n        return 0.0f;\n    }\n    int _11912 = ((ix & 31) * 32) + (iz & 31);\n    int _11917 = base + (_11912 >> 2);\n    float4 _11928 = fa_light_tex.Load(int3(int2(_11917 & 1023, _11917 >> 10), 0));\n    int _11931 = _11912 & 3;\n    float _11935;\n    if (_11931 == 0)\n    {\n        _11935 = _11928.x;\n    }\n    else\n    {\n        float _11943;\n        if (_11931 == 1)\n        {\n            _11943 = _11928.y;\n        }\n        else\n        {\n            float _11951;\n            if (_11931 == 2)\n            {\n                _11951 = _11928.z;\n            }\n            else\n            {\n                _11951 = _11928.w;\n            }\n            _11943 = _11951;\n        }\n        _11935 = _11943;\n    }\n    return float(y < (_11935 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_970_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11981 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11986 = _11981.xz - 0.5f.xx;\n    float2 _11989 = floor(_11986);\n    float2 _11993 = _11986 - _11989;\n    int _11997 = int(_11989.x);\n    int _12001 = int(_11989.y);\n    int _12005 = int(_970_fa_weather3.x);\n    int2 _12013 = int2(int(_970_fa_weather3.y), int(_970_fa_weather3.z));\n    int param = _11997;\n    int param_1 = _12001;\n    float _12021 = _11981.y;\n    float param_2 = _12021;\n    int param_3 = _12005;\n    int2 param_4 = _12013;\n    int _12029 = _11997 + 1;\n    int param_5 = _12029;\n    int param_6 = _12001;\n    float param_7 = _12021;\n    int param_8 = _12005;\n    int2 param_9 = _12013;\n    int _12043 = _12001 + 1;\n    int param_10 = _11997;\n    int param_11 = _12043;\n    float param_12 = _12021;\n    int param_13 = _12005;\n    int2 param_14 = _12013;\n    int param_15 = _12029;\n    int param_16 = _12043;\n    float param_17 = _12021;\n    int param_18 = _12005;\n    int2 param_19 = _12013;\n    float _12073 = _11993.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12073), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12073), _11993.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _970_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11663 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11673 = _11663 + dot(_11663, _11663.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11673.x + _11673.y) * _11673.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11687 = floor(p);\n    float2 _11690 = frac(p);\n    float2 _11698 = (_11690 * _11690) * (3.0f.xx - (_11690 * 2.0f));\n    float2 _11703 = mod(_11687, period.xx);\n    float2 _11710 = mod(_11687 + 1.0f.xx, period.xx);\n    float2 param = _11703;\n    float2 param_1 = float2(_11710.x, _11703.y);\n    float _11722 = _11698.x;\n    float2 param_2 = float2(_11703.x, _11710.y);\n    float2 param_3 = _11710;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11722), lerp(fa_hash21(param_2), fa_hash21(param_3), _11722), _11698.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11765 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11765 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11773 = xz * 3.0f;\n    float2 _11779 = mod(floor(_11773), 3840.0f.xx);\n    float2 param = _11779 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11797 = frac(_11773) - 0.5f.xx;\n    float2 param_1 = _11779 + 3.0f.xx;\n    float2 param_2 = _11779 + 29.0f.xx;\n    float2 _11815 = _11797 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11779 + 17.0f.xx;\n    float _11827 = frac((_970_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11830 = length(_11815);\n    float _11835 = _11830 - (_11827 * 0.3499999940395355224609375f);\n    return (_11815 / max(_11830, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11835 * 70.0f) * (((1.0f - _11827) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11835)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11797.x), abs(_11797.y))))) * _11765);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12089 = clamp(_970_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12089;\n    float _12093 = clamp(_970_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12093;\n    float _12097 = clamp(_970_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12097;\n    if (((_12089 <= 0.0f) && (_12093 <= 0.0f)) && (_12097 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12115 = 1.0f - fa_shelter(param);\n    float _12117 = wet;\n    float _12118 = _12117 * _12115;\n    wet = _12118;\n    float _12120 = snow;\n    float _12121 = _12120 * _12115;\n    snow = _12121;\n    float _12123 = pud;\n    float _12124 = _12123 * _12115;\n    pud = _12124;\n    if (((_12118 <= 0.0f) && (_12121 <= 0.0f)) && (_12124 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12139 = s.normal;\n    float _12143 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12139).y);\n    float _12146 = s.metallic;\n    float _12148 = 1.0f - clamp(_12146, 0.0f, 1.0f);\n    float _12152 = 1.0f - _12143;\n    float _12153 = wet * _12152;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12153) * _12148));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12153);\n    float _12176 = (0.300000011920928955078125f * _12153) * _12148;\n    if (_12176 > s.clearcoat)\n    {\n        s.clearcoat = _12176;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12189;\n    if (pud > 0.0f)\n    {\n        _12189 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12189 = 0.0f;\n    }\n    if (_12189 > 0.0f)\n    {\n        float2 _12207 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12207 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12207 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12240 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12189) * _12152;\n        if (_12240 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12240.xxx);\n            float _12255 = clamp(_970_fa_weather2.x, 0.0f, 1.0f);\n            if (_12255 > 0.0f)\n            {\n                float2 param_5 = _12207;\n                float param_6 = _12255;\n                float param_7 = fa_footprint;\n                float2 _12267 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12267.x, 0.0f, _12267.y) * _12240);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12240));\n            s.metallic *= (1.0f - _12240);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12240);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12240);\n            s.clearcoat = max(s.clearcoat, _12240);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_970_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12143 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12152;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12143);\n    s.clearcoat *= _12152;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12969 = float(3 << rootLevel);\n    float span = _12969;\n    float3 _12975 = floor(rel / _12969.xxx);\n    bool _12978 = any(bool3(_12975.x < 0.0f.xxx.x, _12975.y < 0.0f.xxx.y, _12975.z < 0.0f.xxx.z));\n    bool _12986;\n    if (!_12978)\n    {\n        _12986 = any(bool3(_12975.x >= dims.x, _12975.y >= dims.y, _12975.z >= dims.z));\n    }\n    else\n    {\n        _12986 = _12978;\n    }\n    if (_12986)\n    {\n        return 0;\n    }\n    int _13006 = int((_12975.x + (dims.x * (_12975.y + (dims.y * _12975.z)))) + 0.5f);\n    int param = base + (_13006 / 4);\n    int code = int(fa_light_texel(param)[_13006 & 3]);\n    float3 org = _12975 * span;\n    int _13024 = rootLevel + 2;\n    for (int k = 0; (k < _13024) && (code > 0); k++)\n    {\n        float _13037 = span;\n        float _13038 = _13037 * 0.5f;\n        span = _13038;\n        float3 _13040 = org;\n        float3 _13045 = step(_13040 + _13038.xxx, rel);\n        org = _13040 + (_13045 * _13038);\n        int _13063 = int(((_13045.x + (2.0f * _13045.y)) + (4.0f * _13045.z)) + 0.5f);\n        int param_1 = (base + code) + (_13063 / 4);\n        code = int(fa_light_texel(param_1)[_13063 & 3]);\n    }\n    int _13080;\n    if (code < 0)\n    {\n        _13080 = -code;\n    }\n    else\n    {\n        _13080 = 0;\n    }\n    return _13080;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6209_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6209_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6170 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6173 = _6170.x;\n    float _6175 = _6170.z;\n    float2 e = float2(_6173, _6175);\n    if (_6170.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6175)) * ((_6173 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6173)) * ((_6175 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13095 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13103 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13111 = fa_light_texel(param_2);\n    float _13115 = max(_13095.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13123 = (fa_world_pos - _13095.xyz) / _13115.xxx;\n    int _13130 = region + int(_13111.x + 0.5f);\n    int param_3 = _13130;\n    float3 param_4 = _13123;\n    float3 param_5 = _13103.xyz;\n    int param_6 = int(_13103.w + 0.5f);\n    int _13144 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13144 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13158 = _13123 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13162 = _13130 + _13144;\n    int param_7 = _13162;\n    float4 _13164 = fa_light_texel(param_7);\n    bool _13168 = _13164.x < 0.0f;\n    int _13171;\n    if (_13168)\n    {\n        _13171 = min(int(_13164.y + 0.5f), 8);\n    }\n    else\n    {\n        _13171 = 1;\n    }\n    float _13185 = 0.3257350027561187744140625f * n.y;\n    float _13189 = 0.3257350027561187744140625f * n.z;\n    float _13193 = 0.3257350027561187744140625f * n.x;\n    float _13200 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13207 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13216 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13223 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13236 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13246 = 8 + int(_13111.w);\n    int _13258;\n    float _13414;\n    float _13427;\n    float _13441;\n    for (int i = 0; i < _13171; i++)\n    {\n        if (_13168)\n        {\n            int param_8 = (_13162 + 1) + (i / 4);\n            _13258 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13258 = _13144;\n        }\n        float4 brick = _13164;\n        if (_13168)\n        {\n            int param_9 = _13130 + _13258;\n            brick = fa_light_texel(param_9);\n        }\n        int _13291 = int(brick.x + 0.5f);\n        int _13294 = _13291 & 15;\n        float _13298 = float(1 << _13294);\n        bool _13301 = !_13168;\n        bool _13307;\n        if (_13301)\n        {\n            _13307 = (_13291 & 16) != 0;\n        }\n        else\n        {\n            _13307 = _13301;\n        }\n        bool _13311 = (_13291 & 32) != 0;\n        float3 spot = _13123;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13168)\n        {\n            float3 _13320 = spot;\n            float3 _13329 = clamp(_13320, brick.yzw, brick.yzw + (3.0f * _13298).xxx);\n            float _13336 = 1.0f - (length(_13320 - _13329) / _13298);\n            within = _13336;\n            spot = _13329;\n            if (!(_13336 > 0.0f))\n            {\n                continue;\n            }\n            float _13346 = 1.0f - within;\n            pull = within / max(_13346 * _13346, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13115 * _13298;\n            info.x = float(_13294);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13373 = (spot - brick.yzw) / _13298.xxx;\n        float3 _13376 = floor(_13373);\n        float3 _13377 = clamp(_13376, 0.0f.xxx, 2.0f.xxx);\n        float3 _13382 = clamp(_13373 - _13377, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13246; k++)\n        {\n            float _13400 = float(k & 1);\n            float _13404 = float((k >> 1) & 1);\n            float _13408 = float((k >> 2) & 1);\n            if (_13400 > 0.5f)\n            {\n                _13414 = _13382.x;\n            }\n            else\n            {\n                _13414 = 1.0f - _13382.x;\n            }\n            if (_13404 > 0.5f)\n            {\n                _13427 = _13382.y;\n            }\n            else\n            {\n                _13427 = 1.0f - _13382.y;\n            }\n            if (_13408 > 0.5f)\n            {\n                _13441 = _13382.z;\n            }\n            else\n            {\n                _13441 = 1.0f - _13382.z;\n            }\n            float w = (_13414 * _13427) * _13441;\n            float3 _13455 = _13377 + float3(_13400, _13404, _13408);\n            int _13468 = int(((_13455.x + (4.0f * _13455.y)) + (16.0f * _13455.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13130 + _13258) + 1) + (_13468 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13488 = int(blocks[_13468 & 3]);\n            if (_13488 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13488 < 0))\n            {\n                continue;\n            }\n            float2 _13515 = float2(float(_13488 % 102) * 10.0f, 1024.0f + (float(_13488 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13311)\n            {\n                float2 param_11 = _13515 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13538 = ((_13158 - (brick.yzw + (_13455 * _13298))) * _13115) - moved;\n            float _13541 = length(_13538);\n            if (_13541 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13550 = _13538 / _13541.xxx;\n                float _13557 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13550, n)) * 0.5f);\n                w *= (_13557 * _13557);\n                if (!_13307)\n                {\n                    float3 param_12 = _13550;\n                    float2 param_13 = (_13515 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13578 = fa_gi_fetch(param_13);\n                    float _13585 = min(_13541 / _13111.y, 1.0f);\n                    float _13588 = _13578.x;\n                    if (_13585 > _13588)\n                    {\n                        float _13601 = max(_13578.y - (_13588 * _13588), 0.0f);\n                        float _13606 = _13585 - _13588;\n                        float _13615 = _13601 / max(_13601 + (_13606 * _13606), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_13615 * _13615) * _13615);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13515 + float2(0.5f, 10.5f);\n            float4 _13635 = fa_gi_fetch(param_14);\n            float2 param_15 = _13515 + float2(1.5f, 10.5f);\n            float4 _13640 = fa_gi_fetch(param_15);\n            float2 param_16 = _13515 + float2(2.5f, 10.5f);\n            float4 _13645 = fa_gi_fetch(param_16);\n            float2 param_17 = _13515 + float2(3.5f, 10.5f);\n            float4 _13650 = fa_gi_fetch(param_17);\n            float2 param_18 = _13515 + float2(4.5f, 10.5f);\n            float4 _13655 = fa_gi_fetch(param_18);\n            float2 param_19 = _13515 + float2(5.5f, 10.5f);\n            float4 _13660 = fa_gi_fetch(param_19);\n            float2 param_20 = _13515 + float2(6.5f, 10.5f);\n            here += ((((((((((_13635.xyz * 0.2820948064327239990234375f) + (float3(_13635.w, _13640.xy) * _13185)) + (float3(_13640.zw, _13645.x) * _13189)) + (_13645.yzw * _13193)) + (_13650.xyz * _13200)) + (float3(_13650.w, _13655.xy) * _13207)) + (float3(_13655.zw, _13660.x) * _13216)) + (_13660.yzw * _13223)) + (fa_gi_fetch(param_20).xyz * _13236)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _13751 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_13751 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_13751 / total));\n        weights += _13751;\n        if (_13301 || (_13751 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13376, 1.0f.xxx), 2.0f);\n        }\n        if (_13168 && (_13751 > strongest))\n        {\n            strongest = _13751;\n            spacing = _13115 * _13298;\n            info.x = float(_13294);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13111.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _13825 = !moving;\n    bool _13832;\n    if (_13825)\n    {\n        _13832 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13832 = _13825;\n    }\n    if (_13832)\n    {\n        return;\n    }\n    float4 _13837 = slot;\n    float _13839 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13837;\n    spacing = _13839;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _13848 = left * layer.w;\n    bool _13851 = !(left > 0.001000000047497451305389404296875f);\n    bool _13858;\n    if (!_13851)\n    {\n        _13858 = !(_13848 > 0.0f);\n    }\n    else\n    {\n        _13858 = _13851;\n    }\n    if (_13858)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13848);\n    left -= _13848;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _13876 = int(_970_fa_pv.x + 0.5f);\n    int _13881 = int(_970_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13881) && (i < 8); i++)\n    {\n        int param = _13876;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13923 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13923;\n        if (!(_13923.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13881 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6990 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6998 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _7001 = int(_6990);\n    int _7004 = int(_6998);\n    float _7014 = _6998 - float(_7004);\n    int _7068 = (_7001 * 9) + _7004;\n    int _7088 = ((_7001 + 1) * 9) + _7004;\n    return lerp(lerp(_7064[_7068], _7064[_7068 + 1], _7014), lerp(_7064[_7088], _7064[_7088 + 1], _7014), _6990 - float(_7001));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _16548 = false;\n    float _16549 = 1.0f;\n    float _16550 = 1.0f;\n    float _16551 = 1.0f;\n    float _16552 = 0.0f;\n    float _16553 = 0.0f;\n    float _16554 = 0.0f;\n    float _16555 = 0.0f;\n    float _16557 = 1.0f;\n    bool _16558 = false;\n    float3 _16559 = 0.0f.xxx;\n    float _16560 = 1.0f;\n    float _16561 = 1.0f;\n    float _16562 = 1.0f;\n    float _16563 = 0.0f;\n    float _16564 = 0.0f;\n    float3 _16565 = float3(1.0f, 0.0f, 0.0f);\n    float3 _16566 = float3(0.0f, 0.0f, 1.0f);\n    float _16567 = 1.0f;\n    float _16568 = 1.0f;\n    bool _16569 = false;\n    float _16570 = 0.0f;\n    float3 _16571 = float3(1.0f, 0.0f, 0.0f);\n    float _16572 = 0.0f;\n    float _16573 = 0.0f;\n    float3 _16574 = 1.0f.xxx;\n    float _16575 = 0.0f;\n    float _7147 = clamp(s.specular, 0.0f, 1.0f);\n    float _7151 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7156 = (_7147 != 1.0f) || (_7151 != 1.5f);\n    bool _7164;\n    if (!_7156)\n    {\n        _7164 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7164 = _7156;\n    }\n    if (_7164)\n    {\n        float _7172 = (_7151 - 1.0f) / (_7151 + 1.0f);\n        f0 = lerp(min((_7172 * _7172).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7147, s.albedo, metallic.xxx);\n        _16549 = lerp(_7147, 1.0f, metallic);\n        _16548 = true;\n    }\n    float _7199 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7199 > 0.0f)\n    {\n        float _7207 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _16552 = _7199;\n        _16553 = _7207;\n        float _7214 = _7207 * _7207;\n        _16554 = _7214;\n        _16555 = _7214 * _7214;\n        float _7226 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _16557 = _7226;\n        _16550 = 1.0f - (_7199 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7226, 0.0f, 1.0f), 5.0f))));\n        _16548 = true;\n    }\n    float3 _7245 = max(s.sheen_color, 0.0f.xxx);\n    float _7254 = max(_7245.x, max(_7245.y, _7245.z));\n    if (_7254 > 0.0f)\n    {\n        float _7262 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _16558 = true;\n        _16559 = _7245;\n        _16560 = _7262;\n        _16561 = _7262 * _7262;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7262;\n        float _7279 = fa_sheen_albedo(param, param_1);\n        _16563 = _7279;\n        _16562 = 1.0f - min(_7254 * _7279, 1.0f);\n        _16548 = true;\n    }\n    _16551 = _16550 * _16562;\n    float _7298 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7298 != 0.0f)\n    {\n        float3 _7313 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7313;\n        if (dot(_7313, _7313) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7325 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7325.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7325.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7325.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7329 = t;\n        float3 _7330 = normalize(_7329);\n        t = _7330;\n        float3 _7355 = normalize((_7330 * cos(s.anisotropy_rotation)) + ((cross(n, _7330) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _16565 = _7355;\n        _16566 = cross(n, _7355);\n        float _7365 = roughness * roughness;\n        float _7371 = lerp(_7365, 1.0f, _7298 * _7298);\n        bool _7373 = _7298 > 0.0f;\n        _16567 = _7373 ? _7371 : _7365;\n        _16568 = _7373 ? _7365 : _7371;\n        _16564 = _7298;\n        _16548 = true;\n    }\n    float _7390 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7390 > 0.0f)\n    {\n        float3 _7405 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7405;\n        if (dot(_7405, _7405) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7416 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7416.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7416.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7416.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7420 = t_1;\n        float3 _7421 = normalize(_7420);\n        t_1 = _7421;\n        float3 _7430 = cross(n, _7421) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _16571 = normalize((t_1 * s.hair_flow.x) + (_7430 * s.hair_flow.y));\n        }\n        else\n        {\n            _16571 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7430 * sin(s.anisotropy_rotation)));\n        }\n        _16569 = true;\n        _16570 = _7390;\n        _16572 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _16573 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _16574 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _16575 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7390;\n        _16548 = true;\n    }\n    FaLayers _16604 = { _16548, _16549, _16550, _16551, _16552, _16553, _16554, _16555, i.world_normal, _16557, _16558, _16559, _16560, _16561, _16562, _16563, _16564, _16565, _16566, _16567, _16568, _16569, _16570, _16571, _16572, _16573, _16574, _16575 };\n    return _16604;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_970_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6150 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6150;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_970_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6802 = (1.0f - _970_fa_rpa_tile.w) - _970_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6807 = _970_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6802 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6807)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _970_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6802;\n            }\n        }\n        else\n        {\n            amb = _970_fa_ambient.xyz * _6802;\n        }\n    }\n    bool _6857 = _970_fa_rpa_tile.w > 0.0f;\n    if (_6857)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _970_fa_rpa_tile.xy;\n            float param_4 = _970_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _970_fa_rpa_tile.w);\n        }\n    }\n    bool _6888 = _970_fa_rpb_tile.w > 0.0f;\n    if (_6888)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _970_fa_rpb_tile.xy;\n            float param_7 = _970_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _970_fa_rpb_tile.w);\n        }\n    }\n    if ((_6807 || _6857) || _6888)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12355 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12360 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12365 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12370 = fa_light_texel(param_3);\n    bool _12373 = _12370.z < 0.5f;\n    bool _12381;\n    if (!_12373)\n    {\n        _12381 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12381 = _12373;\n    }\n    if (_12381)\n    {\n        return 0.0f.xxx;\n    }\n    float _12388 = max(_12355.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12391 = _12360.xyz;\n    float3 _12395 = _12355.xyz;\n    float3 _12399 = (fa_world_pos - _12395) / _12388.xxx;\n    float3 _12408 = min(_12399 + 0.5f.xxx, (_12391 - 0.5f.xxx) - _12399);\n    float _12417 = min(_12408.x, min(_12408.y, _12408.z));\n    if (!(_12417 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12432 = _12391 - 1.0f.xxx;\n    float3 _12433 = clamp(_12399, 0.0f.xxx, _12432);\n    float3 _12441 = min(floor(_12433), max(_12391 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12445 = _12433 - _12441;\n    float3 _12456 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12388));\n    int _12461 = int(_12365.y + 0.5f);\n    float _12466 = 0.3257350027561187744140625f * n.y;\n    float _12470 = 0.3257350027561187744140625f * n.z;\n    float _12474 = 0.3257350027561187744140625f * n.x;\n    float _12481 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12488 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12497 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12504 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12517 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12524 = 8 + int(_12370.w);\n    float _12551;\n    float _12564;\n    float _12578;\n    for (int k = 0; k < _12524; k++)\n    {\n        float _12537 = float(k & 1);\n        float _12541 = float((k >> 1) & 1);\n        float _12545 = float((k >> 2) & 1);\n        if (_12537 > 0.5f)\n        {\n            _12551 = _12445.x;\n        }\n        else\n        {\n            _12551 = 1.0f - _12445.x;\n        }\n        if (_12541 > 0.5f)\n        {\n            _12564 = _12445.y;\n        }\n        else\n        {\n            _12564 = 1.0f - _12445.y;\n        }\n        if (_12545 > 0.5f)\n        {\n            _12578 = _12445.z;\n        }\n        else\n        {\n            _12578 = 1.0f - _12445.z;\n        }\n        float _12588 = (_12551 * _12564) * _12578;\n        if (!(_12588 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12601 = min(_12441 + float3(_12537, _12541, _12545), _12432);\n        int _12621 = int(((_12365.x + _12601.x) + (_12360.x * (_12601.y + (_12360.y * _12601.z)))) + 0.5f);\n        float2 _12635 = float2(float(_12621 % _12461) * 10.0f, 1024.0f + (float(_12621 / _12461) * 11.0f));\n        float2 param_4 = _12635 + float2(9.5f, 10.5f);\n        float4 _12643 = fa_gi_fetch(param_4);\n        bool _12646 = _12643.y < 0.5f;\n        bool _12655;\n        if (!_12646)\n        {\n            _12655 = _12643.x > _12370.y;\n        }\n        else\n        {\n            _12655 = _12646;\n        }\n        if (_12655)\n        {\n            continue;\n        }\n        float3 _12667 = _12456 - (_12395 + (_12601 * _12388));\n        float _12670 = length(_12667);\n        float3 _12676 = _12667 / max(_12670, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12686 = max(9.9999997473787516355514526367188e-05f, (dot(-_12676, n) + 1.0f) * 0.5f);\n        float w = _12588 * (_12686 * _12686);\n        float3 param_5 = _12676;\n        float2 param_6 = (_12635 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12705 = fa_gi_fetch(param_6);\n        float _12712 = _12670 / max(_12365.z, 9.9999997473787516355514526367188e-05f);\n        float _12715 = _12705.x;\n        if (_12712 > _12715)\n        {\n            float _12728 = max(_12705.y - (_12715 * _12715), 0.0f);\n            float _12733 = _12712 - _12715;\n            float _12742 = _12728 / max(_12728 + (_12733 * _12733), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12742 * _12742) * _12742);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12635 + float2(0.5f, 10.5f);\n        float2 param_8 = _12635 + float2(1.5f, 10.5f);\n        float2 param_9 = _12635 + float2(2.5f, 10.5f);\n        float2 param_10 = _12635 + float2(3.5f, 10.5f);\n        float2 param_11 = _12635 + float2(4.5f, 10.5f);\n        float2 param_12 = _12635 + float2(5.5f, 10.5f);\n        float2 param_13 = _12635 + float2(6.5f, 10.5f);\n        float2 param_14 = _12635 + float2(7.5f, 10.5f);\n        float2 param_15 = _12635 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12466)) + (fa_gi_fetch(param_9).xyz * _12470)) + (fa_gi_fetch(param_10).xyz * _12474)) + (fa_gi_fetch(param_11).xyz * _12481)) + (fa_gi_fetch(param_12).xyz * _12488)) + (fa_gi_fetch(param_13).xyz * _12497)) + (fa_gi_fetch(param_14).xyz * _12504)) + (fa_gi_fetch(param_15).xyz * _12517)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12417 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12866;\n    if (_970_fa_gi.z > 0.5f)\n    {\n        _12866 = _12370.x;\n    }\n    else\n    {\n        _12866 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12365.w * _12866);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _12886 = _970_fa_stereo_px.x > 0.0f;\n    bool _12894;\n    if (_12886)\n    {\n        _12894 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _12894 = _12886;\n    }\n    float4 _12895;\n    if (_12894)\n    {\n        _12895 = _970_fa_camera_pos_r;\n    }\n    else\n    {\n        _12895 = _970_fa_camera_pos;\n    }\n    float3 _12907 = normalize(_12895.xyz - fa_world_pos);\n    int _12912 = int(_970_fa_gi.x + 0.5f);\n    int _12917 = int(_970_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12917) && (k < 8); k++)\n    {\n        int param = _12912 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12907;\n        float3 _12942 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12947 = param_3 * left;\n        acc += (_12942 * _12947);\n        left -= _12947;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14260 = 1.0f - fa_pv_cover;\n    float left = _14260;\n    if ((_970_fa_gi.y > 0.5f) && (_14260 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14275 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14275;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_970_fa_gi_px.x > 0.5f)\n    {\n        float4 _14316 = float4(fa_world_pos, 1.0f);\n        float2 _14335 = float2(dot(_970_fa_ct_vpx, _14316), dot(_970_fa_ct_vpy, _14316)) / max(dot(_970_fa_ct_vpw, _14316), 9.9999997473787516355514526367188e-05f).xx;\n        float _14344;\n        if (_970_fa_ct_a.y > 0.5f)\n        {\n            _14344 = (_14335.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14344 = 0.5f - (_14335.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14335.x * 0.5f) + 0.5f, _14344) * _970_fa_ct_a.zw), int2(0, 0), int2(_970_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_970_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _970_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_970_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_970_fa_cl_info.x) + int(_970_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_970_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8976;\n    if (fa_lm.z > 0.5f)\n    {\n        _8976 = 0.0f;\n    }\n    else\n    {\n        _8976 = (1.0f - clamp(_970_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8992 = _970_fa_gi_px.y > 0.5f;\n    if ((_8976 >= 1.0f) && (!_8992))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _9007 = fa_light_texel(param_1);\n    bool _9022;\n    if (_8992)\n    {\n        _9022 = (int(_9007.y + 0.5f) & (int(_970_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9022 = _8992;\n    }\n    if (_9022)\n    {\n        return 0.0f;\n    }\n    bool _9027 = _8976 < 1.0f;\n    bool _9033;\n    if (_9027)\n    {\n        _9033 = _9007.w > 0.5f;\n    }\n    else\n    {\n        _9033 = _9027;\n    }\n    return _9033 ? _8976 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9295 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9301;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9301 = normalize(_9295);\n    }\n    else\n    {\n        _9301 = normalize(_9295 - world_pos);\n    }\n    float3 _9316;\n    if (dot(gn, _9301) < 0.0f)\n    {\n        _9316 = -gn;\n    }\n    else\n    {\n        _9316 = gn;\n    }\n    return _9316;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1038_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1038_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1157 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1170 = (c - (ru * hx)) - p;\n        float3 _1176 = ru * (2.0f * hx);\n        float _1182 = max(dot(_1176, _1176), 9.9999999392252902907785028219223e-09f);\n        float _1186 = dot(_1170, _1176);\n        float t = clamp((-_1186) / _1182, 0.0f, 1.0f);\n        if (_1157)\n        {\n            float _1201 = dot(r, _1176);\n            float _1207 = _1182 - (_1201 * _1201);\n            if (abs(_1207) > (9.9999997473787516355514526367188e-06f * _1182))\n            {\n                t = clamp(((dot(r, _1170) * _1201) - _1186) / _1207, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1170) + (_1176 * t);\n    }\n    float3 q = p;\n    float _1239 = dot(r, axis);\n    bool _1247;\n    if (_1157)\n    {\n        _1247 = abs(_1239) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1247 = _1157;\n    }\n    if (_1247)\n    {\n        float _1257 = dot(c - p, axis) / _1239;\n        if (_1257 > 0.0f)\n        {\n            q = p + (r * _1257);\n        }\n    }\n    float3 _1270 = q - c;\n    float2 xy = float2(dot(_1270, ru), dot(_1270, uu));\n    if (shape > 0.5f)\n    {\n        float _1285 = length(xy);\n        if (_1285 > hx)\n        {\n            xy *= (hx / _1285);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _843 = abs(d);\n    float _845 = _843.x;\n    float _847 = _843.y;\n    bool _848 = _845 >= _847;\n    bool _856;\n    if (_848)\n    {\n        _856 = _845 >= _843.z;\n    }\n    else\n    {\n        _856 = _848;\n    }\n    int _857;\n    if (_856)\n    {\n        _857 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _870;\n        if (_847 >= _843.z)\n        {\n            _870 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _870 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _857 = _870;\n    }\n    return _857;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1076 = dot(d, right);\n    float _1080 = dot(d, up);\n    float _1091;\n    if (((_1076 * _1076) + (_1080 * _1080)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1091 = atan2(_1080, _1076) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1091 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1091 - floor(_1091)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1323 = fa_light_base(param);\n    bool _1327 = _970_fa_ambient.w > 4.5f;\n    int param_1 = _1323;\n    float4 _1331 = fa_light_texel(param_1);\n    int param_2 = _1323 + 1;\n    float4 _1336 = fa_light_texel(param_2);\n    float _1339 = _1336.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1349 = _1327 && (_1339 > 2.5f);\n    fa_light_is_area = _1349;\n    bool _1351 = _1339 < 0.5f;\n    float3 l;\n    if (_1351)\n    {\n        l = normalize(_1331.xyz);\n        if (_1327)\n        {\n            int param_3 = _1323 + 6;\n            float4 _1365 = fa_light_texel(param_3);\n            if (_1365.z > 0.5f)\n            {\n                int param_4 = _1323 + 4;\n                float4 _1375 = fa_light_texel(param_4);\n                int param_5 = _1323 + 5;\n                float4 _1380 = fa_light_texel(param_5);\n                float2 param_6 = _1365.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1375.xyz) * _1375.w, (-dot(world_pos, _1380.xyz)) * _1380.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1410 = _1331.xyz;\n        float3 _1412 = _1410 - world_pos;\n        float3 to_light = _1412;\n        float _1415 = length(_1412);\n        float reach = _1415;\n        bool front = true;\n        if (_1349)\n        {\n            int param_8 = _1323 + 7;\n            reach = max(_1415 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1323 + 4;\n            float4 _1439 = fa_light_texel(param_9);\n            int param_10 = _1323 + 5;\n            float4 _1444 = fa_light_texel(param_10);\n            int param_11 = _1323 + 6;\n            float4 _1449 = fa_light_texel(param_11);\n            float _1450 = _1449.w;\n            int param_12 = _1323 + 2;\n            float3 _1457 = normalize(fa_light_texel(param_12).xyz);\n            bool _1459 = _1450 > 1.5f;\n            bool _1467;\n            if (!_1459)\n            {\n                _1467 = dot(_1457, to_light) < 0.0f;\n            }\n            else\n            {\n                _1467 = _1459;\n            }\n            front = _1467;\n            float3 r = 0.0f.xxx;\n            bool _1473 = _970_fa_stereo_px.x > 0.0f;\n            bool _1484;\n            if (_1473)\n            {\n                _1484 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n            }\n            else\n            {\n                _1484 = _1473;\n            }\n            float4 _1485;\n            if (_1484)\n            {\n                _1485 = _970_fa_camera_pos_r;\n            }\n            else\n            {\n                _1485 = _970_fa_camera_pos;\n            }\n            float3 _1498 = _1485.xyz - world_pos;\n            bool _1502 = dot(n, n) > 0.5f;\n            bool _1510;\n            if (_1502)\n            {\n                _1510 = dot(_1498, _1498) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1510 = _1502;\n            }\n            if (_1510)\n            {\n                r = reflect(-normalize(_1498), normalize(n));\n            }\n            float3 param_13 = _1410;\n            float3 param_14 = _1457;\n            float3 param_15 = _1439.xyz;\n            float3 param_16 = _1444.xyz;\n            float param_17 = _1439.w;\n            float param_18 = _1444.w;\n            float param_19 = _1450;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1546 = length(to_light);\n        dist = _1546;\n        l = to_light / max(_1546, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1560 = reach / max(_1331.w, 0.001000000047497451305389404296875f);\n        float _1566 = clamp(1.0f - (_1560 * _1560), 0.0f, 1.0f);\n        float _1568;\n        if (front)\n        {\n            _1568 = _1566 * _1566;\n        }\n        else\n        {\n            _1568 = 0.0f;\n        }\n        atten = _1568;\n        bool _1579 = _1339 < 2.5f;\n        if ((_1339 > 1.5f) && _1579)\n        {\n            int param_22 = _1323 + 2;\n            float4 _1587 = fa_light_texel(param_22);\n            float _1597 = _1587.w;\n            int param_23 = _1323 + 3;\n            float4 _1602 = fa_light_texel(param_23);\n            float _1603 = _1602.x;\n            float cos_inner = _1603;\n            if (_1603 > 1.5f)\n            {\n                cos_inner = lerp(_1597, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1597, cos_inner, dot(-l, normalize(_1587.xyz)));\n        }\n        if (_1327 && (_1339 < 1.5f))\n        {\n            int param_24 = _1323 + 6;\n            float4 _1627 = fa_light_texel(param_24);\n            if (_1627.z > 0.5f)\n            {\n                float3 _1635 = -to_light;\n                int param_25 = _1323 + 4;\n                int param_26 = _1323 + 5;\n                float3 _1649 = fa_light_texel(param_25).xyz;\n                float3 _1653 = fa_light_texel(param_26).xyz;\n                float3 _1662 = float3(dot(_1635, _1649), dot(_1635, _1653), dot(_1635, cross(_1649, _1653)));\n                float3 param_27 = _1662;\n                int _1666 = fa_cube_face(param_27);\n                int param_28 = _1666;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1693 = float2(dot(_1662, cross(param_29, param_30)), dot(_1662, param_30)) / max(dot(_1662, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1697 = _1666 / 3;\n                float2 param_31 = _1627.xy + (float2(float(_1666 - (_1697 * 3)), float(_1697)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1693.x), 0.5f - (0.5f * _1693.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1323 + 7;\n            float4 _1727 = fa_light_texel(param_33);\n            if (_1727.z > 0.5f)\n            {\n                int param_34 = _1323 + 2;\n                int param_35 = _1323 + 4;\n                int param_36 = _1323 + 5;\n                float2 param_37 = _1727.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1327 && _1579)\n            {\n                int param_42 = _1323 + 6;\n                float4 _1774 = fa_light_texel(param_42);\n                int param_43 = _1323 + 7;\n                float4 _1779 = fa_light_texel(param_43);\n                bool _1782 = _1774.z > 0.5f;\n                bool _1789;\n                if (!_1782)\n                {\n                    _1789 = _1779.z > 0.5f;\n                }\n                else\n                {\n                    _1789 = _1782;\n                }\n                if (_1789)\n                {\n                    int param_44 = _1323 + 2;\n                    float4 _1796 = fa_light_texel(param_44);\n                    float3 _1800 = normalize(_1796.xyz);\n                    int param_45 = _1323 + 4;\n                    float4 _1805 = fa_light_texel(param_45);\n                    int param_46 = _1323 + 5;\n                    float4 _1810 = fa_light_texel(param_46);\n                    if (_1782)\n                    {\n                        float3 _1818 = -to_light;\n                        float _1825 = _1796.w;\n                        float _1841 = 0.5f / max(dot(_1818, _1800) * (sqrt(max(1.0f - (_1825 * _1825), 0.0f)) / max(_1825, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1774.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1818, _1805.xyz) * _1841), 0.5f - (dot(_1818, _1810.xyz) * _1841));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1779.z > 0.5f)\n                    {\n                        float2 param_49 = _1779.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1800;\n                        float3 param_52 = _1805.xyz;\n                        float3 param_53 = _1810.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _16536 = _1336.xyz * atten;\n    if (_1327)\n    {\n        _16536 *= fa_light_tint;\n    }\n    int _1910;\n    if (_1351)\n    {\n        _1910 = 0;\n    }\n    else\n    {\n        _1910 = ((_1339 > 1.5f) && (_1339 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _16547 = { l, _16536, atten, 1.0f, dist, _1910 };\n    return _16547;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2654;\n    if (i == 0)\n    {\n        _2654 = _2666_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2672;\n        if (i == 1)\n        {\n            _2672 = _2666_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2680;\n            if (i == 2)\n            {\n                _2680 = _2666_fa_shadow_split.z;\n            }\n            else\n            {\n                _2680 = _2666_fa_shadow_split.w;\n            }\n            _2672 = _2680;\n        }\n        _2654 = _2672;\n    }\n    return _2654;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2666_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3122 = fa_vsm_texel(param);\n    int _3125 = entry & 3;\n    float _3128;\n    if (_3125 == 0)\n    {\n        _3128 = _3122.x;\n    }\n    else\n    {\n        float _3136;\n        if (_3125 == 1)\n        {\n            _3136 = _3122.y;\n        }\n        else\n        {\n            float _3144;\n            if (_3125 == 2)\n            {\n                _3144 = _3122.z;\n            }\n            else\n            {\n                _3144 = _3122.w;\n            }\n            _3136 = _3144;\n        }\n        _3128 = _3136;\n    }\n    return _3128;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3171 = 0.125f * exp2(float(level));\n    float _3177 = exp2(float(got - level));\n    float _3200 = _3171 * _3177;\n    return float4(_2666_fa_vsm_win[got].xy + (floor((page + floor(((_2666_fa_vsm_win[level].xy - _2666_fa_vsm_win[got].xy) / _3171.xx) + 0.5f.xx)) / _3177.xx) * _3200), _3200, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3219 = 0.125f * exp2(float(level));\n    float2 _3228 = floor((at - _2666_fa_vsm_win[level].xy) / _3219.xx);\n    float _3230 = _3228.x;\n    bool _3231 = _3230 < 0.0f;\n    bool _3238;\n    if (!_3231)\n    {\n        _3238 = _3228.y < 0.0f;\n    }\n    else\n    {\n        _3238 = _3231;\n    }\n    bool _3245;\n    if (!_3238)\n    {\n        _3245 = _3230 >= 64.0f;\n    }\n    else\n    {\n        _3245 = _3238;\n    }\n    bool _3252;\n    if (!_3245)\n    {\n        _3252 = _3228.y >= 64.0f;\n    }\n    else\n    {\n        _3252 = _3245;\n    }\n    if (_3252)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3268 = (int2(_2666_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3228)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3268.y * 64) + _3268.x;\n    float _3280 = fa_vsm_entry(param, param_1);\n    if (_3280 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3292 = (int(_3280 + 0.5f) >> 14) & 15;\n    if (_3292 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3292;\n        float2 param_4 = _3228;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3280);\n    }\n    return float4(_2666_fa_vsm_win[level].xy + (_3228 * _3219), _3219, _3280);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3329 = int(found.w + 0.5f);\n    int _3337 = (_3329 & 16383) - 1;\n    int _3343 = int(_2666_fa_vsm_az.w + 0.5f);\n    float _3347 = found.z * 0.0078125f;\n    float _3352;\n    if (_2666_fa_shadow_bias.y > 0.0f)\n    {\n        _3352 = _2666_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3352 = found.z * 0.01171875f;\n    }\n    float _3365 = _3352 * b.z;\n    int _3391 = _3337 / _3343;\n    float2 _3402 = float2(float(_3337 - (_3391 * _3343)), float(_3391)) * 136.0f;\n    uv = ((_3402 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3365)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2666_fa_vsm_atlas.xy;\n    rect = float4((_3402 + 0.5f.xx) / _2666_fa_vsm_atlas.xy, (_3402 + 135.5f.xx) / _2666_fa_vsm_atlas.xy);\n    float _3436 = max(_2666_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3441;\n    if (_2666_fa_shadow_bias.x > 0.0f)\n    {\n        _3441 = _2666_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3441 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3365)) - _2666_fa_vsm_ax.w) * _2666_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3441 * (1.0f + (0.5f * b.w))) / _3436), _3347, _3436, ((_3347 * min(b.w, 3.0f)) * 0.5f) / _3436);\n    fa_vsm_fresh = float(_3329 >> 18);\n    return (_3329 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2969 = max(_2666_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2974 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2980 = sqrt(1.0f - (_2974 * _2974));\n    float _2988 = min(_2980 / max(_2974, 0.20000000298023223876953125f), 4.0f);\n    float _2993;\n    if (_2666_fa_shadow_bias.y > 0.0f)\n    {\n        _2993 = _2666_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2993 = 1.5f * _2666_fa_shadow_info[ci].x;\n    }\n    float4 _3018 = mul(float4(world + (n * (_2993 * _2980)), 1.0f), _2666_fa_shadow_mat[ci]);\n    rect = _2666_fa_shadow_rect[ci];\n    uv = _3018.xy;\n    z = 0.0f.xxxx;\n    float _3026 = _3018.x;\n    bool _3029 = _3026 < rect.x;\n    bool _3038;\n    if (!_3029)\n    {\n        _3038 = _3026 > rect.z;\n    }\n    else\n    {\n        _3038 = _3029;\n    }\n    bool _3047;\n    if (!_3038)\n    {\n        _3047 = _3018.y < rect.y;\n    }\n    else\n    {\n        _3047 = _3038;\n    }\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3018.y > rect.w;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3063;\n    if (!_3056)\n    {\n        _3063 = _3018.z > 1.0f;\n    }\n    else\n    {\n        _3063 = _3056;\n    }\n    if (_3063)\n    {\n        return false;\n    }\n    float _3072;\n    if (_2666_fa_shadow_bias.x > 0.0f)\n    {\n        _3072 = _2666_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3072 = 1.5f * _2666_fa_shadow_info[ci].x;\n    }\n    z = float4(_3018.z - ((_3072 * (1.0f + (0.5f * _2988))) / _2969), _2666_fa_shadow_info[ci].x, _2969, ((_2666_fa_shadow_info[ci].x * min(_2988, 3.0f)) * 0.5f) / _2969);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2713 = fa_shadow_depth(param, param_1);\n    float _2717;\n    if (conv.x < 0.5f)\n    {\n        _2717 = _2713;\n    }\n    else\n    {\n        _2717 = (conv.y * conv.z) / (conv.z - (_2713 * (conv.z - conv.y)));\n    }\n    return _2717;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2615;\n    if (gl_FragCoord.x >= _970_fa_stereo_px.x)\n    {\n        _2615 = _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _2615 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2615, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2763 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2769 = float2(cos(_2763), sin(_2763));\n    float2 dir = _2769;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2778;\n        if (k < 0.0f)\n        {\n            _2778 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2778 = k;\n        }\n        float _2800 = clamp((_2778 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2818 = sqrt((float(i) + 0.5f) * 0.0625f) * _2800;\n            float2 param_3 = uv + (dir * (_2666_fa_shadow_bias.zw * _2818));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2832 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2832 < (zr - (_2818 * plane)))\n            {\n                sum += _2832;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2860 = sum / cnt;\n        float _2870;\n        if (k < 0.0f)\n        {\n            _2870 = (-k) / max(_2860, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2870 = k;\n        }\n        fa_shadow_want = ((max(zr - _2860, 0.0f) * unit) * _2870) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2769;\n    }\n    float lit = 0.0f;\n    int _2904 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2904; i_1++)\n    {\n        float _2923 = sqrt((float(i_1) + 0.5f) / float(_2904)) * radius;\n        float2 param_7 = uv + (dir * (_2666_fa_shadow_bias.zw * _2923));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2923 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2904);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_970_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4425 = int(_2666_fa_shadow_cfg.x + 0.5f);\n    if (_4425 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4434 = _2666_fa_shadow_lcfg.y > 0.5f;\n    float _4444 = dot(world - _2666_fa_shadow_eye.xyz, _2666_fa_shadow_fwd.xyz);\n    float _4447;\n    if (_4434)\n    {\n        _4447 = _2666_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4425 - 1;\n        _4447 = fa_shadow_split_at(param);\n    }\n    if (_4444 > _4447)\n    {\n        return 1.0f;\n    }\n    int _4469 = int(_2666_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4434)\n    {\n        int _4486 = int(_2666_fa_vsm_sel.w + 0.5f);\n        float _4501 = log2(max(((_2666_fa_vsm_sel.x * _4444) + _2666_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2666_fa_vsm_sel.z;\n        int _4506 = clamp(int(floor(_4501)), 0, _4486);\n        own = _4506;\n        if (((_2666_fa_shadow_cfg.y > 0.0f) && (_4501 > 0.0f)) && (_4506 < _4486))\n        {\n            t = clamp((frac(_4501) - (1.0f - _2666_fa_shadow_cfg.y)) / _2666_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4531 = (_4469 == 2) && (own < _4486);\n        wide = _4531;\n        int _4533;\n        if (_4531)\n        {\n            _4533 = min((own + 2), _4486);\n        }\n        else\n        {\n            _4533 = own;\n        }\n        m = _4533;\n        end = _4486 + 1;\n        tries = _4486 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4549 = _4425 > 1;\n        bool _4556;\n        if (_4549)\n        {\n            _4556 = _4444 > _2666_fa_shadow_split.x;\n        }\n        else\n        {\n            _4556 = _4549;\n        }\n        if (_4556)\n        {\n            m = 1;\n        }\n        bool _4560 = _4425 > 2;\n        bool _4567;\n        if (_4560)\n        {\n            _4567 = _4444 > _2666_fa_shadow_split.y;\n        }\n        else\n        {\n            _4567 = _4560;\n        }\n        if (_4567)\n        {\n            m = 2;\n        }\n        bool _4571 = _4425 > 3;\n        bool _4578;\n        if (_4571)\n        {\n            _4578 = _4444 > _2666_fa_shadow_split.z;\n        }\n        else\n        {\n            _4578 = _4571;\n        }\n        if (_4578)\n        {\n            m = 3;\n        }\n        int _4582 = min(_4425, 4);\n        end = _4582;\n        tries = _4582;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4434)\n    {\n        pa = float4(dot(world, _2666_fa_vsm_ax.xyz), dot(world, _2666_fa_vsm_ay.xyz), dot(n, _2666_fa_vsm_ax.xyz), dot(n, _2666_fa_vsm_ay.xyz));\n        float _4618 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4624 = sqrt(1.0f - (_4618 * _4618));\n        pb = float4(dot(world, _2666_fa_vsm_az.xyz), dot(n, _2666_fa_vsm_az.xyz), _4624, min(_4624 / max(_4618, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4717;\n    int _4788;\n    float _4816;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4434)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4671 = fa_vsm_page_at(param_1, param_2);\n            float _4673 = _4671.w;\n            bool _4674 = _4673 >= 0.0f;\n            has = _4674;\n            none = (_4673 > (-1.5f)) && (!_4674);\n            if (_4674)\n            {\n                float4 param_3 = _4671;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4694 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4694;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4710 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4710;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4717 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4717 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4469;\n            float param_25 = _2666_fa_shadow_cfg.w;\n            float param_26 = _4717;\n            float _4759 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4759;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4788 = end;\n            }\n            else\n            {\n                _4788 = m + 1;\n            }\n            m = _4788;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4434)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2666_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4816 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4816 = _2666_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4835 = _2666_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4816, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4444 - (fa_shadow_split_at(param_29) - _4835)) / _4835, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4434)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4434)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4884 = max(_2666_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2666_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4444 - (_2666_fa_shadow_split.x - _4884)) / _4884, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4905;\n        if ((found + 1) < _4425)\n        {\n            _4905 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4905 = 1.0f;\n        }\n        s = lerp(s, _4905, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5095 = _970_fa_ct_b.y > 0.5f;\n    bool _5101;\n    if (_5095)\n    {\n        _5101 = _970_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5101 = _5095;\n    }\n    if (_5101)\n    {\n        float _5115 = dot(_970_fa_ct_fwd.xyz, fa_world_pos) + _970_fa_ct_fwd.w;\n        float4 _5123 = float4(fa_world_pos, 1.0f);\n        float _5129 = dot(_970_fa_ct_vpw, _5123);\n        if (_5129 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5148 = float2(dot(_970_fa_ct_vpx, _5123), dot(_970_fa_ct_vpy, _5123)) / _5129.xx;\n            float _5153 = (_5148.x * 0.5f) + 0.5f;\n            float _5157;\n            if (_970_fa_ct_a.y > 0.5f)\n            {\n                _5157 = (_5148.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5157 = 0.5f - (_5148.y * 0.5f);\n            }\n            bool _5173 = _5153 >= 0.0f;\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5153 < 1.0f;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5157 >= 0.0f;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            bool _5191;\n            if (_5185)\n            {\n                _5191 = _5157 < 1.0f;\n            }\n            else\n            {\n                _5191 = _5185;\n            }\n            if (_5191)\n            {\n                int2 _5207 = clamp(int2(float2(_5153, _5157) * _970_fa_ct_a.zw), int2(0, 0), int2(_970_fa_ct_a.zw) - int2(1, 1));\n                float4 _5215 = fa_screen_tex.Load(int3(_5207, 0));\n                bool _5218 = _5215.w > 0.5f;\n                bool _5234;\n                if (_5218)\n                {\n                    _5234 = abs(_5115 - _5215.x) <= (((0.00200000009499490261077880859375f * _5115) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5234 = _5218;\n                }\n                if (_5234)\n                {\n                    rt_hit = true;\n                    rt_vis = _5215.y;\n                    if (_970_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5254 = fa_screen_tex.Load(int3(_5207 + int2(int(_970_fa_ct_a.z), 0), 0));\n                        float _5255 = _5254.x;\n                        if (_5255 < 16777214.0f)\n                        {\n                            float param = _5255;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5268 = _970_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5268)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5281 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5281;\n    }\n    if (rt_hit)\n    {\n        float _5286;\n        if (_5268)\n        {\n            _5286 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5286 = rt_vis;\n        }\n        return _5286;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5304 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5311 = fa_screen_tex.Load(int3(_5304, 0));\n    bool _5314 = _5311.w > 0.5f;\n    bool _5324;\n    if (_5314)\n    {\n        _5324 = abs(d - _5311.x) <= tol;\n    }\n    else\n    {\n        _5324 = _5314;\n    }\n    if (_5324)\n    {\n        best = min(best, mod(floor(_5311.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5304;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3500 = int(face.y + 0.5f);\n    int _3511 = 32 >> _3500;\n    int _3514 = 32 >> ((want < _3500) ? _3500 : want);\n    int n = _3514;\n    float2 _3526 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3538 = int2(clamp(floor(_3526 * float(_3514)), 0.0f.xx, float(_3514 - 1).xx));\n    int2 page = _3538;\n    int _3556 = (((((_3511 * _3511) - (_3514 * _3514)) * 4) / 3) + (_3538.y * _3514)) + _3538.x;\n    int param = int(face.x + 0.5f) + (_3556 >> 2);\n    float4 _3566 = fa_light_texel(param);\n    int _3569 = _3556 & 3;\n    float _3573;\n    if (_3569 == 0)\n    {\n        _3573 = _3566.x;\n    }\n    else\n    {\n        float _3581;\n        if (_3569 == 1)\n        {\n            _3581 = _3566.y;\n        }\n        else\n        {\n            float _3589;\n            if (_3569 == 2)\n            {\n                _3589 = _3566.z;\n            }\n            else\n            {\n                _3589 = _3566.w;\n            }\n            _3581 = _3589;\n        }\n        _3573 = _3581;\n    }\n    if (_3573 < 0.5f)\n    {\n        return -1;\n    }\n    int _3608 = int(_3573 + 0.5f);\n    int _3612 = (_3608 >> 14) & 15;\n    int _3614 = 32 >> _3612;\n    n = _3614;\n    float _3617 = float(_3614);\n    page = int2(clamp(floor(_3526 * _3617), 0.0f.xx, float(_3614 - 1).xx));\n    int _3629 = (_3608 & 16383) - 1;\n    int _3634 = int(_2666_fa_vsm_az.w + 0.5f);\n    float _3645 = ((2.0f * face.z) * q.z) / (_3617 * 128.0f);\n    float _3650;\n    if (biases.y > 0.0f)\n    {\n        _3650 = biases.y;\n    }\n    else\n    {\n        _3650 = 1.5f * _3645;\n    }\n    float3 _3664 = q + (dq * _3650);\n    float _3672 = _3664.z;\n    int _3692 = _3629 / _3634;\n    float2 _3702 = float2(float(_3629 - (_3692 * _3634)), float(_3692)) * 136.0f;\n    uv = ((_3702 + 4.0f.xx) + clamp(((((_3664.xy / ((2.0f * face.z) * max(_3672, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2666_fa_vsm_atlas.xy;\n    rect = float4((_3702 + 0.5f.xx) / _2666_fa_vsm_atlas.xy, (_3702 + 135.5f.xx) / _2666_fa_vsm_atlas.xy);\n    float _3732;\n    if (biases.x > 0.0f)\n    {\n        _3732 = biases.x;\n    }\n    else\n    {\n        _3732 = 1.5f * _3645;\n    }\n    z = float4(_3672 - (_3732 * (1.0f + (0.5f * biases.z))), _3645, (_3645 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3608 >> 18);\n    return _3612;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3766 = _970_fa_pbr.z < 0.5f;\n    bool _3773;\n    if (!_3766)\n    {\n        _3773 = _2666_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3773 = _3766;\n    }\n    if (_3773)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2666_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3786 = fa_light_texel(param);\n    float _3787 = _3786.x;\n    if (_3787 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3796 = int(_3787 + 0.5f);\n    int param_1 = _3796;\n    float4 _3800 = fa_light_texel(param_1);\n    int param_2 = _3796 + 1;\n    float4 _3805 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3808 = _3800.y;\n    if (_3808 > 0.0f)\n    {\n        float _3825 = 1.0f - smoothstep(0.75f * _3808, _3808, length(world - _2666_fa_shadow_eye.xyz));\n        fade = _3825;\n        if (_3825 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3833 = _3800.x;\n    bool _3834 = _3833 > 2.5f;\n    int face = 0;\n    bool _3838 = _3833 > 3.5f;\n    bool _3850;\n    if (!_3838)\n    {\n        bool _3843 = !_3834;\n        bool _3849;\n        if (_3843)\n        {\n            _3849 = _3833 > 1.5f;\n        }\n        else\n        {\n            _3849 = _3843;\n        }\n        _3850 = _3849;\n    }\n    else\n    {\n        _3850 = _3838;\n    }\n    if (_3850)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3864 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3870 = sqrt(1.0f - (_3864 * _3864));\n    int _3875 = int(_3800.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3834)\n    {\n        int param_4 = _3796 + 2;\n        float4 _3894 = fa_light_texel(param_4);\n        int param_5 = (_3796 + 3) + face;\n        float4 _3901 = fa_light_texel(param_5);\n        if (_3901.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3912 = world - lpos;\n        float3 axis;\n        if (_3838)\n        {\n            int param_6 = face;\n            float3 param_7 = _3912;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3870;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3796 + 4;\n            float3 _3942 = fa_light_texel(param_12).xyz;\n            int param_13 = _3796 + 5;\n            float3 _3948 = fa_light_texel(param_13).xyz;\n            int param_14 = _3796 + 6;\n            float3 _3954 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3912, _3942), dot(_3912, _3948), dot(_3912, _3954));\n            float3 _3974 = float3(dot(n, _3942), dot(n, _3948), dot(n, _3954));\n            axis = _3974;\n            dq = _3974 * _3870;\n        }\n        planes = _3894.xy;\n        bool _3984 = q.z < _3894.x;\n        bool _3993;\n        if (!_3984)\n        {\n            _3993 = q.z > planes.y;\n        }\n        else\n        {\n            _3993 = _3984;\n        }\n        bool _4006;\n        if (!_3993)\n        {\n            _4006 = abs(q.x) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4006 = _3993;\n        }\n        bool _4019;\n        if (!_4006)\n        {\n            _4019 = abs(q.y) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4019 = _4006;\n        }\n        if (_4019)\n        {\n            return 1.0f;\n        }\n        float _4026 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3805.xy, min(sqrt(1.0f - (_4026 * _4026)) / max(abs(dot(n, _3912)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3901.xy, _3894.w, 0.0f);\n        int _4099 = clamp(int(floor(log2(max(max((_2666_fa_vsm_sel.x * dot(world - _2666_fa_shadow_eye.xyz, _2666_fa_shadow_fwd.xyz)) + _2666_fa_vsm_sel.y, 0.0f) / max(_3894.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3805.z)), int(_3901.z + 0.5f), 5);\n        own = _4099;\n        bool _4104 = (_3875 == 2) && (_4099 < 5);\n        wide = _4104;\n        tries = _4104 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4113 = (_3796 + 2) + (face * 6);\n        int param_15 = _4113;\n        int param_16 = _4113 + 1;\n        int param_17 = _4113 + 3;\n        float4 _4127 = fa_light_texel(param_17);\n        int param_18 = _4113 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4113 + 5;\n        float4 _4136 = fa_light_texel(param_19);\n        float _4148 = _4136.x * max(dot(_4127, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4165 = clamp(dot(n, _4127.xyz), -1.0f, 1.0f);\n        float _4184 = min(sqrt(1.0f - (_4165 * _4165)) / max(abs(dot(n, world - lpos)) / max(dot(_4127, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4187 = _3805.y;\n        float _4189;\n        if (_4187 > 0.0f)\n        {\n            _4189 = _4187;\n        }\n        else\n        {\n            _4189 = 1.5f * _4148;\n        }\n        float4 _4209 = float4(world + (n * (_4189 * _3870)), 1.0f);\n        float _4213 = dot(_4127, _4209);\n        if (_4213 < _4136.y)\n        {\n            return 1.0f;\n        }\n        float2 _4230 = float2(dot(fa_light_texel(param_15), _4209), dot(fa_light_texel(param_16), _4209)) / _4213.xx;\n        uv = _4230;\n        bool _4235 = _4230.x < rect.x;\n        bool _4244;\n        if (!_4235)\n        {\n            _4244 = uv.x > rect.z;\n        }\n        else\n        {\n            _4244 = _4235;\n        }\n        bool _4253;\n        if (!_4244)\n        {\n            _4253 = uv.y < rect.y;\n        }\n        else\n        {\n            _4253 = _4244;\n        }\n        bool _4262;\n        if (!_4253)\n        {\n            _4262 = uv.y > rect.w;\n        }\n        else\n        {\n            _4262 = _4253;\n        }\n        if (_4262)\n        {\n            return 1.0f;\n        }\n        float _4268 = _3805.x;\n        float _4270;\n        if (_4268 > 0.0f)\n        {\n            _4270 = _4268;\n        }\n        else\n        {\n            _4270 = 1.5f * _4148;\n        }\n        z = float4(_4213 - (_4270 * (1.0f + (0.5f * _4184))), _4148, (_4148 * min(_4184, 3.0f)) * 0.5f, 0.0f);\n        planes = _4136.yz;\n    }\n    float s = -1.0f;\n    int _4310;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4342;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3834)\n        {\n            if (wide)\n            {\n                _4310 = min((own + 2), 5);\n            }\n            else\n            {\n                _4310 = own;\n            }\n            int param_20 = _4310;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4331 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4331;\n            if (_4331 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4342 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4342 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3875;\n        float param_37 = _3800.w;\n        float param_38 = _4342;\n        float _4385 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4385 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4385;\n        if (_3834)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4405;\n    if (s < 0.0f)\n    {\n        _4405 = 1.0f;\n    }\n    else\n    {\n        _4405 = lerp(1.0f, s, fade);\n    }\n    return _4405;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5687 = _970_fa_ct_b.w > 0.5f;\n    bool _5693;\n    if (_5687)\n    {\n        _5693 = _970_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5693 = _5687;\n    }\n    bool _5699;\n    if (_5693)\n    {\n        _5699 = _2666_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5699 = _5693;\n    }\n    if (_5699)\n    {\n        int param = (int(_2666_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5711 = fa_light_texel(param);\n        float _5712 = _5711.z;\n        if (_5712 > 0.5f)\n        {\n            traced = true;\n            float _5725 = dot(_970_fa_ct_fwd.xyz, world) + _970_fa_ct_fwd.w;\n            float _5730 = fa_rt_slope;\n            float _5731 = ((0.00200000009499490261077880859375f * _5725) + 0.00999999977648258209228515625f) + _5730;\n            float4 _5737 = float4(world, 1.0f);\n            float _5742 = dot(_970_fa_ct_vpw, _5737);\n            if (_5742 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5759 = float2(dot(_970_fa_ct_vpx, _5737), dot(_970_fa_ct_vpy, _5737)) / _5742.xx;\n                float _5764 = (_5759.x * 0.5f) + 0.5f;\n                float _5768;\n                if (_970_fa_ct_a.y > 0.5f)\n                {\n                    _5768 = (_5759.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5768 = 0.5f - (_5759.y * 0.5f);\n                }\n                bool _5784 = _5764 >= 0.0f;\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5764 < 1.0f;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5768 >= 0.0f;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                bool _5802;\n                if (_5796)\n                {\n                    _5802 = _5768 < 1.0f;\n                }\n                else\n                {\n                    _5802 = _5796;\n                }\n                if (_5802)\n                {\n                    int2 _5809 = int2(_970_fa_ct_a.zw);\n                    int2 _5820 = clamp(int2(float2(_5764, _5768) * _970_fa_ct_a.zw), int2(0, 0), _5809 - int2(1, 1));\n                    bool _5823 = _5712 < 1.5f;\n                    float _5824;\n                    if (_5823)\n                    {\n                        _5824 = 1.0f;\n                    }\n                    else\n                    {\n                        _5824 = (_5712 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5838 = fa_screen_tex.Load(int3(_5820, 0));\n                    bool _5841 = _5838.w > 0.5f;\n                    bool _5851;\n                    if (_5841)\n                    {\n                        _5851 = abs(_5725 - _5838.x) <= _5731;\n                    }\n                    else\n                    {\n                        _5851 = _5841;\n                    }\n                    if (_5851)\n                    {\n                        best = mod(floor(_5838.z / _5824), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5820;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5820 + int2(-1, -1);\n                        int2 param_2 = _5809;\n                        float param_3 = _5725;\n                        float param_4 = _5731;\n                        float param_5 = _5824;\n                        float param_6 = best;\n                        float _5876 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5876;\n                        int2 param_7 = _5820 + int2(0, -1);\n                        int2 param_8 = _5809;\n                        float param_9 = _5725;\n                        float param_10 = _5731;\n                        float param_11 = _5824;\n                        float param_12 = _5876;\n                        float _5890 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5890;\n                        int2 param_13 = _5820 + int2(1, -1);\n                        int2 param_14 = _5809;\n                        float param_15 = _5725;\n                        float param_16 = _5731;\n                        float param_17 = _5824;\n                        float param_18 = _5890;\n                        float _5904 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5904;\n                        int2 param_19 = _5820 + int2(-1, 0);\n                        int2 param_20 = _5809;\n                        float param_21 = _5725;\n                        float param_22 = _5731;\n                        float param_23 = _5824;\n                        float param_24 = _5904;\n                        float _5918 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5918;\n                        int2 param_25 = _5820 + int2(1, 0);\n                        int2 param_26 = _5809;\n                        float param_27 = _5725;\n                        float param_28 = _5731;\n                        float param_29 = _5824;\n                        float param_30 = _5918;\n                        float _5932 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5932;\n                        int2 param_31 = _5820 + int2(-1, 1);\n                        int2 param_32 = _5809;\n                        float param_33 = _5725;\n                        float param_34 = _5731;\n                        float param_35 = _5824;\n                        float param_36 = _5932;\n                        float _5946 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5946;\n                        int2 param_37 = _5820 + int2(0, 1);\n                        int2 param_38 = _5809;\n                        float param_39 = _5725;\n                        float param_40 = _5731;\n                        float param_41 = _5824;\n                        float param_42 = _5946;\n                        float _5960 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5960;\n                        int2 param_43 = _5820 + int2(1, 1);\n                        int2 param_44 = _5809;\n                        float param_45 = _5725;\n                        float param_46 = _5731;\n                        float param_47 = _5824;\n                        float param_48 = _5960;\n                        float _5974 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5974;\n                    }\n                    if ((_970_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5993 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5809.x, 0), 0));\n                        float _5997;\n                        if (_5823)\n                        {\n                            _5997 = _5993.y;\n                        }\n                        else\n                        {\n                            float _6005;\n                            if (_5712 < 2.5f)\n                            {\n                                _6005 = _5993.z;\n                            }\n                            else\n                            {\n                                _6005 = _5993.w;\n                            }\n                            _5997 = _6005;\n                        }\n                        if (_5997 < 16777214.0f)\n                        {\n                            float param_49 = _5997;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _6024 = !traced;\n    bool _6031;\n    if (!_6024)\n    {\n        _6031 = _970_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6031 = _6024;\n    }\n    if (_6031)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6044 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6044;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8175 = _970_fa_ct_a.x < 0.5f;\n    bool _8182;\n    if (!_8175)\n    {\n        _8182 = _2666_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8182 = _8175;\n    }\n    if (_8182)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2666_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8195 = fa_light_texel(param);\n    float _8196 = _8195.y;\n    float len = _8196;\n    if (_8196 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8206 = _970_fa_stereo_px.x > 0.0f;\n    bool _8214;\n    if (_8206)\n    {\n        _8214 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _8214 = _8206;\n    }\n    float4 _8215;\n    if (_8214)\n    {\n        _8215 = _970_fa_camera_pos_r;\n    }\n    else\n    {\n        _8215 = _970_fa_camera_pos;\n    }\n    float _8226 = length(world - _8215.xyz);\n    float _8235 = 1.0f - smoothstep(0.5f * _970_fa_ct_b.x, _970_fa_ct_b.x, _8226);\n    if (_8235 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8241 = len;\n    float _8244 = min(_8241, 0.89999997615814208984375f * dist);\n    len = _8244;\n    float _8249 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8226);\n    float _8254 = _8249 + (0.5f * _8244);\n    float3 _8260 = world + (gn * _8249);\n    float _8262 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8323;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8277 = (float(k) + _8262) * 0.083333335816860198974609375f;\n        float3 _8285 = _8260 + (l * (_8277 * len));\n        float4 _8291 = float4(_8285, 1.0f);\n        float _8296 = dot(_970_fa_ct_vpw, _8291);\n        if (_8296 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8314 = float2(dot(_970_fa_ct_vpx, _8291), dot(_970_fa_ct_vpy, _8291)) / _8296.xx;\n        float _8318 = _8314.x * 0.5f;\n        float _8319 = _8318 + 0.5f;\n        if (_970_fa_ct_a.y > 0.5f)\n        {\n            _8323 = (_8314.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8323 = 0.5f - (_8314.y * 0.5f);\n        }\n        bool _8339 = _8319 < 0.0f;\n        bool _8346;\n        if (!_8339)\n        {\n            _8346 = _8319 >= 1.0f;\n        }\n        else\n        {\n            _8346 = _8339;\n        }\n        bool _8353;\n        if (!_8346)\n        {\n            _8353 = _8323 < 0.0f;\n        }\n        else\n        {\n            _8353 = _8346;\n        }\n        bool _8360;\n        if (!_8353)\n        {\n            _8360 = _8323 >= 1.0f;\n        }\n        else\n        {\n            _8360 = _8353;\n        }\n        if (_8360)\n        {\n            break;\n        }\n        float4 _8384 = fa_screen_tex.Load(int3(clamp(int2(float2(_8319, _8323) * _970_fa_ct_a.zw), int2(0, 0), int2(_970_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8384.w < 0.5f)\n        {\n            continue;\n        }\n        float _8402 = (dot(_970_fa_ct_fwd.xyz, _8285) + _970_fa_ct_fwd.w) - _8384.x;\n        if ((_8402 > _8249) && (_8402 < _8254))\n        {\n            occ = max(occ, (1.0f - (_8277 * _8277)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8319, 0.5f - _8318), min(_8323, 1.0f - _8323))));\n        }\n    }\n    return 1.0f - (occ * _8235);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9100 = fa_baked_keep(param);\n    if (_9100 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _16617 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _16617;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9126 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _16619 = _9126.color;\n    float _16620 = _9126.attenuation;\n    float _16621 = _9126.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9130 = shadow_always || fa_light_is_area;\n    bool _9137;\n    if (!_9130)\n    {\n        _9137 = _2666_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9137 = _9130;\n    }\n    bool _9146;\n    if (!_9137)\n    {\n        _9146 = dot(seen, _9126.direction) > 0.0f;\n    }\n    else\n    {\n        _9146 = _9137;\n    }\n    bool _9155;\n    if (!_9146)\n    {\n        _9155 = dot(coat, _9126.direction) > 0.0f;\n    }\n    else\n    {\n        _9155 = _9146;\n    }\n    bool _9162;\n    if (_9155)\n    {\n        _9162 = _9126.type == 0;\n    }\n    else\n    {\n        _9162 = _9155;\n    }\n    if (_9162 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9126.direction;\n        float _9173 = fa_shadow_factor(param_5, param_6);\n        _16621 = _9173;\n        _16619 = (_16619 * _9173) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9190;\n        if (_9155)\n        {\n            _9190 = _9126.type != 0;\n        }\n        else\n        {\n            _9190 = _9155;\n        }\n        bool _9196;\n        if (_9190)\n        {\n            _9196 = _16620 > 0.0f;\n        }\n        else\n        {\n            _9196 = _9190;\n        }\n        if (_9196)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9126.direction;\n            float _9215 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _16621 = _9215;\n            _16619 = (_16619 * _9215) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9234;\n    if (_9155)\n    {\n        _9234 = _970_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9234 = _9155;\n    }\n    bool _9240;\n    if (_9234)\n    {\n        _9240 = _16620 > 0.0f;\n    }\n    else\n    {\n        _9240 = _9234;\n    }\n    if (_9240)\n    {\n        float _9247;\n        if (_9126.type == 0)\n        {\n            _9247 = 1000000000.0f;\n        }\n        else\n        {\n            _9247 = _9126._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9126.direction;\n        float param_18 = _9247;\n        float _9265 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _16621 *= _9265;\n        _16619 *= _9265;\n    }\n    float _9278 = _16620;\n    float _9279 = _9278 * _9100;\n    _16620 = _9279;\n    float3 _9283 = _16619;\n    float3 _9284 = _9283 * _9100;\n    _16619 = _9284;\n    LightSample _16636 = { _9126.direction, _9284, _9279, _16621, _9126._distance, _9126.type };\n    return _16636;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9355 = v - (n * dot(v, n));\n    float3 t = _9355;\n    float _9359 = dot(_9355, _9355);\n    float l2 = _9359;\n    if (_9359 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9369;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9369 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9369 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9369;\n        l2 = dot(_9369, _9369);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9756;\n    if ((j == 0) || (j == 7))\n    {\n        _9756 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9766;\n        if ((j == 3) || (j == 4))\n        {\n            _9766 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9766 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9756 = _9766;\n    }\n    float _9787;\n    if ((j == 1) || (j == 2))\n    {\n        _9787 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9796;\n        if ((j == 5) || (j == 6))\n        {\n            _9796 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9796 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9787 = _9796;\n    }\n    return (pc + (ex * _9756)) + (ey * _9787);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9404 = dot(a, a);\n    float _9408 = dot(b, b);\n    if ((_9404 < 1.0000000195414813782625560981111e-24f) || (_9408 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9422 = a * rsqrt(_9404);\n    float3 _9427 = b * rsqrt(_9408);\n    float _9431 = dot(_9422, _9427);\n    float _9434 = abs(_9431);\n    float g = (((((((((((0.0416471660137176513671875f * _9434) - 0.1924748718738555908203125f) * _9434) + 0.4179156124591827392578125f) * _9434) - 0.616057217121124267578125f) * _9434) + 0.777722418308258056640625f) * _9434) - 0.999542415142059326171875f) * _9434) + 1.570791721343994140625f;\n    if (_9431 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9431 * _9431), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9422, _9427) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9491 = a.z > 0.0f;\n    bool _9495 = b.z > 0.0f;\n    if (_9491 && _9495)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9491 != _9495)\n        {\n            float3 _9530 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9530.z = 0.0f;\n            if (_9491)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9530;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9530;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9530;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9530;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9579 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9605 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9631 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9657 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9579;\n    float3 param_1 = _9605;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9605;\n    float3 param_7 = _9631;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9631;\n    float3 param_13 = _9657;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9657;\n    float3 param_19 = _9579;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9825 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9843;\n    for (int k = 0; k < (2 * _9825); k++)\n    {\n        bool _9840 = k >= _9825;\n        if (_9840)\n        {\n            _9843 = k - _9825;\n        }\n        else\n        {\n            _9843 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9825 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9889 = 2 * _9843;\n            int param_4 = _9889 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9889 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9889 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9926 = _9840.xxxx;\n        float4 param_16 = float4(_9926.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9926.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9926.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9926.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9937 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9840)\n        {\n            float2 _16956 = sum;\n            _16956.y = _16956.y + _9937;\n            sum = _16956;\n        }\n        else\n        {\n            float2 _16959 = sum;\n            _16959.x = _16959.x + _9937;\n            sum = _16959;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9961 = fa_light_base(param);\n    int param_1 = _9961;\n    int param_2 = _9961 + 1;\n    int param_3 = _9961 + 2;\n    int param_4 = _9961 + 4;\n    float4 _9983 = fa_light_texel(param_4);\n    int param_5 = _9961 + 5;\n    float4 _9988 = fa_light_texel(param_5);\n    int param_6 = _9961 + 6;\n    float4 _9993 = fa_light_texel(param_6);\n    float _9994 = _9993.w;\n    float3 _9999 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10001 = _9994 < 1.5f;\n    bool _10008;\n    if (_10001)\n    {\n        _10008 = dot(normalize(fa_light_texel(param_3).xyz), _9999) >= 0.0f;\n    }\n    else\n    {\n        _10008 = _10001;\n    }\n    if (_10008)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10017 = (_9994 > 0.5f) && _10001;\n    float _10021 = _10017 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10024 = _9983.xyz;\n    float _10026 = _9983.w;\n    float3 _10032 = _9988.xyz;\n    float _10034 = _9988.w;\n    float3 up = _10032 * (_10034 * _10021);\n    float _10040;\n    if (_10017)\n    {\n        _10040 = (3.1415927410125732421875f * _10026) * _10026;\n    }\n    else\n    {\n        _10040 = (4.0f * _10026) * _10034;\n    }\n    if (_9994 > 1.5f)\n    {\n        float3 _10066 = cross(_10024, -_9999);\n        float3 perp = _10066;\n        float _10070 = dot(_10066, _10066);\n        float3 _10073;\n        if (_10070 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10073 = perp * rsqrt(_10070);\n        }\n        else\n        {\n            _10073 = _10032;\n        }\n        perp = _10073;\n        up = _10073 * _10034;\n    }\n    float _10094 = max(_10040, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10104 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10104;\n    float3 param_10 = n;\n    float3 param_11 = _9999;\n    float3 param_12 = _10104;\n    float3 param_13 = n;\n    float3 param_14 = _10024 * (_10026 * _10021);\n    float3 param_15 = _10104;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10135 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10135;\n    float2 param_21 = _10135 + float2(64.0f, 0.0f);\n    float4 _10145 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9994;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10157 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10157.x) + (((f0 * _10145.x) + ((f90.xxx - f0) * _10145.y)) * _10157.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9999, _9999)) + _10094) / _10094) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7786 = 1.0f / alpha;\n    return ((2.0f + _7786) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7786)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7821 = max(dot(L.nc, l), 0.0f);\n    float _7827 = max(dot(L.nc, h), 0.0f);\n    float _7836 = ((_7827 * _7827) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7836) * _7836)) * (0.5f / max(lerp((2.0f * _7821) * L.coat_ndv, _7821 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7821)) * _7821;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10194;\n    if (L.sheen_on)\n    {\n        _10194 = L.sheen_scale;\n    }\n    else\n    {\n        _10194 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10194);\n    float3 _10207 = normalize(l + v);\n    int param = li;\n    float3 _10218 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10227 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10207), 0.0f);\n        float param_3 = _10227;\n        float param_4 = ndv;\n        result += ((L.sheen * _10218) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10227)) * _10227) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10207;\n        float param_8 = max(dot(v, _10207), 0.0f);\n        result += (_10218 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7689 = tdh / at;\n    float _7693 = bdh / ab;\n    float _7705 = ((_7689 * _7689) + (_7693 * _7693)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7705) * _7705);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7889 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7893 = max(_7889 * 0.25f, 1.0f);\n    float _7915 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7919 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7915) * pow(sqrt(max(1.0f - (_7915 * _7915), 0.0f)), _7889)) * (_7889 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7919) * pow(sqrt(max(1.0f - (_7919 * _7919), 0.0f)), _7893)) * (_7893 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7966 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7979 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8045 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8045) * _8045);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7979 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7966);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7979;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7979 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7966, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7966));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5345 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5352 = fa_screen_tex.Load(int3(_5345, 0));\n    float _5358 = abs(d - _5352.x);\n    if ((_5352.w > 0.5f) && (_5358 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5358;\n        fa_rt_many_px = _5345;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5375 = float4(world, 1.0f);\n    float2 _5394 = float2(dot(_970_fa_ct_vpx, _5375), dot(_970_fa_ct_vpy, _5375)) / max(dot(_970_fa_ct_vpw, _5375), 9.9999997473787516355514526367188e-05f).xx;\n    float _5403;\n    if (_970_fa_ct_a.y > 0.5f)\n    {\n        _5403 = (_5394.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5403 = 0.5f - (_5394.y * 0.5f);\n    }\n    int2 _5421 = int2(_970_fa_ct_a.zw);\n    int2 _5432 = clamp(int2(float2((_5394.x * 0.5f) + 0.5f, _5403) * _970_fa_ct_a.zw), int2(0, 0), _5421 - int2(1, 1));\n    float _5441 = dot(_970_fa_ct_fwd.xyz, world) + _970_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5432;\n    int2 param_1 = _5421;\n    float param_2 = _5441;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5441)))\n    {\n        int2 param_3 = _5432 + int2(-1, 0);\n        int2 param_4 = _5421;\n        float param_5 = _5441;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5432 + int2(1, 0);\n        int2 param_7 = _5421;\n        float param_8 = _5441;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5432 + int2(0, -1);\n        int2 param_10 = _5421;\n        float param_11 = _5441;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5432 + int2(0, 1);\n        int2 param_13 = _5421;\n        float param_14 = _5441;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5432 + int2(-1, -1);\n        int2 param_16 = _5421;\n        float param_17 = _5441;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5432 + int2(1, -1);\n        int2 param_19 = _5421;\n        float param_20 = _5441;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5432 + int2(-1, 1);\n        int2 param_22 = _5421;\n        float param_23 = _5441;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5432 + int2(1, 1);\n        int2 param_25 = _5421;\n        float param_26 = _5441;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5432 + int2(-2, 0);\n        int2 param_28 = _5421;\n        float param_29 = _5441;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5432 + int2(2, 0);\n        int2 param_31 = _5421;\n        float param_32 = _5441;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5432 + int2(0, -2);\n        int2 param_34 = _5421;\n        float param_35 = _5441;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5432 + int2(0, 2);\n        int2 param_37 = _5421;\n        float param_38 = _5441;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5432 + int2(-2, -2);\n        int2 param_40 = _5421;\n        float param_41 = _5441;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5432 + int2(2, -2);\n        int2 param_43 = _5421;\n        float param_44 = _5441;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5432 + int2(-2, 2);\n        int2 param_46 = _5421;\n        float param_47 = _5441;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5432 + int2(2, 2);\n        int2 param_49 = _5421;\n        float param_50 = _5441;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5432 + int2(-3, 0);\n        int2 param_52 = _5421;\n        float param_53 = _5441;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5432 + int2(3, 0);\n        int2 param_55 = _5421;\n        float param_56 = _5441;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5432 + int2(0, -3);\n        int2 param_58 = _5421;\n        float param_59 = _5441;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5432 + int2(0, 3);\n        int2 param_61 = _5421;\n        float param_62 = _5441;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5655 = _5421.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5655, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5655, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6954 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6957 = _6954.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6957 * _6957, exp2((-9.27999973297119140625f) * ndv)) * _6957) + _6954.y)) + _6954.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6389 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6396 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6403 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6409 = dot(bx.xyz, d);\n    float _6413 = dot(by.xyz, d);\n    float _6417 = dot(bz.xyz, d);\n    float _6423;\n    if (_6409 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6423 = (1.0f - _6389) / _6409;\n    }\n    else\n    {\n        float _6437;\n        if (_6409 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6437 = ((-1.0f) - _6389) / _6409;\n        }\n        else\n        {\n            _6437 = 1000000015047466219876688855040.0f;\n        }\n        _6423 = _6437;\n    }\n    float tx = _6423;\n    float _6454;\n    if (_6413 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6454 = (1.0f - _6396) / _6413;\n    }\n    else\n    {\n        float _6467;\n        if (_6413 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6467 = ((-1.0f) - _6396) / _6413;\n        }\n        else\n        {\n            _6467 = 1000000015047466219876688855040.0f;\n        }\n        _6454 = _6467;\n    }\n    float ty = _6454;\n    float _6483;\n    if (_6417 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6483 = (1.0f - _6403) / _6417;\n    }\n    else\n    {\n        float _6496;\n        if (_6417 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6496 = ((-1.0f) - _6403) / _6417;\n        }\n        else\n        {\n            _6496 = 1000000015047466219876688855040.0f;\n        }\n        _6483 = _6496;\n    }\n    float _6508 = tx;\n    float _6511 = (_6508 > 0.0f) ? _6508 : 1000000015047466219876688855040.0f;\n    tx = _6511;\n    float _6512 = ty;\n    float _6515 = (_6512 > 0.0f) ? _6512 : 1000000015047466219876688855040.0f;\n    ty = _6515;\n    float _6525 = min(_6511, min(_6515, (_6483 > 0.0f) ? _6483 : 1000000015047466219876688855040.0f));\n    if (_6525 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6541 = (fa_world_pos + (d * _6525)) - posw.xyz;\n    float3 _6546;\n    if (dot(_6541, _6541) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6546 = normalize(_6541);\n    }\n    else\n    {\n        _6546 = d;\n    }\n    return _6546;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6222;\n    if (lv == 0)\n    {\n        _6222 = 0.0f;\n    }\n    else\n    {\n        _6222 = res + 2.0f;\n    }\n    float _6232;\n    if (lv == 0)\n    {\n        _6232 = 0.0f;\n    }\n    else\n    {\n        _6232 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6222, _6232)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6278;\n    if (res > 64.5f)\n    {\n        _6278 = 5.0f;\n    }\n    else\n    {\n        _6278 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6293 = clamp(rough, 0.0f, 1.0f) * (_6278 - 1.0f);\n    int _6300 = int(min(floor(_6293), _6278 - 2.0f));\n    float _6305 = _6293 - float(_6300);\n    float3 param = d;\n    float2 _6309 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6300;\n    float2 param_4 = _6309;\n    float3 _6319 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6305 < 0.00200000009499490261077880859375f)\n    {\n        return _6319;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6300 + 1;\n    float2 param_8 = _6309;\n    return lerp(_6319, fa_probe_level(param_5, param_6, param_7, param_8), _6305.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6572 = (1.0f - _970_fa_rpa_tile.w) - _970_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6576 = _6572 > 0.0005000000237487256526947021484375f;\n    bool _6582;\n    if (_6576)\n    {\n        _6582 = _970_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6582 = _6576;\n    }\n    if (_6582)\n    {\n        float _6588 = rough * rough;\n        float _6617 = 0.60000002384185791015625f * _6588;\n        outc = lerp(lerp(_970_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_970_fa_env_horizon.xyz, _970_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6588)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6617, 0.0500000007450580596923828125f + _6617, d.y).xxx), ((_970_fa_env_sky.xyz + _970_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6588 * 0.60000002384185791015625f).xxx) * _6572;\n    }\n    float4 _6681;\n    float4 _6702;\n    float4 _6716;\n    float4 _6730;\n    float4 _6744;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _970_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6572;\n        bool _6671;\n        if (_6576)\n        {\n            _6671 = _970_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6671 = _6576;\n        }\n        bool run = _6671;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6681 = _970_fa_rpa_tile;\n            }\n            else\n            {\n                _6681 = _970_fa_rpb_tile;\n            }\n            origin = _6681.xy;\n            res = _6681.z;\n            wgt = _6681.w;\n            run = _6681.w > 0.0f;\n            if (t == 1)\n            {\n                _6702 = _970_fa_rpa_pos;\n            }\n            else\n            {\n                _6702 = _970_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6716 = _970_fa_rpa_bx;\n            }\n            else\n            {\n                _6716 = _970_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6730 = _970_fa_rpa_by;\n            }\n            else\n            {\n                _6730 = _970_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6744 = _970_fa_rpa_bz;\n            }\n            else\n            {\n                _6744 = _970_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6702;\n                float4 param_2 = _6716;\n                float4 param_3 = _6730;\n                float4 param_4 = _6744;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7509 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7509, _7509) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7509), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7537;\n            if (L.aniso >= 0.0f)\n            {\n                _7537 = L.b;\n            }\n            else\n            {\n                _7537 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7537, v), _7537), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7568 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7568.x) + (L.f90.xxx * _7568.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7638 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7638.x) + _7638.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14157 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14157 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14157);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_970_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_970_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8505 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8509 = fa_xm_origin(param_1);\n    float2 _8515 = (uv * _8505) - 0.5f.xx;\n    float2 _8518 = frac(_8515);\n    float2 _8521 = floor(_8515);\n    float2 param_2 = _8505;\n    float2 param_3 = _8509;\n    float2 param_4 = _8521;\n    float2 param_5 = _8505;\n    float2 param_6 = _8509;\n    float2 param_7 = _8521 + float2(1.0f, 0.0f);\n    float2 param_8 = _8505;\n    float2 param_9 = _8509;\n    float2 param_10 = _8521 + float2(0.0f, 1.0f);\n    float2 param_11 = _8505;\n    float2 param_12 = _8509;\n    float2 param_13 = _8521 + 1.0f.xx;\n    float3 _8563 = _8518.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8563), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8563), _8518.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8582 = max(_970_fa_tr_b.w - 1.0f, 0.0f);\n    float _8586 = clamp(lod, 0.0f, _8582);\n    int _8590 = int(floor(_8586));\n    int param = _8590;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8600 = float(_8590);\n    float _8601 = _8586 - _8600;\n    bool _8603 = _8601 > 0.001000000047497451305389404296875f;\n    bool _8610;\n    if (_8603)\n    {\n        _8610 = _8600 < _8582;\n    }\n    else\n    {\n        _8610 = _8603;\n    }\n    if (_8610)\n    {\n        int param_2 = _8590 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8601.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8636 = fa_env_brdf(param, param_1);\n    float3 _8660 = ((1.0f.xxx - clamp((f0 * _8636.x) + (f90.xxx * _8636.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8660;\n    float _8666 = max(s.thickness, 0.0f);\n    bool _8671 = _8666 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8671)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8666);\n    }\n    bool _8696 = _970_fa_tr_a.w > 1.5f;\n    bool _8702;\n    if (_8696)\n    {\n        _8702 = _970_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8702 = _8696;\n    }\n    bool _8709;\n    if (!_8702)\n    {\n        _8709 = _970_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8709 = _8702;\n    }\n    if (_8709)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8724 = float4(fa_world_pos, 1.0f);\n    float _8729 = dot(_970_fa_ct_vpw, _8724);\n    float2 uv0 = 0.5f.xx;\n    if (_8729 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8747 = float2(dot(_970_fa_ct_vpx, _8724), dot(_970_fa_ct_vpy, _8724)) / _8729.xx;\n        float _8755;\n        if (_970_fa_ct_a.y > 0.5f)\n        {\n            _8755 = (_8747.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8755 = 0.5f - (_8747.y * 0.5f);\n        }\n        uv0 = float2((_8747.x * 0.5f) + 0.5f, _8755);\n    }\n    if (_970_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8776 = fa_xm_size(param_2);\n        float2 _8784 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8776);\n        if (fa_screen_tex.Load(int3(int2(_8784), 0)).w > 0.5f)\n        {\n            int _8804 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8826 = abs(dx) > _8804;\n                    bool _8834;\n                    if (!_8826)\n                    {\n                        _8834 = abs(dy) > _8804;\n                    }\n                    else\n                    {\n                        _8834 = _8826;\n                    }\n                    if (_8834)\n                    {\n                        continue;\n                    }\n                    float4 _8855 = fa_screen_tex.Load(int3(int2(clamp(_8784 + float2(float(dx), float(dy)), 0.0f.xx, _8776 - 1.0f.xx)), 0));\n                    if (_8855.w > 0.5f)\n                    {\n                        acc += _8855.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8660 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8671)\n    {\n        float4 _8903 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8666), 1.0f);\n        float _8908 = dot(_970_fa_ct_vpw, _8903);\n        uv = 0.5f.xx;\n        if (_8908 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8925 = float2(dot(_970_fa_ct_vpx, _8903), dot(_970_fa_ct_vpy, _8903)) / _8908.xx;\n            float _8933;\n            if (_970_fa_ct_a.y > 0.5f)\n            {\n                _8933 = (_8925.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8933 = 0.5f - (_8925.y * 0.5f);\n            }\n            uv = float2((_8925.x * 0.5f) + 0.5f, _8933);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_970_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2666_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2666_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4949 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4952;\n            if (_4949 == 0)\n            {\n                _4952 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4960;\n                if (_4949 == 1)\n                {\n                    _4960 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4968;\n                    if (_4949 == 2)\n                    {\n                        _4968 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4976;\n                        if (_4949 == 3)\n                        {\n                            _4976 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4986 = (_4949 == 4).xxx;\n                            _4976 = float3(_4986.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4986.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4986.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4968 = _4976;\n                    }\n                    _4960 = _4968;\n                }\n                _4952 = _4960;\n            }\n            paint = lerp(_4952, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5008 = int(_2666_fa_shadow_cfg.x + 0.5f);\n    float _5018 = dot(world - _2666_fa_shadow_eye.xyz, _2666_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5021 = _5008 > 0;\n    bool _5030;\n    if (_5021)\n    {\n        int param = _5008 - 1;\n        _5030 = _5018 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5030 = _5021;\n    }\n    if (_5030)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5034 = _5008 > 1;\n        bool _5041;\n        if (_5034)\n        {\n            _5041 = _5018 > _2666_fa_shadow_split.x;\n        }\n        else\n        {\n            _5041 = _5034;\n        }\n        if (_5041)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5045 = _5008 > 2;\n        bool _5052;\n        if (_5045)\n        {\n            _5052 = _5018 > _2666_fa_shadow_split.y;\n        }\n        else\n        {\n            _5052 = _5045;\n        }\n        if (_5052)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5056 = _5008 > 3;\n        bool _5063;\n        if (_5056)\n        {\n            _5063 = _5018 > _2666_fa_shadow_split.z;\n        }\n        else\n        {\n            _5063 = _5056;\n        }\n        if (_5063)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_970_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14209 = int(fa_pv_info.x + 0.5f);\n    float3 _14213;\n    if (_14209 == 0)\n    {\n        _14213 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14220;\n        if (_14209 == 1)\n        {\n            _14220 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14230 = (_14209 == 2).xxx;\n            _14220 = float3(_14230.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14230.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14230.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14213 = _14220;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14213 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10749 = int2(frag) & int2(3, 3);\n    int _10752 = _10749.x;\n    int _10755 = _10749.y;\n    int _10756 = _10755 & 1;\n    int _10769 = _10755 >> 1;\n    return (float((4 * ((2 * ((_10752 & 1) ^ _10756)) + _10756)) + ((2 * ((_10752 >> 1) ^ _10769)) + _10769)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10792 = _970_fa_retro.z > 0.5f;\n    if (_10792)\n    {\n        float3 param = c;\n        float3 _10797 = fa_linear_to_srgb(param);\n        c = _10797;\n    }\n    float _10802 = exp2(_970_fa_retro.x) - 1.0f;\n    float _10807;\n    if (_970_fa_retro.y > 0.5f)\n    {\n        float _10817;\n        if (gl_FragCoord.x >= _970_fa_stereo_px.x)\n        {\n            _10817 = _970_fa_stereo_px.x;\n        }\n        else\n        {\n            _10817 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10817, 0.0f);\n        _10807 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10807 = 0.5f;\n    }\n    c = floor((c * _10802) + _10807.xxx) / _10802.xxx;\n    if (_10792)\n    {\n        float3 param_2 = c;\n        float3 _10847 = fa_srgb_to_linear(param_2);\n        c = _10847;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _16087 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16087 = -_16087;\n    }\n    float2 param = fa_uv;\n    float2 _15116 = fa_retro_uv(param);\n    bool _15123 = _970_fa_stereo_px.x > 0.0f;\n    bool _15131;\n    if (_15123)\n    {\n        _15131 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _15131 = _15123;\n    }\n    float4 _15132;\n    if (_15131)\n    {\n        _15132 = _970_fa_camera_pos_r;\n    }\n    else\n    {\n        _15132 = _970_fa_camera_pos;\n    }\n    float3 _15144 = normalize(_15132.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _16100 = { fa_world_pos, _16087, fa_world_tangent, _15116, fa_vertex_color, _15144, gl_FrontFacing };\n    SurfaceInput param_2 = _16100;\n    Surface _15152 = fa_standard_surface(param_2);\n    float3 _16118 = _15152.albedo;\n    float _16119 = _15152.alpha;\n    float3 _16120 = _15152.normal;\n    float _16121 = _15152.metallic;\n    float _16122 = _15152.roughness;\n    float _16123 = _15152.occlusion;\n    float3 _16124 = _15152.emission;\n    float _16125 = _15152.clearcoat;\n    float _16126 = _15152.clearcoat_roughness;\n    float3 _16127 = _15152.sheen_color;\n    float _16128 = _15152.sheen_roughness;\n    float _16129 = _15152.anisotropy;\n    float _16130 = _15152.anisotropy_rotation;\n    float _16131 = _15152.specular;\n    float _16132 = _15152.ior;\n    float3 _16133 = _15152.specular_color;\n    float _16134 = _15152.transmission;\n    float _16135 = _15152.thickness;\n    float3 _16136 = _15152.attenuation_color;\n    float _16137 = _15152.attenuation_distance;\n    float _16138 = _15152.hair;\n    float _16139 = _15152.hair_shift;\n    float _16140 = _15152.hair_secondary_shift;\n    float3 _16141 = _15152.hair_secondary_color;\n    float _16142 = _15152.hair_wrap;\n    float2 _16143 = _15152.hair_flow;\n    SurfaceInput _16108 = { fa_world_pos, _16087, fa_world_tangent, _15116, fa_vertex_color, _15144, gl_FrontFacing };\n    SurfaceInput param_3 = _16108;\n    Surface param_4 = _15152;\n    surface(param_3, param_4);\n    _16118 = param_4.albedo;\n    _16119 = param_4.alpha;\n    _16120 = param_4.normal;\n    _16121 = param_4.metallic;\n    _16122 = param_4.roughness;\n    _16123 = param_4.occlusion;\n    _16124 = param_4.emission;\n    _16125 = param_4.clearcoat;\n    _16126 = param_4.clearcoat_roughness;\n    _16127 = param_4.sheen_color;\n    _16128 = param_4.sheen_roughness;\n    _16129 = param_4.anisotropy;\n    _16130 = param_4.anisotropy_rotation;\n    _16131 = param_4.specular;\n    _16132 = param_4.ior;\n    _16133 = param_4.specular_color;\n    _16134 = param_4.transmission;\n    _16135 = param_4.thickness;\n    _16136 = param_4.attenuation_color;\n    _16137 = param_4.attenuation_distance;\n    _16138 = param_4.hair;\n    _16139 = param_4.hair_shift;\n    _16140 = param_4.hair_secondary_shift;\n    _16141 = param_4.hair_secondary_color;\n    _16142 = param_4.hair_wrap;\n    _16143 = param_4.hair_flow;\n    if (_970_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _16249 = { _16118, _16119, _16120, _16121, _16122, _16123, _16124, _16125, _16126, _16127, _16128, _16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143 };\n        Surface param_6 = _16249;\n        fa_ground_blend(param_5, param_6);\n        _16118 = param_6.albedo;\n        _16119 = param_6.alpha;\n        _16120 = param_6.normal;\n        _16121 = param_6.metallic;\n        _16122 = param_6.roughness;\n        _16123 = param_6.occlusion;\n        _16124 = param_6.emission;\n        _16125 = param_6.clearcoat;\n        _16126 = param_6.clearcoat_roughness;\n        _16127 = param_6.sheen_color;\n        _16128 = param_6.sheen_roughness;\n        _16129 = param_6.anisotropy;\n        _16130 = param_6.anisotropy_rotation;\n        _16131 = param_6.specular;\n        _16132 = param_6.ior;\n        _16133 = param_6.specular_color;\n        _16134 = param_6.transmission;\n        _16135 = param_6.thickness;\n        _16136 = param_6.attenuation_color;\n        _16137 = param_6.attenuation_distance;\n        _16138 = param_6.hair;\n        _16139 = param_6.hair_shift;\n        _16140 = param_6.hair_secondary_shift;\n        _16141 = param_6.hair_secondary_color;\n        _16142 = param_6.hair_wrap;\n        _16143 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _16087;\n    float3 param_9 = _16118;\n    float3 param_10 = _16120;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16118 = param_9;\n    _16120 = param_10;\n    if (_970_fa_emissive.w < 0.5f)\n    {\n        Surface _16302 = { _16118, _16119, _16120, _16121, _16122, _16123, _16124, _16125, _16126, _16127, _16128, _16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143 };\n        Surface param_11 = _16302;\n        float3 param_12 = _16087;\n        fa_apply_weather(param_11, param_12);\n        _16118 = param_11.albedo;\n        _16119 = param_11.alpha;\n        _16120 = param_11.normal;\n        _16121 = param_11.metallic;\n        _16122 = param_11.roughness;\n        _16123 = param_11.occlusion;\n        _16124 = param_11.emission;\n        _16125 = param_11.clearcoat;\n        _16126 = param_11.clearcoat_roughness;\n        _16127 = param_11.sheen_color;\n        _16128 = param_11.sheen_roughness;\n        _16129 = param_11.anisotropy;\n        _16130 = param_11.anisotropy_rotation;\n        _16131 = param_11.specular;\n        _16132 = param_11.ior;\n        _16133 = param_11.specular_color;\n        _16134 = param_11.transmission;\n        _16135 = param_11.thickness;\n        _16136 = param_11.attenuation_color;\n        _16137 = param_11.attenuation_distance;\n        _16138 = param_11.hair;\n        _16139 = param_11.hair_shift;\n        _16140 = param_11.hair_secondary_shift;\n        _16141 = param_11.hair_secondary_color;\n        _16142 = param_11.hair_wrap;\n        _16143 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_970_fa_emissive.w > 0.5f)\n    {\n        result = _16118;\n    }\n    else\n    {\n        float3 _15216 = normalize(_16120);\n        bool _15222 = _970_fa_pv.y > 0.5f;\n        bool _15228;\n        if (_15222)\n        {\n            _15228 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _15228 = _15222;\n        }\n        if (_15228)\n        {\n            float3 param_13 = _15216;\n            float3 param_14 = _15144;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15239 = clamp(_16121, 0.0f, 1.0f);\n        float _15243 = clamp(_16122, 0.0500000007450580596923828125f, 1.0f);\n        float _15247 = _15243 * _15243;\n        float _15251 = _15247 * _15247;\n        float _15256 = max(dot(_15216, _15144), 9.9999997473787516355514526367188e-05f);\n        float _15262 = 1.0f - _15239;\n        float _15263 = clamp(_16134, 0.0f, 1.0f) * _15262;\n        float3 _15272 = (_16118 * _15262) * (1.0f - _15263);\n        float3 _15279 = lerp(0.039999999105930328369140625f.xxx, _16118, _15239.xxx);\n        float3 f0 = _15279;\n        SurfaceInput _16116 = { fa_world_pos, _16087, fa_world_tangent, _15116, fa_vertex_color, _15144, gl_FrontFacing };\n        SurfaceInput param_15 = _16116;\n        Surface _16355 = { _16118, _16119, _16120, _16121, _16122, _16123, _16124, _16125, _16126, _16127, _16128, _16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143 };\n        Surface param_16 = _16355;\n        float3 param_17 = _15216;\n        float3 param_18 = _15144;\n        float param_19 = _15239;\n        float param_20 = _15243;\n        float3 param_21 = _15279;\n        FaLayers _15295 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15216;\n        float3 lit = (fa_indirect_diffuse(param_22) * _15272) * _16123;\n        if (_15295.on)\n        {\n            lit *= _15295.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_970_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15393;\n        float _15464;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15336 = fa_cl_light(param_23);\n            int param_24 = _15336;\n            if (fa_baked_keep(param_24) <= 0.0f)\n            {\n                continue;\n            }\n            bool _15350 = (_970_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _15357;\n            if (_15350)\n            {\n                int param_25 = _15336;\n                _15357 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15357 = _15350;\n            }\n            if (_15357)\n            {\n                continue;\n            }\n            float3 sgn = _16087;\n            bool _15366 = _970_fa_leaf_a.x > 0.0f;\n            bool _15373;\n            if (_15366)\n            {\n                int param_26 = _15336;\n                _15373 = fa_light_type(param_26) < 2.5f;\n            }\n            else\n            {\n                _15373 = _15366;\n            }\n            if (_15373)\n            {\n                int param_27 = _15336;\n                float3 param_28 = fa_world_pos;\n                float3 param_29 = _16087;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15392;\n            if (_15295.on)\n            {\n                _15392 = _15295.coat > 0.0f;\n            }\n            else\n            {\n                _15392 = _15295.on;\n            }\n            if (_15392)\n            {\n                _15393 = _15295.nc;\n            }\n            else\n            {\n                _15393 = _15216;\n            }\n            bool _15413;\n            if (!_15366)\n            {\n                _15413 = _15295.on && _15295.hair_on;\n            }\n            else\n            {\n                _15413 = _15366;\n            }\n            int param_30 = _15336;\n            float3 param_31 = fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15216;\n            float3 param_34 = _15393;\n            bool param_35 = _15413;\n            LightSample _15428 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15435 = dot(_15216, _15428.direction);\n            float _15436 = max(_15435, 0.0f);\n            float _15442 = _15428.attenuation * _15428.shadow;\n            float3 _15447 = normalize(_15428.direction + _15144);\n            float _15452 = max(dot(_15216, _15447), 0.0f);\n            float _15457 = max(dot(_15144, _15447), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_15295.on)\n                {\n                    _15464 = _15295.f90;\n                }\n                else\n                {\n                    _15464 = 1.0f;\n                }\n                int param_36 = _15336;\n                float3 param_37 = fa_world_pos;\n                float3 param_38 = _15216;\n                float3 param_39 = _15144;\n                float3 param_40 = _15272;\n                float3 param_41 = f0;\n                float param_42 = _15464;\n                float param_43 = _15243;\n                float param_44 = _15256;\n                float param_45 = _15442;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15295.on)\n                {\n                    FaLayers param_46 = _15295;\n                    float3 param_47 = area;\n                    int param_48 = _15336;\n                    float3 param_49 = _15216;\n                    float3 param_50 = _15144;\n                    float3 param_51 = _15428.direction;\n                    float param_52 = _15256;\n                    float param_53 = _15442;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15295.on)\n                {\n                    FaLayers param_54 = _15295;\n                    float3 param_55 = _15272;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15216;\n                    float3 param_58 = _15144;\n                    float3 param_59 = _15428.direction;\n                    float3 param_60 = _15447;\n                    float param_61 = _15436;\n                    float param_62 = _15256;\n                    float param_63 = _15452;\n                    float param_64 = _15457;\n                    float param_65 = _15247;\n                    float param_66 = _15251;\n                    int param_67 = _15336;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15442));\n                }\n                else\n                {\n                    float _15568 = ((_15452 * _15452) * (_15251 - 1.0f)) + 1.0f;\n                    int param_68 = _15336;\n                    lit += (((_15272 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _15457, 5.0f))) * (((_15251 / ((3.1415927410125732421875f * _15568) * _15568)) * (0.5f / max(lerp((2.0f * _15436) * _15256, _15436 + _15256, _15247), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _15436))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15436 * _15442));\n                }\n            }\n            if (_15366 && (!fa_light_is_area))\n            {\n                float _15636 = clamp(-_15435, 0.0f, 1.0f);\n                if (_15636 > 0.0f)\n                {\n                    int param_69 = _15336;\n                    lit += (((_15272 * _970_fa_leaf_b.xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15442 * _15636) * pow(clamp(dot(_15144, -_15428.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _970_fa_leaf_a.y)) * _970_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_970_fa_gi_px.z > 0.5f)\n        {\n            float3 param_70 = fa_world_pos;\n            float3 param_71 = _15272;\n            float3 param_72 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _15687 = fa_rt_many(param_70, param_71, param_72);\n            lit += _15687;\n        }\n        FaLayers param_73 = _15295;\n        float3 param_74 = _15216;\n        float3 param_75 = _15144;\n        float3 param_76 = f0;\n        float param_77 = _15243;\n        float param_78 = _16123;\n        float3 param_79 = _15216;\n        float param_80 = _15243;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15263 > 0.0f)\n        {\n            float _15718;\n            if (_15295.on)\n            {\n                _15718 = _15295.f90;\n            }\n            else\n            {\n                _15718 = 1.0f;\n            }\n            float _15726;\n            if (_15295.on)\n            {\n                _15726 = _15295.base_scale;\n            }\n            else\n            {\n                _15726 = 1.0f;\n            }\n            Surface _16382 = { _16118, _16119, _16120, _16121, _16122, _16123, _16124, _16125, _16126, _16127, _16128, _16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143 };\n            Surface param_81 = _16382;\n            float3 param_82 = _15216;\n            float3 param_83 = _15144;\n            float param_84 = _15243;\n            float3 param_85 = f0;\n            float param_86 = _15718;\n            float param_87 = _15726;\n            float param_88 = _15263;\n            float param_89 = fa_tr_blend;\n            float3 _15750 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _15750;\n        }\n        result = lit;\n    }\n    float3 _15757 = result;\n    float3 _15758 = _15757 + _16124;\n    result = _15758;\n    float3 param_90 = _15758;\n    float3 param_91 = fa_world_pos;\n    float3 _15764 = fa_shadow_debug(param_90, param_91);\n    result = _15764;\n    float3 param_92 = _15764;\n    result = fa_pv_debug(param_92);\n    bool _15770 = _970_fa_fog.w > 0.0f;\n    bool _15777;\n    if (!_15770)\n    {\n        _15777 = _970_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _15777 = _15770;\n    }\n    if (_15777)\n    {\n        bool _15793;\n        if (_15123)\n        {\n            _15793 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n        }\n        else\n        {\n            _15793 = _15123;\n        }\n        float4 _15794;\n        if (_15793)\n        {\n            _15794 = _970_fa_camera_pos_r;\n        }\n        else\n        {\n            _15794 = _970_fa_camera_pos;\n        }\n        float3 _15804 = fa_world_pos - _15794.xyz;\n        float _15810 = dot(_15804, _970_fa_fog_c.xyz);\n        bool _15814 = _970_fa_fog_c.w > 0.5f;\n        float _15815;\n        if (_15814)\n        {\n            _15815 = _15810;\n        }\n        else\n        {\n            _15815 = length(_15804);\n        }\n        float _15827 = _15815 - _970_fa_fog_b.x;\n        if (_15827 > 0.0f)\n        {\n            float _15836 = _970_fa_fog.w * _15827;\n            float tau = _15836 * _15836;\n            if (_970_fa_fog_b.y > 0.0f)\n            {\n                float _15852;\n                if (_15814)\n                {\n                    _15852 = fa_world_pos.y - (_970_fa_fog_c.y * _15810);\n                }\n                else\n                {\n                    bool _15872;\n                    if (_15123)\n                    {\n                        _15872 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15872 = _15123;\n                    }\n                    float4 _15873;\n                    if (_15872)\n                    {\n                        _15873 = _970_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15873 = _970_fa_camera_pos;\n                    }\n                    _15852 = _15873.y;\n                }\n                float _15892 = lerp(_15852, fa_world_pos.y, clamp(_970_fa_fog_b.x / _15815, 0.0f, 1.0f));\n                float _15896 = fa_world_pos.y - _15892;\n                float _15901 = _15892 - _970_fa_fog_b.z;\n                float _15906 = fa_world_pos.y - _970_fa_fog_b.z;\n                bool _15909 = _15901 <= 0.0f;\n                bool _15910 = !_15909;\n                bool _15916;\n                if (_15910)\n                {\n                    _15916 = _970_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15916 = _15909;\n                }\n                float _15917;\n                if (_15916)\n                {\n                    _15917 = _970_fa_fog_b.y;\n                }\n                else\n                {\n                    _15917 = _970_fa_fog_b.y * exp(-min(_970_fa_fog_b.w * _15901, 80.0f));\n                }\n                bool _15944;\n                if (_15910)\n                {\n                    _15944 = _970_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15944 = _15909;\n                }\n                float _15945;\n                if (_15944)\n                {\n                    _15945 = _970_fa_fog_b.y * _15901;\n                }\n                else\n                {\n                    _15945 = (_970_fa_fog_b.y * (1.0f - exp(-min(_970_fa_fog_b.w * _15901, 80.0f)))) / _970_fa_fog_b.w;\n                }\n                bool _15970 = _15906 <= 0.0f;\n                bool _15977;\n                if (!_15970)\n                {\n                    _15977 = _970_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15977 = _15970;\n                }\n                float _15978;\n                if (_15977)\n                {\n                    _15978 = _970_fa_fog_b.y * _15906;\n                }\n                else\n                {\n                    _15978 = (_970_fa_fog_b.y * (1.0f - exp(-min(_970_fa_fog_b.w * _15906, 80.0f)))) / _970_fa_fog_b.w;\n                }\n                float _16005;\n                if (abs(_15896) < 0.001000000047497451305389404296875f)\n                {\n                    _16005 = _15917;\n                }\n                else\n                {\n                    _16005 = (_15978 - _15945) / _15896;\n                }\n                tau += (_15827 * max(_16005, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_970_fa_retro.w > 0.5f)\n            {\n                f = clamp((_15815 - _970_fa_retro_b.x) / max(_970_fa_retro_b.y - _970_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _970_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _16058 = 1.0f - fa_tr_blend;\n        result /= _16058.xxx;\n        _16119 *= _16058;\n    }\n    if (_970_fa_retro.x > 0.0f)\n    {\n        float3 param_93 = result;\n        float3 _16075 = fa_retro_depth(param_93);\n        result = _16075;\n    }\n    fa_frag_color = float4(result, _16119);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_970",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10284",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _97_fa_view_proj : packoffset(c0);\n    row_major float4x4 _97_fa_light_vp : packoffset(c4);\n    float4 _97_fa_uv_scale : packoffset(c8);\n    float4 _97_fa_time : packoffset(c9);\n    float4 _97_fa_lm_so : packoffset(c10);\n    float4 _97_fa_retro : packoffset(c11);\n    float4 _97_fa_weather : packoffset(c12);\n    float4 _97_fa_weather2 : packoffset(c13);\n    float4 _97_fa_wind_a : packoffset(c14);\n    float4 _97_fa_wind_b : packoffset(c15);\n    row_major float4x4 _97_fa_view_proj_r : packoffset(c16);\n    float4 _97_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nint fa_morph_header()\n{\n    int param = int(_389_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _398 = fa_morph_header();\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (gl_VertexIndex >= _417)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + gl_VertexIndex) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _807 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _807;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _105 = _97_fa_stereo.x > 0.5f;\n    bool _115;\n    if (_105)\n    {\n        _115 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97_fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97_fa_view_proj;\n    }\n    return _117;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _134 = _97_fa_retro.x > 0.0f;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0f;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97_fa_retro.x * _97_fa_retro.y, _97_fa_retro.x) * 0.5f;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / _158.xx) * _154) + 0.5f.xx) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _182;\n    if (_97_fa_retro.z > 0.5f)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _814 = _623.world_pos;\n    fa_world_pos = _814;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = mul(float4(_814, 1.0f), fa_view_proj_eye());\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_97_fa_stereo.x > 0.5f)\n    {\n        float _670 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _827 = clip;\n        inside = _827.w + (_670 * _827.x);\n        _827.x = (0.5f * _827.x) + ((0.5f * _670) * _827.w);\n        clip = _827;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_970",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10284",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10284",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _405_fa_skin_info : packoffset(c0);\n    float4 _405_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nint fa_morph_header()\n{\n    int param = int(_405_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _657 = fa_morph_header();\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (gl_VertexIndex >= _676)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + gl_VertexIndex) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_405_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _418 = int(_405_fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = asfloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0f) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0f)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0f))\n        {\n            float4 _551 = total.xxxx;\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1079 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1079;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _149 = _113_fa_retro.x > 0.0f;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0f;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / _173.xx) * _169) + 0.5f.xx) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _197;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1086 = _882.world_pos;\n    fa_world_pos = _1086;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = mul(float4(_1086, 1.0f), fa_view_proj_eye());\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_113_fa_stereo.x > 0.5f)\n    {\n        float _929 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1111 = clip;\n        inside = _1111.w + (_929 * _1111.x);\n        _1111.x = (0.5f * _1111.x) + ((0.5f * _929) * _1111.w);\n        clip = _1111;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _966 = int(fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1046, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_970",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_10284",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _635 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _635;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0f);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_642 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _175_glow : packoffset(c0);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _668_fa_camera_pos : packoffset(c0);\n    float4 _668_fa_ambient : packoffset(c1);\n    float4 _668_fa_base_color : packoffset(c2);\n    float4 _668_fa_emissive : packoffset(c3);\n    float4 _668_fa_model_emissive : packoffset(c4);\n    float4 _668_fa_pbr : packoffset(c5);\n    float4 _668_fa_maps : packoffset(c6);\n    float4 _668_fa_fog : packoffset(c7);\n    float4 _668_fa_fog_b : packoffset(c8);\n    float4 _668_fa_fog_c : packoffset(c9);\n    float4 _668_fa_counts : packoffset(c10);\n    float4 _668_fa_env_sky : packoffset(c11);\n    float4 _668_fa_env_horizon : packoffset(c12);\n    float4 _668_fa_time : packoffset(c13);\n    float4 _668_fa_cl_vpx : packoffset(c14);\n    float4 _668_fa_cl_vpy : packoffset(c15);\n    float4 _668_fa_cl_vpw : packoffset(c16);\n    float4 _668_fa_cl_fwd : packoffset(c17);\n    float4 _668_fa_cl_grid : packoffset(c18);\n    float4 _668_fa_cl_info : packoffset(c19);\n    float4 _668_fa_layers_a : packoffset(c20);\n    float4 _668_fa_layers_b : packoffset(c21);\n    float4 _668_fa_layers_c : packoffset(c22);\n    float4 _668_fa_layers_d : packoffset(c23);\n    float4 _668_fa_ct_a : packoffset(c24);\n    float4 _668_fa_ct_b : packoffset(c25);\n    float4 _668_fa_ct_vpx : packoffset(c26);\n    float4 _668_fa_ct_vpy : packoffset(c27);\n    float4 _668_fa_ct_vpw : packoffset(c28);\n    float4 _668_fa_ct_fwd : packoffset(c29);\n    float4 _668_fa_tr_a : packoffset(c30);\n    float4 _668_fa_tr_b : packoffset(c31);\n    float4 _668_fa_probe_sh[9] : packoffset(c32);\n    float4 _668_fa_atlas : packoffset(c41);\n    float4 _668_fa_rpa_tile : packoffset(c42);\n    float4 _668_fa_rpa_pos : packoffset(c43);\n    float4 _668_fa_rpa_bx : packoffset(c44);\n    float4 _668_fa_rpa_by : packoffset(c45);\n    float4 _668_fa_rpa_bz : packoffset(c46);\n    float4 _668_fa_rpb_tile : packoffset(c47);\n    float4 _668_fa_rpb_pos : packoffset(c48);\n    float4 _668_fa_rpb_bx : packoffset(c49);\n    float4 _668_fa_rpb_by : packoffset(c50);\n    float4 _668_fa_rpb_bz : packoffset(c51);\n    float4 _668_fa_gi : packoffset(c52);\n    float4 _668_fa_gi_px : packoffset(c53);\n    float4 _668_fa_pv : packoffset(c54);\n    float4 _668_fa_retro : packoffset(c55);\n    float4 _668_fa_retro_b : packoffset(c56);\n    float4 _668_fa_layers_e : packoffset(c57);\n    float4 _668_fa_layers_f : packoffset(c58);\n    float4 _668_fa_leaf_a : packoffset(c59);\n    float4 _668_fa_leaf_b : packoffset(c60);\n    float4 _668_fa_weather : packoffset(c61);\n    float4 _668_fa_weather2 : packoffset(c62);\n    float4 _668_fa_vt[5] : packoffset(c63);\n    float4 _668_fa_weather3 : packoffset(c68);\n    float4 _668_fa_weather4 : packoffset(c69);\n    float4 _668_fa_camera_pos_r : packoffset(c70);\n    float4 _668_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _673;\n    if (_668_fa_retro_b.z > 0.5f)\n    {\n        _673 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _673 = uv;\n    }\n    return _673;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _215;\n    if (info.x < 0.0f)\n    {\n        _215 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _215 = info.x;\n    }\n    int _227 = int(_215);\n    int param = _227 + (level >> 1);\n    float4 _234 = fa_vt_texel(param);\n    float2 _239;\n    if ((level & 1) == 0)\n    {\n        _239 = _234.xy;\n    }\n    else\n    {\n        _239 = _234.zw;\n    }\n    float2 _258 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _261 = frac(uv);\n    float2 _276 = min(floor((_261 * _258) * 0.0078125f.xx), ceil(_258 * 0.0078125f.xx) - 1.0f.xx);\n    int _292 = (int(_239.x) + (int(_276.y) * int(_239.y))) + int(_276.x);\n    int param_1 = (_227 + 8) + (_292 >> 2);\n    float4 _301 = fa_vt_texel(param_1);\n    int _305 = _292 & 3;\n    float _309;\n    if (_305 == 0)\n    {\n        _309 = _301.x;\n    }\n    else\n    {\n        float _317;\n        if (_305 == 1)\n        {\n            _317 = _301.y;\n        }\n        else\n        {\n            float _325;\n            if (_305 == 2)\n            {\n                _325 = _301.z;\n            }\n            else\n            {\n                _325 = _301.w;\n            }\n            _317 = _325;\n        }\n        _309 = _317;\n    }\n    float _339 = max(_309 - 1.0f, 0.0f);\n    float _344 = floor(_339 * 0.000244140625f);\n    float _349 = _339 - (_344 * 4096.0f);\n    float _354 = floor(_349 * 0.015625f);\n    float2 _370 = max(floor(info.yz * exp2(-_344)), 1.0f.xx);\n    return float4((((float2(_349 - (_354 * 64.0f), _354) * 136.0f) + 4.0f.xx) + clamp((_261 * _370) - (min(floor(_276 * exp2(float(level) - _344)), ceil(_370 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _370 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _427 = dx * info.yz;\n    float2 _432 = dy * info.yz;\n    float _436 = dot(_427, _427);\n    float _440 = dot(_432, _432);\n    float _462 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _473 = clamp((0.5f * log2(max(max(min(_436, _440), max(_436, _440) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _462);\n    float _476 = floor(_473);\n    weight = _473 - _476;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_476);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_476 + 1.0f, _462));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _503 = dx * tap.zw;\n    float2 _508 = dy * tap.zw;\n    float _516 = max(length(_503), length(_508)) * side;\n    float _520;\n    if (_516 > 4.0f)\n    {\n        _520 = 4.0f / _516;\n    }\n    else\n    {\n        _520 = 1.0f;\n    }\n    return float4(_503 * _520, _508 * _520);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _562 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _568 = min(_562, 128.0f.xx - _562);\n    float3 _583 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _593 = (min(_568.x, _568.y) < 2.0f).xxx;\n    return float4(float3(_593.x ? 0.0f.xxx.x : _583.x, _593.y ? 0.0f.xxx.y : _583.y, _593.z ? 0.0f.xxx.z : _583.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _650 = fa_linear_to_srgb(param);\n        c = _650;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _658 = fa_srgb_to_linear(param_1);\n            c = _658;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    float3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    float3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    float3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _700 = ddx(i.uv);\n    float2 _704 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_668_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _668_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _700;\n        float2 param_3 = _704;\n        float param_4 = _668_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _700;\n        float2 param_9 = _704;\n        float4 param_10 = param_5;\n        float param_11 = _668_fa_vt[0].w;\n        float4 _745 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _700;\n        float2 param_13 = _704;\n        float4 param_14 = param_6;\n        float param_15 = _668_fa_vt[0].w;\n        float4 _756 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _745.xy, _745.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _756.xy, _756.zw), param_7.xxxx);\n        if (_668_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _668_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _668_fa_env_horizon.w);\n    }\n    float param_19 = _668_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _815 = fa_tex_fix(param_21, param_22);\n    float4 _1923 = base_t;\n    _1923.x = _815.x;\n    _1923.y = _815.y;\n    _1923.z = _815.z;\n    base_t = _1923;\n    float4 _830 = (_1923 * _668_fa_base_color) * i.vertex_color;\n    float3 _1855 = i.world_normal;\n    float2 _1878 = 0.0f.xx;\n    if (_668_fa_maps.z > 0.5f)\n    {\n        float2 _852 = ddx(i.uv);\n        float2 _856 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_668_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _668_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _852;\n            float2 param_26 = _856;\n            float param_27 = _668_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _852;\n            float2 param_32 = _856;\n            float4 param_33 = param_28;\n            float param_34 = _668_fa_vt[1].w;\n            float4 _895 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _852;\n            float2 param_36 = _856;\n            float4 param_37 = param_29;\n            float param_38 = _668_fa_vt[1].w;\n            float4 _906 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _895.xy, _895.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _906.xy, _906.zw), param_30.xxxx);\n            if (_668_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _668_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _668_fa_env_horizon.w);\n        }\n        float param_42 = _668_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _965 = fa_tex_fix(param_44, param_45);\n        float3 m = (_965 * 2.0f) - 1.0f.xxx;\n        bool _972 = _668_fa_layers_f.w > 0.5f;\n        bool _979;\n        if (_972)\n        {\n            _979 = _668_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _979 = _972;\n        }\n        if (_979)\n        {\n            _1878 = m.xy;\n        }\n        else\n        {\n            float3 _988 = m;\n            float2 _990 = _988.xy * _668_fa_maps.x;\n            float3 _1932 = _988;\n            _1932.x = _990.x;\n            _1932.y = _990.y;\n            m = _1932;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1932;\n            _1855 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1004 = ddx(i.uv);\n    float2 _1008 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_668_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _668_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1004;\n        float2 param_51 = _1008;\n        float param_52 = _668_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1004;\n        float2 param_57 = _1008;\n        float4 param_58 = param_53;\n        float param_59 = _668_fa_vt[2].w;\n        float4 _1047 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1004;\n        float2 param_61 = _1008;\n        float4 param_62 = param_54;\n        float param_63 = _668_fa_vt[2].w;\n        float4 _1058 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1047.xy, _1047.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1058.xy, _1058.zw), param_55.xxxx);\n        if (_668_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _668_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _668_fa_env_horizon.w);\n    }\n    float param_67 = _668_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1116 = fa_tex_fix(param_69, param_70);\n    float4 _1936 = mrt;\n    _1936.x = _1116.x;\n    _1936.y = _1116.y;\n    _1936.z = _1116.z;\n    mrt = _1936;\n    float2 _1142 = ddx(i.uv);\n    float2 _1146 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_668_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _668_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1142;\n        float2 param_74 = _1146;\n        float param_75 = _668_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1142;\n        float2 param_80 = _1146;\n        float4 param_81 = param_76;\n        float param_82 = _668_fa_vt[3].w;\n        float4 _1185 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1142;\n        float2 param_84 = _1146;\n        float4 param_85 = param_77;\n        float param_86 = _668_fa_vt[3].w;\n        float4 _1196 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1185.xy, _1185.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1196.xy, _1196.zw), param_78.xxxx);\n        if (_668_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _668_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _668_fa_env_horizon.w);\n    }\n    float param_90 = _668_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1256 = fa_tex_fix(param_92, param_93);\n    float2 _1268 = ddx(i.uv);\n    float2 _1272 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_668_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _668_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1268;\n        float2 param_97 = _1272;\n        float param_98 = _668_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1268;\n        float2 param_103 = _1272;\n        float4 param_104 = param_99;\n        float param_105 = _668_fa_vt[4].w;\n        float4 _1311 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1268;\n        float2 param_107 = _1272;\n        float4 param_108 = param_100;\n        float param_109 = _668_fa_vt[4].w;\n        float4 _1322 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1311.xy, _1311.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1322.xy, _1322.zw), param_101.xxxx);\n        if (_668_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _668_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _668_fa_env_horizon.w);\n    }\n    if (_668_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _668_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1392 = fa_tex_fix(param_115, param_116);\n    float _1860 = _668_fa_layers_a.x;\n    float _1861 = _668_fa_layers_a.y;\n    float _1864 = _668_fa_layers_a.z;\n    float _1863 = _668_fa_layers_b.w;\n    float _1866 = _668_fa_layers_c.x;\n    if (_668_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_668_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1860 *= _1256.y;\n            _1861 *= _1256.z;\n            _1863 *= occ_t.w;\n        }\n        if (_668_fa_layers_c.z > 1.5f)\n        {\n            _1864 *= mrt.x;\n            _1866 *= mrt.w;\n        }\n    }\n    Surface _1905 = { _830.xyz, _830.w, _1855, clamp(_668_fa_pbr.x * _1116.z, 0.0f, 1.0f), clamp(_668_fa_pbr.y * _1116.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_668_fa_maps.y * (_1256.x - 1.0f)), _668_fa_emissive.xyz + (_668_fa_model_emissive.xyz * _1392), _1860, _1861, _668_fa_layers_b.xyz, _1863, _1864, _668_fa_layers_a.w, _1866, _668_fa_layers_c.y, _668_fa_layers_d.xyz, _668_fa_tr_a.x, _668_fa_tr_a.y, _668_fa_tr_b.xyz, _668_fa_tr_a.z, _668_fa_layers_e.x, _668_fa_layers_e.y, _668_fa_layers_e.z, _668_fa_layers_f.xyz, _668_fa_layers_e.w, _1878 };\n    return _1905;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_175_glow.xyz * _175_glow.w);\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1726 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1726 = -_1726;\n    }\n    float2 param = fa_uv;\n    float2 _1560 = fa_retro_uv(param);\n    bool _1568 = _668_fa_stereo_px.x > 0.0f;\n    bool _1576;\n    if (_1568)\n    {\n        _1576 = gl_FragCoord.x >= _668_fa_stereo_px.x;\n    }\n    else\n    {\n        _1576 = _1568;\n    }\n    float4 _1577;\n    if (_1576)\n    {\n        _1577 = _668_fa_camera_pos_r;\n    }\n    else\n    {\n        _1577 = _668_fa_camera_pos;\n    }\n    float3 _1590 = normalize(_1577.xyz - fa_world_pos);\n    SurfaceInput _1739 = { fa_world_pos, _1726, fa_world_tangent, _1560, fa_vertex_color, _1590, gl_FrontFacing };\n    SurfaceInput param_1 = _1739;\n    SurfaceInput _1747 = { fa_world_pos, _1726, fa_world_tangent, _1560, fa_vertex_color, _1590, gl_FrontFacing };\n    SurfaceInput param_2 = _1747;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1605 = normalize(param_3.normal);\n    float3 _1620 = normalize(float3(dot(fa_pre_r0, _1605), dot(fa_pre_r1, _1605), dot(fa_pre_r2, _1605)));\n    float _1632 = _1620.z;\n    float2 e = _1620.xy / ((abs(_1620.x) + abs(_1620.y)) + abs(_1632)).xx;\n    if (_1632 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1675 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1682;\n    if (_1675)\n    {\n        _1682 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1682 = _1675;\n    }\n    if (_1682)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_175",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_668",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _414_fa_skin_info : packoffset(c0);\n    float4 _414_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _851_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _851_fa_vel_prev_vp : packoffset(c4);\n    float4 _851_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nint fa_morph_header()\n{\n    int param = int(_414_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _423 = fa_morph_header();\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (gl_VertexIndex >= _442)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + gl_VertexIndex) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1136 = { mul(float4(position, 1.0f), model).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1136;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _127 = _119_fa_stereo.x > 0.5f;\n    bool _137;\n    if (_127)\n    {\n        _137 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119_fa_view_proj;\n    }\n    return _139;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _155 = _119_fa_retro.x > 0.0f;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0f;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / _179.xx) * _175) + 0.5f.xx) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _203;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (gl_VertexIndex >= _652)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + gl_VertexIndex) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _700.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _736 = int(_414_fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1143 = _870.world_pos;\n    float4 _880 = float4(_1143, 1.0f);\n    fa_world_pos = _1143;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = mul(_880, fa_view_proj_eye());\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_880, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_880, _851_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1143 + mul(_967, fa_prev_model()).xyz) - mul(_967, model).xyz, 1.0f), _851_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_175",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_668",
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
            "inst_name": "_175",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_668",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _143_fa_view_proj : packoffset(c0);\n    row_major float4x4 _143_fa_light_vp : packoffset(c4);\n    float4 _143_fa_uv_scale : packoffset(c8);\n    float4 _143_fa_time : packoffset(c9);\n    float4 _143_fa_lm_so : packoffset(c10);\n    float4 _143_fa_retro : packoffset(c11);\n    float4 _143_fa_weather : packoffset(c12);\n    float4 _143_fa_weather2 : packoffset(c13);\n    float4 _143_fa_wind_a : packoffset(c14);\n    float4 _143_fa_wind_b : packoffset(c15);\n    row_major float4x4 _143_fa_view_proj_r : packoffset(c16);\n    float4 _143_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _438_fa_skin_info : packoffset(c0);\n    float4 _438_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1329_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1329_fa_vel_prev_vp : packoffset(c4);\n    float4 _1329_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nint fa_morph_header()\n{\n    int param = int(_438_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _906 = fa_morph_header();\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (gl_VertexIndex >= _925)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + gl_VertexIndex) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _450 = int(_438_fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = asfloat(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0f) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0f)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0f))\n        {\n            float4 _583 = total.xxxx;\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _143_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1638 = { mul(float4(position, 1.0f), model).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1638;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _150 = _143_fa_stereo.x > 0.5f;\n    bool _160;\n    if (_150)\n    {\n        _160 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143_fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143_fa_view_proj;\n    }\n    return _162;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _178 = _143_fa_retro.x > 0.0f;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0f;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143_fa_retro.x * _143_fa_retro.y, _143_fa_retro.x) * 0.5f;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / _202.xx) * _198) + 0.5f.xx) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _226;\n    if (_143_fa_retro.z > 0.5f)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _668 = int(_438_fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = asfloat(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0f) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0f)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0f))\n        {\n            float4 _800 = total.xxxx;\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (gl_VertexIndex >= _1135)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + gl_VertexIndex) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1183.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1219 = int(_438_fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1516, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1645 = _1348.world_pos;\n    float4 _1358 = float4(_1645, 1.0f);\n    fa_world_pos = _1645;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = mul(_1358, fa_view_proj_eye());\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1358, _143_fa_light_vp).z;\n    fa_pre_r0 = float3(_143_fa_light_vp[0].x, _143_fa_light_vp[1].x, _143_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143_fa_light_vp[0].y, _143_fa_light_vp[1].y, _143_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143_fa_light_vp[0].z, _143_fa_light_vp[1].z, _143_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1358, _1329_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1645 + mul(_1445, fa_prev_model()).xyz) - mul(_1445, model).xyz, 1.0f), _1329_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1525 = int(fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1601, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_175",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_668",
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
