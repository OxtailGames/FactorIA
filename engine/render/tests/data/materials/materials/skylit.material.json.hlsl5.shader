{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6523[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _784_fa_camera_pos : packoffset(c0);\n    float4 _784_fa_ambient : packoffset(c1);\n    float4 _784_fa_base_color : packoffset(c2);\n    float4 _784_fa_emissive : packoffset(c3);\n    float4 _784_fa_model_emissive : packoffset(c4);\n    float4 _784_fa_pbr : packoffset(c5);\n    float4 _784_fa_maps : packoffset(c6);\n    float4 _784_fa_fog : packoffset(c7);\n    float4 _784_fa_fog_b : packoffset(c8);\n    float4 _784_fa_fog_c : packoffset(c9);\n    float4 _784_fa_counts : packoffset(c10);\n    float4 _784_fa_env_sky : packoffset(c11);\n    float4 _784_fa_env_horizon : packoffset(c12);\n    float4 _784_fa_time : packoffset(c13);\n    float4 _784_fa_cl_vpx : packoffset(c14);\n    float4 _784_fa_cl_vpy : packoffset(c15);\n    float4 _784_fa_cl_vpw : packoffset(c16);\n    float4 _784_fa_cl_fwd : packoffset(c17);\n    float4 _784_fa_cl_grid : packoffset(c18);\n    float4 _784_fa_cl_info : packoffset(c19);\n    float4 _784_fa_layers_a : packoffset(c20);\n    float4 _784_fa_layers_b : packoffset(c21);\n    float4 _784_fa_layers_c : packoffset(c22);\n    float4 _784_fa_layers_d : packoffset(c23);\n    float4 _784_fa_ct_a : packoffset(c24);\n    float4 _784_fa_ct_b : packoffset(c25);\n    float4 _784_fa_ct_vpx : packoffset(c26);\n    float4 _784_fa_ct_vpy : packoffset(c27);\n    float4 _784_fa_ct_vpw : packoffset(c28);\n    float4 _784_fa_ct_fwd : packoffset(c29);\n    float4 _784_fa_tr_a : packoffset(c30);\n    float4 _784_fa_tr_b : packoffset(c31);\n    float4 _784_fa_probe_sh[9] : packoffset(c32);\n    float4 _784_fa_atlas : packoffset(c41);\n    float4 _784_fa_rpa_tile : packoffset(c42);\n    float4 _784_fa_rpa_pos : packoffset(c43);\n    float4 _784_fa_rpa_bx : packoffset(c44);\n    float4 _784_fa_rpa_by : packoffset(c45);\n    float4 _784_fa_rpa_bz : packoffset(c46);\n    float4 _784_fa_rpb_tile : packoffset(c47);\n    float4 _784_fa_rpb_pos : packoffset(c48);\n    float4 _784_fa_rpb_bx : packoffset(c49);\n    float4 _784_fa_rpb_by : packoffset(c50);\n    float4 _784_fa_rpb_bz : packoffset(c51);\n    float4 _784_fa_gi : packoffset(c52);\n    float4 _784_fa_gi_px : packoffset(c53);\n    float4 _784_fa_pv : packoffset(c54);\n    float4 _784_fa_retro : packoffset(c55);\n    float4 _784_fa_retro_b : packoffset(c56);\n    float4 _784_fa_layers_e : packoffset(c57);\n    float4 _784_fa_layers_f : packoffset(c58);\n    float4 _784_fa_leaf_a : packoffset(c59);\n    float4 _784_fa_leaf_b : packoffset(c60);\n    float4 _784_fa_weather : packoffset(c61);\n    float4 _784_fa_weather2 : packoffset(c62);\n    float4 _784_fa_vt[5] : packoffset(c63);\n    float4 _784_fa_weather3 : packoffset(c68);\n    float4 _784_fa_weather4 : packoffset(c69);\n    float4 _784_fa_camera_pos_r : packoffset(c70);\n    float4 _784_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2459_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2459_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2459_fa_shadow_info[4] : packoffset(c20);\n    float4 _2459_fa_shadow_split : packoffset(c24);\n    float4 _2459_fa_shadow_cfg : packoffset(c25);\n    float4 _2459_fa_shadow_bias : packoffset(c26);\n    float4 _2459_fa_shadow_eye : packoffset(c27);\n    float4 _2459_fa_shadow_fwd : packoffset(c28);\n    float4 _2459_fa_shadow_lcfg : packoffset(c29);\n    float4 _2459_fa_vsm_win[12] : packoffset(c30);\n    float4 _2459_fa_vsm_ax : packoffset(c42);\n    float4 _2459_fa_vsm_ay : packoffset(c43);\n    float4 _2459_fa_vsm_az : packoffset(c44);\n    float4 _2459_fa_vsm_sel : packoffset(c45);\n    float4 _2459_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8234;\n    if (_784_fa_retro_b.z > 0.5f)\n    {\n        _8234 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8234 = uv;\n    }\n    return _8234;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1721 = _784_fa_cl_info.x < 0.0f;\n    bool _1728;\n    if (!_1721)\n    {\n        _1728 = _784_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1728 = _1721;\n    }\n    bool _1736;\n    if (!_1728)\n    {\n        _1736 = _784_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1736 = _1728;\n    }\n    bool _1743;\n    if (!_1736)\n    {\n        _1743 = _784_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1743 = _1736;\n    }\n    bool _1750;\n    if (!_1743)\n    {\n        _1750 = _784_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1750 = _1743;\n    }\n    if (_1750)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1760 = float4(world_pos, 1.0f);\n    float _1766 = dot(_784_fa_cl_vpw, _1760);\n    if (!(_1766 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1788 = float2(dot(_784_fa_cl_vpx, _1760), dot(_784_fa_cl_vpy, _1760)) / _1766.xx;\n    int _1792 = int(_784_fa_cl_grid.x);\n    int _1796 = int(_784_fa_cl_grid.y);\n    int param = (int(_784_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_784_fa_cl_fwd.xyz, world_pos) + _784_fa_cl_fwd.w, _784_fa_cl_grid.w) / _784_fa_cl_grid.w) * _784_fa_cl_grid.z)), 0, int(_784_fa_cl_info.y) - 1) * _1796) + clamp(int(floor(((_1788.y * 0.5f) + 0.5f) * _784_fa_cl_grid.y)), 0, _1796 - 1)) * _1792)) + clamp(int(floor(((_1788.x * 0.5f) + 0.5f) * _784_fa_cl_grid.x)), 0, _1792 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1872 = fa_cluster_texel(param);\n    return int2(int(_1872.x), int(_1872.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7544 = dot(_784_fa_ct_fwd.xyz, world_pos) + _784_fa_ct_fwd.w;\n    float _7547 = fwidth(_7544);\n    bool _7550 = _784_fa_ct_b.y > 0.5f;\n    bool _7557;\n    if (!_7550)\n    {\n        _7557 = _784_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7557 = _7550;\n    }\n    if (_7557)\n    {\n        fa_rt_slope = min(1.5f * _7547, 0.100000001490116119384765625f * _7544);\n    }\n    fa_cl_ndir = int(_784_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7572 = fa_cluster_lookup(param);\n    fa_cl_slot = _7572.x;\n    fa_cl_local = _7572.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _7812;\n    if (info.x < 0.0f)\n    {\n        _7812 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _7812 = info.x;\n    }\n    int _7823 = int(_7812);\n    int param = _7823 + (level >> 1);\n    float4 _7830 = fa_vt_texel(param);\n    float2 _7835;\n    if ((level & 1) == 0)\n    {\n        _7835 = _7830.xy;\n    }\n    else\n    {\n        _7835 = _7830.zw;\n    }\n    float2 _7853 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _7856 = frac(uv);\n    float2 _7870 = min(floor((_7856 * _7853) * 0.0078125f.xx), ceil(_7853 * 0.0078125f.xx) - 1.0f.xx);\n    int _7886 = (int(_7835.x) + (int(_7870.y) * int(_7835.y))) + int(_7870.x);\n    int param_1 = (_7823 + 8) + (_7886 >> 2);\n    float4 _7894 = fa_vt_texel(param_1);\n    int _7897 = _7886 & 3;\n    float _7901;\n    if (_7897 == 0)\n    {\n        _7901 = _7894.x;\n    }\n    else\n    {\n        float _7909;\n        if (_7897 == 1)\n        {\n            _7909 = _7894.y;\n        }\n        else\n        {\n            float _7917;\n            if (_7897 == 2)\n            {\n                _7917 = _7894.z;\n            }\n            else\n            {\n                _7917 = _7894.w;\n            }\n            _7909 = _7917;\n        }\n        _7901 = _7909;\n    }\n    float _7931 = max(_7901 - 1.0f, 0.0f);\n    float _7936 = floor(_7931 * 0.000244140625f);\n    float _7941 = _7931 - (_7936 * 4096.0f);\n    float _7945 = floor(_7941 * 0.015625f);\n    float2 _7961 = max(floor(info.yz * exp2(-_7936)), 1.0f.xx);\n    return float4((((float2(_7941 - (_7945 * 64.0f), _7945) * 136.0f) + 4.0f.xx) + clamp((_7856 * _7961) - (min(floor(_7870 * exp2(float(level) - _7936)), ceil(_7961 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _7961 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _8014 = dx * info.yz;\n    float2 _8019 = dy * info.yz;\n    float _8023 = dot(_8014, _8014);\n    float _8027 = dot(_8019, _8019);\n    float _8048 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _8057 = clamp((0.5f * log2(max(max(min(_8023, _8027), max(_8023, _8027) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _8048);\n    float _8060 = floor(_8057);\n    weight = _8057 - _8060;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_8060);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_8060 + 1.0f, _8048));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _8087 = dx * tap.zw;\n    float2 _8092 = dy * tap.zw;\n    float _8100 = max(length(_8087), length(_8092)) * side;\n    float _8104;\n    if (_8100 > 4.0f)\n    {\n        _8104 = 4.0f / _8100;\n    }\n    else\n    {\n        _8104 = 1.0f;\n    }\n    return float4(_8087 * _8104, _8092 * _8104);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _8146 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _8152 = min(_8146, 128.0f.xx - _8146);\n    float3 _8165 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _8173 = (min(_8152.x, _8152.y) < 2.0f).xxx;\n    return float4(float3(_8173.x ? 0.0f.xxx.x : _8165.x, _8173.y ? 0.0f.xxx.y : _8165.y, _8173.z ? 0.0f.xxx.z : _8165.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8218 = fa_linear_to_srgb(param);\n        c = _8218;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8226 = fa_srgb_to_linear(param_1);\n            c = _8226;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _591;\n    if (i.front_facing)\n    {\n        _591 = i.world_normal;\n    }\n    else\n    {\n        _591 = -i.world_normal;\n    }\n    float3 _615 = normalize(i.world_tangent.xyz - (_591 * dot(_591, i.world_tangent.xyz)));\n    float3 _642 = normalize(((_615 * m.x) + ((cross(_591, _615) * i.world_tangent.w) * m.y)) + (_591 * m.z));\n    float3 _645;\n    if (i.front_facing)\n    {\n        _645 = _642;\n    }\n    else\n    {\n        _645 = -_642;\n    }\n    return _645;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _8363 = ddx(i.uv);\n    float2 _8367 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_784_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _784_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8363;\n        float2 param_3 = _8367;\n        float param_4 = _784_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _8363;\n        float2 param_9 = _8367;\n        float4 param_10 = param_5;\n        float param_11 = _784_fa_vt[0].w;\n        float4 _8407 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8363;\n        float2 param_13 = _8367;\n        float4 param_14 = param_6;\n        float param_15 = _784_fa_vt[0].w;\n        float4 _8418 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _8407.xy, _8407.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _8418.xy, _8418.zw), param_7.xxxx);\n        if (_784_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _784_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _784_fa_env_horizon.w);\n    }\n    float param_19 = _784_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8477 = fa_tex_fix(param_21, param_22);\n    float4 _13921 = base_t;\n    _13921.x = _8477.x;\n    _13921.y = _8477.y;\n    _13921.z = _8477.z;\n    base_t = _13921;\n    float4 _8491 = (_13921 * _784_fa_base_color) * i.vertex_color;\n    float3 _13612 = i.world_normal;\n    float2 _13635 = 0.0f.xx;\n    if (_784_fa_maps.z > 0.5f)\n    {\n        float2 _8511 = ddx(i.uv);\n        float2 _8515 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_784_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _784_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8511;\n            float2 param_26 = _8515;\n            float param_27 = _784_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _8511;\n            float2 param_32 = _8515;\n            float4 param_33 = param_28;\n            float param_34 = _784_fa_vt[1].w;\n            float4 _8554 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8511;\n            float2 param_36 = _8515;\n            float4 param_37 = param_29;\n            float param_38 = _784_fa_vt[1].w;\n            float4 _8565 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _8554.xy, _8554.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _8565.xy, _8565.zw), param_30.xxxx);\n            if (_784_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _784_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _784_fa_env_horizon.w);\n        }\n        float param_42 = _784_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8624 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8624 * 2.0f) - 1.0f.xxx;\n        bool _8631 = _784_fa_layers_f.w > 0.5f;\n        bool _8638;\n        if (_8631)\n        {\n            _8638 = _784_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8638 = _8631;\n        }\n        if (_8638)\n        {\n            _13635 = m.xy;\n        }\n        else\n        {\n            float3 _8647 = m;\n            float2 _8649 = _8647.xy * _784_fa_maps.x;\n            float3 _13930 = _8647;\n            _13930.x = _8649.x;\n            _13930.y = _8649.y;\n            m = _13930;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _13930;\n            _13612 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8663 = ddx(i.uv);\n    float2 _8667 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_784_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _784_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8663;\n        float2 param_51 = _8667;\n        float param_52 = _784_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _8663;\n        float2 param_57 = _8667;\n        float4 param_58 = param_53;\n        float param_59 = _784_fa_vt[2].w;\n        float4 _8706 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8663;\n        float2 param_61 = _8667;\n        float4 param_62 = param_54;\n        float param_63 = _784_fa_vt[2].w;\n        float4 _8717 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _8706.xy, _8706.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _8717.xy, _8717.zw), param_55.xxxx);\n        if (_784_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _784_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _784_fa_env_horizon.w);\n    }\n    float param_67 = _784_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8775 = fa_tex_fix(param_69, param_70);\n    float4 _13934 = mrt;\n    _13934.x = _8775.x;\n    _13934.y = _8775.y;\n    _13934.z = _8775.z;\n    mrt = _13934;\n    float2 _8799 = ddx(i.uv);\n    float2 _8803 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_784_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _784_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8799;\n        float2 param_74 = _8803;\n        float param_75 = _784_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _8799;\n        float2 param_80 = _8803;\n        float4 param_81 = param_76;\n        float param_82 = _784_fa_vt[3].w;\n        float4 _8842 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8799;\n        float2 param_84 = _8803;\n        float4 param_85 = param_77;\n        float param_86 = _784_fa_vt[3].w;\n        float4 _8853 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _8842.xy, _8842.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _8853.xy, _8853.zw), param_78.xxxx);\n        if (_784_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _784_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _784_fa_env_horizon.w);\n    }\n    float param_90 = _784_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8912 = fa_tex_fix(param_92, param_93);\n    float2 _8924 = ddx(i.uv);\n    float2 _8928 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_784_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _784_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8924;\n        float2 param_97 = _8928;\n        float param_98 = _784_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _8924;\n        float2 param_103 = _8928;\n        float4 param_104 = param_99;\n        float param_105 = _784_fa_vt[4].w;\n        float4 _8967 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8924;\n        float2 param_107 = _8928;\n        float4 param_108 = param_100;\n        float param_109 = _784_fa_vt[4].w;\n        float4 _8978 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _8967.xy, _8967.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _8978.xy, _8978.zw), param_101.xxxx);\n        if (_784_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _784_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _784_fa_env_horizon.w);\n    }\n    if (_784_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _784_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _9048 = fa_tex_fix(param_115, param_116);\n    float _13617 = _784_fa_layers_a.x;\n    float _13618 = _784_fa_layers_a.y;\n    float _13621 = _784_fa_layers_a.z;\n    float _13620 = _784_fa_layers_b.w;\n    float _13623 = _784_fa_layers_c.x;\n    if (_784_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_784_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _13617 *= _8912.y;\n            _13618 *= _8912.z;\n            _13620 *= occ_t.w;\n        }\n        if (_784_fa_layers_c.z > 1.5f)\n        {\n            _13621 *= mrt.x;\n            _13623 *= mrt.w;\n        }\n    }\n    Surface _13662 = { _8491.xyz, _8491.w, _13612, clamp(_784_fa_pbr.x * _8775.z, 0.0f, 1.0f), clamp(_784_fa_pbr.y * _8775.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_784_fa_maps.y * (_8912.x - 1.0f)), _784_fa_emissive.xyz + (_784_fa_model_emissive.xyz * _9048), _13617, _13618, _784_fa_layers_b.xyz, _13620, _13621, _784_fa_layers_a.w, _13623, _784_fa_layers_c.y, _784_fa_layers_d.xyz, _784_fa_tr_a.x, _784_fa_tr_a.y, _784_fa_tr_b.xyz, _784_fa_tr_a.z, _784_fa_layers_e.x, _784_fa_layers_e.y, _784_fa_layers_e.z, _784_fa_layers_f.xyz, _784_fa_layers_e.w, _13635 };\n    return _13662;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _11910 = fa_light_texel(param);\n    float2 _11915;\n    if ((level & 1) == 0)\n    {\n        _11915 = _11910.xy;\n    }\n    else\n    {\n        _11915 = _11910.zw;\n    }\n    float2 _11933 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _11947 = min(floor((uv * _11933) * 0.0078125f.xx), ceil(_11933 * 0.0078125f.xx) - 1.0f.xx);\n    int _11963 = (int(_11915.x) + (int(_11947.y) * int(_11915.y))) + int(_11947.x);\n    int param_1 = (base_levels + 8) + (_11963 >> 2);\n    float4 _11971 = fa_light_texel(param_1);\n    int _11974 = _11963 & 3;\n    float _11978;\n    if (_11974 == 0)\n    {\n        _11978 = _11971.x;\n    }\n    else\n    {\n        float _11986;\n        if (_11974 == 1)\n        {\n            _11986 = _11971.y;\n        }\n        else\n        {\n            float _11994;\n            if (_11974 == 2)\n            {\n                _11994 = _11971.z;\n            }\n            else\n            {\n                _11994 = _11971.w;\n            }\n            _11986 = _11994;\n        }\n        _11978 = _11986;\n    }\n    float _12008 = max(_11978 - 1.0f, 0.0f);\n    float _12012 = floor(_12008 * 0.000244140625f);\n    float _12017 = _12008 - (_12012 * 4096.0f);\n    float _12021 = floor(_12017 * 0.015625f);\n    float2 _12037 = max(floor(g0.yz * exp2(-_12012)), 1.0f.xx);\n    return float4(((float2(_12017 - (_12021 * 64.0f), _12021) * 136.0f) + 4.0f.xx) + clamp((uv * _12037) - (min(floor(_11947 * exp2(float(level) - _12012)), ceil(_12037 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _12037);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _12084 = int(_784_fa_retro_b.w + 0.5f);\n    int param = _12084 - 1;\n    float4 _12089 = fa_light_texel(param);\n    int param_1 = _12084;\n    float4 _12094 = fa_light_texel(param_1);\n    int param_2 = _12084 + 1;\n    float4 _12099 = fa_light_texel(param_2);\n    int param_3 = _12084 + 2;\n    float4 _12104 = fa_light_texel(param_3);\n    int param_4 = _12084 + 3;\n    float4 _12109 = fa_light_texel(param_4);\n    int param_5 = _12084 + 4;\n    float4 _12114 = fa_light_texel(param_5);\n    float4 _12120 = float4(world, 1.0f);\n    float _12127 = dot(_12094, _12120);\n    float3 _12134 = ddx(world);\n    float3 _12137 = ddy(world);\n    float2 _12142 = _12109.xy;\n    float2 _12145 = (float3(dot(_12089, _12120), _12127, dot(_12099, _12120)).xz * _12142) + 0.5f.xx;\n    bool _12149 = any(bool2(_12145.x < 0.0f.xx.x, _12145.y < 0.0f.xx.y));\n    bool _12156;\n    if (!_12149)\n    {\n        _12156 = any(bool2(_12145.x > 1.0f.xx.x, _12145.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _12156 = _12149;\n    }\n    if (_12156)\n    {\n        return;\n    }\n    float3 _12162 = _12089.xyz;\n    float3 _12166 = _12099.xyz;\n    float2 _12174 = _12104.yz;\n    float2 _12175 = (float2(dot(_12162, _12134), dot(_12166, _12134)) * _12142) * _12174;\n    float2 _12191 = (float2(dot(_12162, _12137), dot(_12166, _12137)) * _12142) * _12174;\n    float _12195 = dot(_12175, _12175);\n    float _12199 = dot(_12191, _12191);\n    float4 param_6 = _12104;\n    int param_7 = int(_12104.x + 0.5f);\n    float2 param_8 = _12145;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_12195, _12199), max(_12195, _12199) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _12109.z - 1.0f));\n    float4 _12232 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _12237 = _12232.xy - 0.5f.xx;\n    float2 _12240 = floor(_12237);\n    int2 _12241 = int2(_12240);\n    float2 _12252 = _12237 - _12240;\n    float4 _12259 = fa_emissive_tex.Load(int3(_12241, 0));\n    float4 _12267 = fa_emissive_tex.Load(int3(_12241 + int2(1, 0), 0));\n    float4 _12275 = fa_emissive_tex.Load(int3(_12241 + int2(0, 1), 0));\n    float4 _12283 = fa_emissive_tex.Load(int3(_12241 + int2(1, 1), 0));\n    int2 _12290 = _12241 + int2(int(_12104.w + 0.5f), 0);\n    float4 _12292 = fa_emissive_tex.Load(int3(_12290, 0));\n    float4 _12302 = fa_emissive_tex.Load(int3(_12290 + int2(1, 0), 0));\n    float4 _12312 = fa_emissive_tex.Load(int3(_12290 + int2(0, 1), 0));\n    float4 _12322 = fa_emissive_tex.Load(int3(_12290 + int2(1, 1), 0));\n    float _12333 = ((_12259.w * 65280.0f) + (_12292.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12342 = ((_12267.w * 65280.0f) + (_12302.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12351 = ((_12275.w * 65280.0f) + (_12312.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12360 = ((_12283.w * 65280.0f) + (_12322.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _12367 = _12252.x;\n    float _12375 = _12252.y;\n    float _12378 = _12114.y;\n    float _12393 = 1.0f - smoothstep(0.0f, _784_fa_leaf_b.w, (_12127 - (_12114.x + (lerp(lerp(_12333, _12342, _12367), lerp(_12351, _12360, _12367), _12375) * _12378))) * _12114.z);\n    if (_12393 <= 0.0f)\n    {\n        return;\n    }\n    float4 _12404 = _12367.xxxx;\n    float4 _12414 = _12375.xxxx;\n    float4 _12415 = lerp(lerp(_12259, _12267, _12404), lerp(_12275, _12283, _12404), _12414);\n    float4 _12432 = lerp(lerp(_12292, _12302, _12404), lerp(_12312, _12322, _12404), _12414);\n    float2 _12442 = 1.0f.xx / max(_12142 * _12232.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _12480 = (_12432.xy * 2.0f) - 1.0f.xx;\n    float3 _12500 = (normalize(float3(-((lerp(_12342 - _12333, _12360 - _12351, _12375) * _12378) / _12442.x), 1.0f, -((lerp(_12351 - _12333, _12360 - _12342, _12367) * _12378) / _12442.y))) * sqrt(max(1.0f - dot(_12480, _12480), 0.0f))) + float3(_12480.x, 0.0f, _12480.y);\n    float3 _12525;\n    if (_12109.w > 0.5f)\n    {\n        float3 param_10 = _12415.xyz;\n        float param_11 = 1.0f;\n        float3 _12532 = fa_tex_fix(param_10, param_11);\n        _12525 = _12532;\n    }\n    else\n    {\n        _12525 = _12415.xyz;\n    }\n    float3 _12538 = _12393.xxx;\n    s.albedo = lerp(s.albedo, _12525, _12538);\n    s.normal = normalize(lerp(s.normal, normalize(((_12162 * _12500.x) + (_12094.xyz * _12500.y)) + (_12166 * _12500.z)), _12538));\n    s.roughness = lerp(s.roughness, _12432.z, _12393);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1952 = rect.zw - rect.xy;\n    float2 _1956 = _1952 * atlas;\n    float2 _1960 = ddx * _1956;\n    float2 _1964 = ddy * _1956;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1952), clamp(0.5f * log2(max(max(dot(_1960, _1960), dot(_1964, _1964)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1997 = _784_fa_counts.y < 0.5f;\n    bool _2004;\n    if (!_1997)\n    {\n        _2004 = _784_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2004 = _1997;\n    }\n    if (_2004)\n    {\n        return;\n    }\n    float3 _2010 = ddx(world_pos);\n    float3 _2013 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2017 = fa_cluster_texel(param);\n    int _2021 = int(_2017.w);\n    if (_2021 < 1)\n    {\n        return;\n    }\n    int _2031 = int(_784_fa_counts.y + 0.5f);\n    int param_1 = _2031;\n    float4 _2035 = fa_light_texel(param_1);\n    float2 _2038 = _2035.yz;\n    int _2042 = int(_2035.w);\n    int param_2 = _2031 + 1;\n    float4 _2047 = fa_light_texel(param_2);\n    float _2048 = _2047.x;\n    int _2054 = int(_784_fa_counts.w + 0.5f) - 1;\n    int _2058 = int(_2017.z);\n    float3 _2323;\n    for (int k = 0; k < _2021; k++)\n    {\n        int _2071 = _2058 + k;\n        int param_3 = _2042 + (_2071 >> 2);\n        int _2088 = (_2031 + 2) + (int(fa_light_texel(param_3)[_2071 & 3]) * 7);\n        int param_4 = _2088 + 6;\n        float4 _2093 = fa_light_texel(param_4);\n        if (((int(_2093.w + 0.5f) >> _2054) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2088;\n        float4 _2108 = fa_light_texel(param_5);\n        int param_6 = _2088 + 1;\n        float4 _2113 = fa_light_texel(param_6);\n        int param_7 = _2088 + 2;\n        float4 _2118 = fa_light_texel(param_7);\n        float3 _2121 = _2108.xyz;\n        float _2126 = dot(_2121, world_pos) + _2108.w;\n        float3 _2128 = _2113.xyz;\n        float _2133 = dot(_2128, world_pos) + _2113.w;\n        float3 _2135 = _2118.xyz;\n        float _2140 = dot(_2135, world_pos) + _2118.w;\n        bool _2145 = abs(_2126) > 0.5f;\n        bool _2153;\n        if (!_2145)\n        {\n            _2153 = abs(_2133) > 0.5f;\n        }\n        else\n        {\n            _2153 = _2145;\n        }\n        bool _2161;\n        if (!_2153)\n        {\n            _2161 = abs(_2140) > 0.5f;\n        }\n        else\n        {\n            _2161 = _2153;\n        }\n        if (_2161)\n        {\n            continue;\n        }\n        float _2176 = clamp(dot(geo_normal, normalize(_2135)) * _2093.z, 0.0f, 1.0f);\n        if (_2176 <= 0.0f)\n        {\n            continue;\n        }\n        float _2196 = (clamp((0.5f - abs(_2140)) * 10.0f, 0.0f, 1.0f) * _2176) * _2093.x;\n        float2 _2204 = float2(_2126 + 0.5f, 0.5f - _2133);\n        float2 _2214 = float2(dot(_2121, _2010), dot(_2128, _2010));\n        float2 _2224 = float2(dot(_2121, _2013), dot(_2128, _2013));\n        int param_8 = _2088 + 5;\n        float4 _2229 = fa_light_texel(param_8);\n        int param_9 = _2088 + 3;\n        float4 _2234 = fa_light_texel(param_9);\n        int param_10 = _2088 + 4;\n        float4 _2239 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2229.xyz;\n        bool _2249 = _2234.z > _2234.x;\n        if (_2249)\n        {\n            float4 param_11 = _2234;\n            float2 param_12 = _2204;\n            float2 param_13 = _2038;\n            float2 param_14 = _2214;\n            float2 param_15 = _2224;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2048 > 0.5f) && (_2048 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2275 = fa_dc_to_linear(param_16);\n                float4 _13713 = tx;\n                _13713.x = _2275.x;\n                _13713.y = _2275.y;\n                _13713.z = _2275.z;\n                tx = _13713;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2196 * tex_a) * _2229.w, 0.0f, 1.0f).xxx);\n        if (_2239.z > _2239.x)\n        {\n            float4 param_17 = _2239;\n            float2 param_18 = _2204;\n            float2 param_19 = _2038;\n            float2 param_20 = _2214;\n            float2 param_21 = _2224;\n            float4 _2319 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2048 > 1.5f)\n            {\n                float3 param_22 = _2319.xyz;\n                float3 _2329 = fa_dc_to_srgb(param_22);\n                _2323 = _2329;\n            }\n            else\n            {\n                _2323 = _2319.xyz;\n            }\n            float3 _2338 = (_2323 * 2.0f) - 1.0f.xxx;\n            float2 _2343 = _2338.xy * _2093.y;\n            float3 _2365 = (normalize(_2121) * _2343.x) + (normalize(_2128) * _2343.y);\n            float3 _2368 = normalize(normal);\n            normal = normalize(lerp(_2368, normalize((_2368 * max(_2338.z, 0.0500000007450580596923828125f)) + (_2365 - (_2368 * dot(_2368, _2365)))), clamp(_2196 * (_2249 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9379 = ix < org.x;\n    bool _9388;\n    if (!_9379)\n    {\n        _9388 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9388 = _9379;\n    }\n    bool _9396;\n    if (!_9388)\n    {\n        _9396 = iz < org.y;\n    }\n    else\n    {\n        _9396 = _9388;\n    }\n    bool _9405;\n    if (!_9396)\n    {\n        _9405 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9405 = _9396;\n    }\n    if (_9405)\n    {\n        return 0.0f;\n    }\n    int _9415 = ((ix & 31) * 32) + (iz & 31);\n    int _9420 = base + (_9415 >> 2);\n    float4 _9431 = fa_light_tex.Load(int3(int2(_9420 & 1023, _9420 >> 10), 0));\n    int _9434 = _9415 & 3;\n    float _9438;\n    if (_9434 == 0)\n    {\n        _9438 = _9431.x;\n    }\n    else\n    {\n        float _9446;\n        if (_9434 == 1)\n        {\n            _9446 = _9431.y;\n        }\n        else\n        {\n            float _9454;\n            if (_9434 == 2)\n            {\n                _9454 = _9431.z;\n            }\n            else\n            {\n                _9454 = _9431.w;\n            }\n            _9446 = _9454;\n        }\n        _9438 = _9446;\n    }\n    return float(y < (_9438 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_784_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9484 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9489 = _9484.xz - 0.5f.xx;\n    float2 _9492 = floor(_9489);\n    float2 _9496 = _9489 - _9492;\n    int _9500 = int(_9492.x);\n    int _9504 = int(_9492.y);\n    int _9508 = int(_784_fa_weather3.x);\n    int2 _9516 = int2(int(_784_fa_weather3.y), int(_784_fa_weather3.z));\n    int param = _9500;\n    int param_1 = _9504;\n    float _9524 = _9484.y;\n    float param_2 = _9524;\n    int param_3 = _9508;\n    int2 param_4 = _9516;\n    int _9532 = _9500 + 1;\n    int param_5 = _9532;\n    int param_6 = _9504;\n    float param_7 = _9524;\n    int param_8 = _9508;\n    int2 param_9 = _9516;\n    int _9546 = _9504 + 1;\n    int param_10 = _9500;\n    int param_11 = _9546;\n    float param_12 = _9524;\n    int param_13 = _9508;\n    int2 param_14 = _9516;\n    int param_15 = _9532;\n    int param_16 = _9546;\n    float param_17 = _9524;\n    int param_18 = _9508;\n    int2 param_19 = _9516;\n    float _9576 = _9496.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9576), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9576), _9496.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _784_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9166 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9176 = _9166 + dot(_9166, _9166.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9176.x + _9176.y) * _9176.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9190 = floor(p);\n    float2 _9193 = frac(p);\n    float2 _9201 = (_9193 * _9193) * (3.0f.xx - (_9193 * 2.0f));\n    float2 _9206 = mod(_9190, period.xx);\n    float2 _9213 = mod(_9190 + 1.0f.xx, period.xx);\n    float2 param = _9206;\n    float2 param_1 = float2(_9213.x, _9206.y);\n    float _9225 = _9201.x;\n    float2 param_2 = float2(_9206.x, _9213.y);\n    float2 param_3 = _9213;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9225), lerp(fa_hash21(param_2), fa_hash21(param_3), _9225), _9201.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9268 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9268 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9276 = xz * 3.0f;\n    float2 _9282 = mod(floor(_9276), 3840.0f.xx);\n    float2 param = _9282 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9300 = frac(_9276) - 0.5f.xx;\n    float2 param_1 = _9282 + 3.0f.xx;\n    float2 param_2 = _9282 + 29.0f.xx;\n    float2 _9318 = _9300 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9282 + 17.0f.xx;\n    float _9330 = frac((_784_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9333 = length(_9318);\n    float _9338 = _9333 - (_9330 * 0.3499999940395355224609375f);\n    return (_9318 / max(_9333, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9338 * 70.0f) * (((1.0f - _9330) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9338)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9300.x), abs(_9300.y))))) * _9268);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9592 = clamp(_784_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9592;\n    float _9596 = clamp(_784_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9596;\n    float _9600 = clamp(_784_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9600;\n    if (((_9592 <= 0.0f) && (_9596 <= 0.0f)) && (_9600 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9618 = 1.0f - fa_shelter(param);\n    float _9620 = wet;\n    float _9621 = _9620 * _9618;\n    wet = _9621;\n    float _9623 = snow;\n    float _9624 = _9623 * _9618;\n    snow = _9624;\n    float _9626 = pud;\n    float _9627 = _9626 * _9618;\n    pud = _9627;\n    if (((_9621 <= 0.0f) && (_9624 <= 0.0f)) && (_9627 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9642 = s.normal;\n    float _9646 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9642).y);\n    float _9649 = s.metallic;\n    float _9651 = 1.0f - clamp(_9649, 0.0f, 1.0f);\n    float _9655 = 1.0f - _9646;\n    float _9656 = wet * _9655;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9656) * _9651));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9656);\n    float _9679 = (0.300000011920928955078125f * _9656) * _9651;\n    if (_9679 > s.clearcoat)\n    {\n        s.clearcoat = _9679;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9692;\n    if (pud > 0.0f)\n    {\n        _9692 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9692 = 0.0f;\n    }\n    if (_9692 > 0.0f)\n    {\n        float2 _9710 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9710 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9710 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9744 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9692) * _9655;\n        if (_9744 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9744.xxx);\n            float _9759 = clamp(_784_fa_weather2.x, 0.0f, 1.0f);\n            if (_9759 > 0.0f)\n            {\n                float2 param_5 = _9710;\n                float param_6 = _9759;\n                float param_7 = fa_footprint;\n                float2 _9771 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9771.x, 0.0f, _9771.y) * _9744);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9744));\n            s.metallic *= (1.0f - _9744);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9744);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9744);\n            s.clearcoat = max(s.clearcoat, _9744);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_784_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9646 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9655;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9646);\n    s.clearcoat *= _9655;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _10475 = float(3 << rootLevel);\n    float span = _10475;\n    float3 _10481 = floor(rel / _10475.xxx);\n    bool _10484 = any(bool3(_10481.x < 0.0f.xxx.x, _10481.y < 0.0f.xxx.y, _10481.z < 0.0f.xxx.z));\n    bool _10492;\n    if (!_10484)\n    {\n        _10492 = any(bool3(_10481.x >= dims.x, _10481.y >= dims.y, _10481.z >= dims.z));\n    }\n    else\n    {\n        _10492 = _10484;\n    }\n    if (_10492)\n    {\n        return 0;\n    }\n    int _10512 = int((_10481.x + (dims.x * (_10481.y + (dims.y * _10481.z)))) + 0.5f);\n    int param = base + (_10512 / 4);\n    int code = int(fa_light_texel(param)[_10512 & 3]);\n    float3 org = _10481 * span;\n    int _10530 = rootLevel + 2;\n    for (int k = 0; (k < _10530) && (code > 0); k++)\n    {\n        float _10543 = span;\n        float _10544 = _10543 * 0.5f;\n        span = _10544;\n        float3 _10546 = org;\n        float3 _10551 = step(_10546 + _10544.xxx, rel);\n        org = _10546 + (_10551 * _10544);\n        int _10569 = int(((_10551.x + (2.0f * _10551.y)) + (4.0f * _10551.z)) + 0.5f);\n        int param_1 = (base + code) + (_10569 / 4);\n        code = int(fa_light_texel(param_1)[_10569 & 3]);\n    }\n    int _10586;\n    if (code < 0)\n    {\n        _10586 = -code;\n    }\n    else\n    {\n        _10586 = 0;\n    }\n    return _10586;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5667_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5667_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5628 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5631 = _5628.x;\n    float _5633 = _5628.z;\n    float2 e = float2(_5631, _5633);\n    if (_5628.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5633)) * ((_5631 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5631)) * ((_5633 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _10601 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _10609 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _10617 = fa_light_texel(param_2);\n    float _10621 = max(_10601.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10629 = (fa_world_pos - _10601.xyz) / _10621.xxx;\n    int _10636 = region + int(_10617.x + 0.5f);\n    int param_3 = _10636;\n    float3 param_4 = _10629;\n    float3 param_5 = _10609.xyz;\n    int param_6 = int(_10609.w + 0.5f);\n    int _10650 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_10650 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _10664 = _10629 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _10668 = _10636 + _10650;\n    int param_7 = _10668;\n    float4 _10670 = fa_light_texel(param_7);\n    bool _10674 = _10670.x < 0.0f;\n    int _10677;\n    if (_10674)\n    {\n        _10677 = min(int(_10670.y + 0.5f), 8);\n    }\n    else\n    {\n        _10677 = 1;\n    }\n    float _10691 = 0.3257350027561187744140625f * n.y;\n    float _10695 = 0.3257350027561187744140625f * n.z;\n    float _10699 = 0.3257350027561187744140625f * n.x;\n    float _10706 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10713 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10722 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10729 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10742 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _10752 = 8 + int(_10617.w);\n    int _10764;\n    float _10920;\n    float _10933;\n    float _10947;\n    for (int i = 0; i < _10677; i++)\n    {\n        if (_10674)\n        {\n            int param_8 = (_10668 + 1) + (i / 4);\n            _10764 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10764 = _10650;\n        }\n        float4 brick = _10670;\n        if (_10674)\n        {\n            int param_9 = _10636 + _10764;\n            brick = fa_light_texel(param_9);\n        }\n        int _10797 = int(brick.x + 0.5f);\n        int _10800 = _10797 & 15;\n        float _10804 = float(1 << _10800);\n        bool _10807 = !_10674;\n        bool _10813;\n        if (_10807)\n        {\n            _10813 = (_10797 & 16) != 0;\n        }\n        else\n        {\n            _10813 = _10807;\n        }\n        bool _10817 = (_10797 & 32) != 0;\n        float3 spot = _10629;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_10674)\n        {\n            float3 _10826 = spot;\n            float3 _10835 = clamp(_10826, brick.yzw, brick.yzw + (3.0f * _10804).xxx);\n            float _10842 = 1.0f - (length(_10826 - _10835) / _10804);\n            within = _10842;\n            spot = _10835;\n            if (!(_10842 > 0.0f))\n            {\n                continue;\n            }\n            float _10852 = 1.0f - within;\n            pull = within / max(_10852 * _10852, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _10621 * _10804;\n            info.x = float(_10800);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _10879 = (spot - brick.yzw) / _10804.xxx;\n        float3 _10882 = floor(_10879);\n        float3 _10883 = clamp(_10882, 0.0f.xxx, 2.0f.xxx);\n        float3 _10888 = clamp(_10879 - _10883, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _10752; k++)\n        {\n            float _10906 = float(k & 1);\n            float _10910 = float((k >> 1) & 1);\n            float _10914 = float((k >> 2) & 1);\n            if (_10906 > 0.5f)\n            {\n                _10920 = _10888.x;\n            }\n            else\n            {\n                _10920 = 1.0f - _10888.x;\n            }\n            if (_10910 > 0.5f)\n            {\n                _10933 = _10888.y;\n            }\n            else\n            {\n                _10933 = 1.0f - _10888.y;\n            }\n            if (_10914 > 0.5f)\n            {\n                _10947 = _10888.z;\n            }\n            else\n            {\n                _10947 = 1.0f - _10888.z;\n            }\n            float w = (_10920 * _10933) * _10947;\n            float3 _10961 = _10883 + float3(_10906, _10910, _10914);\n            int _10974 = int(((_10961.x + (4.0f * _10961.y)) + (16.0f * _10961.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_10636 + _10764) + 1) + (_10974 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10994 = int(blocks[_10974 & 3]);\n            if (_10994 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_10994 < 0))\n            {\n                continue;\n            }\n            float2 _11021 = float2(float(_10994 % 102) * 10.0f, 1024.0f + (float(_10994 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_10817)\n            {\n                float2 param_11 = _11021 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _11044 = ((_10664 - (brick.yzw + (_10961 * _10804))) * _10621) - moved;\n            float _11047 = length(_11044);\n            if (_11047 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _11056 = _11044 / _11047.xxx;\n                float _11063 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_11056, n)) * 0.5f);\n                w *= (_11063 * _11063);\n                if (!_10813)\n                {\n                    float3 param_12 = _11056;\n                    float2 param_13 = (_11021 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _11084 = fa_gi_fetch(param_13);\n                    float _11091 = min(_11047 / _10617.y, 1.0f);\n                    float _11094 = _11084.x;\n                    if (_11091 > _11094)\n                    {\n                        float _11107 = max(_11084.y - (_11094 * _11094), 0.0f);\n                        float _11112 = _11091 - _11094;\n                        float _11121 = _11107 / max(_11107 + (_11112 * _11112), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_11121 * _11121) * _11121);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _11021 + float2(0.5f, 10.5f);\n            float4 _11141 = fa_gi_fetch(param_14);\n            float2 param_15 = _11021 + float2(1.5f, 10.5f);\n            float4 _11146 = fa_gi_fetch(param_15);\n            float2 param_16 = _11021 + float2(2.5f, 10.5f);\n            float4 _11151 = fa_gi_fetch(param_16);\n            float2 param_17 = _11021 + float2(3.5f, 10.5f);\n            float4 _11156 = fa_gi_fetch(param_17);\n            float2 param_18 = _11021 + float2(4.5f, 10.5f);\n            float4 _11161 = fa_gi_fetch(param_18);\n            float2 param_19 = _11021 + float2(5.5f, 10.5f);\n            float4 _11166 = fa_gi_fetch(param_19);\n            float2 param_20 = _11021 + float2(6.5f, 10.5f);\n            here += ((((((((((_11141.xyz * 0.2820948064327239990234375f) + (float3(_11141.w, _11146.xy) * _10691)) + (float3(_11146.zw, _11151.x) * _10695)) + (_11151.yzw * _10699)) + (_11156.xyz * _10706)) + (float3(_11156.w, _11161.xy) * _10713)) + (float3(_11161.zw, _11166.x) * _10722)) + (_11166.yzw * _10729)) + (fa_gi_fetch(param_20).xyz * _10742)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _11257 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_11257 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_11257 / total));\n        weights += _11257;\n        if (_10807 || (_11257 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10882, 1.0f.xxx), 2.0f);\n        }\n        if (_10674 && (_11257 > strongest))\n        {\n            strongest = _11257;\n            spacing = _10621 * _10804;\n            info.x = float(_10800);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _10617.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _11331 = !moving;\n    bool _11338;\n    if (_11331)\n    {\n        _11338 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11338 = _11331;\n    }\n    if (_11338)\n    {\n        return;\n    }\n    float4 _11343 = slot;\n    float _11345 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11343;\n    spacing = _11345;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _11354 = left * layer.w;\n    bool _11357 = !(left > 0.001000000047497451305389404296875f);\n    bool _11364;\n    if (!_11357)\n    {\n        _11364 = !(_11354 > 0.0f);\n    }\n    else\n    {\n        _11364 = _11357;\n    }\n    if (_11364)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11354);\n    left -= _11354;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _11382 = int(_784_fa_pv.x + 0.5f);\n    int _11387 = int(_784_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _11387) && (i < 8); i++)\n    {\n        int param = _11382;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _11429 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _11429;\n        if (!(_11429.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11387 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_784_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5608 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5608;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_784_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6260 = (1.0f - _784_fa_rpa_tile.w) - _784_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6265 = _784_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6260 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6265)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _784_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6260;\n            }\n        }\n        else\n        {\n            amb = _784_fa_ambient.xyz * _6260;\n        }\n    }\n    bool _6315 = _784_fa_rpa_tile.w > 0.0f;\n    if (_6315)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _784_fa_rpa_tile.xy;\n            float param_4 = _784_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _784_fa_rpa_tile.w);\n        }\n    }\n    bool _6346 = _784_fa_rpb_tile.w > 0.0f;\n    if (_6346)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _784_fa_rpb_tile.xy;\n            float param_7 = _784_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _784_fa_rpb_tile.w);\n        }\n    }\n    if ((_6265 || _6315) || _6346)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9860 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9865 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9870 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9875 = fa_light_texel(param_3);\n    bool _9878 = _9875.z < 0.5f;\n    bool _9886;\n    if (!_9878)\n    {\n        _9886 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9886 = _9878;\n    }\n    if (_9886)\n    {\n        return 0.0f.xxx;\n    }\n    float _9893 = max(_9860.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9896 = _9865.xyz;\n    float3 _9900 = _9860.xyz;\n    float3 _9904 = (fa_world_pos - _9900) / _9893.xxx;\n    float3 _9913 = min(_9904 + 0.5f.xxx, (_9896 - 0.5f.xxx) - _9904);\n    float _9922 = min(_9913.x, min(_9913.y, _9913.z));\n    if (!(_9922 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9937 = _9896 - 1.0f.xxx;\n    float3 _9938 = clamp(_9904, 0.0f.xxx, _9937);\n    float3 _9946 = min(floor(_9938), max(_9896 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9950 = _9938 - _9946;\n    float3 _9961 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9893));\n    int _9966 = int(_9870.y + 0.5f);\n    float _9971 = 0.3257350027561187744140625f * n.y;\n    float _9975 = 0.3257350027561187744140625f * n.z;\n    float _9979 = 0.3257350027561187744140625f * n.x;\n    float _9986 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9993 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10002 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10009 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10022 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _10029 = 8 + int(_9875.w);\n    float _10056;\n    float _10069;\n    float _10083;\n    for (int k = 0; k < _10029; k++)\n    {\n        float _10042 = float(k & 1);\n        float _10046 = float((k >> 1) & 1);\n        float _10050 = float((k >> 2) & 1);\n        if (_10042 > 0.5f)\n        {\n            _10056 = _9950.x;\n        }\n        else\n        {\n            _10056 = 1.0f - _9950.x;\n        }\n        if (_10046 > 0.5f)\n        {\n            _10069 = _9950.y;\n        }\n        else\n        {\n            _10069 = 1.0f - _9950.y;\n        }\n        if (_10050 > 0.5f)\n        {\n            _10083 = _9950.z;\n        }\n        else\n        {\n            _10083 = 1.0f - _9950.z;\n        }\n        float _10093 = (_10056 * _10069) * _10083;\n        if (!(_10093 > 0.0f))\n        {\n            continue;\n        }\n        float3 _10106 = min(_9946 + float3(_10042, _10046, _10050), _9937);\n        int _10126 = int(((_9870.x + _10106.x) + (_9865.x * (_10106.y + (_9865.y * _10106.z)))) + 0.5f);\n        float2 _10140 = float2(float(_10126 % _9966) * 10.0f, 1024.0f + (float(_10126 / _9966) * 11.0f));\n        float2 param_4 = _10140 + float2(9.5f, 10.5f);\n        float4 _10148 = fa_gi_fetch(param_4);\n        bool _10151 = _10148.y < 0.5f;\n        bool _10160;\n        if (!_10151)\n        {\n            _10160 = _10148.x > _9875.y;\n        }\n        else\n        {\n            _10160 = _10151;\n        }\n        if (_10160)\n        {\n            continue;\n        }\n        float3 _10172 = _9961 - (_9900 + (_10106 * _9893));\n        float _10175 = length(_10172);\n        float3 _10181 = _10172 / max(_10175, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10191 = max(9.9999997473787516355514526367188e-05f, (dot(-_10181, n) + 1.0f) * 0.5f);\n        float w = _10093 * (_10191 * _10191);\n        float3 param_5 = _10181;\n        float2 param_6 = (_10140 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10210 = fa_gi_fetch(param_6);\n        float _10217 = _10175 / max(_9870.z, 9.9999997473787516355514526367188e-05f);\n        float _10220 = _10210.x;\n        if (_10217 > _10220)\n        {\n            float _10233 = max(_10210.y - (_10220 * _10220), 0.0f);\n            float _10238 = _10217 - _10220;\n            float _10247 = _10233 / max(_10233 + (_10238 * _10238), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10247 * _10247) * _10247);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10140 + float2(0.5f, 10.5f);\n        float2 param_8 = _10140 + float2(1.5f, 10.5f);\n        float2 param_9 = _10140 + float2(2.5f, 10.5f);\n        float2 param_10 = _10140 + float2(3.5f, 10.5f);\n        float2 param_11 = _10140 + float2(4.5f, 10.5f);\n        float2 param_12 = _10140 + float2(5.5f, 10.5f);\n        float2 param_13 = _10140 + float2(6.5f, 10.5f);\n        float2 param_14 = _10140 + float2(7.5f, 10.5f);\n        float2 param_15 = _10140 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9971)) + (fa_gi_fetch(param_9).xyz * _9975)) + (fa_gi_fetch(param_10).xyz * _9979)) + (fa_gi_fetch(param_11).xyz * _9986)) + (fa_gi_fetch(param_12).xyz * _9993)) + (fa_gi_fetch(param_13).xyz * _10002)) + (fa_gi_fetch(param_14).xyz * _10009)) + (fa_gi_fetch(param_15).xyz * _10022)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9922 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10372;\n    if (_784_fa_gi.z > 0.5f)\n    {\n        _10372 = _9875.x;\n    }\n    else\n    {\n        _10372 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9870.w * _10372);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _10392 = _784_fa_stereo_px.x > 0.0f;\n    bool _10400;\n    if (_10392)\n    {\n        _10400 = gl_FragCoord.x >= _784_fa_stereo_px.x;\n    }\n    else\n    {\n        _10400 = _10392;\n    }\n    float4 _10401;\n    if (_10400)\n    {\n        _10401 = _784_fa_camera_pos_r;\n    }\n    else\n    {\n        _10401 = _784_fa_camera_pos;\n    }\n    float3 _10413 = normalize(_10401.xyz - fa_world_pos);\n    int _10418 = int(_784_fa_gi.x + 0.5f);\n    int _10423 = int(_784_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10423) && (k < 8); k++)\n    {\n        int param = _10418 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10413;\n        float3 _10448 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10453 = param_3 * left;\n        acc += (_10448 * _10453);\n        left -= _10453;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _11729 = 1.0f - fa_pv_cover;\n    float left = _11729;\n    if ((_784_fa_gi.y > 0.5f) && (_11729 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _11744 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _11744;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_784_fa_gi_px.x > 0.5f)\n    {\n        float4 _11785 = float4(fa_world_pos, 1.0f);\n        float2 _11804 = float2(dot(_784_fa_ct_vpx, _11785), dot(_784_fa_ct_vpy, _11785)) / max(dot(_784_fa_ct_vpw, _11785), 9.9999997473787516355514526367188e-05f).xx;\n        float _11813;\n        if (_784_fa_ct_a.y > 0.5f)\n        {\n            _11813 = (_11804.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _11813 = 0.5f - (_11804.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_11804.x * 0.5f) + 0.5f, _11813) * _784_fa_ct_a.zw), int2(0, 0), int2(_784_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_784_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _784_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_784_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6448 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6456 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6459 = int(_6448);\n    int _6462 = int(_6456);\n    float _6472 = _6456 - float(_6462);\n    int _6527 = (_6459 * 9) + _6462;\n    int _6547 = ((_6459 + 1) * 9) + _6462;\n    return lerp(lerp(_6523[_6527], _6523[_6527 + 1], _6472), lerp(_6523[_6547], _6523[_6547 + 1], _6472), _6448 - float(_6459));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13436 = false;\n    float _13437 = 1.0f;\n    float _13438 = 1.0f;\n    float _13439 = 1.0f;\n    float _13440 = 0.0f;\n    float _13441 = 0.0f;\n    float _13442 = 0.0f;\n    float _13443 = 0.0f;\n    float _13445 = 1.0f;\n    bool _13446 = false;\n    float3 _13447 = 0.0f.xxx;\n    float _13448 = 1.0f;\n    float _13449 = 1.0f;\n    float _13450 = 1.0f;\n    float _13451 = 0.0f;\n    float _13452 = 0.0f;\n    float3 _13453 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13454 = float3(0.0f, 0.0f, 1.0f);\n    float _13455 = 1.0f;\n    float _13456 = 1.0f;\n    bool _13457 = false;\n    float _13458 = 0.0f;\n    float3 _13459 = float3(1.0f, 0.0f, 0.0f);\n    float _13460 = 0.0f;\n    float _13461 = 0.0f;\n    float3 _13462 = 1.0f.xxx;\n    float _13463 = 0.0f;\n    float _6606 = clamp(s.specular, 0.0f, 1.0f);\n    float _6610 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6615 = (_6606 != 1.0f) || (_6610 != 1.5f);\n    bool _6623;\n    if (!_6615)\n    {\n        _6623 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6623 = _6615;\n    }\n    if (_6623)\n    {\n        float _6631 = (_6610 - 1.0f) / (_6610 + 1.0f);\n        f0 = lerp(min((_6631 * _6631).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6606, s.albedo, metallic.xxx);\n        _13437 = lerp(_6606, 1.0f, metallic);\n        _13436 = true;\n    }\n    float _6658 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6658 > 0.0f)\n    {\n        float _6666 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13440 = _6658;\n        _13441 = _6666;\n        float _6673 = _6666 * _6666;\n        _13442 = _6673;\n        _13443 = _6673 * _6673;\n        float _6685 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13445 = _6685;\n        _13438 = 1.0f - (_6658 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6685, 0.0f, 1.0f), 5.0f))));\n        _13436 = true;\n    }\n    float3 _6704 = max(s.sheen_color, 0.0f.xxx);\n    float _6713 = max(_6704.x, max(_6704.y, _6704.z));\n    if (_6713 > 0.0f)\n    {\n        float _6721 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13446 = true;\n        _13447 = _6704;\n        _13448 = _6721;\n        _13449 = _6721 * _6721;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6721;\n        float _6738 = fa_sheen_albedo(param, param_1);\n        _13451 = _6738;\n        _13450 = 1.0f - min(_6713 * _6738, 1.0f);\n        _13436 = true;\n    }\n    _13439 = _13438 * _13450;\n    float _6757 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6757 != 0.0f)\n    {\n        float3 _6772 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6772;\n        if (dot(_6772, _6772) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6784 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6784.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6784.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6784.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6788 = t;\n        float3 _6789 = normalize(_6788);\n        t = _6789;\n        float3 _6814 = normalize((_6789 * cos(s.anisotropy_rotation)) + ((cross(n, _6789) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13453 = _6814;\n        _13454 = cross(n, _6814);\n        float _6824 = roughness * roughness;\n        float _6830 = lerp(_6824, 1.0f, _6757 * _6757);\n        bool _6832 = _6757 > 0.0f;\n        _13455 = _6832 ? _6830 : _6824;\n        _13456 = _6832 ? _6824 : _6830;\n        _13452 = _6757;\n        _13436 = true;\n    }\n    float _6849 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6849 > 0.0f)\n    {\n        float3 _6864 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6864;\n        if (dot(_6864, _6864) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6875 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6875.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6875.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6875.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6879 = t_1;\n        float3 _6880 = normalize(_6879);\n        t_1 = _6880;\n        float3 _6889 = cross(n, _6880) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13459 = normalize((t_1 * s.hair_flow.x) + (_6889 * s.hair_flow.y));\n        }\n        else\n        {\n            _13459 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6889 * sin(s.anisotropy_rotation)));\n        }\n        _13457 = true;\n        _13458 = _6849;\n        _13460 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13461 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13462 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13463 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6849;\n        _13436 = true;\n    }\n    FaLayers _13492 = { _13436, _13437, _13438, _13439, _13440, _13441, _13442, _13443, i.world_normal, _13445, _13446, _13447, _13448, _13449, _13450, _13451, _13452, _13453, _13454, _13455, _13456, _13457, _13458, _13459, _13460, _13461, _13462, _13463 };\n    return _13492;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6412 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6415 = _6412.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6415 * _6415, exp2((-9.27999973297119140625f) * ndv)) * _6415) + _6412.y)) + _6412.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5847 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5854 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5861 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5867 = dot(bx.xyz, d);\n    float _5871 = dot(by.xyz, d);\n    float _5875 = dot(bz.xyz, d);\n    float _5881;\n    if (_5867 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5881 = (1.0f - _5847) / _5867;\n    }\n    else\n    {\n        float _5895;\n        if (_5867 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5895 = ((-1.0f) - _5847) / _5867;\n        }\n        else\n        {\n            _5895 = 1000000015047466219876688855040.0f;\n        }\n        _5881 = _5895;\n    }\n    float tx = _5881;\n    float _5912;\n    if (_5871 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5912 = (1.0f - _5854) / _5871;\n    }\n    else\n    {\n        float _5925;\n        if (_5871 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5925 = ((-1.0f) - _5854) / _5871;\n        }\n        else\n        {\n            _5925 = 1000000015047466219876688855040.0f;\n        }\n        _5912 = _5925;\n    }\n    float ty = _5912;\n    float _5941;\n    if (_5875 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5941 = (1.0f - _5861) / _5875;\n    }\n    else\n    {\n        float _5954;\n        if (_5875 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5954 = ((-1.0f) - _5861) / _5875;\n        }\n        else\n        {\n            _5954 = 1000000015047466219876688855040.0f;\n        }\n        _5941 = _5954;\n    }\n    float _5966 = tx;\n    float _5969 = (_5966 > 0.0f) ? _5966 : 1000000015047466219876688855040.0f;\n    tx = _5969;\n    float _5970 = ty;\n    float _5973 = (_5970 > 0.0f) ? _5970 : 1000000015047466219876688855040.0f;\n    ty = _5973;\n    float _5983 = min(_5969, min(_5973, (_5941 > 0.0f) ? _5941 : 1000000015047466219876688855040.0f));\n    if (_5983 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5999 = (fa_world_pos + (d * _5983)) - posw.xyz;\n    float3 _6004;\n    if (dot(_5999, _5999) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6004 = normalize(_5999);\n    }\n    else\n    {\n        _6004 = d;\n    }\n    return _6004;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5680;\n    if (lv == 0)\n    {\n        _5680 = 0.0f;\n    }\n    else\n    {\n        _5680 = res + 2.0f;\n    }\n    float _5690;\n    if (lv == 0)\n    {\n        _5690 = 0.0f;\n    }\n    else\n    {\n        _5690 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5680, _5690)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5736;\n    if (res > 64.5f)\n    {\n        _5736 = 5.0f;\n    }\n    else\n    {\n        _5736 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5751 = clamp(rough, 0.0f, 1.0f) * (_5736 - 1.0f);\n    int _5758 = int(min(floor(_5751), _5736 - 2.0f));\n    float _5763 = _5751 - float(_5758);\n    float3 param = d;\n    float2 _5767 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5758;\n    float2 param_4 = _5767;\n    float3 _5777 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5763 < 0.00200000009499490261077880859375f)\n    {\n        return _5777;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5758 + 1;\n    float2 param_8 = _5767;\n    return lerp(_5777, fa_probe_level(param_5, param_6, param_7, param_8), _5763.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6030 = (1.0f - _784_fa_rpa_tile.w) - _784_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6034 = _6030 > 0.0005000000237487256526947021484375f;\n    bool _6040;\n    if (_6034)\n    {\n        _6040 = _784_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6040 = _6034;\n    }\n    if (_6040)\n    {\n        float _6046 = rough * rough;\n        float _6075 = 0.60000002384185791015625f * _6046;\n        outc = lerp(lerp(_784_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_784_fa_env_horizon.xyz, _784_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6046)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6075, 0.0500000007450580596923828125f + _6075, d.y).xxx), ((_784_fa_env_sky.xyz + _784_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6046 * 0.60000002384185791015625f).xxx) * _6030;\n    }\n    float4 _6139;\n    float4 _6160;\n    float4 _6174;\n    float4 _6188;\n    float4 _6202;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _784_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6030;\n        bool _6129;\n        if (_6034)\n        {\n            _6129 = _784_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6129 = _6034;\n        }\n        bool run = _6129;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6139 = _784_fa_rpa_tile;\n            }\n            else\n            {\n                _6139 = _784_fa_rpb_tile;\n            }\n            origin = _6139.xy;\n            res = _6139.z;\n            wgt = _6139.w;\n            run = _6139.w > 0.0f;\n            if (t == 1)\n            {\n                _6160 = _784_fa_rpa_pos;\n            }\n            else\n            {\n                _6160 = _784_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6174 = _784_fa_rpa_bx;\n            }\n            else\n            {\n                _6174 = _784_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6188 = _784_fa_rpa_by;\n            }\n            else\n            {\n                _6188 = _784_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6202 = _784_fa_rpa_bz;\n            }\n            else\n            {\n                _6202 = _784_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6160;\n                float4 param_2 = _6174;\n                float4 param_3 = _6188;\n                float4 param_4 = _6202;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6968 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6968, _6968) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6968), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6996;\n            if (L.aniso >= 0.0f)\n            {\n                _6996 = L.b;\n            }\n            else\n            {\n                _6996 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6996, v), _6996), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7027 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7027.x) + (L.f90.xxx * _7027.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7097 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7097.x) + _7097.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7148 = clamp(s.metallic, 0.0f, 1.0f);\n    float _7152 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _7163 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7163;\n    float3 param_3 = i.view_dir;\n    float param_4 = _7148;\n    float param_5 = _7152;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _7148.xxx);\n    FaLayers _7180 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7180;\n    float3 param_8 = _7163;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _7152;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_784_fa_cl_info.x) + int(_784_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_784_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7474;\n    if (fa_lm.z > 0.5f)\n    {\n        _7474 = 0.0f;\n    }\n    else\n    {\n        _7474 = (1.0f - clamp(_784_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7490 = _784_fa_gi_px.y > 0.5f;\n    if ((_7474 >= 1.0f) && (!_7490))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7505 = fa_light_texel(param_1);\n    bool _7520;\n    if (_7490)\n    {\n        _7520 = (int(_7505.y + 0.5f) & (int(_784_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7520 = _7490;\n    }\n    if (_7520)\n    {\n        return 0.0f;\n    }\n    bool _7525 = _7474 < 1.0f;\n    bool _7531;\n    if (_7525)\n    {\n        _7531 = _7505.w > 0.5f;\n    }\n    else\n    {\n        _7531 = _7525;\n    }\n    return _7531 ? _7474 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _951 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _964 = (c - (ru * hx)) - p;\n        float3 _970 = ru * (2.0f * hx);\n        float _976 = max(dot(_970, _970), 9.9999999392252902907785028219223e-09f);\n        float _980 = dot(_964, _970);\n        float t = clamp((-_980) / _976, 0.0f, 1.0f);\n        if (_951)\n        {\n            float _995 = dot(r, _970);\n            float _1001 = _976 - (_995 * _995);\n            if (abs(_1001) > (9.9999997473787516355514526367188e-06f * _976))\n            {\n                t = clamp(((dot(r, _964) * _995) - _980) / _1001, 0.0f, 1.0f);\n            }\n        }\n        return (p + _964) + (_970 * t);\n    }\n    float3 q = p;\n    float _1033 = dot(r, axis);\n    bool _1041;\n    if (_951)\n    {\n        _1041 = abs(_1033) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1041 = _951;\n    }\n    if (_1041)\n    {\n        float _1051 = dot(c - p, axis) / _1033;\n        if (_1051 > 0.0f)\n        {\n            q = p + (r * _1051);\n        }\n    }\n    float3 _1064 = q - c;\n    float2 xy = float2(dot(_1064, ru), dot(_1064, uu));\n    if (shape > 0.5f)\n    {\n        float _1079 = length(xy);\n        if (_1079 > hx)\n        {\n            xy *= (hx / _1079);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _832_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _832_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _870 = dot(d, right);\n    float _874 = dot(d, up);\n    float _885;\n    if (((_870 * _870) + (_874 * _874)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _885 = atan2(_874, _870) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _885 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_885 - floor(_885)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _657 = abs(d);\n    float _659 = _657.x;\n    float _661 = _657.y;\n    bool _662 = _659 >= _661;\n    bool _670;\n    if (_662)\n    {\n        _670 = _659 >= _657.z;\n    }\n    else\n    {\n        _670 = _662;\n    }\n    int _671;\n    if (_670)\n    {\n        _671 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _684;\n        if (_661 >= _657.z)\n        {\n            _684 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _684 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _671 = _684;\n    }\n    return _671;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1117 = fa_light_base(param);\n    bool _1121 = _784_fa_ambient.w > 4.5f;\n    int param_1 = _1117;\n    float4 _1125 = fa_light_texel(param_1);\n    int param_2 = _1117 + 1;\n    float4 _1130 = fa_light_texel(param_2);\n    float _1133 = _1130.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1143 = _1121 && (_1133 > 2.5f);\n    fa_light_is_area = _1143;\n    bool _1145 = _1133 < 0.5f;\n    float3 l;\n    if (_1145)\n    {\n        l = normalize(_1125.xyz);\n        if (_1121)\n        {\n            int param_3 = _1117 + 6;\n            float4 _1159 = fa_light_texel(param_3);\n            if (_1159.z > 0.5f)\n            {\n                int param_4 = _1117 + 4;\n                float4 _1169 = fa_light_texel(param_4);\n                int param_5 = _1117 + 5;\n                float4 _1174 = fa_light_texel(param_5);\n                float2 param_6 = _1159.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1169.xyz) * _1169.w, (-dot(world_pos, _1174.xyz)) * _1174.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1204 = _1125.xyz;\n        float3 _1206 = _1204 - world_pos;\n        float3 to_light = _1206;\n        float _1209 = length(_1206);\n        float reach = _1209;\n        bool front = true;\n        if (_1143)\n        {\n            int param_8 = _1117 + 7;\n            reach = max(_1209 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1117 + 4;\n            float4 _1233 = fa_light_texel(param_9);\n            int param_10 = _1117 + 5;\n            float4 _1238 = fa_light_texel(param_10);\n            int param_11 = _1117 + 6;\n            float4 _1243 = fa_light_texel(param_11);\n            float _1244 = _1243.w;\n            int param_12 = _1117 + 2;\n            float3 _1251 = normalize(fa_light_texel(param_12).xyz);\n            bool _1253 = _1244 > 1.5f;\n            bool _1261;\n            if (!_1253)\n            {\n                _1261 = dot(_1251, to_light) < 0.0f;\n            }\n            else\n            {\n                _1261 = _1253;\n            }\n            front = _1261;\n            float3 r = 0.0f.xxx;\n            bool _1267 = _784_fa_stereo_px.x > 0.0f;\n            bool _1278;\n            if (_1267)\n            {\n                _1278 = gl_FragCoord.x >= _784_fa_stereo_px.x;\n            }\n            else\n            {\n                _1278 = _1267;\n            }\n            float4 _1279;\n            if (_1278)\n            {\n                _1279 = _784_fa_camera_pos_r;\n            }\n            else\n            {\n                _1279 = _784_fa_camera_pos;\n            }\n            float3 _1292 = _1279.xyz - world_pos;\n            bool _1296 = dot(n, n) > 0.5f;\n            bool _1304;\n            if (_1296)\n            {\n                _1304 = dot(_1292, _1292) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1304 = _1296;\n            }\n            if (_1304)\n            {\n                r = reflect(-normalize(_1292), normalize(n));\n            }\n            float3 param_13 = _1204;\n            float3 param_14 = _1251;\n            float3 param_15 = _1233.xyz;\n            float3 param_16 = _1238.xyz;\n            float param_17 = _1233.w;\n            float param_18 = _1238.w;\n            float param_19 = _1244;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1340 = length(to_light);\n        dist = _1340;\n        l = to_light / max(_1340, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1354 = reach / max(_1125.w, 0.001000000047497451305389404296875f);\n        float _1360 = clamp(1.0f - (_1354 * _1354), 0.0f, 1.0f);\n        float _1362;\n        if (front)\n        {\n            _1362 = _1360 * _1360;\n        }\n        else\n        {\n            _1362 = 0.0f;\n        }\n        atten = _1362;\n        bool _1373 = _1133 < 2.5f;\n        if ((_1133 > 1.5f) && _1373)\n        {\n            int param_22 = _1117 + 2;\n            float4 _1381 = fa_light_texel(param_22);\n            float _1391 = _1381.w;\n            int param_23 = _1117 + 3;\n            float4 _1396 = fa_light_texel(param_23);\n            float _1397 = _1396.x;\n            float cos_inner = _1397;\n            if (_1397 > 1.5f)\n            {\n                cos_inner = lerp(_1391, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1391, cos_inner, dot(-l, normalize(_1381.xyz)));\n        }\n        if (_1121 && (_1133 < 1.5f))\n        {\n            int param_24 = _1117 + 6;\n            float4 _1421 = fa_light_texel(param_24);\n            if (_1421.z > 0.5f)\n            {\n                float3 _1429 = -to_light;\n                int param_25 = _1117 + 4;\n                int param_26 = _1117 + 5;\n                float3 _1443 = fa_light_texel(param_25).xyz;\n                float3 _1447 = fa_light_texel(param_26).xyz;\n                float3 _1456 = float3(dot(_1429, _1443), dot(_1429, _1447), dot(_1429, cross(_1443, _1447)));\n                float3 param_27 = _1456;\n                int _1460 = fa_cube_face(param_27);\n                int param_28 = _1460;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1487 = float2(dot(_1456, cross(param_29, param_30)), dot(_1456, param_30)) / max(dot(_1456, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1491 = _1460 / 3;\n                float2 param_31 = _1421.xy + (float2(float(_1460 - (_1491 * 3)), float(_1491)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1487.x), 0.5f - (0.5f * _1487.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1117 + 7;\n            float4 _1521 = fa_light_texel(param_33);\n            if (_1521.z > 0.5f)\n            {\n                int param_34 = _1117 + 2;\n                int param_35 = _1117 + 4;\n                int param_36 = _1117 + 5;\n                float2 param_37 = _1521.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1121 && _1373)\n            {\n                int param_42 = _1117 + 6;\n                float4 _1568 = fa_light_texel(param_42);\n                int param_43 = _1117 + 7;\n                float4 _1573 = fa_light_texel(param_43);\n                bool _1576 = _1568.z > 0.5f;\n                bool _1583;\n                if (!_1576)\n                {\n                    _1583 = _1573.z > 0.5f;\n                }\n                else\n                {\n                    _1583 = _1576;\n                }\n                if (_1583)\n                {\n                    int param_44 = _1117 + 2;\n                    float4 _1590 = fa_light_texel(param_44);\n                    float3 _1594 = normalize(_1590.xyz);\n                    int param_45 = _1117 + 4;\n                    float4 _1599 = fa_light_texel(param_45);\n                    int param_46 = _1117 + 5;\n                    float4 _1604 = fa_light_texel(param_46);\n                    if (_1576)\n                    {\n                        float3 _1612 = -to_light;\n                        float _1619 = _1590.w;\n                        float _1635 = 0.5f / max(dot(_1612, _1594) * (sqrt(max(1.0f - (_1619 * _1619), 0.0f)) / max(_1619, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1568.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1612, _1599.xyz) * _1635), 0.5f - (dot(_1612, _1604.xyz) * _1635));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1573.z > 0.5f)\n                    {\n                        float2 param_49 = _1573.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1594;\n                        float3 param_52 = _1599.xyz;\n                        float3 param_53 = _1604.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13424 = _1130.xyz * atten;\n    if (_1121)\n    {\n        _13424 *= fa_light_tint;\n    }\n    int _1703;\n    if (_1145)\n    {\n        _1703 = 0;\n    }\n    else\n    {\n        _1703 = ((_1133 > 1.5f) && (_1133 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13435 = { l, _13424, atten, 1.0f, dist, _1703 };\n    return _13435;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5098 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5105 = fa_screen_tex.Load(int3(_5098, 0));\n    bool _5108 = _5105.w > 0.5f;\n    bool _5118;\n    if (_5108)\n    {\n        _5118 = abs(d - _5105.x) <= tol;\n    }\n    else\n    {\n        _5118 = _5108;\n    }\n    if (_5118)\n    {\n        best = min(best, mod(floor(_5105.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5098;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3294 = int(face.y + 0.5f);\n    int _3305 = 32 >> _3294;\n    int _3308 = 32 >> ((want < _3294) ? _3294 : want);\n    int n = _3308;\n    float2 _3320 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3332 = int2(clamp(floor(_3320 * float(_3308)), 0.0f.xx, float(_3308 - 1).xx));\n    int2 page = _3332;\n    int _3350 = (((((_3305 * _3305) - (_3308 * _3308)) * 4) / 3) + (_3332.y * _3308)) + _3332.x;\n    int param = int(face.x + 0.5f) + (_3350 >> 2);\n    float4 _3360 = fa_light_texel(param);\n    int _3363 = _3350 & 3;\n    float _3367;\n    if (_3363 == 0)\n    {\n        _3367 = _3360.x;\n    }\n    else\n    {\n        float _3375;\n        if (_3363 == 1)\n        {\n            _3375 = _3360.y;\n        }\n        else\n        {\n            float _3383;\n            if (_3363 == 2)\n            {\n                _3383 = _3360.z;\n            }\n            else\n            {\n                _3383 = _3360.w;\n            }\n            _3375 = _3383;\n        }\n        _3367 = _3375;\n    }\n    if (_3367 < 0.5f)\n    {\n        return -1;\n    }\n    int _3402 = int(_3367 + 0.5f);\n    int _3406 = (_3402 >> 14) & 15;\n    int _3408 = 32 >> _3406;\n    n = _3408;\n    float _3411 = float(_3408);\n    page = int2(clamp(floor(_3320 * _3411), 0.0f.xx, float(_3408 - 1).xx));\n    int _3423 = (_3402 & 16383) - 1;\n    int _3428 = int(_2459_fa_vsm_az.w + 0.5f);\n    float _3439 = ((2.0f * face.z) * q.z) / (_3411 * 128.0f);\n    float _3444;\n    if (biases.y > 0.0f)\n    {\n        _3444 = biases.y;\n    }\n    else\n    {\n        _3444 = 1.5f * _3439;\n    }\n    float3 _3458 = q + (dq * _3444);\n    float _3466 = _3458.z;\n    int _3486 = _3423 / _3428;\n    float2 _3496 = float2(float(_3423 - (_3486 * _3428)), float(_3486)) * 136.0f;\n    uv = ((_3496 + 4.0f.xx) + clamp(((((_3458.xy / ((2.0f * face.z) * max(_3466, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2459_fa_vsm_atlas.xy;\n    rect = float4((_3496 + 0.5f.xx) / _2459_fa_vsm_atlas.xy, (_3496 + 135.5f.xx) / _2459_fa_vsm_atlas.xy);\n    float _3526;\n    if (biases.x > 0.0f)\n    {\n        _3526 = biases.x;\n    }\n    else\n    {\n        _3526 = 1.5f * _3439;\n    }\n    z = float4(_3466 - (_3526 * (1.0f + (0.5f * biases.z))), _3439, (_3439 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3402 >> 18);\n    return _3406;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2506 = fa_shadow_depth(param, param_1);\n    float _2510;\n    if (conv.x < 0.5f)\n    {\n        _2510 = _2506;\n    }\n    else\n    {\n        _2510 = (conv.y * conv.z) / (conv.z - (_2506 * (conv.z - conv.y)));\n    }\n    return _2510;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2408;\n    if (gl_FragCoord.x >= _784_fa_stereo_px.x)\n    {\n        _2408 = _784_fa_stereo_px.x;\n    }\n    else\n    {\n        _2408 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2408, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2556 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2562 = float2(cos(_2556), sin(_2556));\n    float2 dir = _2562;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2571;\n        if (k < 0.0f)\n        {\n            _2571 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2571 = k;\n        }\n        float _2594 = clamp((_2571 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2612 = sqrt((float(i) + 0.5f) * 0.0625f) * _2594;\n            float2 param_3 = uv + (dir * (_2459_fa_shadow_bias.zw * _2612));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2626 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2626 < (zr - (_2612 * plane)))\n            {\n                sum += _2626;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2654 = sum / cnt;\n        float _2664;\n        if (k < 0.0f)\n        {\n            _2664 = (-k) / max(_2654, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2664 = k;\n        }\n        fa_shadow_want = ((max(zr - _2654, 0.0f) * unit) * _2664) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2562;\n    }\n    float lit = 0.0f;\n    int _2698 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2698; i_1++)\n    {\n        float _2717 = sqrt((float(i_1) + 0.5f) / float(_2698)) * radius;\n        float2 param_7 = uv + (dir * (_2459_fa_shadow_bias.zw * _2717));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2717 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2698);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3560 = _784_fa_pbr.z < 0.5f;\n    bool _3567;\n    if (!_3560)\n    {\n        _3567 = _2459_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3567 = _3560;\n    }\n    if (_3567)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2459_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3580 = fa_light_texel(param);\n    float _3581 = _3580.x;\n    if (_3581 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3590 = int(_3581 + 0.5f);\n    int param_1 = _3590;\n    float4 _3594 = fa_light_texel(param_1);\n    int param_2 = _3590 + 1;\n    float4 _3599 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3602 = _3594.y;\n    if (_3602 > 0.0f)\n    {\n        float _3619 = 1.0f - smoothstep(0.75f * _3602, _3602, length(world - _2459_fa_shadow_eye.xyz));\n        fade = _3619;\n        if (_3619 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3627 = _3594.x;\n    bool _3628 = _3627 > 2.5f;\n    int face = 0;\n    bool _3632 = _3627 > 3.5f;\n    bool _3644;\n    if (!_3632)\n    {\n        bool _3637 = !_3628;\n        bool _3643;\n        if (_3637)\n        {\n            _3643 = _3627 > 1.5f;\n        }\n        else\n        {\n            _3643 = _3637;\n        }\n        _3644 = _3643;\n    }\n    else\n    {\n        _3644 = _3632;\n    }\n    if (_3644)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3658 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3664 = sqrt(1.0f - (_3658 * _3658));\n    int _3669 = int(_3594.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3628)\n    {\n        int param_4 = _3590 + 2;\n        float4 _3688 = fa_light_texel(param_4);\n        int param_5 = (_3590 + 3) + face;\n        float4 _3695 = fa_light_texel(param_5);\n        if (_3695.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3706 = world - lpos;\n        float3 axis;\n        if (_3632)\n        {\n            int param_6 = face;\n            float3 param_7 = _3706;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3664;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3590 + 4;\n            float3 _3736 = fa_light_texel(param_12).xyz;\n            int param_13 = _3590 + 5;\n            float3 _3742 = fa_light_texel(param_13).xyz;\n            int param_14 = _3590 + 6;\n            float3 _3748 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3706, _3736), dot(_3706, _3742), dot(_3706, _3748));\n            float3 _3768 = float3(dot(n, _3736), dot(n, _3742), dot(n, _3748));\n            axis = _3768;\n            dq = _3768 * _3664;\n        }\n        planes = _3688.xy;\n        bool _3778 = q.z < _3688.x;\n        bool _3787;\n        if (!_3778)\n        {\n            _3787 = q.z > planes.y;\n        }\n        else\n        {\n            _3787 = _3778;\n        }\n        bool _3800;\n        if (!_3787)\n        {\n            _3800 = abs(q.x) > (_3688.w * q.z);\n        }\n        else\n        {\n            _3800 = _3787;\n        }\n        bool _3813;\n        if (!_3800)\n        {\n            _3813 = abs(q.y) > (_3688.w * q.z);\n        }\n        else\n        {\n            _3813 = _3800;\n        }\n        if (_3813)\n        {\n            return 1.0f;\n        }\n        float _3820 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3599.xy, min(sqrt(1.0f - (_3820 * _3820)) / max(abs(dot(n, _3706)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3695.xy, _3688.w, 0.0f);\n        int _3893 = clamp(int(floor(log2(max(max((_2459_fa_vsm_sel.x * dot(world - _2459_fa_shadow_eye.xyz, _2459_fa_shadow_fwd.xyz)) + _2459_fa_vsm_sel.y, 0.0f) / max(_3688.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3599.z)), int(_3695.z + 0.5f), 5);\n        own = _3893;\n        bool _3898 = (_3669 == 2) && (_3893 < 5);\n        wide = _3898;\n        tries = _3898 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3907 = (_3590 + 2) + (face * 6);\n        int param_15 = _3907;\n        int param_16 = _3907 + 1;\n        int param_17 = _3907 + 3;\n        float4 _3921 = fa_light_texel(param_17);\n        int param_18 = _3907 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3907 + 5;\n        float4 _3930 = fa_light_texel(param_19);\n        float _3942 = _3930.x * max(dot(_3921, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3959 = clamp(dot(n, _3921.xyz), -1.0f, 1.0f);\n        float _3978 = min(sqrt(1.0f - (_3959 * _3959)) / max(abs(dot(n, world - lpos)) / max(dot(_3921, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3981 = _3599.y;\n        float _3983;\n        if (_3981 > 0.0f)\n        {\n            _3983 = _3981;\n        }\n        else\n        {\n            _3983 = 1.5f * _3942;\n        }\n        float4 _4003 = float4(world + (n * (_3983 * _3664)), 1.0f);\n        float _4007 = dot(_3921, _4003);\n        if (_4007 < _3930.y)\n        {\n            return 1.0f;\n        }\n        float2 _4024 = float2(dot(fa_light_texel(param_15), _4003), dot(fa_light_texel(param_16), _4003)) / _4007.xx;\n        uv = _4024;\n        bool _4029 = _4024.x < rect.x;\n        bool _4038;\n        if (!_4029)\n        {\n            _4038 = uv.x > rect.z;\n        }\n        else\n        {\n            _4038 = _4029;\n        }\n        bool _4047;\n        if (!_4038)\n        {\n            _4047 = uv.y < rect.y;\n        }\n        else\n        {\n            _4047 = _4038;\n        }\n        bool _4056;\n        if (!_4047)\n        {\n            _4056 = uv.y > rect.w;\n        }\n        else\n        {\n            _4056 = _4047;\n        }\n        if (_4056)\n        {\n            return 1.0f;\n        }\n        float _4062 = _3599.x;\n        float _4064;\n        if (_4062 > 0.0f)\n        {\n            _4064 = _4062;\n        }\n        else\n        {\n            _4064 = 1.5f * _3942;\n        }\n        z = float4(_4007 - (_4064 * (1.0f + (0.5f * _3978))), _3942, (_3942 * min(_3978, 3.0f)) * 0.5f, 0.0f);\n        planes = _3930.yz;\n    }\n    float s = -1.0f;\n    int _4104;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4136;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3628)\n        {\n            if (wide)\n            {\n                _4104 = min((own + 2), 5);\n            }\n            else\n            {\n                _4104 = own;\n            }\n            int param_20 = _4104;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4125 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4125;\n            if (_4125 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4136 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4136 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3669;\n        float param_37 = _3594.w;\n        float param_38 = _4136;\n        float _4179 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4179 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4179;\n        if (_3628)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4199;\n    if (s < 0.0f)\n    {\n        _4199 = 1.0f;\n    }\n    else\n    {\n        _4199 = lerp(1.0f, s, fade);\n    }\n    return _4199;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5138 = _784_fa_ct_b.w > 0.5f;\n    bool _5144;\n    if (_5138)\n    {\n        _5144 = _784_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5144 = _5138;\n    }\n    bool _5150;\n    if (_5144)\n    {\n        _5150 = _2459_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5150 = _5144;\n    }\n    if (_5150)\n    {\n        int param = (int(_2459_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5162 = fa_light_texel(param);\n        float _5163 = _5162.z;\n        if (_5163 > 0.5f)\n        {\n            traced = true;\n            float _5176 = dot(_784_fa_ct_fwd.xyz, world) + _784_fa_ct_fwd.w;\n            float _5181 = fa_rt_slope;\n            float _5182 = ((0.00200000009499490261077880859375f * _5176) + 0.00999999977648258209228515625f) + _5181;\n            float4 _5188 = float4(world, 1.0f);\n            float _5193 = dot(_784_fa_ct_vpw, _5188);\n            if (_5193 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5210 = float2(dot(_784_fa_ct_vpx, _5188), dot(_784_fa_ct_vpy, _5188)) / _5193.xx;\n                float _5215 = (_5210.x * 0.5f) + 0.5f;\n                float _5219;\n                if (_784_fa_ct_a.y > 0.5f)\n                {\n                    _5219 = (_5210.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5219 = 0.5f - (_5210.y * 0.5f);\n                }\n                bool _5235 = _5215 >= 0.0f;\n                bool _5241;\n                if (_5235)\n                {\n                    _5241 = _5215 < 1.0f;\n                }\n                else\n                {\n                    _5241 = _5235;\n                }\n                bool _5247;\n                if (_5241)\n                {\n                    _5247 = _5219 >= 0.0f;\n                }\n                else\n                {\n                    _5247 = _5241;\n                }\n                bool _5253;\n                if (_5247)\n                {\n                    _5253 = _5219 < 1.0f;\n                }\n                else\n                {\n                    _5253 = _5247;\n                }\n                if (_5253)\n                {\n                    int2 _5260 = int2(_784_fa_ct_a.zw);\n                    int2 _5271 = clamp(int2(float2(_5215, _5219) * _784_fa_ct_a.zw), int2(0, 0), _5260 - int2(1, 1));\n                    bool _5274 = _5163 < 1.5f;\n                    float _5275;\n                    if (_5274)\n                    {\n                        _5275 = 1.0f;\n                    }\n                    else\n                    {\n                        _5275 = (_5163 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5289 = fa_screen_tex.Load(int3(_5271, 0));\n                    bool _5292 = _5289.w > 0.5f;\n                    bool _5302;\n                    if (_5292)\n                    {\n                        _5302 = abs(_5176 - _5289.x) <= _5182;\n                    }\n                    else\n                    {\n                        _5302 = _5292;\n                    }\n                    if (_5302)\n                    {\n                        best = mod(floor(_5289.z / _5275), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5271;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5271 + int2(-1, -1);\n                        int2 param_2 = _5260;\n                        float param_3 = _5176;\n                        float param_4 = _5182;\n                        float param_5 = _5275;\n                        float param_6 = best;\n                        float _5327 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5327;\n                        int2 param_7 = _5271 + int2(0, -1);\n                        int2 param_8 = _5260;\n                        float param_9 = _5176;\n                        float param_10 = _5182;\n                        float param_11 = _5275;\n                        float param_12 = _5327;\n                        float _5342 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5342;\n                        int2 param_13 = _5271 + int2(1, -1);\n                        int2 param_14 = _5260;\n                        float param_15 = _5176;\n                        float param_16 = _5182;\n                        float param_17 = _5275;\n                        float param_18 = _5342;\n                        float _5357 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5357;\n                        int2 param_19 = _5271 + int2(-1, 0);\n                        int2 param_20 = _5260;\n                        float param_21 = _5176;\n                        float param_22 = _5182;\n                        float param_23 = _5275;\n                        float param_24 = _5357;\n                        float _5372 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5372;\n                        int2 param_25 = _5271 + int2(1, 0);\n                        int2 param_26 = _5260;\n                        float param_27 = _5176;\n                        float param_28 = _5182;\n                        float param_29 = _5275;\n                        float param_30 = _5372;\n                        float _5387 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5387;\n                        int2 param_31 = _5271 + int2(-1, 1);\n                        int2 param_32 = _5260;\n                        float param_33 = _5176;\n                        float param_34 = _5182;\n                        float param_35 = _5275;\n                        float param_36 = _5387;\n                        float _5402 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5402;\n                        int2 param_37 = _5271 + int2(0, 1);\n                        int2 param_38 = _5260;\n                        float param_39 = _5176;\n                        float param_40 = _5182;\n                        float param_41 = _5275;\n                        float param_42 = _5402;\n                        float _5417 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5417;\n                        int2 param_43 = _5271 + int2(1, 1);\n                        int2 param_44 = _5260;\n                        float param_45 = _5176;\n                        float param_46 = _5182;\n                        float param_47 = _5275;\n                        float param_48 = _5417;\n                        float _5432 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5432;\n                    }\n                    if ((_784_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5451 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5260.x, 0), 0));\n                        float _5455;\n                        if (_5274)\n                        {\n                            _5455 = _5451.y;\n                        }\n                        else\n                        {\n                            float _5463;\n                            if (_5163 < 2.5f)\n                            {\n                                _5463 = _5451.z;\n                            }\n                            else\n                            {\n                                _5463 = _5451.w;\n                            }\n                            _5455 = _5463;\n                        }\n                        if (_5455 < 16777214.0f)\n                        {\n                            float param_49 = _5455;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5482 = !traced;\n    bool _5489;\n    if (!_5482)\n    {\n        _5489 = _784_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5489 = _5482;\n    }\n    if (_5489)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5502 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5502;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2447;\n    if (i == 0)\n    {\n        _2447 = _2459_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2465;\n        if (i == 1)\n        {\n            _2465 = _2459_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2473;\n            if (i == 2)\n            {\n                _2473 = _2459_fa_shadow_split.z;\n            }\n            else\n            {\n                _2473 = _2459_fa_shadow_split.w;\n            }\n            _2465 = _2473;\n        }\n        _2447 = _2465;\n    }\n    return _2447;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2763 = max(_2459_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2768 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2774 = sqrt(1.0f - (_2768 * _2768));\n    float _2782 = min(_2774 / max(_2768, 0.20000000298023223876953125f), 4.0f);\n    float _2787;\n    if (_2459_fa_shadow_bias.y > 0.0f)\n    {\n        _2787 = _2459_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2787 = 1.5f * _2459_fa_shadow_info[ci].x;\n    }\n    float4 _2812 = mul(float4(world + (n * (_2787 * _2774)), 1.0f), _2459_fa_shadow_mat[ci]);\n    rect = _2459_fa_shadow_rect[ci];\n    uv = _2812.xy;\n    z = 0.0f.xxxx;\n    float _2820 = _2812.x;\n    bool _2823 = _2820 < rect.x;\n    bool _2832;\n    if (!_2823)\n    {\n        _2832 = _2820 > rect.z;\n    }\n    else\n    {\n        _2832 = _2823;\n    }\n    bool _2841;\n    if (!_2832)\n    {\n        _2841 = _2812.y < rect.y;\n    }\n    else\n    {\n        _2841 = _2832;\n    }\n    bool _2850;\n    if (!_2841)\n    {\n        _2850 = _2812.y > rect.w;\n    }\n    else\n    {\n        _2850 = _2841;\n    }\n    bool _2857;\n    if (!_2850)\n    {\n        _2857 = _2812.z > 1.0f;\n    }\n    else\n    {\n        _2857 = _2850;\n    }\n    if (_2857)\n    {\n        return false;\n    }\n    float _2866;\n    if (_2459_fa_shadow_bias.x > 0.0f)\n    {\n        _2866 = _2459_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2866 = 1.5f * _2459_fa_shadow_info[ci].x;\n    }\n    z = float4(_2812.z - ((_2866 * (1.0f + (0.5f * _2782))) / _2763), _2459_fa_shadow_info[ci].x, _2763, ((_2459_fa_shadow_info[ci].x * min(_2782, 3.0f)) * 0.5f) / _2763);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2459_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2916 = fa_vsm_texel(param);\n    int _2919 = entry & 3;\n    float _2922;\n    if (_2919 == 0)\n    {\n        _2922 = _2916.x;\n    }\n    else\n    {\n        float _2930;\n        if (_2919 == 1)\n        {\n            _2930 = _2916.y;\n        }\n        else\n        {\n            float _2938;\n            if (_2919 == 2)\n            {\n                _2938 = _2916.z;\n            }\n            else\n            {\n                _2938 = _2916.w;\n            }\n            _2930 = _2938;\n        }\n        _2922 = _2930;\n    }\n    return _2922;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2965 = 0.125f * exp2(float(level));\n    float _2971 = exp2(float(got - level));\n    float _2994 = _2965 * _2971;\n    return float4(_2459_fa_vsm_win[got].xy + (floor((page + floor(((_2459_fa_vsm_win[level].xy - _2459_fa_vsm_win[got].xy) / _2965.xx) + 0.5f.xx)) / _2971.xx) * _2994), _2994, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3013 = 0.125f * exp2(float(level));\n    float2 _3022 = floor((at - _2459_fa_vsm_win[level].xy) / _3013.xx);\n    float _3024 = _3022.x;\n    bool _3025 = _3024 < 0.0f;\n    bool _3032;\n    if (!_3025)\n    {\n        _3032 = _3022.y < 0.0f;\n    }\n    else\n    {\n        _3032 = _3025;\n    }\n    bool _3039;\n    if (!_3032)\n    {\n        _3039 = _3024 >= 64.0f;\n    }\n    else\n    {\n        _3039 = _3032;\n    }\n    bool _3046;\n    if (!_3039)\n    {\n        _3046 = _3022.y >= 64.0f;\n    }\n    else\n    {\n        _3046 = _3039;\n    }\n    if (_3046)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3062 = (int2(_2459_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3022)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3062.y * 64) + _3062.x;\n    float _3074 = fa_vsm_entry(param, param_1);\n    if (_3074 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3086 = (int(_3074 + 0.5f) >> 14) & 15;\n    if (_3086 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3086;\n        float2 param_4 = _3022;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3074);\n    }\n    return float4(_2459_fa_vsm_win[level].xy + (_3022 * _3013), _3013, _3074);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3123 = int(found.w + 0.5f);\n    int _3131 = (_3123 & 16383) - 1;\n    int _3137 = int(_2459_fa_vsm_az.w + 0.5f);\n    float _3141 = found.z * 0.0078125f;\n    float _3146;\n    if (_2459_fa_shadow_bias.y > 0.0f)\n    {\n        _3146 = _2459_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3146 = found.z * 0.01171875f;\n    }\n    float _3159 = _3146 * b.z;\n    int _3185 = _3131 / _3137;\n    float2 _3196 = float2(float(_3131 - (_3185 * _3137)), float(_3185)) * 136.0f;\n    uv = ((_3196 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3159)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2459_fa_vsm_atlas.xy;\n    rect = float4((_3196 + 0.5f.xx) / _2459_fa_vsm_atlas.xy, (_3196 + 135.5f.xx) / _2459_fa_vsm_atlas.xy);\n    float _3230 = max(_2459_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3235;\n    if (_2459_fa_shadow_bias.x > 0.0f)\n    {\n        _3235 = _2459_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3235 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3159)) - _2459_fa_vsm_ax.w) * _2459_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3235 * (1.0f + (0.5f * b.w))) / _3230), _3141, _3230, ((_3141 * min(b.w, 3.0f)) * 0.5f) / _3230);\n    fa_vsm_fresh = float(_3123 >> 18);\n    return (_3123 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_784_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4219 = int(_2459_fa_shadow_cfg.x + 0.5f);\n    if (_4219 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4228 = _2459_fa_shadow_lcfg.y > 0.5f;\n    float _4238 = dot(world - _2459_fa_shadow_eye.xyz, _2459_fa_shadow_fwd.xyz);\n    float _4241;\n    if (_4228)\n    {\n        _4241 = _2459_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4219 - 1;\n        _4241 = fa_shadow_split_at(param);\n    }\n    if (_4238 > _4241)\n    {\n        return 1.0f;\n    }\n    int _4263 = int(_2459_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4228)\n    {\n        int _4280 = int(_2459_fa_vsm_sel.w + 0.5f);\n        float _4295 = log2(max(((_2459_fa_vsm_sel.x * _4238) + _2459_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2459_fa_vsm_sel.z;\n        int _4300 = clamp(int(floor(_4295)), 0, _4280);\n        own = _4300;\n        if (((_2459_fa_shadow_cfg.y > 0.0f) && (_4295 > 0.0f)) && (_4300 < _4280))\n        {\n            t = clamp((frac(_4295) - (1.0f - _2459_fa_shadow_cfg.y)) / _2459_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4325 = (_4263 == 2) && (own < _4280);\n        wide = _4325;\n        int _4327;\n        if (_4325)\n        {\n            _4327 = min((own + 2), _4280);\n        }\n        else\n        {\n            _4327 = own;\n        }\n        m = _4327;\n        end = _4280 + 1;\n        tries = _4280 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4343 = _4219 > 1;\n        bool _4350;\n        if (_4343)\n        {\n            _4350 = _4238 > _2459_fa_shadow_split.x;\n        }\n        else\n        {\n            _4350 = _4343;\n        }\n        if (_4350)\n        {\n            m = 1;\n        }\n        bool _4354 = _4219 > 2;\n        bool _4361;\n        if (_4354)\n        {\n            _4361 = _4238 > _2459_fa_shadow_split.y;\n        }\n        else\n        {\n            _4361 = _4354;\n        }\n        if (_4361)\n        {\n            m = 2;\n        }\n        bool _4365 = _4219 > 3;\n        bool _4372;\n        if (_4365)\n        {\n            _4372 = _4238 > _2459_fa_shadow_split.z;\n        }\n        else\n        {\n            _4372 = _4365;\n        }\n        if (_4372)\n        {\n            m = 3;\n        }\n        int _4376 = min(_4219, 4);\n        end = _4376;\n        tries = _4376;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4228)\n    {\n        pa = float4(dot(world, _2459_fa_vsm_ax.xyz), dot(world, _2459_fa_vsm_ay.xyz), dot(n, _2459_fa_vsm_ax.xyz), dot(n, _2459_fa_vsm_ay.xyz));\n        float _4412 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4418 = sqrt(1.0f - (_4412 * _4412));\n        pb = float4(dot(world, _2459_fa_vsm_az.xyz), dot(n, _2459_fa_vsm_az.xyz), _4418, min(_4418 / max(_4412, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4511;\n    int _4582;\n    float _4610;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4228)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4465 = fa_vsm_page_at(param_1, param_2);\n            float _4467 = _4465.w;\n            bool _4468 = _4467 >= 0.0f;\n            has = _4468;\n            none = (_4467 > (-1.5f)) && (!_4468);\n            if (_4468)\n            {\n                float4 param_3 = _4465;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4488 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4488;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4504 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4504;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4511 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4511 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4263;\n            float param_25 = _2459_fa_shadow_cfg.w;\n            float param_26 = _4511;\n            float _4553 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4553;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4582 = end;\n            }\n            else\n            {\n                _4582 = m + 1;\n            }\n            m = _4582;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4228)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2459_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4610 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4610 = _2459_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4629 = _2459_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4610, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4238 - (fa_shadow_split_at(param_29) - _4629)) / _4629, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4228)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4228)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4678 = max(_2459_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2459_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4238 - (_2459_fa_shadow_split.x - _4678)) / _4678, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4699;\n        if ((found + 1) < _4219)\n        {\n            _4699 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4699 = 1.0f;\n        }\n        s = lerp(s, _4699, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4889 = _784_fa_ct_b.y > 0.5f;\n    bool _4895;\n    if (_4889)\n    {\n        _4895 = _784_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4895 = _4889;\n    }\n    if (_4895)\n    {\n        float _4909 = dot(_784_fa_ct_fwd.xyz, fa_world_pos) + _784_fa_ct_fwd.w;\n        float4 _4917 = float4(fa_world_pos, 1.0f);\n        float _4923 = dot(_784_fa_ct_vpw, _4917);\n        if (_4923 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4942 = float2(dot(_784_fa_ct_vpx, _4917), dot(_784_fa_ct_vpy, _4917)) / _4923.xx;\n            float _4947 = (_4942.x * 0.5f) + 0.5f;\n            float _4951;\n            if (_784_fa_ct_a.y > 0.5f)\n            {\n                _4951 = (_4942.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4951 = 0.5f - (_4942.y * 0.5f);\n            }\n            bool _4967 = _4947 >= 0.0f;\n            bool _4973;\n            if (_4967)\n            {\n                _4973 = _4947 < 1.0f;\n            }\n            else\n            {\n                _4973 = _4967;\n            }\n            bool _4979;\n            if (_4973)\n            {\n                _4979 = _4951 >= 0.0f;\n            }\n            else\n            {\n                _4979 = _4973;\n            }\n            bool _4985;\n            if (_4979)\n            {\n                _4985 = _4951 < 1.0f;\n            }\n            else\n            {\n                _4985 = _4979;\n            }\n            if (_4985)\n            {\n                int2 _5001 = clamp(int2(float2(_4947, _4951) * _784_fa_ct_a.zw), int2(0, 0), int2(_784_fa_ct_a.zw) - int2(1, 1));\n                float4 _5009 = fa_screen_tex.Load(int3(_5001, 0));\n                bool _5012 = _5009.w > 0.5f;\n                bool _5028;\n                if (_5012)\n                {\n                    _5028 = abs(_4909 - _5009.x) <= (((0.00200000009499490261077880859375f * _4909) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5028 = _5012;\n                }\n                if (_5028)\n                {\n                    rt_hit = true;\n                    rt_vis = _5009.y;\n                    if (_784_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5048 = fa_screen_tex.Load(int3(_5001 + int2(int(_784_fa_ct_a.z), 0), 0));\n                        float _5049 = _5048.x;\n                        if (_5049 < 16777214.0f)\n                        {\n                            float param = _5049;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5062 = _784_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5062)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5075 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5075;\n    }\n    if (rt_hit)\n    {\n        float _5080;\n        if (_5062)\n        {\n            _5080 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5080 = rt_vis;\n        }\n        return _5080;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7201 = _784_fa_ct_a.x < 0.5f;\n    bool _7208;\n    if (!_7201)\n    {\n        _7208 = _2459_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7208 = _7201;\n    }\n    if (_7208)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2459_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7221 = fa_light_texel(param);\n    float _7222 = _7221.y;\n    float len = _7222;\n    if (_7222 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7232 = _784_fa_stereo_px.x > 0.0f;\n    bool _7240;\n    if (_7232)\n    {\n        _7240 = gl_FragCoord.x >= _784_fa_stereo_px.x;\n    }\n    else\n    {\n        _7240 = _7232;\n    }\n    float4 _7241;\n    if (_7240)\n    {\n        _7241 = _784_fa_camera_pos_r;\n    }\n    else\n    {\n        _7241 = _784_fa_camera_pos;\n    }\n    float _7252 = length(world - _7241.xyz);\n    float _7261 = 1.0f - smoothstep(0.5f * _784_fa_ct_b.x, _784_fa_ct_b.x, _7252);\n    if (_7261 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7267 = len;\n    float _7270 = min(_7267, 0.89999997615814208984375f * dist);\n    len = _7270;\n    float _7275 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7252);\n    float _7280 = _7275 + (0.5f * _7270);\n    float3 _7286 = world + (gn * _7275);\n    float _7288 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7349;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7303 = (float(k) + _7288) * 0.083333335816860198974609375f;\n        float3 _7311 = _7286 + (l * (_7303 * len));\n        float4 _7317 = float4(_7311, 1.0f);\n        float _7322 = dot(_784_fa_ct_vpw, _7317);\n        if (_7322 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7340 = float2(dot(_784_fa_ct_vpx, _7317), dot(_784_fa_ct_vpy, _7317)) / _7322.xx;\n        float _7344 = _7340.x * 0.5f;\n        float _7345 = _7344 + 0.5f;\n        if (_784_fa_ct_a.y > 0.5f)\n        {\n            _7349 = (_7340.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7349 = 0.5f - (_7340.y * 0.5f);\n        }\n        bool _7365 = _7345 < 0.0f;\n        bool _7372;\n        if (!_7365)\n        {\n            _7372 = _7345 >= 1.0f;\n        }\n        else\n        {\n            _7372 = _7365;\n        }\n        bool _7379;\n        if (!_7372)\n        {\n            _7379 = _7349 < 0.0f;\n        }\n        else\n        {\n            _7379 = _7372;\n        }\n        bool _7386;\n        if (!_7379)\n        {\n            _7386 = _7349 >= 1.0f;\n        }\n        else\n        {\n            _7386 = _7379;\n        }\n        if (_7386)\n        {\n            break;\n        }\n        float4 _7410 = fa_screen_tex.Load(int3(clamp(int2(float2(_7345, _7349) * _784_fa_ct_a.zw), int2(0, 0), int2(_784_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7410.w < 0.5f)\n        {\n            continue;\n        }\n        float _7428 = (dot(_784_fa_ct_fwd.xyz, _7311) + _784_fa_ct_fwd.w) - _7410.x;\n        if ((_7428 > _7275) && (_7428 < _7280))\n        {\n            occ = max(occ, (1.0f - (_7303 * _7303)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7345, 0.5f - _7344), min(_7349, 1.0f - _7349))));\n        }\n    }\n    return 1.0f - (occ * _7261);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7598 = fa_baked_keep(param);\n    if (_7598 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _13590 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _13590;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7624 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _13592 = _7624.color;\n    float _13593 = _7624.attenuation;\n    float _13594 = _7624.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7628 = shadow_always || fa_light_is_area;\n    bool _7635;\n    if (!_7628)\n    {\n        _7635 = _2459_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7635 = _7628;\n    }\n    bool _7644;\n    if (!_7635)\n    {\n        _7644 = dot(seen, _7624.direction) > 0.0f;\n    }\n    else\n    {\n        _7644 = _7635;\n    }\n    bool _7653;\n    if (!_7644)\n    {\n        _7653 = dot(coat, _7624.direction) > 0.0f;\n    }\n    else\n    {\n        _7653 = _7644;\n    }\n    bool _7660;\n    if (_7653)\n    {\n        _7660 = _7624.type == 0;\n    }\n    else\n    {\n        _7660 = _7653;\n    }\n    if (_7660 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7624.direction;\n        float _7671 = fa_shadow_factor(param_5, param_6);\n        _13594 = _7671;\n        _13592 = (_13592 * _7671) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7688;\n        if (_7653)\n        {\n            _7688 = _7624.type != 0;\n        }\n        else\n        {\n            _7688 = _7653;\n        }\n        bool _7694;\n        if (_7688)\n        {\n            _7694 = _13593 > 0.0f;\n        }\n        else\n        {\n            _7694 = _7688;\n        }\n        if (_7694)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7624.direction;\n            float _7713 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13594 = _7713;\n            _13592 = (_13592 * _7713) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7732;\n    if (_7653)\n    {\n        _7732 = _784_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7732 = _7653;\n    }\n    bool _7738;\n    if (_7732)\n    {\n        _7738 = _13593 > 0.0f;\n    }\n    else\n    {\n        _7738 = _7732;\n    }\n    if (_7738)\n    {\n        float _7745;\n        if (_7624.type == 0)\n        {\n            _7745 = 1000000000.0f;\n        }\n        else\n        {\n            _7745 = _7624._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7624.direction;\n        float param_18 = _7745;\n        float _7763 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13594 *= _7763;\n        _13592 *= _7763;\n    }\n    float _7776 = _13593;\n    float _7777 = _7776 * _7598;\n    _13593 = _7777;\n    float3 _7781 = _13592;\n    float3 _7782 = _7781 * _7598;\n    _13592 = _7782;\n    LightSample _13609 = { _7624.direction, _7782, _7777, _13594, _7624._distance, _7624.type };\n    return _13609;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2459_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2459_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4743 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4746;\n            if (_4743 == 0)\n            {\n                _4746 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4754;\n                if (_4743 == 1)\n                {\n                    _4754 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4762;\n                    if (_4743 == 2)\n                    {\n                        _4762 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4770;\n                        if (_4743 == 3)\n                        {\n                            _4770 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4780 = (_4743 == 4).xxx;\n                            _4770 = float3(_4780.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4780.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4780.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4762 = _4770;\n                    }\n                    _4754 = _4762;\n                }\n                _4746 = _4754;\n            }\n            paint = lerp(_4746, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4802 = int(_2459_fa_shadow_cfg.x + 0.5f);\n    float _4812 = dot(world - _2459_fa_shadow_eye.xyz, _2459_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4815 = _4802 > 0;\n    bool _4824;\n    if (_4815)\n    {\n        int param = _4802 - 1;\n        _4824 = _4812 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4824 = _4815;\n    }\n    if (_4824)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4828 = _4802 > 1;\n        bool _4835;\n        if (_4828)\n        {\n            _4835 = _4812 > _2459_fa_shadow_split.x;\n        }\n        else\n        {\n            _4835 = _4828;\n        }\n        if (_4835)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4839 = _4802 > 2;\n        bool _4846;\n        if (_4839)\n        {\n            _4846 = _4812 > _2459_fa_shadow_split.y;\n        }\n        else\n        {\n            _4846 = _4839;\n        }\n        if (_4846)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4850 = _4802 > 3;\n        bool _4857;\n        if (_4850)\n        {\n            _4857 = _4812 > _2459_fa_shadow_split.z;\n        }\n        else\n        {\n            _4857 = _4850;\n        }\n        if (_4857)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_784_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _11678 = int(fa_pv_info.x + 0.5f);\n    float3 _11682;\n    if (_11678 == 0)\n    {\n        _11682 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _11689;\n        if (_11678 == 1)\n        {\n            _11689 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _11699 = (_11678 == 2).xxx;\n            _11689 = float3(_11699.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _11699.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _11699.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _11682 = _11689;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _11682 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8250 = int2(frag) & int2(3, 3);\n    int _8253 = _8250.x;\n    int _8256 = _8250.y;\n    int _8257 = _8256 & 1;\n    int _8270 = _8256 >> 1;\n    return (float((4 * ((2 * ((_8253 & 1) ^ _8257)) + _8257)) + ((2 * ((_8253 >> 1) ^ _8270)) + _8270)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8293 = _784_fa_retro.z > 0.5f;\n    if (_8293)\n    {\n        float3 param = c;\n        float3 _8298 = fa_linear_to_srgb(param);\n        c = _8298;\n    }\n    float _8303 = exp2(_784_fa_retro.x) - 1.0f;\n    float _8308;\n    if (_784_fa_retro.y > 0.5f)\n    {\n        float _8318;\n        if (gl_FragCoord.x >= _784_fa_stereo_px.x)\n        {\n            _8318 = _784_fa_stereo_px.x;\n        }\n        else\n        {\n            _8318 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8318, 0.0f);\n        _8308 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8308 = 0.5f;\n    }\n    c = floor((c * _8303) + _8308.xxx) / _8303.xxx;\n    if (_8293)\n    {\n        float3 param_2 = c;\n        float3 _8348 = fa_srgb_to_linear(param_2);\n        c = _8348;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13100 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13100 = -_13100;\n    }\n    float2 param = fa_uv;\n    float2 _12585 = fa_retro_uv(param);\n    bool _12592 = _784_fa_stereo_px.x > 0.0f;\n    bool _12600;\n    if (_12592)\n    {\n        _12600 = gl_FragCoord.x >= _784_fa_stereo_px.x;\n    }\n    else\n    {\n        _12600 = _12592;\n    }\n    float4 _12601;\n    if (_12600)\n    {\n        _12601 = _784_fa_camera_pos_r;\n    }\n    else\n    {\n        _12601 = _784_fa_camera_pos;\n    }\n    float3 _12613 = normalize(_12601.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13113 = { fa_world_pos, _13100, fa_world_tangent, _12585, fa_vertex_color, _12613, gl_FrontFacing };\n    SurfaceInput param_2 = _13113;\n    Surface _12621 = fa_standard_surface(param_2);\n    float3 _13139 = _12621.albedo;\n    float _13140 = _12621.alpha;\n    float3 _13141 = _12621.normal;\n    float _13142 = _12621.metallic;\n    float _13143 = _12621.roughness;\n    float _13144 = _12621.occlusion;\n    float3 _13145 = _12621.emission;\n    float _13146 = _12621.clearcoat;\n    float _13147 = _12621.clearcoat_roughness;\n    float3 _13148 = _12621.sheen_color;\n    float _13149 = _12621.sheen_roughness;\n    float _13150 = _12621.anisotropy;\n    float _13151 = _12621.anisotropy_rotation;\n    float _13152 = _12621.specular;\n    float _13153 = _12621.ior;\n    float3 _13154 = _12621.specular_color;\n    float _13155 = _12621.transmission;\n    float _13156 = _12621.thickness;\n    float3 _13157 = _12621.attenuation_color;\n    float _13158 = _12621.attenuation_distance;\n    float _13159 = _12621.hair;\n    float _13160 = _12621.hair_shift;\n    float _13161 = _12621.hair_secondary_shift;\n    float3 _13162 = _12621.hair_secondary_color;\n    float _13163 = _12621.hair_wrap;\n    float2 _13164 = _12621.hair_flow;\n    SurfaceInput _13121 = { fa_world_pos, _13100, fa_world_tangent, _12585, fa_vertex_color, _12613, gl_FrontFacing };\n    SurfaceInput param_3 = _13121;\n    Surface param_4 = _12621;\n    surface(param_3, param_4);\n    _13139 = param_4.albedo;\n    _13140 = param_4.alpha;\n    _13141 = param_4.normal;\n    _13142 = param_4.metallic;\n    _13143 = param_4.roughness;\n    _13144 = param_4.occlusion;\n    _13145 = param_4.emission;\n    _13146 = param_4.clearcoat;\n    _13147 = param_4.clearcoat_roughness;\n    _13148 = param_4.sheen_color;\n    _13149 = param_4.sheen_roughness;\n    _13150 = param_4.anisotropy;\n    _13151 = param_4.anisotropy_rotation;\n    _13152 = param_4.specular;\n    _13153 = param_4.ior;\n    _13154 = param_4.specular_color;\n    _13155 = param_4.transmission;\n    _13156 = param_4.thickness;\n    _13157 = param_4.attenuation_color;\n    _13158 = param_4.attenuation_distance;\n    _13159 = param_4.hair;\n    _13160 = param_4.hair_shift;\n    _13161 = param_4.hair_secondary_shift;\n    _13162 = param_4.hair_secondary_color;\n    _13163 = param_4.hair_wrap;\n    _13164 = param_4.hair_flow;\n    if (_784_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _13270 = { _13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164 };\n        Surface param_6 = _13270;\n        fa_ground_blend(param_5, param_6);\n        _13139 = param_6.albedo;\n        _13140 = param_6.alpha;\n        _13141 = param_6.normal;\n        _13142 = param_6.metallic;\n        _13143 = param_6.roughness;\n        _13144 = param_6.occlusion;\n        _13145 = param_6.emission;\n        _13146 = param_6.clearcoat;\n        _13147 = param_6.clearcoat_roughness;\n        _13148 = param_6.sheen_color;\n        _13149 = param_6.sheen_roughness;\n        _13150 = param_6.anisotropy;\n        _13151 = param_6.anisotropy_rotation;\n        _13152 = param_6.specular;\n        _13153 = param_6.ior;\n        _13154 = param_6.specular_color;\n        _13155 = param_6.transmission;\n        _13156 = param_6.thickness;\n        _13157 = param_6.attenuation_color;\n        _13158 = param_6.attenuation_distance;\n        _13159 = param_6.hair;\n        _13160 = param_6.hair_shift;\n        _13161 = param_6.hair_secondary_shift;\n        _13162 = param_6.hair_secondary_color;\n        _13163 = param_6.hair_wrap;\n        _13164 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _13100;\n    float3 param_9 = _13139;\n    float3 param_10 = _13141;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _13139 = param_9;\n    _13141 = param_10;\n    if (_784_fa_emissive.w < 0.5f)\n    {\n        Surface _13323 = { _13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164 };\n        Surface param_11 = _13323;\n        float3 param_12 = _13100;\n        fa_apply_weather(param_11, param_12);\n        _13139 = param_11.albedo;\n        _13140 = param_11.alpha;\n        _13141 = param_11.normal;\n        _13142 = param_11.metallic;\n        _13143 = param_11.roughness;\n        _13144 = param_11.occlusion;\n        _13145 = param_11.emission;\n        _13146 = param_11.clearcoat;\n        _13147 = param_11.clearcoat_roughness;\n        _13148 = param_11.sheen_color;\n        _13149 = param_11.sheen_roughness;\n        _13150 = param_11.anisotropy;\n        _13151 = param_11.anisotropy_rotation;\n        _13152 = param_11.specular;\n        _13153 = param_11.ior;\n        _13154 = param_11.specular_color;\n        _13155 = param_11.transmission;\n        _13156 = param_11.thickness;\n        _13157 = param_11.attenuation_color;\n        _13158 = param_11.attenuation_distance;\n        _13159 = param_11.hair;\n        _13160 = param_11.hair_shift;\n        _13161 = param_11.hair_secondary_shift;\n        _13162 = param_11.hair_secondary_color;\n        _13163 = param_11.hair_wrap;\n        _13164 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_784_fa_emissive.w > 0.5f)\n    {\n        result = _13139;\n    }\n    else\n    {\n        float3 _12684 = _13141;\n        float3 _12685 = normalize(_12684);\n        bool _12691 = _784_fa_pv.y > 0.5f;\n        bool _12697;\n        if (_12691)\n        {\n            _12697 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _12697 = _12691;\n        }\n        if (_12697)\n        {\n            float3 param_13 = _12685;\n            float3 param_14 = _12613;\n            fa_pv_apply(param_13, param_14);\n        }\n        _13141 = _12685;\n        float3 param_15 = _12685;\n        SurfaceInput _13129 = { fa_world_pos, _13100, fa_world_tangent, _12585, fa_vertex_color, _12613, gl_FrontFacing };\n        SurfaceInput param_16 = _13129;\n        Surface _13376 = { _13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164 };\n        Surface param_17 = _13376;\n        float3 param_18 = fa_indirect_diffuse(param_15);\n        float3 lit = ambient(param_16, param_17, param_18);\n        int _12720 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _12720; ln++)\n        {\n            int param_19 = ln;\n            int _12733 = fa_cl_light(param_19);\n            int param_20 = _12733;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _12733;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _13100;\n            float3 param_24 = _13100;\n            float3 param_25 = _13100;\n            bool param_26 = true;\n            LightSample _12754 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput _13137 = { fa_world_pos, _13100, fa_world_tangent, _12585, fa_vertex_color, _12613, gl_FrontFacing };\n            SurfaceInput param_27 = _13137;\n            Surface _13403 = { _13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164 };\n            Surface param_28 = _13403;\n            LightSample param_29 = _12754;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    float3 _12769 = result;\n    float3 _12770 = _12769 + _13145;\n    result = _12770;\n    float3 param_30 = _12770;\n    float3 param_31 = fa_world_pos;\n    float3 _12776 = fa_shadow_debug(param_30, param_31);\n    result = _12776;\n    float3 param_32 = _12776;\n    result = fa_pv_debug(param_32);\n    bool _12782 = _784_fa_fog.w > 0.0f;\n    bool _12789;\n    if (!_12782)\n    {\n        _12789 = _784_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12789 = _12782;\n    }\n    if (_12789)\n    {\n        bool _12805;\n        if (_12592)\n        {\n            _12805 = gl_FragCoord.x >= _784_fa_stereo_px.x;\n        }\n        else\n        {\n            _12805 = _12592;\n        }\n        float4 _12806;\n        if (_12805)\n        {\n            _12806 = _784_fa_camera_pos_r;\n        }\n        else\n        {\n            _12806 = _784_fa_camera_pos;\n        }\n        float3 _12816 = fa_world_pos - _12806.xyz;\n        float _12822 = dot(_12816, _784_fa_fog_c.xyz);\n        bool _12826 = _784_fa_fog_c.w > 0.5f;\n        float _12827;\n        if (_12826)\n        {\n            _12827 = _12822;\n        }\n        else\n        {\n            _12827 = length(_12816);\n        }\n        float _12839 = _12827 - _784_fa_fog_b.x;\n        if (_12839 > 0.0f)\n        {\n            float _12848 = _784_fa_fog.w * _12839;\n            float tau = _12848 * _12848;\n            if (_784_fa_fog_b.y > 0.0f)\n            {\n                float _12864;\n                if (_12826)\n                {\n                    _12864 = fa_world_pos.y - (_784_fa_fog_c.y * _12822);\n                }\n                else\n                {\n                    bool _12884;\n                    if (_12592)\n                    {\n                        _12884 = gl_FragCoord.x >= _784_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12884 = _12592;\n                    }\n                    float4 _12885;\n                    if (_12884)\n                    {\n                        _12885 = _784_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12885 = _784_fa_camera_pos;\n                    }\n                    _12864 = _12885.y;\n                }\n                float _12904 = lerp(_12864, fa_world_pos.y, clamp(_784_fa_fog_b.x / _12827, 0.0f, 1.0f));\n                float _12908 = fa_world_pos.y - _12904;\n                float _12913 = _12904 - _784_fa_fog_b.z;\n                float _12918 = fa_world_pos.y - _784_fa_fog_b.z;\n                bool _12921 = _12913 <= 0.0f;\n                bool _12922 = !_12921;\n                bool _12928;\n                if (_12922)\n                {\n                    _12928 = _784_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12928 = _12921;\n                }\n                float _12929;\n                if (_12928)\n                {\n                    _12929 = _784_fa_fog_b.y;\n                }\n                else\n                {\n                    _12929 = _784_fa_fog_b.y * exp(-min(_784_fa_fog_b.w * _12913, 80.0f));\n                }\n                bool _12956;\n                if (_12922)\n                {\n                    _12956 = _784_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12956 = _12921;\n                }\n                float _12957;\n                if (_12956)\n                {\n                    _12957 = _784_fa_fog_b.y * _12913;\n                }\n                else\n                {\n                    _12957 = (_784_fa_fog_b.y * (1.0f - exp(-min(_784_fa_fog_b.w * _12913, 80.0f)))) / _784_fa_fog_b.w;\n                }\n                bool _12982 = _12918 <= 0.0f;\n                bool _12989;\n                if (!_12982)\n                {\n                    _12989 = _784_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12989 = _12982;\n                }\n                float _12990;\n                if (_12989)\n                {\n                    _12990 = _784_fa_fog_b.y * _12918;\n                }\n                else\n                {\n                    _12990 = (_784_fa_fog_b.y * (1.0f - exp(-min(_784_fa_fog_b.w * _12918, 80.0f)))) / _784_fa_fog_b.w;\n                }\n                float _13017;\n                if (abs(_12908) < 0.001000000047497451305389404296875f)\n                {\n                    _13017 = _12929;\n                }\n                else\n                {\n                    _13017 = (_12990 - _12957) / _12908;\n                }\n                tau += (_12839 * max(_13017, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_784_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12827 - _784_fa_retro_b.x) / max(_784_fa_retro_b.y - _784_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _784_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_784_fa_retro.x > 0.0f)\n    {\n        float3 param_33 = result;\n        float3 _13087 = fa_retro_depth(param_33);\n        result = _13087;\n    }\n    fa_frag_color = float4(result, _13140);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_784",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2459",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_784",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2459",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_784",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2459",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_784",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2459",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _653_fa_camera_pos : packoffset(c0);\n    float4 _653_fa_ambient : packoffset(c1);\n    float4 _653_fa_base_color : packoffset(c2);\n    float4 _653_fa_emissive : packoffset(c3);\n    float4 _653_fa_model_emissive : packoffset(c4);\n    float4 _653_fa_pbr : packoffset(c5);\n    float4 _653_fa_maps : packoffset(c6);\n    float4 _653_fa_fog : packoffset(c7);\n    float4 _653_fa_fog_b : packoffset(c8);\n    float4 _653_fa_fog_c : packoffset(c9);\n    float4 _653_fa_counts : packoffset(c10);\n    float4 _653_fa_env_sky : packoffset(c11);\n    float4 _653_fa_env_horizon : packoffset(c12);\n    float4 _653_fa_time : packoffset(c13);\n    float4 _653_fa_cl_vpx : packoffset(c14);\n    float4 _653_fa_cl_vpy : packoffset(c15);\n    float4 _653_fa_cl_vpw : packoffset(c16);\n    float4 _653_fa_cl_fwd : packoffset(c17);\n    float4 _653_fa_cl_grid : packoffset(c18);\n    float4 _653_fa_cl_info : packoffset(c19);\n    float4 _653_fa_layers_a : packoffset(c20);\n    float4 _653_fa_layers_b : packoffset(c21);\n    float4 _653_fa_layers_c : packoffset(c22);\n    float4 _653_fa_layers_d : packoffset(c23);\n    float4 _653_fa_ct_a : packoffset(c24);\n    float4 _653_fa_ct_b : packoffset(c25);\n    float4 _653_fa_ct_vpx : packoffset(c26);\n    float4 _653_fa_ct_vpy : packoffset(c27);\n    float4 _653_fa_ct_vpw : packoffset(c28);\n    float4 _653_fa_ct_fwd : packoffset(c29);\n    float4 _653_fa_tr_a : packoffset(c30);\n    float4 _653_fa_tr_b : packoffset(c31);\n    float4 _653_fa_probe_sh[9] : packoffset(c32);\n    float4 _653_fa_atlas : packoffset(c41);\n    float4 _653_fa_rpa_tile : packoffset(c42);\n    float4 _653_fa_rpa_pos : packoffset(c43);\n    float4 _653_fa_rpa_bx : packoffset(c44);\n    float4 _653_fa_rpa_by : packoffset(c45);\n    float4 _653_fa_rpa_bz : packoffset(c46);\n    float4 _653_fa_rpb_tile : packoffset(c47);\n    float4 _653_fa_rpb_pos : packoffset(c48);\n    float4 _653_fa_rpb_bx : packoffset(c49);\n    float4 _653_fa_rpb_by : packoffset(c50);\n    float4 _653_fa_rpb_bz : packoffset(c51);\n    float4 _653_fa_gi : packoffset(c52);\n    float4 _653_fa_gi_px : packoffset(c53);\n    float4 _653_fa_pv : packoffset(c54);\n    float4 _653_fa_retro : packoffset(c55);\n    float4 _653_fa_retro_b : packoffset(c56);\n    float4 _653_fa_layers_e : packoffset(c57);\n    float4 _653_fa_layers_f : packoffset(c58);\n    float4 _653_fa_leaf_a : packoffset(c59);\n    float4 _653_fa_leaf_b : packoffset(c60);\n    float4 _653_fa_weather : packoffset(c61);\n    float4 _653_fa_weather2 : packoffset(c62);\n    float4 _653_fa_vt[5] : packoffset(c63);\n    float4 _653_fa_weather3 : packoffset(c68);\n    float4 _653_fa_weather4 : packoffset(c69);\n    float4 _653_fa_camera_pos_r : packoffset(c70);\n    float4 _653_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _659;\n    if (_653_fa_retro_b.z > 0.5f)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0f)\n    {\n        _200 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    float4 _219 = fa_vt_texel(param);\n    float2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    float2 _243 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _246 = frac(uv);\n    float2 _261 = min(floor((_246 * _243) * 0.0078125f.xx), ceil(_243 * 0.0078125f.xx) - 1.0f.xx);\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    float4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0f, 0.0f);\n    float _329 = floor(_324 * 0.000244140625f);\n    float _334 = _324 - (_329 * 4096.0f);\n    float _339 = floor(_334 * 0.015625f);\n    float2 _355 = max(floor(info.yz * exp2(-_329)), 1.0f.xx);\n    return float4((((float2(_334 - (_339 * 64.0f), _339) * 136.0f) + 4.0f.xx) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _355 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _412 = dx * info.yz;\n    float2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _458 = clamp((0.5f * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0f, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _488 = dx * tap.zw;\n    float2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0f)\n    {\n        _505 = 4.0f / _501;\n    }\n    else\n    {\n        _505 = 1.0f;\n    }\n    return float4(_488 * _505, _493 * _505);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _547 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _553 = min(_547, 128.0f.xx - _547);\n    float3 _568 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _578 = (min(_553.x, _553.y) < 2.0f).xxx;\n    return float4(float3(_578.x ? 0.0f.xxx.x : _568.x, _578.y ? 0.0f.xxx.y : _568.y, _578.z ? 0.0f.xxx.z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    float3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    float3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    float3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _686 = ddx(i.uv);\n    float2 _690 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_653_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _653_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _686;\n        float2 param_3 = _690;\n        float param_4 = _653_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _686;\n        float2 param_9 = _690;\n        float4 param_10 = param_5;\n        float param_11 = _653_fa_vt[0].w;\n        float4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _686;\n        float2 param_13 = _690;\n        float4 param_14 = param_6;\n        float param_15 = _653_fa_vt[0].w;\n        float4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _732.xy, _732.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _743.xy, _743.zw), param_7.xxxx);\n        if (_653_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _653_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_19 = _653_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _802 = fa_tex_fix(param_21, param_22);\n    float4 _1959 = base_t;\n    _1959.x = _802.x;\n    _1959.y = _802.y;\n    _1959.z = _802.z;\n    base_t = _1959;\n    float4 _817 = (_1959 * _653_fa_base_color) * i.vertex_color;\n    float3 _1891 = i.world_normal;\n    float2 _1914 = 0.0f.xx;\n    if (_653_fa_maps.z > 0.5f)\n    {\n        float2 _839 = ddx(i.uv);\n        float2 _843 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_653_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _653_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _839;\n            float2 param_26 = _843;\n            float param_27 = _653_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _839;\n            float2 param_32 = _843;\n            float4 param_33 = param_28;\n            float param_34 = _653_fa_vt[1].w;\n            float4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _839;\n            float2 param_36 = _843;\n            float4 param_37 = param_29;\n            float param_38 = _653_fa_vt[1].w;\n            float4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _882.xy, _882.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _893.xy, _893.zw), param_30.xxxx);\n            if (_653_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _653_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n        }\n        float param_42 = _653_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _952 = fa_tex_fix(param_44, param_45);\n        float3 m = (_952 * 2.0f) - 1.0f.xxx;\n        bool _959 = _653_fa_layers_f.w > 0.5f;\n        bool _966;\n        if (_959)\n        {\n            _966 = _653_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1914 = m.xy;\n        }\n        else\n        {\n            float3 _975 = m;\n            float2 _977 = _975.xy * _653_fa_maps.x;\n            float3 _1968 = _975;\n            _1968.x = _977.x;\n            _1968.y = _977.y;\n            m = _1968;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1968;\n            _1891 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _991 = ddx(i.uv);\n    float2 _995 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_653_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _653_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _991;\n        float2 param_51 = _995;\n        float param_52 = _653_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _991;\n        float2 param_57 = _995;\n        float4 param_58 = param_53;\n        float param_59 = _653_fa_vt[2].w;\n        float4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _991;\n        float2 param_61 = _995;\n        float4 param_62 = param_54;\n        float param_63 = _653_fa_vt[2].w;\n        float4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1034.xy, _1034.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1045.xy, _1045.zw), param_55.xxxx);\n        if (_653_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _653_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_67 = _653_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1103 = fa_tex_fix(param_69, param_70);\n    float4 _1972 = mrt;\n    _1972.x = _1103.x;\n    _1972.y = _1103.y;\n    _1972.z = _1103.z;\n    mrt = _1972;\n    float2 _1129 = ddx(i.uv);\n    float2 _1133 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_653_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _653_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1129;\n        float2 param_74 = _1133;\n        float param_75 = _653_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1129;\n        float2 param_80 = _1133;\n        float4 param_81 = param_76;\n        float param_82 = _653_fa_vt[3].w;\n        float4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1129;\n        float2 param_84 = _1133;\n        float4 param_85 = param_77;\n        float param_86 = _653_fa_vt[3].w;\n        float4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1172.xy, _1172.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1183.xy, _1183.zw), param_78.xxxx);\n        if (_653_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _653_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_90 = _653_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1243 = fa_tex_fix(param_92, param_93);\n    float2 _1255 = ddx(i.uv);\n    float2 _1259 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_653_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _653_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1255;\n        float2 param_97 = _1259;\n        float param_98 = _653_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1255;\n        float2 param_103 = _1259;\n        float4 param_104 = param_99;\n        float param_105 = _653_fa_vt[4].w;\n        float4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1255;\n        float2 param_107 = _1259;\n        float4 param_108 = param_100;\n        float param_109 = _653_fa_vt[4].w;\n        float4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1298.xy, _1298.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1309.xy, _1309.zw), param_101.xxxx);\n        if (_653_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _653_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    if (_653_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _653_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1379 = fa_tex_fix(param_115, param_116);\n    float _1896 = _653_fa_layers_a.x;\n    float _1897 = _653_fa_layers_a.y;\n    float _1900 = _653_fa_layers_a.z;\n    float _1899 = _653_fa_layers_b.w;\n    float _1902 = _653_fa_layers_c.x;\n    if (_653_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_653_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1896 *= _1243.y;\n            _1897 *= _1243.z;\n            _1899 *= occ_t.w;\n        }\n        if (_653_fa_layers_c.z > 1.5f)\n        {\n            _1900 *= mrt.x;\n            _1902 *= mrt.w;\n        }\n    }\n    Surface _1941 = { _817.xyz, _817.w, _1891, clamp(_653_fa_pbr.x * _1103.z, 0.0f, 1.0f), clamp(_653_fa_pbr.y * _1103.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_653_fa_maps.y * (_1243.x - 1.0f)), _653_fa_emissive.xyz + (_653_fa_model_emissive.xyz * _1379), _1896, _1897, _653_fa_layers_b.xyz, _1899, _1900, _653_fa_layers_a.w, _1902, _653_fa_layers_c.y, _653_fa_layers_d.xyz, _653_fa_tr_a.x, _653_fa_tr_a.y, _653_fa_tr_b.xyz, _653_fa_tr_a.z, _653_fa_layers_e.x, _653_fa_layers_e.y, _653_fa_layers_e.z, _653_fa_layers_f.xyz, _653_fa_layers_e.w, _1914 };\n    return _1941;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1762 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1762 = -_1762;\n    }\n    float2 param = fa_uv;\n    float2 _1547 = fa_retro_uv(param);\n    bool _1555 = _653_fa_stereo_px.x > 0.0f;\n    bool _1563;\n    if (_1555)\n    {\n        _1563 = gl_FragCoord.x >= _653_fa_stereo_px.x;\n    }\n    else\n    {\n        _1563 = _1555;\n    }\n    float4 _1564;\n    if (_1563)\n    {\n        _1564 = _653_fa_camera_pos_r;\n    }\n    else\n    {\n        _1564 = _653_fa_camera_pos;\n    }\n    float3 _1577 = normalize(_1564.xyz - fa_world_pos);\n    SurfaceInput _1775 = { fa_world_pos, _1762, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing };\n    SurfaceInput param_1 = _1775;\n    SurfaceInput _1783 = { fa_world_pos, _1762, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing };\n    SurfaceInput param_2 = _1783;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1592 = normalize(param_3.normal);\n    float3 _1607 = normalize(float3(dot(fa_pre_r0, _1592), dot(fa_pre_r1, _1592), dot(fa_pre_r2, _1592)));\n    float _1619 = _1607.z;\n    float2 e = _1607.xy / ((abs(_1607.x) + abs(_1607.y)) + abs(_1619)).xx;\n    if (_1619 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1662 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1669;\n    if (_1662)\n    {\n        _1669 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    if (_1669)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_653",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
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
