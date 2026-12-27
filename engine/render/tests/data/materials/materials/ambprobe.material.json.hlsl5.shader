{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "a4bf7ef5a00915593762c45dd167b095002d8f1589140a8600b8ddf72f45d5e3",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _711_fa_camera_pos : packoffset(c0);\n    float4 _711_fa_ambient : packoffset(c1);\n    float4 _711_fa_base_color : packoffset(c2);\n    float4 _711_fa_emissive : packoffset(c3);\n    float4 _711_fa_model_emissive : packoffset(c4);\n    float4 _711_fa_pbr : packoffset(c5);\n    float4 _711_fa_maps : packoffset(c6);\n    float4 _711_fa_fog : packoffset(c7);\n    float4 _711_fa_fog_b : packoffset(c8);\n    float4 _711_fa_fog_c : packoffset(c9);\n    float4 _711_fa_counts : packoffset(c10);\n    float4 _711_fa_env_sky : packoffset(c11);\n    float4 _711_fa_env_horizon : packoffset(c12);\n    float4 _711_fa_time : packoffset(c13);\n    float4 _711_fa_cl_vpx : packoffset(c14);\n    float4 _711_fa_cl_vpy : packoffset(c15);\n    float4 _711_fa_cl_vpw : packoffset(c16);\n    float4 _711_fa_cl_fwd : packoffset(c17);\n    float4 _711_fa_cl_grid : packoffset(c18);\n    float4 _711_fa_cl_info : packoffset(c19);\n    float4 _711_fa_layers_a : packoffset(c20);\n    float4 _711_fa_layers_b : packoffset(c21);\n    float4 _711_fa_layers_c : packoffset(c22);\n    float4 _711_fa_layers_d : packoffset(c23);\n    float4 _711_fa_ct_a : packoffset(c24);\n    float4 _711_fa_ct_b : packoffset(c25);\n    float4 _711_fa_ct_vpx : packoffset(c26);\n    float4 _711_fa_ct_vpy : packoffset(c27);\n    float4 _711_fa_ct_vpw : packoffset(c28);\n    float4 _711_fa_ct_fwd : packoffset(c29);\n    float4 _711_fa_tr_a : packoffset(c30);\n    float4 _711_fa_tr_b : packoffset(c31);\n    float4 _711_fa_probe_sh[9] : packoffset(c32);\n    float4 _711_fa_atlas : packoffset(c41);\n    float4 _711_fa_rpa_tile : packoffset(c42);\n    float4 _711_fa_rpa_pos : packoffset(c43);\n    float4 _711_fa_rpa_bx : packoffset(c44);\n    float4 _711_fa_rpa_by : packoffset(c45);\n    float4 _711_fa_rpa_bz : packoffset(c46);\n    float4 _711_fa_rpb_tile : packoffset(c47);\n    float4 _711_fa_rpb_pos : packoffset(c48);\n    float4 _711_fa_rpb_bx : packoffset(c49);\n    float4 _711_fa_rpb_by : packoffset(c50);\n    float4 _711_fa_rpb_bz : packoffset(c51);\n    float4 _711_fa_gi : packoffset(c52);\n    float4 _711_fa_gi_px : packoffset(c53);\n    float4 _711_fa_pv : packoffset(c54);\n    float4 _711_fa_retro : packoffset(c55);\n    float4 _711_fa_retro_b : packoffset(c56);\n    float4 _711_fa_layers_e : packoffset(c57);\n    float4 _711_fa_layers_f : packoffset(c58);\n    float4 _711_fa_leaf_a : packoffset(c59);\n    float4 _711_fa_leaf_b : packoffset(c60);\n    float4 _711_fa_weather : packoffset(c61);\n    float4 _711_fa_weather2 : packoffset(c62);\n    float4 _711_fa_vt[5] : packoffset(c63);\n    float4 _711_fa_weather3 : packoffset(c68);\n    float4 _711_fa_weather4 : packoffset(c69);\n    float4 _711_fa_camera_pos_r : packoffset(c70);\n    float4 _711_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2386_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2386_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2386_fa_shadow_info[4] : packoffset(c20);\n    float4 _2386_fa_shadow_split : packoffset(c24);\n    float4 _2386_fa_shadow_cfg : packoffset(c25);\n    float4 _2386_fa_shadow_bias : packoffset(c26);\n    float4 _2386_fa_shadow_eye : packoffset(c27);\n    float4 _2386_fa_shadow_fwd : packoffset(c28);\n    float4 _2386_fa_shadow_lcfg : packoffset(c29);\n    float4 _2386_fa_vsm_win[12] : packoffset(c30);\n    float4 _2386_fa_vsm_ax : packoffset(c42);\n    float4 _2386_fa_vsm_ay : packoffset(c43);\n    float4 _2386_fa_vsm_az : packoffset(c44);\n    float4 _2386_fa_vsm_sel : packoffset(c45);\n    float4 _2386_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6822;\n    if (_711_fa_retro_b.z > 0.5f)\n    {\n        _6822 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6822 = uv;\n    }\n    return _6822;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1648 = _711_fa_cl_info.x < 0.0f;\n    bool _1655;\n    if (!_1648)\n    {\n        _1655 = _711_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1655 = _1648;\n    }\n    bool _1663;\n    if (!_1655)\n    {\n        _1663 = _711_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1663 = _1655;\n    }\n    bool _1670;\n    if (!_1663)\n    {\n        _1670 = _711_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1670 = _1663;\n    }\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = _711_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    if (_1677)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1687 = float4(world_pos, 1.0f);\n    float _1693 = dot(_711_fa_cl_vpw, _1687);\n    if (!(_1693 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1715 = float2(dot(_711_fa_cl_vpx, _1687), dot(_711_fa_cl_vpy, _1687)) / _1693.xx;\n    int _1719 = int(_711_fa_cl_grid.x);\n    int _1723 = int(_711_fa_cl_grid.y);\n    int param = (int(_711_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_711_fa_cl_fwd.xyz, world_pos) + _711_fa_cl_fwd.w, _711_fa_cl_grid.w) / _711_fa_cl_grid.w) * _711_fa_cl_grid.z)), 0, int(_711_fa_cl_info.y) - 1) * _1723) + clamp(int(floor(((_1715.y * 0.5f) + 0.5f) * _711_fa_cl_grid.y)), 0, _1723 - 1)) * _1719)) + clamp(int(floor(((_1715.x * 0.5f) + 0.5f) * _711_fa_cl_grid.x)), 0, _1719 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1799 = fa_cluster_texel(param);\n    return int2(int(_1799.x), int(_1799.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6135 = dot(_711_fa_ct_fwd.xyz, world_pos) + _711_fa_ct_fwd.w;\n    float _6138 = fwidth(_6135);\n    bool _6141 = _711_fa_ct_b.y > 0.5f;\n    bool _6148;\n    if (!_6141)\n    {\n        _6148 = _711_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6148 = _6141;\n    }\n    if (_6148)\n    {\n        fa_rt_slope = min(1.5f * _6138, 0.100000001490116119384765625f * _6135);\n    }\n    fa_cl_ndir = int(_711_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6163 = fa_cluster_lookup(param);\n    fa_cl_slot = _6163.x;\n    fa_cl_local = _6163.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6399;\n    if (info.x < 0.0f)\n    {\n        _6399 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6399 = info.x;\n    }\n    int _6410 = int(_6399);\n    int param = _6410 + (level >> 1);\n    float4 _6417 = fa_vt_texel(param);\n    float2 _6422;\n    if ((level & 1) == 0)\n    {\n        _6422 = _6417.xy;\n    }\n    else\n    {\n        _6422 = _6417.zw;\n    }\n    float2 _6440 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6443 = frac(uv);\n    float2 _6457 = min(floor((_6443 * _6440) * 0.0078125f.xx), ceil(_6440 * 0.0078125f.xx) - 1.0f.xx);\n    int _6473 = (int(_6422.x) + (int(_6457.y) * int(_6422.y))) + int(_6457.x);\n    int param_1 = (_6410 + 8) + (_6473 >> 2);\n    float4 _6481 = fa_vt_texel(param_1);\n    int _6484 = _6473 & 3;\n    float _6488;\n    if (_6484 == 0)\n    {\n        _6488 = _6481.x;\n    }\n    else\n    {\n        float _6496;\n        if (_6484 == 1)\n        {\n            _6496 = _6481.y;\n        }\n        else\n        {\n            float _6504;\n            if (_6484 == 2)\n            {\n                _6504 = _6481.z;\n            }\n            else\n            {\n                _6504 = _6481.w;\n            }\n            _6496 = _6504;\n        }\n        _6488 = _6496;\n    }\n    float _6518 = max(_6488 - 1.0f, 0.0f);\n    float _6523 = floor(_6518 * 0.000244140625f);\n    float _6528 = _6518 - (_6523 * 4096.0f);\n    float _6532 = floor(_6528 * 0.015625f);\n    float2 _6548 = max(floor(info.yz * exp2(-_6523)), 1.0f.xx);\n    return float4((((float2(_6528 - (_6532 * 64.0f), _6532) * 136.0f) + 4.0f.xx) + clamp((_6443 * _6548) - (min(floor(_6457 * exp2(float(level) - _6523)), ceil(_6548 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6548 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _6601 = dx * info.yz;\n    float2 _6606 = dy * info.yz;\n    float _6610 = dot(_6601, _6601);\n    float _6614 = dot(_6606, _6606);\n    float _6635 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _6644 = clamp((0.5f * log2(max(max(min(_6610, _6614), max(_6610, _6614) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _6635);\n    float _6647 = floor(_6644);\n    weight = _6644 - _6647;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6647);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_6647 + 1.0f, _6635));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _6674 = dx * tap.zw;\n    float2 _6679 = dy * tap.zw;\n    float _6687 = max(length(_6674), length(_6679)) * side;\n    float _6691;\n    if (_6687 > 4.0f)\n    {\n        _6691 = 4.0f / _6687;\n    }\n    else\n    {\n        _6691 = 1.0f;\n    }\n    return float4(_6674 * _6691, _6679 * _6691);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _6733 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _6739 = min(_6733, 128.0f.xx - _6733);\n    float3 _6753 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _6761 = (min(_6739.x, _6739.y) < 2.0f).xxx;\n    return float4(float3(_6761.x ? 0.0f.xxx.x : _6753.x, _6761.y ? 0.0f.xxx.y : _6753.y, _6761.z ? 0.0f.xxx.z : _6753.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6806 = fa_linear_to_srgb(param);\n        c = _6806;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6814 = fa_srgb_to_linear(param_1);\n            c = _6814;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _518;\n    if (i.front_facing)\n    {\n        _518 = i.world_normal;\n    }\n    else\n    {\n        _518 = -i.world_normal;\n    }\n    float3 _542 = normalize(i.world_tangent.xyz - (_518 * dot(_518, i.world_tangent.xyz)));\n    float3 _569 = normalize(((_542 * m.x) + ((cross(_518, _542) * i.world_tangent.w) * m.y)) + (_518 * m.z));\n    float3 _572;\n    if (i.front_facing)\n    {\n        _572 = _569;\n    }\n    else\n    {\n        _572 = -_569;\n    }\n    return _572;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _6951 = ddx(i.uv);\n    float2 _6955 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_711_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _711_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _6951;\n        float2 param_3 = _6955;\n        float param_4 = _711_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _6951;\n        float2 param_9 = _6955;\n        float4 param_10 = param_5;\n        float param_11 = _711_fa_vt[0].w;\n        float4 _6995 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _6951;\n        float2 param_13 = _6955;\n        float4 param_14 = param_6;\n        float param_15 = _711_fa_vt[0].w;\n        float4 _7006 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _6995.xy, _6995.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _7006.xy, _7006.zw), param_7.xxxx);\n        if (_711_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _711_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _711_fa_env_horizon.w);\n    }\n    float param_19 = _711_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7065 = fa_tex_fix(param_21, param_22);\n    float4 _11666 = base_t;\n    _11666.x = _7065.x;\n    _11666.y = _7065.y;\n    _11666.z = _7065.z;\n    base_t = _11666;\n    float4 _7079 = (_11666 * _711_fa_base_color) * i.vertex_color;\n    float3 _11391 = i.world_normal;\n    float2 _11414 = 0.0f.xx;\n    if (_711_fa_maps.z > 0.5f)\n    {\n        float2 _7099 = ddx(i.uv);\n        float2 _7103 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_711_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _711_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7099;\n            float2 param_26 = _7103;\n            float param_27 = _711_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _7099;\n            float2 param_32 = _7103;\n            float4 param_33 = param_28;\n            float param_34 = _711_fa_vt[1].w;\n            float4 _7142 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7099;\n            float2 param_36 = _7103;\n            float4 param_37 = param_29;\n            float param_38 = _711_fa_vt[1].w;\n            float4 _7153 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _7142.xy, _7142.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7153.xy, _7153.zw), param_30.xxxx);\n            if (_711_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _711_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _711_fa_env_horizon.w);\n        }\n        float param_42 = _711_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7212 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7212 * 2.0f) - 1.0f.xxx;\n        bool _7219 = _711_fa_layers_f.w > 0.5f;\n        bool _7226;\n        if (_7219)\n        {\n            _7226 = _711_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7226 = _7219;\n        }\n        if (_7226)\n        {\n            _11414 = m.xy;\n        }\n        else\n        {\n            float3 _7235 = m;\n            float2 _7237 = _7235.xy * _711_fa_maps.x;\n            float3 _11675 = _7235;\n            _11675.x = _7237.x;\n            _11675.y = _7237.y;\n            m = _11675;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _11675;\n            _11391 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7251 = ddx(i.uv);\n    float2 _7255 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_711_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _711_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7251;\n        float2 param_51 = _7255;\n        float param_52 = _711_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7251;\n        float2 param_57 = _7255;\n        float4 param_58 = param_53;\n        float param_59 = _711_fa_vt[2].w;\n        float4 _7294 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7251;\n        float2 param_61 = _7255;\n        float4 param_62 = param_54;\n        float param_63 = _711_fa_vt[2].w;\n        float4 _7305 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7294.xy, _7294.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7305.xy, _7305.zw), param_55.xxxx);\n        if (_711_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _711_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _711_fa_env_horizon.w);\n    }\n    float param_67 = _711_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7363 = fa_tex_fix(param_69, param_70);\n    float4 _11679 = mrt;\n    _11679.x = _7363.x;\n    _11679.y = _7363.y;\n    _11679.z = _7363.z;\n    mrt = _11679;\n    float2 _7387 = ddx(i.uv);\n    float2 _7391 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_711_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _711_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7387;\n        float2 param_74 = _7391;\n        float param_75 = _711_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7387;\n        float2 param_80 = _7391;\n        float4 param_81 = param_76;\n        float param_82 = _711_fa_vt[3].w;\n        float4 _7430 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7387;\n        float2 param_84 = _7391;\n        float4 param_85 = param_77;\n        float param_86 = _711_fa_vt[3].w;\n        float4 _7441 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7430.xy, _7430.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7441.xy, _7441.zw), param_78.xxxx);\n        if (_711_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _711_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _711_fa_env_horizon.w);\n    }\n    float param_90 = _711_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7500 = fa_tex_fix(param_92, param_93);\n    float2 _7512 = ddx(i.uv);\n    float2 _7516 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_711_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _711_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7512;\n        float2 param_97 = _7516;\n        float param_98 = _711_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7512;\n        float2 param_103 = _7516;\n        float4 param_104 = param_99;\n        float param_105 = _711_fa_vt[4].w;\n        float4 _7555 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7512;\n        float2 param_107 = _7516;\n        float4 param_108 = param_100;\n        float param_109 = _711_fa_vt[4].w;\n        float4 _7566 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7555.xy, _7555.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7566.xy, _7566.zw), param_101.xxxx);\n        if (_711_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _711_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _711_fa_env_horizon.w);\n    }\n    float param_113 = _711_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7630 = fa_tex_fix(param_115, param_116);\n    float _11396 = _711_fa_layers_a.x;\n    float _11397 = _711_fa_layers_a.y;\n    float _11400 = _711_fa_layers_a.z;\n    float _11399 = _711_fa_layers_b.w;\n    float _11402 = _711_fa_layers_c.x;\n    if (_711_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_711_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11396 *= _7500.y;\n            _11397 *= _7500.z;\n            _11399 *= occ_t.w;\n        }\n        if (_711_fa_layers_c.z > 1.5f)\n        {\n            _11400 *= mrt.x;\n            _11402 *= mrt.w;\n        }\n    }\n    Surface _11441 = { _7079.xyz, _7079.w, _11391, clamp(_711_fa_pbr.x * _7363.z, 0.0f, 1.0f), clamp(_711_fa_pbr.y * _7363.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_711_fa_maps.y * (_7500.x - 1.0f)), _711_fa_emissive.xyz + (_711_fa_model_emissive.xyz * _7630), _11396, _11397, _711_fa_layers_b.xyz, _11399, _11400, _711_fa_layers_a.w, _11402, _711_fa_layers_c.y, _711_fa_layers_d.xyz, _711_fa_tr_a.x, _711_fa_tr_a.y, _711_fa_tr_b.xyz, _711_fa_tr_a.z, _711_fa_layers_e.x, _711_fa_layers_e.y, _711_fa_layers_e.z, _711_fa_layers_f.xyz, _711_fa_layers_e.w, _11414 };\n    return _11441;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1879 = rect.zw - rect.xy;\n    float2 _1883 = _1879 * atlas;\n    float2 _1887 = ddx * _1883;\n    float2 _1891 = ddy * _1883;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1879), clamp(0.5f * log2(max(max(dot(_1887, _1887), dot(_1891, _1891)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1924 = _711_fa_counts.y < 0.5f;\n    bool _1931;\n    if (!_1924)\n    {\n        _1931 = _711_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1931 = _1924;\n    }\n    if (_1931)\n    {\n        return;\n    }\n    float3 _1937 = ddx(world_pos);\n    float3 _1940 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1944 = fa_cluster_texel(param);\n    int _1948 = int(_1944.w);\n    if (_1948 < 1)\n    {\n        return;\n    }\n    int _1958 = int(_711_fa_counts.y + 0.5f);\n    int param_1 = _1958;\n    float4 _1962 = fa_light_texel(param_1);\n    float2 _1965 = _1962.yz;\n    int _1969 = int(_1962.w);\n    int param_2 = _1958 + 1;\n    float4 _1974 = fa_light_texel(param_2);\n    float _1975 = _1974.x;\n    int _1981 = int(_711_fa_counts.w + 0.5f) - 1;\n    int _1985 = int(_1944.z);\n    float3 _2250;\n    for (int k = 0; k < _1948; k++)\n    {\n        int _1998 = _1985 + k;\n        int param_3 = _1969 + (_1998 >> 2);\n        int _2015 = (_1958 + 2) + (int(fa_light_texel(param_3)[_1998 & 3]) * 7);\n        int param_4 = _2015 + 6;\n        float4 _2020 = fa_light_texel(param_4);\n        if (((int(_2020.w + 0.5f) >> _1981) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2015;\n        float4 _2035 = fa_light_texel(param_5);\n        int param_6 = _2015 + 1;\n        float4 _2040 = fa_light_texel(param_6);\n        int param_7 = _2015 + 2;\n        float4 _2045 = fa_light_texel(param_7);\n        float3 _2048 = _2035.xyz;\n        float _2053 = dot(_2048, world_pos) + _2035.w;\n        float3 _2055 = _2040.xyz;\n        float _2060 = dot(_2055, world_pos) + _2040.w;\n        float3 _2062 = _2045.xyz;\n        float _2067 = dot(_2062, world_pos) + _2045.w;\n        bool _2072 = abs(_2053) > 0.5f;\n        bool _2080;\n        if (!_2072)\n        {\n            _2080 = abs(_2060) > 0.5f;\n        }\n        else\n        {\n            _2080 = _2072;\n        }\n        bool _2088;\n        if (!_2080)\n        {\n            _2088 = abs(_2067) > 0.5f;\n        }\n        else\n        {\n            _2088 = _2080;\n        }\n        if (_2088)\n        {\n            continue;\n        }\n        float _2103 = clamp(dot(geo_normal, normalize(_2062)) * _2020.z, 0.0f, 1.0f);\n        if (_2103 <= 0.0f)\n        {\n            continue;\n        }\n        float _2123 = (clamp((0.5f - abs(_2067)) * 10.0f, 0.0f, 1.0f) * _2103) * _2020.x;\n        float2 _2131 = float2(_2053 + 0.5f, 0.5f - _2060);\n        float2 _2141 = float2(dot(_2048, _1937), dot(_2055, _1937));\n        float2 _2151 = float2(dot(_2048, _1940), dot(_2055, _1940));\n        int param_8 = _2015 + 5;\n        float4 _2156 = fa_light_texel(param_8);\n        int param_9 = _2015 + 3;\n        float4 _2161 = fa_light_texel(param_9);\n        int param_10 = _2015 + 4;\n        float4 _2166 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2156.xyz;\n        bool _2176 = _2161.z > _2161.x;\n        if (_2176)\n        {\n            float4 param_11 = _2161;\n            float2 param_12 = _2131;\n            float2 param_13 = _1965;\n            float2 param_14 = _2141;\n            float2 param_15 = _2151;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1975 > 0.5f) && (_1975 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2202 = fa_dc_to_linear(param_16);\n                float4 _11492 = tx;\n                _11492.x = _2202.x;\n                _11492.y = _2202.y;\n                _11492.z = _2202.z;\n                tx = _11492;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2123 * tex_a) * _2156.w, 0.0f, 1.0f).xxx);\n        if (_2166.z > _2166.x)\n        {\n            float4 param_17 = _2166;\n            float2 param_18 = _2131;\n            float2 param_19 = _1965;\n            float2 param_20 = _2141;\n            float2 param_21 = _2151;\n            float4 _2246 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1975 > 1.5f)\n            {\n                float3 param_22 = _2246.xyz;\n                float3 _2256 = fa_dc_to_srgb(param_22);\n                _2250 = _2256;\n            }\n            else\n            {\n                _2250 = _2246.xyz;\n            }\n            float3 _2265 = (_2250 * 2.0f) - 1.0f.xxx;\n            float2 _2270 = _2265.xy * _2020.y;\n            float3 _2292 = (normalize(_2048) * _2270.x) + (normalize(_2055) * _2270.y);\n            float3 _2295 = normalize(normal);\n            normal = normalize(lerp(_2295, normalize((_2295 * max(_2265.z, 0.0500000007450580596923828125f)) + (_2292 - (_2295 * dot(_2295, _2292)))), clamp(_2123 * (_2176 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _7965 = ix < org.x;\n    bool _7974;\n    if (!_7965)\n    {\n        _7974 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7974 = _7965;\n    }\n    bool _7982;\n    if (!_7974)\n    {\n        _7982 = iz < org.y;\n    }\n    else\n    {\n        _7982 = _7974;\n    }\n    bool _7991;\n    if (!_7982)\n    {\n        _7991 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7991 = _7982;\n    }\n    if (_7991)\n    {\n        return 0.0f;\n    }\n    int _8001 = ((ix & 31) * 32) + (iz & 31);\n    int _8006 = base + (_8001 >> 2);\n    float4 _8017 = fa_light_tex.Load(int3(int2(_8006 & 1023, _8006 >> 10), 0));\n    int _8020 = _8001 & 3;\n    float _8024;\n    if (_8020 == 0)\n    {\n        _8024 = _8017.x;\n    }\n    else\n    {\n        float _8032;\n        if (_8020 == 1)\n        {\n            _8032 = _8017.y;\n        }\n        else\n        {\n            float _8040;\n            if (_8020 == 2)\n            {\n                _8040 = _8017.z;\n            }\n            else\n            {\n                _8040 = _8017.w;\n            }\n            _8032 = _8040;\n        }\n        _8024 = _8032;\n    }\n    return float(y < (_8024 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_711_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8070 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8075 = _8070.xz - 0.5f.xx;\n    float2 _8078 = floor(_8075);\n    float2 _8082 = _8075 - _8078;\n    int _8086 = int(_8078.x);\n    int _8090 = int(_8078.y);\n    int _8094 = int(_711_fa_weather3.x);\n    int2 _8102 = int2(int(_711_fa_weather3.y), int(_711_fa_weather3.z));\n    int param = _8086;\n    int param_1 = _8090;\n    float _8110 = _8070.y;\n    float param_2 = _8110;\n    int param_3 = _8094;\n    int2 param_4 = _8102;\n    int _8118 = _8086 + 1;\n    int param_5 = _8118;\n    int param_6 = _8090;\n    float param_7 = _8110;\n    int param_8 = _8094;\n    int2 param_9 = _8102;\n    int _8132 = _8090 + 1;\n    int param_10 = _8086;\n    int param_11 = _8132;\n    float param_12 = _8110;\n    int param_13 = _8094;\n    int2 param_14 = _8102;\n    int param_15 = _8118;\n    int param_16 = _8132;\n    float param_17 = _8110;\n    int param_18 = _8094;\n    int2 param_19 = _8102;\n    float _8162 = _8082.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8162), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8162), _8082.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _711_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7752 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7762 = _7752 + dot(_7752, _7752.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7762.x + _7762.y) * _7762.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _7776 = floor(p);\n    float2 _7779 = frac(p);\n    float2 _7787 = (_7779 * _7779) * (3.0f.xx - (_7779 * 2.0f));\n    float2 _7792 = mod(_7776, period.xx);\n    float2 _7799 = mod(_7776 + 1.0f.xx, period.xx);\n    float2 param = _7792;\n    float2 param_1 = float2(_7799.x, _7792.y);\n    float _7811 = _7787.x;\n    float2 param_2 = float2(_7792.x, _7799.y);\n    float2 param_3 = _7799;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _7811), lerp(fa_hash21(param_2), fa_hash21(param_3), _7811), _7787.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _7854 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_7854 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _7862 = xz * 3.0f;\n    float2 _7868 = mod(floor(_7862), 3840.0f.xx);\n    float2 param = _7868 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _7886 = frac(_7862) - 0.5f.xx;\n    float2 param_1 = _7868 + 3.0f.xx;\n    float2 param_2 = _7868 + 29.0f.xx;\n    float2 _7904 = _7886 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _7868 + 17.0f.xx;\n    float _7916 = frac((_711_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7919 = length(_7904);\n    float _7924 = _7919 - (_7916 * 0.3499999940395355224609375f);\n    return (_7904 / max(_7919, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7924 * 70.0f) * (((1.0f - _7916) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7924)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_7886.x), abs(_7886.y))))) * _7854);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8178 = clamp(_711_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8178;\n    float _8182 = clamp(_711_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8182;\n    float _8186 = clamp(_711_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8186;\n    if (((_8178 <= 0.0f) && (_8182 <= 0.0f)) && (_8186 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8204 = 1.0f - fa_shelter(param);\n    float _8206 = wet;\n    float _8207 = _8206 * _8204;\n    wet = _8207;\n    float _8209 = snow;\n    float _8210 = _8209 * _8204;\n    snow = _8210;\n    float _8212 = pud;\n    float _8213 = _8212 * _8204;\n    pud = _8213;\n    if (((_8207 <= 0.0f) && (_8210 <= 0.0f)) && (_8213 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8228 = s.normal;\n    float _8232 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8228).y);\n    float _8235 = s.metallic;\n    float _8237 = 1.0f - clamp(_8235, 0.0f, 1.0f);\n    float _8241 = 1.0f - _8232;\n    float _8242 = wet * _8241;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8242) * _8237));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8242);\n    float _8265 = (0.300000011920928955078125f * _8242) * _8237;\n    if (_8265 > s.clearcoat)\n    {\n        s.clearcoat = _8265;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8278;\n    if (pud > 0.0f)\n    {\n        _8278 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8278 = 0.0f;\n    }\n    if (_8278 > 0.0f)\n    {\n        float2 _8296 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8296 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8296 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8330 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8278) * _8241;\n        if (_8330 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8330.xxx);\n            float _8345 = clamp(_711_fa_weather2.x, 0.0f, 1.0f);\n            if (_8345 > 0.0f)\n            {\n                float2 param_5 = _8296;\n                float param_6 = _8345;\n                float param_7 = fa_footprint;\n                float2 _8357 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8357.x, 0.0f, _8357.y) * _8330);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8330));\n            s.metallic *= (1.0f - _8330);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8330);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8330);\n            s.clearcoat = max(s.clearcoat, _8330);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_711_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8232 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8241;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8232);\n    s.clearcoat *= _8241;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9065 = float(3 << rootLevel);\n    float span = _9065;\n    float3 _9071 = floor(rel / _9065.xxx);\n    bool _9074 = any(bool3(_9071.x < 0.0f.xxx.x, _9071.y < 0.0f.xxx.y, _9071.z < 0.0f.xxx.z));\n    bool _9082;\n    if (!_9074)\n    {\n        _9082 = any(bool3(_9071.x >= dims.x, _9071.y >= dims.y, _9071.z >= dims.z));\n    }\n    else\n    {\n        _9082 = _9074;\n    }\n    if (_9082)\n    {\n        return 0;\n    }\n    int _9102 = int((_9071.x + (dims.x * (_9071.y + (dims.y * _9071.z)))) + 0.5f);\n    int param = base + (_9102 / 4);\n    int code = int(fa_light_texel(param)[_9102 & 3]);\n    float3 org = _9071 * span;\n    int _9120 = rootLevel + 2;\n    for (int k = 0; (k < _9120) && (code > 0); k++)\n    {\n        float _9133 = span;\n        float _9134 = _9133 * 0.5f;\n        span = _9134;\n        float3 _9136 = org;\n        float3 _9141 = step(_9136 + _9134.xxx, rel);\n        org = _9136 + (_9141 * _9134);\n        int _9159 = int(((_9141.x + (2.0f * _9141.y)) + (4.0f * _9141.z)) + 0.5f);\n        int param_1 = (base + code) + (_9159 / 4);\n        code = int(fa_light_texel(param_1)[_9159 & 3]);\n    }\n    int _9176;\n    if (code < 0)\n    {\n        _9176 = -code;\n    }\n    else\n    {\n        _9176 = 0;\n    }\n    return _9176;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5594_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5594_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5555 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5558 = _5555.x;\n    float _5560 = _5555.z;\n    float2 e = float2(_5558, _5560);\n    if (_5555.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5560)) * ((_5558 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5558)) * ((_5560 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9191 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9199 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9207 = fa_light_texel(param_2);\n    float _9211 = max(_9191.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9219 = (fa_world_pos - _9191.xyz) / _9211.xxx;\n    int _9226 = region + int(_9207.x + 0.5f);\n    int param_3 = _9226;\n    float3 param_4 = _9219;\n    float3 param_5 = _9199.xyz;\n    int param_6 = int(_9199.w + 0.5f);\n    int _9240 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9240 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9254 = _9219 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9258 = _9226 + _9240;\n    int param_7 = _9258;\n    float4 _9260 = fa_light_texel(param_7);\n    bool _9264 = _9260.x < 0.0f;\n    int _9267;\n    if (_9264)\n    {\n        _9267 = min(int(_9260.y + 0.5f), 8);\n    }\n    else\n    {\n        _9267 = 1;\n    }\n    float _9281 = 0.3257350027561187744140625f * n.y;\n    float _9285 = 0.3257350027561187744140625f * n.z;\n    float _9289 = 0.3257350027561187744140625f * n.x;\n    float _9296 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9303 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9312 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9319 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9332 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _9342 = 8 + int(_9207.w);\n    int _9354;\n    float _9510;\n    float _9523;\n    float _9537;\n    for (int i = 0; i < _9267; i++)\n    {\n        if (_9264)\n        {\n            int param_8 = (_9258 + 1) + (i / 4);\n            _9354 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9354 = _9240;\n        }\n        float4 brick = _9260;\n        if (_9264)\n        {\n            int param_9 = _9226 + _9354;\n            brick = fa_light_texel(param_9);\n        }\n        int _9387 = int(brick.x + 0.5f);\n        int _9390 = _9387 & 15;\n        float _9394 = float(1 << _9390);\n        bool _9397 = !_9264;\n        bool _9403;\n        if (_9397)\n        {\n            _9403 = (_9387 & 16) != 0;\n        }\n        else\n        {\n            _9403 = _9397;\n        }\n        bool _9407 = (_9387 & 32) != 0;\n        float3 spot = _9219;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9264)\n        {\n            float3 _9416 = spot;\n            float3 _9425 = clamp(_9416, brick.yzw, brick.yzw + (3.0f * _9394).xxx);\n            float _9432 = 1.0f - (length(_9416 - _9425) / _9394);\n            within = _9432;\n            spot = _9425;\n            if (!(_9432 > 0.0f))\n            {\n                continue;\n            }\n            float _9442 = 1.0f - within;\n            pull = within / max(_9442 * _9442, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9211 * _9394;\n            info.x = float(_9390);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9469 = (spot - brick.yzw) / _9394.xxx;\n        float3 _9472 = floor(_9469);\n        float3 _9473 = clamp(_9472, 0.0f.xxx, 2.0f.xxx);\n        float3 _9478 = clamp(_9469 - _9473, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _9342; k++)\n        {\n            float _9496 = float(k & 1);\n            float _9500 = float((k >> 1) & 1);\n            float _9504 = float((k >> 2) & 1);\n            if (_9496 > 0.5f)\n            {\n                _9510 = _9478.x;\n            }\n            else\n            {\n                _9510 = 1.0f - _9478.x;\n            }\n            if (_9500 > 0.5f)\n            {\n                _9523 = _9478.y;\n            }\n            else\n            {\n                _9523 = 1.0f - _9478.y;\n            }\n            if (_9504 > 0.5f)\n            {\n                _9537 = _9478.z;\n            }\n            else\n            {\n                _9537 = 1.0f - _9478.z;\n            }\n            float w = (_9510 * _9523) * _9537;\n            float3 _9551 = _9473 + float3(_9496, _9500, _9504);\n            int _9564 = int(((_9551.x + (4.0f * _9551.y)) + (16.0f * _9551.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9226 + _9354) + 1) + (_9564 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9584 = int(blocks[_9564 & 3]);\n            if (_9584 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_9584 < 0))\n            {\n                continue;\n            }\n            float2 _9611 = float2(float(_9584 % 102) * 10.0f, 1024.0f + (float(_9584 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9407)\n            {\n                float2 param_11 = _9611 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _9634 = ((_9254 - (brick.yzw + (_9551 * _9394))) * _9211) - moved;\n            float _9637 = length(_9634);\n            if (_9637 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _9646 = _9634 / _9637.xxx;\n                float _9653 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_9646, n)) * 0.5f);\n                w *= (_9653 * _9653);\n                if (!_9403)\n                {\n                    float3 param_12 = _9646;\n                    float2 param_13 = (_9611 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _9674 = fa_gi_fetch(param_13);\n                    float _9681 = min(_9637 / _9207.y, 1.0f);\n                    float _9684 = _9674.x;\n                    if (_9681 > _9684)\n                    {\n                        float _9697 = max(_9674.y - (_9684 * _9684), 0.0f);\n                        float _9702 = _9681 - _9684;\n                        float _9711 = _9697 / max(_9697 + (_9702 * _9702), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_9711 * _9711) * _9711);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _9611 + float2(0.5f, 10.5f);\n            float4 _9731 = fa_gi_fetch(param_14);\n            float2 param_15 = _9611 + float2(1.5f, 10.5f);\n            float4 _9736 = fa_gi_fetch(param_15);\n            float2 param_16 = _9611 + float2(2.5f, 10.5f);\n            float4 _9741 = fa_gi_fetch(param_16);\n            float2 param_17 = _9611 + float2(3.5f, 10.5f);\n            float4 _9746 = fa_gi_fetch(param_17);\n            float2 param_18 = _9611 + float2(4.5f, 10.5f);\n            float4 _9751 = fa_gi_fetch(param_18);\n            float2 param_19 = _9611 + float2(5.5f, 10.5f);\n            float4 _9756 = fa_gi_fetch(param_19);\n            float2 param_20 = _9611 + float2(6.5f, 10.5f);\n            here += ((((((((((_9731.xyz * 0.2820948064327239990234375f) + (float3(_9731.w, _9736.xy) * _9281)) + (float3(_9736.zw, _9741.x) * _9285)) + (_9741.yzw * _9289)) + (_9746.xyz * _9296)) + (float3(_9746.w, _9751.xy) * _9303)) + (float3(_9751.zw, _9756.x) * _9312)) + (_9756.yzw * _9319)) + (fa_gi_fetch(param_20).xyz * _9332)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _9847 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_9847 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_9847 / total));\n        weights += _9847;\n        if (_9397 || (_9847 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9472, 1.0f.xxx), 2.0f);\n        }\n        if (_9264 && (_9847 > strongest))\n        {\n            strongest = _9847;\n            spacing = _9211 * _9394;\n            info.x = float(_9390);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9207.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _9921 = !moving;\n    bool _9928;\n    if (_9921)\n    {\n        _9928 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9928 = _9921;\n    }\n    if (_9928)\n    {\n        return;\n    }\n    float4 _9933 = slot;\n    float _9935 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9933;\n    spacing = _9935;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _9944 = left * layer.w;\n    bool _9947 = !(left > 0.001000000047497451305389404296875f);\n    bool _9954;\n    if (!_9947)\n    {\n        _9954 = !(_9944 > 0.0f);\n    }\n    else\n    {\n        _9954 = _9947;\n    }\n    if (_9954)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9944);\n    left -= _9944;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _9972 = int(_711_fa_pv.x + 0.5f);\n    int _9977 = int(_711_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _9977) && (i < 8); i++)\n    {\n        int param = _9972;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10020 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10020;\n        if (!(_10020.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9977 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_711_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5535 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5535;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_711_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5651 = (1.0f - _711_fa_rpa_tile.w) - _711_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5656 = _711_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5651 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5656)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _711_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5651;\n            }\n        }\n        else\n        {\n            amb = _711_fa_ambient.xyz * _5651;\n        }\n    }\n    bool _5707 = _711_fa_rpa_tile.w > 0.0f;\n    if (_5707)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _711_fa_rpa_tile.xy;\n            float param_4 = _711_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _711_fa_rpa_tile.w);\n        }\n    }\n    bool _5738 = _711_fa_rpb_tile.w > 0.0f;\n    if (_5738)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _711_fa_rpb_tile.xy;\n            float param_7 = _711_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _711_fa_rpb_tile.w);\n        }\n    }\n    if ((_5656 || _5707) || _5738)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8446 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8451 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8456 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8461 = fa_light_texel(param_3);\n    bool _8464 = _8461.z < 0.5f;\n    bool _8472;\n    if (!_8464)\n    {\n        _8472 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8472 = _8464;\n    }\n    if (_8472)\n    {\n        return 0.0f.xxx;\n    }\n    float _8479 = max(_8446.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8482 = _8451.xyz;\n    float3 _8486 = _8446.xyz;\n    float3 _8490 = (fa_world_pos - _8486) / _8479.xxx;\n    float3 _8499 = min(_8490 + 0.5f.xxx, (_8482 - 0.5f.xxx) - _8490);\n    float _8508 = min(_8499.x, min(_8499.y, _8499.z));\n    if (!(_8508 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8523 = _8482 - 1.0f.xxx;\n    float3 _8524 = clamp(_8490, 0.0f.xxx, _8523);\n    float3 _8532 = min(floor(_8524), max(_8482 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8536 = _8524 - _8532;\n    float3 _8548 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8479));\n    int _8553 = int(_8456.y + 0.5f);\n    float _8558 = 0.3257350027561187744140625f * n.y;\n    float _8562 = 0.3257350027561187744140625f * n.z;\n    float _8566 = 0.3257350027561187744140625f * n.x;\n    float _8573 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8580 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8589 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8596 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8609 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8616 = 8 + int(_8461.w);\n    float _8643;\n    float _8656;\n    float _8670;\n    for (int k = 0; k < _8616; k++)\n    {\n        float _8629 = float(k & 1);\n        float _8633 = float((k >> 1) & 1);\n        float _8637 = float((k >> 2) & 1);\n        if (_8629 > 0.5f)\n        {\n            _8643 = _8536.x;\n        }\n        else\n        {\n            _8643 = 1.0f - _8536.x;\n        }\n        if (_8633 > 0.5f)\n        {\n            _8656 = _8536.y;\n        }\n        else\n        {\n            _8656 = 1.0f - _8536.y;\n        }\n        if (_8637 > 0.5f)\n        {\n            _8670 = _8536.z;\n        }\n        else\n        {\n            _8670 = 1.0f - _8536.z;\n        }\n        float _8680 = (_8643 * _8656) * _8670;\n        if (!(_8680 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8693 = min(_8532 + float3(_8629, _8633, _8637), _8523);\n        int _8713 = int(((_8456.x + _8693.x) + (_8451.x * (_8693.y + (_8451.y * _8693.z)))) + 0.5f);\n        float2 _8727 = float2(float(_8713 % _8553) * 10.0f, 1024.0f + (float(_8713 / _8553) * 11.0f));\n        float2 param_4 = _8727 + float2(9.5f, 10.5f);\n        float4 _8735 = fa_gi_fetch(param_4);\n        bool _8738 = _8735.y < 0.5f;\n        bool _8747;\n        if (!_8738)\n        {\n            _8747 = _8735.x > _8461.y;\n        }\n        else\n        {\n            _8747 = _8738;\n        }\n        if (_8747)\n        {\n            continue;\n        }\n        float3 _8759 = _8548 - (_8486 + (_8693 * _8479));\n        float _8762 = length(_8759);\n        float3 _8768 = _8759 / max(_8762, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8778 = max(9.9999997473787516355514526367188e-05f, (dot(-_8768, n) + 1.0f) * 0.5f);\n        float w = _8680 * (_8778 * _8778);\n        float3 param_5 = _8768;\n        float2 param_6 = (_8727 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8798 = fa_gi_fetch(param_6);\n        float _8805 = _8762 / max(_8456.z, 9.9999997473787516355514526367188e-05f);\n        float _8808 = _8798.x;\n        if (_8805 > _8808)\n        {\n            float _8821 = max(_8798.y - (_8808 * _8808), 0.0f);\n            float _8826 = _8805 - _8808;\n            float _8835 = _8821 / max(_8821 + (_8826 * _8826), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8835 * _8835) * _8835);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8727 + float2(0.5f, 10.5f);\n        float2 param_8 = _8727 + float2(1.5f, 10.5f);\n        float2 param_9 = _8727 + float2(2.5f, 10.5f);\n        float2 param_10 = _8727 + float2(3.5f, 10.5f);\n        float2 param_11 = _8727 + float2(4.5f, 10.5f);\n        float2 param_12 = _8727 + float2(5.5f, 10.5f);\n        float2 param_13 = _8727 + float2(6.5f, 10.5f);\n        float2 param_14 = _8727 + float2(7.5f, 10.5f);\n        float2 param_15 = _8727 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8558)) + (fa_gi_fetch(param_9).xyz * _8562)) + (fa_gi_fetch(param_10).xyz * _8566)) + (fa_gi_fetch(param_11).xyz * _8573)) + (fa_gi_fetch(param_12).xyz * _8580)) + (fa_gi_fetch(param_13).xyz * _8589)) + (fa_gi_fetch(param_14).xyz * _8596)) + (fa_gi_fetch(param_15).xyz * _8609)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8508 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8962;\n    if (_711_fa_gi.z > 0.5f)\n    {\n        _8962 = _8461.x;\n    }\n    else\n    {\n        _8962 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8456.w * _8962);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _8982 = _711_fa_stereo_px.x > 0.0f;\n    bool _8990;\n    if (_8982)\n    {\n        _8990 = gl_FragCoord.x >= _711_fa_stereo_px.x;\n    }\n    else\n    {\n        _8990 = _8982;\n    }\n    float4 _8991;\n    if (_8990)\n    {\n        _8991 = _711_fa_camera_pos_r;\n    }\n    else\n    {\n        _8991 = _711_fa_camera_pos;\n    }\n    float3 _9003 = normalize(_8991.xyz - fa_world_pos);\n    int _9008 = int(_711_fa_gi.x + 0.5f);\n    int _9013 = int(_711_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9013) && (k < 8); k++)\n    {\n        int param = _9008 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9003;\n        float3 _9038 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9043 = param_3 * left;\n        acc += (_9038 * _9043);\n        left -= _9043;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _10321 = 1.0f - fa_pv_cover;\n    float left = _10321;\n    if ((_711_fa_gi.y > 0.5f) && (_10321 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10336 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10336;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_711_fa_gi_px.x > 0.5f)\n    {\n        float4 _10377 = float4(fa_world_pos, 1.0f);\n        float2 _10396 = float2(dot(_711_fa_ct_vpx, _10377), dot(_711_fa_ct_vpy, _10377)) / max(dot(_711_fa_ct_vpw, _10377), 9.9999997473787516355514526367188e-05f).xx;\n        float _10405;\n        if (_711_fa_ct_a.y > 0.5f)\n        {\n            _10405 = (_10396.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10405 = 0.5f - (_10396.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_10396.x * 0.5f) + 0.5f, _10405) * _711_fa_ct_a.zw), int2(0, 0), int2(_711_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_711_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _711_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_711_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    return ambientColor;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_711_fa_cl_info.x) + int(_711_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_711_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6065;\n    if (fa_lm.z > 0.5f)\n    {\n        _6065 = 0.0f;\n    }\n    else\n    {\n        _6065 = (1.0f - clamp(_711_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _6081 = _711_fa_gi_px.y > 0.5f;\n    if ((_6065 >= 1.0f) && (!_6081))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _6096 = fa_light_texel(param_1);\n    bool _6111;\n    if (_6081)\n    {\n        _6111 = (int(_6096.y + 0.5f) & (int(_711_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _6111 = _6081;\n    }\n    if (_6111)\n    {\n        return 0.0f;\n    }\n    bool _6116 = _6065 < 1.0f;\n    bool _6122;\n    if (_6116)\n    {\n        _6122 = _6096.w > 0.5f;\n    }\n    else\n    {\n        _6122 = _6116;\n    }\n    return _6122 ? _6065 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _878 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _891 = (c - (ru * hx)) - p;\n        float3 _897 = ru * (2.0f * hx);\n        float _903 = max(dot(_897, _897), 9.9999999392252902907785028219223e-09f);\n        float _907 = dot(_891, _897);\n        float t = clamp((-_907) / _903, 0.0f, 1.0f);\n        if (_878)\n        {\n            float _922 = dot(r, _897);\n            float _928 = _903 - (_922 * _922);\n            if (abs(_928) > (9.9999997473787516355514526367188e-06f * _903))\n            {\n                t = clamp(((dot(r, _891) * _922) - _907) / _928, 0.0f, 1.0f);\n            }\n        }\n        return (p + _891) + (_897 * t);\n    }\n    float3 q = p;\n    float _960 = dot(r, axis);\n    bool _968;\n    if (_878)\n    {\n        _968 = abs(_960) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _968 = _878;\n    }\n    if (_968)\n    {\n        float _978 = dot(c - p, axis) / _960;\n        if (_978 > 0.0f)\n        {\n            q = p + (r * _978);\n        }\n    }\n    float3 _991 = q - c;\n    float2 xy = float2(dot(_991, ru), dot(_991, uu));\n    if (shape > 0.5f)\n    {\n        float _1006 = length(xy);\n        if (_1006 > hx)\n        {\n            xy *= (hx / _1006);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _759_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _759_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _797 = dot(d, right);\n    float _801 = dot(d, up);\n    float _812;\n    if (((_797 * _797) + (_801 * _801)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _812 = atan2(_801, _797) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _812 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_812 - floor(_812)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _584 = abs(d);\n    float _586 = _584.x;\n    float _588 = _584.y;\n    bool _589 = _586 >= _588;\n    bool _597;\n    if (_589)\n    {\n        _597 = _586 >= _584.z;\n    }\n    else\n    {\n        _597 = _589;\n    }\n    int _598;\n    if (_597)\n    {\n        _598 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _611;\n        if (_588 >= _584.z)\n        {\n            _611 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _611 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _598 = _611;\n    }\n    return _598;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1044 = fa_light_base(param);\n    bool _1048 = _711_fa_ambient.w > 4.5f;\n    int param_1 = _1044;\n    float4 _1052 = fa_light_texel(param_1);\n    int param_2 = _1044 + 1;\n    float4 _1057 = fa_light_texel(param_2);\n    float _1060 = _1057.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1070 = _1048 && (_1060 > 2.5f);\n    fa_light_is_area = _1070;\n    bool _1072 = _1060 < 0.5f;\n    float3 l;\n    if (_1072)\n    {\n        l = normalize(_1052.xyz);\n        if (_1048)\n        {\n            int param_3 = _1044 + 6;\n            float4 _1086 = fa_light_texel(param_3);\n            if (_1086.z > 0.5f)\n            {\n                int param_4 = _1044 + 4;\n                float4 _1096 = fa_light_texel(param_4);\n                int param_5 = _1044 + 5;\n                float4 _1101 = fa_light_texel(param_5);\n                float2 param_6 = _1086.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1096.xyz) * _1096.w, (-dot(world_pos, _1101.xyz)) * _1101.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1131 = _1052.xyz;\n        float3 _1133 = _1131 - world_pos;\n        float3 to_light = _1133;\n        float _1136 = length(_1133);\n        float reach = _1136;\n        bool front = true;\n        if (_1070)\n        {\n            int param_8 = _1044 + 7;\n            reach = max(_1136 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1044 + 4;\n            float4 _1160 = fa_light_texel(param_9);\n            int param_10 = _1044 + 5;\n            float4 _1165 = fa_light_texel(param_10);\n            int param_11 = _1044 + 6;\n            float4 _1170 = fa_light_texel(param_11);\n            float _1171 = _1170.w;\n            int param_12 = _1044 + 2;\n            float3 _1178 = normalize(fa_light_texel(param_12).xyz);\n            bool _1180 = _1171 > 1.5f;\n            bool _1188;\n            if (!_1180)\n            {\n                _1188 = dot(_1178, to_light) < 0.0f;\n            }\n            else\n            {\n                _1188 = _1180;\n            }\n            front = _1188;\n            float3 r = 0.0f.xxx;\n            bool _1194 = _711_fa_stereo_px.x > 0.0f;\n            bool _1205;\n            if (_1194)\n            {\n                _1205 = gl_FragCoord.x >= _711_fa_stereo_px.x;\n            }\n            else\n            {\n                _1205 = _1194;\n            }\n            float4 _1206;\n            if (_1205)\n            {\n                _1206 = _711_fa_camera_pos_r;\n            }\n            else\n            {\n                _1206 = _711_fa_camera_pos;\n            }\n            float3 _1219 = _1206.xyz - world_pos;\n            bool _1223 = dot(n, n) > 0.5f;\n            bool _1231;\n            if (_1223)\n            {\n                _1231 = dot(_1219, _1219) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1231 = _1223;\n            }\n            if (_1231)\n            {\n                r = reflect(-normalize(_1219), normalize(n));\n            }\n            float3 param_13 = _1131;\n            float3 param_14 = _1178;\n            float3 param_15 = _1160.xyz;\n            float3 param_16 = _1165.xyz;\n            float param_17 = _1160.w;\n            float param_18 = _1165.w;\n            float param_19 = _1171;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1267 = length(to_light);\n        dist = _1267;\n        l = to_light / max(_1267, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1281 = reach / max(_1052.w, 0.001000000047497451305389404296875f);\n        float _1287 = clamp(1.0f - (_1281 * _1281), 0.0f, 1.0f);\n        float _1289;\n        if (front)\n        {\n            _1289 = _1287 * _1287;\n        }\n        else\n        {\n            _1289 = 0.0f;\n        }\n        atten = _1289;\n        bool _1300 = _1060 < 2.5f;\n        if ((_1060 > 1.5f) && _1300)\n        {\n            int param_22 = _1044 + 2;\n            float4 _1308 = fa_light_texel(param_22);\n            float _1318 = _1308.w;\n            int param_23 = _1044 + 3;\n            float4 _1323 = fa_light_texel(param_23);\n            float _1324 = _1323.x;\n            float cos_inner = _1324;\n            if (_1324 > 1.5f)\n            {\n                cos_inner = lerp(_1318, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1318, cos_inner, dot(-l, normalize(_1308.xyz)));\n        }\n        if (_1048 && (_1060 < 1.5f))\n        {\n            int param_24 = _1044 + 6;\n            float4 _1348 = fa_light_texel(param_24);\n            if (_1348.z > 0.5f)\n            {\n                float3 _1356 = -to_light;\n                int param_25 = _1044 + 4;\n                int param_26 = _1044 + 5;\n                float3 _1370 = fa_light_texel(param_25).xyz;\n                float3 _1374 = fa_light_texel(param_26).xyz;\n                float3 _1383 = float3(dot(_1356, _1370), dot(_1356, _1374), dot(_1356, cross(_1370, _1374)));\n                float3 param_27 = _1383;\n                int _1387 = fa_cube_face(param_27);\n                int param_28 = _1387;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1414 = float2(dot(_1383, cross(param_29, param_30)), dot(_1383, param_30)) / max(dot(_1383, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1418 = _1387 / 3;\n                float2 param_31 = _1348.xy + (float2(float(_1387 - (_1418 * 3)), float(_1418)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1414.x), 0.5f - (0.5f * _1414.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1044 + 7;\n            float4 _1448 = fa_light_texel(param_33);\n            if (_1448.z > 0.5f)\n            {\n                int param_34 = _1044 + 2;\n                int param_35 = _1044 + 4;\n                int param_36 = _1044 + 5;\n                float2 param_37 = _1448.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1048 && _1300)\n            {\n                int param_42 = _1044 + 6;\n                float4 _1495 = fa_light_texel(param_42);\n                int param_43 = _1044 + 7;\n                float4 _1500 = fa_light_texel(param_43);\n                bool _1503 = _1495.z > 0.5f;\n                bool _1510;\n                if (!_1503)\n                {\n                    _1510 = _1500.z > 0.5f;\n                }\n                else\n                {\n                    _1510 = _1503;\n                }\n                if (_1510)\n                {\n                    int param_44 = _1044 + 2;\n                    float4 _1517 = fa_light_texel(param_44);\n                    float3 _1521 = normalize(_1517.xyz);\n                    int param_45 = _1044 + 4;\n                    float4 _1526 = fa_light_texel(param_45);\n                    int param_46 = _1044 + 5;\n                    float4 _1531 = fa_light_texel(param_46);\n                    if (_1503)\n                    {\n                        float3 _1539 = -to_light;\n                        float _1546 = _1517.w;\n                        float _1562 = 0.5f / max(dot(_1539, _1521) * (sqrt(max(1.0f - (_1546 * _1546), 0.0f)) / max(_1546, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1495.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1539, _1526.xyz) * _1562), 0.5f - (dot(_1539, _1531.xyz) * _1562));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1500.z > 0.5f)\n                    {\n                        float2 param_49 = _1500.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1521;\n                        float3 param_52 = _1526.xyz;\n                        float3 param_53 = _1531.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11345 = _1057.xyz * atten;\n    if (_1048)\n    {\n        _11345 *= fa_light_tint;\n    }\n    int _1630;\n    if (_1072)\n    {\n        _1630 = 0;\n    }\n    else\n    {\n        _1630 = ((_1060 > 1.5f) && (_1060 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11356 = { l, _11345, atten, 1.0f, dist, _1630 };\n    return _11356;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5025 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5032 = fa_screen_tex.Load(int3(_5025, 0));\n    bool _5035 = _5032.w > 0.5f;\n    bool _5045;\n    if (_5035)\n    {\n        _5045 = abs(d - _5032.x) <= tol;\n    }\n    else\n    {\n        _5045 = _5035;\n    }\n    if (_5045)\n    {\n        best = min(best, mod(floor(_5032.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5025;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3221 = int(face.y + 0.5f);\n    int _3232 = 32 >> _3221;\n    int _3235 = 32 >> ((want < _3221) ? _3221 : want);\n    int n = _3235;\n    float2 _3247 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3259 = int2(clamp(floor(_3247 * float(_3235)), 0.0f.xx, float(_3235 - 1).xx));\n    int2 page = _3259;\n    int _3277 = (((((_3232 * _3232) - (_3235 * _3235)) * 4) / 3) + (_3259.y * _3235)) + _3259.x;\n    int param = int(face.x + 0.5f) + (_3277 >> 2);\n    float4 _3287 = fa_light_texel(param);\n    int _3290 = _3277 & 3;\n    float _3294;\n    if (_3290 == 0)\n    {\n        _3294 = _3287.x;\n    }\n    else\n    {\n        float _3302;\n        if (_3290 == 1)\n        {\n            _3302 = _3287.y;\n        }\n        else\n        {\n            float _3310;\n            if (_3290 == 2)\n            {\n                _3310 = _3287.z;\n            }\n            else\n            {\n                _3310 = _3287.w;\n            }\n            _3302 = _3310;\n        }\n        _3294 = _3302;\n    }\n    if (_3294 < 0.5f)\n    {\n        return -1;\n    }\n    int _3329 = int(_3294 + 0.5f);\n    int _3333 = (_3329 >> 14) & 15;\n    int _3335 = 32 >> _3333;\n    n = _3335;\n    float _3338 = float(_3335);\n    page = int2(clamp(floor(_3247 * _3338), 0.0f.xx, float(_3335 - 1).xx));\n    int _3350 = (_3329 & 16383) - 1;\n    int _3355 = int(_2386_fa_vsm_az.w + 0.5f);\n    float _3366 = ((2.0f * face.z) * q.z) / (_3338 * 128.0f);\n    float _3371;\n    if (biases.y > 0.0f)\n    {\n        _3371 = biases.y;\n    }\n    else\n    {\n        _3371 = 1.5f * _3366;\n    }\n    float3 _3385 = q + (dq * _3371);\n    float _3393 = _3385.z;\n    int _3413 = _3350 / _3355;\n    float2 _3423 = float2(float(_3350 - (_3413 * _3355)), float(_3413)) * 136.0f;\n    uv = ((_3423 + 4.0f.xx) + clamp(((((_3385.xy / ((2.0f * face.z) * max(_3393, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2386_fa_vsm_atlas.xy;\n    rect = float4((_3423 + 0.5f.xx) / _2386_fa_vsm_atlas.xy, (_3423 + 135.5f.xx) / _2386_fa_vsm_atlas.xy);\n    float _3453;\n    if (biases.x > 0.0f)\n    {\n        _3453 = biases.x;\n    }\n    else\n    {\n        _3453 = 1.5f * _3366;\n    }\n    z = float4(_3393 - (_3453 * (1.0f + (0.5f * biases.z))), _3366, (_3366 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3329 >> 18);\n    return _3333;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2433 = fa_shadow_depth(param, param_1);\n    float _2437;\n    if (conv.x < 0.5f)\n    {\n        _2437 = _2433;\n    }\n    else\n    {\n        _2437 = (conv.y * conv.z) / (conv.z - (_2433 * (conv.z - conv.y)));\n    }\n    return _2437;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2335;\n    if (gl_FragCoord.x >= _711_fa_stereo_px.x)\n    {\n        _2335 = _711_fa_stereo_px.x;\n    }\n    else\n    {\n        _2335 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2335, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2483 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2489 = float2(cos(_2483), sin(_2483));\n    float2 dir = _2489;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2498;\n        if (k < 0.0f)\n        {\n            _2498 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2498 = k;\n        }\n        float _2521 = clamp((_2498 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2539 = sqrt((float(i) + 0.5f) * 0.0625f) * _2521;\n            float2 param_3 = uv + (dir * (_2386_fa_shadow_bias.zw * _2539));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2553 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2553 < (zr - (_2539 * plane)))\n            {\n                sum += _2553;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2581 = sum / cnt;\n        float _2591;\n        if (k < 0.0f)\n        {\n            _2591 = (-k) / max(_2581, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2591 = k;\n        }\n        fa_shadow_want = ((max(zr - _2581, 0.0f) * unit) * _2591) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2489;\n    }\n    float lit = 0.0f;\n    int _2625 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2625; i_1++)\n    {\n        float _2644 = sqrt((float(i_1) + 0.5f) / float(_2625)) * radius;\n        float2 param_7 = uv + (dir * (_2386_fa_shadow_bias.zw * _2644));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2644 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2625);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3487 = _711_fa_pbr.z < 0.5f;\n    bool _3494;\n    if (!_3487)\n    {\n        _3494 = _2386_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3494 = _3487;\n    }\n    if (_3494)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2386_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3507 = fa_light_texel(param);\n    float _3508 = _3507.x;\n    if (_3508 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3517 = int(_3508 + 0.5f);\n    int param_1 = _3517;\n    float4 _3521 = fa_light_texel(param_1);\n    int param_2 = _3517 + 1;\n    float4 _3526 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3529 = _3521.y;\n    if (_3529 > 0.0f)\n    {\n        float _3546 = 1.0f - smoothstep(0.75f * _3529, _3529, length(world - _2386_fa_shadow_eye.xyz));\n        fade = _3546;\n        if (_3546 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3554 = _3521.x;\n    bool _3555 = _3554 > 2.5f;\n    int face = 0;\n    bool _3559 = _3554 > 3.5f;\n    bool _3571;\n    if (!_3559)\n    {\n        bool _3564 = !_3555;\n        bool _3570;\n        if (_3564)\n        {\n            _3570 = _3554 > 1.5f;\n        }\n        else\n        {\n            _3570 = _3564;\n        }\n        _3571 = _3570;\n    }\n    else\n    {\n        _3571 = _3559;\n    }\n    if (_3571)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3585 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3591 = sqrt(1.0f - (_3585 * _3585));\n    int _3596 = int(_3521.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3555)\n    {\n        int param_4 = _3517 + 2;\n        float4 _3615 = fa_light_texel(param_4);\n        int param_5 = (_3517 + 3) + face;\n        float4 _3622 = fa_light_texel(param_5);\n        if (_3622.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3633 = world - lpos;\n        float3 axis;\n        if (_3559)\n        {\n            int param_6 = face;\n            float3 param_7 = _3633;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3591;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3517 + 4;\n            float3 _3663 = fa_light_texel(param_12).xyz;\n            int param_13 = _3517 + 5;\n            float3 _3669 = fa_light_texel(param_13).xyz;\n            int param_14 = _3517 + 6;\n            float3 _3675 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3633, _3663), dot(_3633, _3669), dot(_3633, _3675));\n            float3 _3695 = float3(dot(n, _3663), dot(n, _3669), dot(n, _3675));\n            axis = _3695;\n            dq = _3695 * _3591;\n        }\n        planes = _3615.xy;\n        bool _3705 = q.z < _3615.x;\n        bool _3714;\n        if (!_3705)\n        {\n            _3714 = q.z > planes.y;\n        }\n        else\n        {\n            _3714 = _3705;\n        }\n        bool _3727;\n        if (!_3714)\n        {\n            _3727 = abs(q.x) > (_3615.w * q.z);\n        }\n        else\n        {\n            _3727 = _3714;\n        }\n        bool _3740;\n        if (!_3727)\n        {\n            _3740 = abs(q.y) > (_3615.w * q.z);\n        }\n        else\n        {\n            _3740 = _3727;\n        }\n        if (_3740)\n        {\n            return 1.0f;\n        }\n        float _3747 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3526.xy, min(sqrt(1.0f - (_3747 * _3747)) / max(abs(dot(n, _3633)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3622.xy, _3615.w, 0.0f);\n        int _3820 = clamp(int(floor(log2(max(max((_2386_fa_vsm_sel.x * dot(world - _2386_fa_shadow_eye.xyz, _2386_fa_shadow_fwd.xyz)) + _2386_fa_vsm_sel.y, 0.0f) / max(_3615.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3526.z)), int(_3622.z + 0.5f), 5);\n        own = _3820;\n        bool _3825 = (_3596 == 2) && (_3820 < 5);\n        wide = _3825;\n        tries = _3825 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3834 = (_3517 + 2) + (face * 6);\n        int param_15 = _3834;\n        int param_16 = _3834 + 1;\n        int param_17 = _3834 + 3;\n        float4 _3848 = fa_light_texel(param_17);\n        int param_18 = _3834 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3834 + 5;\n        float4 _3857 = fa_light_texel(param_19);\n        float _3869 = _3857.x * max(dot(_3848, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3886 = clamp(dot(n, _3848.xyz), -1.0f, 1.0f);\n        float _3905 = min(sqrt(1.0f - (_3886 * _3886)) / max(abs(dot(n, world - lpos)) / max(dot(_3848, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3908 = _3526.y;\n        float _3910;\n        if (_3908 > 0.0f)\n        {\n            _3910 = _3908;\n        }\n        else\n        {\n            _3910 = 1.5f * _3869;\n        }\n        float4 _3930 = float4(world + (n * (_3910 * _3591)), 1.0f);\n        float _3934 = dot(_3848, _3930);\n        if (_3934 < _3857.y)\n        {\n            return 1.0f;\n        }\n        float2 _3951 = float2(dot(fa_light_texel(param_15), _3930), dot(fa_light_texel(param_16), _3930)) / _3934.xx;\n        uv = _3951;\n        bool _3956 = _3951.x < rect.x;\n        bool _3965;\n        if (!_3956)\n        {\n            _3965 = uv.x > rect.z;\n        }\n        else\n        {\n            _3965 = _3956;\n        }\n        bool _3974;\n        if (!_3965)\n        {\n            _3974 = uv.y < rect.y;\n        }\n        else\n        {\n            _3974 = _3965;\n        }\n        bool _3983;\n        if (!_3974)\n        {\n            _3983 = uv.y > rect.w;\n        }\n        else\n        {\n            _3983 = _3974;\n        }\n        if (_3983)\n        {\n            return 1.0f;\n        }\n        float _3989 = _3526.x;\n        float _3991;\n        if (_3989 > 0.0f)\n        {\n            _3991 = _3989;\n        }\n        else\n        {\n            _3991 = 1.5f * _3869;\n        }\n        z = float4(_3934 - (_3991 * (1.0f + (0.5f * _3905))), _3869, (_3869 * min(_3905, 3.0f)) * 0.5f, 0.0f);\n        planes = _3857.yz;\n    }\n    float s = -1.0f;\n    int _4031;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4063;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3555)\n        {\n            if (wide)\n            {\n                _4031 = min((own + 2), 5);\n            }\n            else\n            {\n                _4031 = own;\n            }\n            int param_20 = _4031;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4052 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4052;\n            if (_4052 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4063 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4063 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3596;\n        float param_37 = _3521.w;\n        float param_38 = _4063;\n        float _4106 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4106 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4106;\n        if (_3555)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4126;\n    if (s < 0.0f)\n    {\n        _4126 = 1.0f;\n    }\n    else\n    {\n        _4126 = lerp(1.0f, s, fade);\n    }\n    return _4126;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5065 = _711_fa_ct_b.w > 0.5f;\n    bool _5071;\n    if (_5065)\n    {\n        _5071 = _711_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5071 = _5065;\n    }\n    bool _5077;\n    if (_5071)\n    {\n        _5077 = _2386_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5077 = _5071;\n    }\n    if (_5077)\n    {\n        int param = (int(_2386_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5089 = fa_light_texel(param);\n        float _5090 = _5089.z;\n        if (_5090 > 0.5f)\n        {\n            traced = true;\n            float _5103 = dot(_711_fa_ct_fwd.xyz, world) + _711_fa_ct_fwd.w;\n            float _5108 = fa_rt_slope;\n            float _5109 = ((0.00200000009499490261077880859375f * _5103) + 0.00999999977648258209228515625f) + _5108;\n            float4 _5115 = float4(world, 1.0f);\n            float _5120 = dot(_711_fa_ct_vpw, _5115);\n            if (_5120 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5137 = float2(dot(_711_fa_ct_vpx, _5115), dot(_711_fa_ct_vpy, _5115)) / _5120.xx;\n                float _5142 = (_5137.x * 0.5f) + 0.5f;\n                float _5146;\n                if (_711_fa_ct_a.y > 0.5f)\n                {\n                    _5146 = (_5137.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5146 = 0.5f - (_5137.y * 0.5f);\n                }\n                bool _5162 = _5142 >= 0.0f;\n                bool _5168;\n                if (_5162)\n                {\n                    _5168 = _5142 < 1.0f;\n                }\n                else\n                {\n                    _5168 = _5162;\n                }\n                bool _5174;\n                if (_5168)\n                {\n                    _5174 = _5146 >= 0.0f;\n                }\n                else\n                {\n                    _5174 = _5168;\n                }\n                bool _5180;\n                if (_5174)\n                {\n                    _5180 = _5146 < 1.0f;\n                }\n                else\n                {\n                    _5180 = _5174;\n                }\n                if (_5180)\n                {\n                    int2 _5187 = int2(_711_fa_ct_a.zw);\n                    int2 _5198 = clamp(int2(float2(_5142, _5146) * _711_fa_ct_a.zw), int2(0, 0), _5187 - int2(1, 1));\n                    bool _5201 = _5090 < 1.5f;\n                    float _5202;\n                    if (_5201)\n                    {\n                        _5202 = 1.0f;\n                    }\n                    else\n                    {\n                        _5202 = (_5090 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5216 = fa_screen_tex.Load(int3(_5198, 0));\n                    bool _5219 = _5216.w > 0.5f;\n                    bool _5229;\n                    if (_5219)\n                    {\n                        _5229 = abs(_5103 - _5216.x) <= _5109;\n                    }\n                    else\n                    {\n                        _5229 = _5219;\n                    }\n                    if (_5229)\n                    {\n                        best = mod(floor(_5216.z / _5202), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5198;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5198 + int2(-1, -1);\n                        int2 param_2 = _5187;\n                        float param_3 = _5103;\n                        float param_4 = _5109;\n                        float param_5 = _5202;\n                        float param_6 = best;\n                        float _5254 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5254;\n                        int2 param_7 = _5198 + int2(0, -1);\n                        int2 param_8 = _5187;\n                        float param_9 = _5103;\n                        float param_10 = _5109;\n                        float param_11 = _5202;\n                        float param_12 = _5254;\n                        float _5269 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5269;\n                        int2 param_13 = _5198 + int2(1, -1);\n                        int2 param_14 = _5187;\n                        float param_15 = _5103;\n                        float param_16 = _5109;\n                        float param_17 = _5202;\n                        float param_18 = _5269;\n                        float _5284 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5284;\n                        int2 param_19 = _5198 + int2(-1, 0);\n                        int2 param_20 = _5187;\n                        float param_21 = _5103;\n                        float param_22 = _5109;\n                        float param_23 = _5202;\n                        float param_24 = _5284;\n                        float _5299 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5299;\n                        int2 param_25 = _5198 + int2(1, 0);\n                        int2 param_26 = _5187;\n                        float param_27 = _5103;\n                        float param_28 = _5109;\n                        float param_29 = _5202;\n                        float param_30 = _5299;\n                        float _5314 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5314;\n                        int2 param_31 = _5198 + int2(-1, 1);\n                        int2 param_32 = _5187;\n                        float param_33 = _5103;\n                        float param_34 = _5109;\n                        float param_35 = _5202;\n                        float param_36 = _5314;\n                        float _5329 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5329;\n                        int2 param_37 = _5198 + int2(0, 1);\n                        int2 param_38 = _5187;\n                        float param_39 = _5103;\n                        float param_40 = _5109;\n                        float param_41 = _5202;\n                        float param_42 = _5329;\n                        float _5344 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5344;\n                        int2 param_43 = _5198 + int2(1, 1);\n                        int2 param_44 = _5187;\n                        float param_45 = _5103;\n                        float param_46 = _5109;\n                        float param_47 = _5202;\n                        float param_48 = _5344;\n                        float _5359 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5359;\n                    }\n                    if ((_711_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5378 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5187.x, 0), 0));\n                        float _5382;\n                        if (_5201)\n                        {\n                            _5382 = _5378.y;\n                        }\n                        else\n                        {\n                            float _5390;\n                            if (_5090 < 2.5f)\n                            {\n                                _5390 = _5378.z;\n                            }\n                            else\n                            {\n                                _5390 = _5378.w;\n                            }\n                            _5382 = _5390;\n                        }\n                        if (_5382 < 16777214.0f)\n                        {\n                            float param_49 = _5382;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5409 = !traced;\n    bool _5416;\n    if (!_5409)\n    {\n        _5416 = _711_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5416 = _5409;\n    }\n    if (_5416)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5429 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5429;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2374;\n    if (i == 0)\n    {\n        _2374 = _2386_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2392;\n        if (i == 1)\n        {\n            _2392 = _2386_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2400;\n            if (i == 2)\n            {\n                _2400 = _2386_fa_shadow_split.z;\n            }\n            else\n            {\n                _2400 = _2386_fa_shadow_split.w;\n            }\n            _2392 = _2400;\n        }\n        _2374 = _2392;\n    }\n    return _2374;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2690 = max(_2386_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2695 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2701 = sqrt(1.0f - (_2695 * _2695));\n    float _2709 = min(_2701 / max(_2695, 0.20000000298023223876953125f), 4.0f);\n    float _2714;\n    if (_2386_fa_shadow_bias.y > 0.0f)\n    {\n        _2714 = _2386_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2714 = 1.5f * _2386_fa_shadow_info[ci].x;\n    }\n    float4 _2739 = mul(float4(world + (n * (_2714 * _2701)), 1.0f), _2386_fa_shadow_mat[ci]);\n    rect = _2386_fa_shadow_rect[ci];\n    uv = _2739.xy;\n    z = 0.0f.xxxx;\n    float _2747 = _2739.x;\n    bool _2750 = _2747 < rect.x;\n    bool _2759;\n    if (!_2750)\n    {\n        _2759 = _2747 > rect.z;\n    }\n    else\n    {\n        _2759 = _2750;\n    }\n    bool _2768;\n    if (!_2759)\n    {\n        _2768 = _2739.y < rect.y;\n    }\n    else\n    {\n        _2768 = _2759;\n    }\n    bool _2777;\n    if (!_2768)\n    {\n        _2777 = _2739.y > rect.w;\n    }\n    else\n    {\n        _2777 = _2768;\n    }\n    bool _2784;\n    if (!_2777)\n    {\n        _2784 = _2739.z > 1.0f;\n    }\n    else\n    {\n        _2784 = _2777;\n    }\n    if (_2784)\n    {\n        return false;\n    }\n    float _2793;\n    if (_2386_fa_shadow_bias.x > 0.0f)\n    {\n        _2793 = _2386_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2793 = 1.5f * _2386_fa_shadow_info[ci].x;\n    }\n    z = float4(_2739.z - ((_2793 * (1.0f + (0.5f * _2709))) / _2690), _2386_fa_shadow_info[ci].x, _2690, ((_2386_fa_shadow_info[ci].x * min(_2709, 3.0f)) * 0.5f) / _2690);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2386_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2843 = fa_vsm_texel(param);\n    int _2846 = entry & 3;\n    float _2849;\n    if (_2846 == 0)\n    {\n        _2849 = _2843.x;\n    }\n    else\n    {\n        float _2857;\n        if (_2846 == 1)\n        {\n            _2857 = _2843.y;\n        }\n        else\n        {\n            float _2865;\n            if (_2846 == 2)\n            {\n                _2865 = _2843.z;\n            }\n            else\n            {\n                _2865 = _2843.w;\n            }\n            _2857 = _2865;\n        }\n        _2849 = _2857;\n    }\n    return _2849;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2892 = 0.125f * exp2(float(level));\n    float _2898 = exp2(float(got - level));\n    float _2921 = _2892 * _2898;\n    return float4(_2386_fa_vsm_win[got].xy + (floor((page + floor(((_2386_fa_vsm_win[level].xy - _2386_fa_vsm_win[got].xy) / _2892.xx) + 0.5f.xx)) / _2898.xx) * _2921), _2921, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2940 = 0.125f * exp2(float(level));\n    float2 _2949 = floor((at - _2386_fa_vsm_win[level].xy) / _2940.xx);\n    float _2951 = _2949.x;\n    bool _2952 = _2951 < 0.0f;\n    bool _2959;\n    if (!_2952)\n    {\n        _2959 = _2949.y < 0.0f;\n    }\n    else\n    {\n        _2959 = _2952;\n    }\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2951 >= 64.0f;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2949.y >= 64.0f;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    if (_2973)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2989 = (int2(_2386_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2949)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2989.y * 64) + _2989.x;\n    float _3001 = fa_vsm_entry(param, param_1);\n    if (_3001 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3013 = (int(_3001 + 0.5f) >> 14) & 15;\n    if (_3013 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3013;\n        float2 param_4 = _2949;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3001);\n    }\n    return float4(_2386_fa_vsm_win[level].xy + (_2949 * _2940), _2940, _3001);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3050 = int(found.w + 0.5f);\n    int _3058 = (_3050 & 16383) - 1;\n    int _3064 = int(_2386_fa_vsm_az.w + 0.5f);\n    float _3068 = found.z * 0.0078125f;\n    float _3073;\n    if (_2386_fa_shadow_bias.y > 0.0f)\n    {\n        _3073 = _2386_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3073 = found.z * 0.01171875f;\n    }\n    float _3086 = _3073 * b.z;\n    int _3112 = _3058 / _3064;\n    float2 _3123 = float2(float(_3058 - (_3112 * _3064)), float(_3112)) * 136.0f;\n    uv = ((_3123 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3086)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2386_fa_vsm_atlas.xy;\n    rect = float4((_3123 + 0.5f.xx) / _2386_fa_vsm_atlas.xy, (_3123 + 135.5f.xx) / _2386_fa_vsm_atlas.xy);\n    float _3157 = max(_2386_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3162;\n    if (_2386_fa_shadow_bias.x > 0.0f)\n    {\n        _3162 = _2386_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3162 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3086)) - _2386_fa_vsm_ax.w) * _2386_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3162 * (1.0f + (0.5f * b.w))) / _3157), _3068, _3157, ((_3068 * min(b.w, 3.0f)) * 0.5f) / _3157);\n    fa_vsm_fresh = float(_3050 >> 18);\n    return (_3050 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_711_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4146 = int(_2386_fa_shadow_cfg.x + 0.5f);\n    if (_4146 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4155 = _2386_fa_shadow_lcfg.y > 0.5f;\n    float _4165 = dot(world - _2386_fa_shadow_eye.xyz, _2386_fa_shadow_fwd.xyz);\n    float _4168;\n    if (_4155)\n    {\n        _4168 = _2386_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4146 - 1;\n        _4168 = fa_shadow_split_at(param);\n    }\n    if (_4165 > _4168)\n    {\n        return 1.0f;\n    }\n    int _4190 = int(_2386_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4155)\n    {\n        int _4207 = int(_2386_fa_vsm_sel.w + 0.5f);\n        float _4222 = log2(max(((_2386_fa_vsm_sel.x * _4165) + _2386_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2386_fa_vsm_sel.z;\n        int _4227 = clamp(int(floor(_4222)), 0, _4207);\n        own = _4227;\n        if (((_2386_fa_shadow_cfg.y > 0.0f) && (_4222 > 0.0f)) && (_4227 < _4207))\n        {\n            t = clamp((frac(_4222) - (1.0f - _2386_fa_shadow_cfg.y)) / _2386_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4252 = (_4190 == 2) && (own < _4207);\n        wide = _4252;\n        int _4254;\n        if (_4252)\n        {\n            _4254 = min((own + 2), _4207);\n        }\n        else\n        {\n            _4254 = own;\n        }\n        m = _4254;\n        end = _4207 + 1;\n        tries = _4207 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4270 = _4146 > 1;\n        bool _4277;\n        if (_4270)\n        {\n            _4277 = _4165 > _2386_fa_shadow_split.x;\n        }\n        else\n        {\n            _4277 = _4270;\n        }\n        if (_4277)\n        {\n            m = 1;\n        }\n        bool _4281 = _4146 > 2;\n        bool _4288;\n        if (_4281)\n        {\n            _4288 = _4165 > _2386_fa_shadow_split.y;\n        }\n        else\n        {\n            _4288 = _4281;\n        }\n        if (_4288)\n        {\n            m = 2;\n        }\n        bool _4292 = _4146 > 3;\n        bool _4299;\n        if (_4292)\n        {\n            _4299 = _4165 > _2386_fa_shadow_split.z;\n        }\n        else\n        {\n            _4299 = _4292;\n        }\n        if (_4299)\n        {\n            m = 3;\n        }\n        int _4303 = min(_4146, 4);\n        end = _4303;\n        tries = _4303;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4155)\n    {\n        pa = float4(dot(world, _2386_fa_vsm_ax.xyz), dot(world, _2386_fa_vsm_ay.xyz), dot(n, _2386_fa_vsm_ax.xyz), dot(n, _2386_fa_vsm_ay.xyz));\n        float _4339 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4345 = sqrt(1.0f - (_4339 * _4339));\n        pb = float4(dot(world, _2386_fa_vsm_az.xyz), dot(n, _2386_fa_vsm_az.xyz), _4345, min(_4345 / max(_4339, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4438;\n    int _4509;\n    float _4537;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4155)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4392 = fa_vsm_page_at(param_1, param_2);\n            float _4394 = _4392.w;\n            bool _4395 = _4394 >= 0.0f;\n            has = _4395;\n            none = (_4394 > (-1.5f)) && (!_4395);\n            if (_4395)\n            {\n                float4 param_3 = _4392;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4415 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4415;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4431 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4431;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4438 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4438 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4190;\n            float param_25 = _2386_fa_shadow_cfg.w;\n            float param_26 = _4438;\n            float _4480 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4480;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4509 = end;\n            }\n            else\n            {\n                _4509 = m + 1;\n            }\n            m = _4509;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4155)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2386_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4537 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4537 = _2386_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4556 = _2386_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4537, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4165 - (fa_shadow_split_at(param_29) - _4556)) / _4556, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4155)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4155)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4605 = max(_2386_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2386_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4165 - (_2386_fa_shadow_split.x - _4605)) / _4605, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4626;\n        if ((found + 1) < _4146)\n        {\n            _4626 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4626 = 1.0f;\n        }\n        s = lerp(s, _4626, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4816 = _711_fa_ct_b.y > 0.5f;\n    bool _4822;\n    if (_4816)\n    {\n        _4822 = _711_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4822 = _4816;\n    }\n    if (_4822)\n    {\n        float _4836 = dot(_711_fa_ct_fwd.xyz, fa_world_pos) + _711_fa_ct_fwd.w;\n        float4 _4844 = float4(fa_world_pos, 1.0f);\n        float _4850 = dot(_711_fa_ct_vpw, _4844);\n        if (_4850 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4869 = float2(dot(_711_fa_ct_vpx, _4844), dot(_711_fa_ct_vpy, _4844)) / _4850.xx;\n            float _4874 = (_4869.x * 0.5f) + 0.5f;\n            float _4878;\n            if (_711_fa_ct_a.y > 0.5f)\n            {\n                _4878 = (_4869.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4878 = 0.5f - (_4869.y * 0.5f);\n            }\n            bool _4894 = _4874 >= 0.0f;\n            bool _4900;\n            if (_4894)\n            {\n                _4900 = _4874 < 1.0f;\n            }\n            else\n            {\n                _4900 = _4894;\n            }\n            bool _4906;\n            if (_4900)\n            {\n                _4906 = _4878 >= 0.0f;\n            }\n            else\n            {\n                _4906 = _4900;\n            }\n            bool _4912;\n            if (_4906)\n            {\n                _4912 = _4878 < 1.0f;\n            }\n            else\n            {\n                _4912 = _4906;\n            }\n            if (_4912)\n            {\n                int2 _4928 = clamp(int2(float2(_4874, _4878) * _711_fa_ct_a.zw), int2(0, 0), int2(_711_fa_ct_a.zw) - int2(1, 1));\n                float4 _4936 = fa_screen_tex.Load(int3(_4928, 0));\n                bool _4939 = _4936.w > 0.5f;\n                bool _4955;\n                if (_4939)\n                {\n                    _4955 = abs(_4836 - _4936.x) <= (((0.00200000009499490261077880859375f * _4836) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4955 = _4939;\n                }\n                if (_4955)\n                {\n                    rt_hit = true;\n                    rt_vis = _4936.y;\n                    if (_711_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _4975 = fa_screen_tex.Load(int3(_4928 + int2(int(_711_fa_ct_a.z), 0), 0));\n                        float _4976 = _4975.x;\n                        if (_4976 < 16777214.0f)\n                        {\n                            float param = _4976;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4989 = _711_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _4989)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5002 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5002;\n    }\n    if (rt_hit)\n    {\n        float _5007;\n        if (_4989)\n        {\n            _5007 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5007 = rt_vis;\n        }\n        return _5007;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5791 = _711_fa_ct_a.x < 0.5f;\n    bool _5798;\n    if (!_5791)\n    {\n        _5798 = _2386_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5798 = _5791;\n    }\n    if (_5798)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2386_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5811 = fa_light_texel(param);\n    float _5812 = _5811.y;\n    float len = _5812;\n    if (_5812 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5822 = _711_fa_stereo_px.x > 0.0f;\n    bool _5830;\n    if (_5822)\n    {\n        _5830 = gl_FragCoord.x >= _711_fa_stereo_px.x;\n    }\n    else\n    {\n        _5830 = _5822;\n    }\n    float4 _5831;\n    if (_5830)\n    {\n        _5831 = _711_fa_camera_pos_r;\n    }\n    else\n    {\n        _5831 = _711_fa_camera_pos;\n    }\n    float _5842 = length(world - _5831.xyz);\n    float _5851 = 1.0f - smoothstep(0.5f * _711_fa_ct_b.x, _711_fa_ct_b.x, _5842);\n    if (_5851 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5857 = len;\n    float _5860 = min(_5857, 0.89999997615814208984375f * dist);\n    len = _5860;\n    float _5866 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5842);\n    float _5871 = _5866 + (0.5f * _5860);\n    float3 _5877 = world + (gn * _5866);\n    float _5879 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5940;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5894 = (float(k) + _5879) * 0.083333335816860198974609375f;\n        float3 _5902 = _5877 + (l * (_5894 * len));\n        float4 _5908 = float4(_5902, 1.0f);\n        float _5913 = dot(_711_fa_ct_vpw, _5908);\n        if (_5913 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5931 = float2(dot(_711_fa_ct_vpx, _5908), dot(_711_fa_ct_vpy, _5908)) / _5913.xx;\n        float _5935 = _5931.x * 0.5f;\n        float _5936 = _5935 + 0.5f;\n        if (_711_fa_ct_a.y > 0.5f)\n        {\n            _5940 = (_5931.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5940 = 0.5f - (_5931.y * 0.5f);\n        }\n        bool _5956 = _5936 < 0.0f;\n        bool _5963;\n        if (!_5956)\n        {\n            _5963 = _5936 >= 1.0f;\n        }\n        else\n        {\n            _5963 = _5956;\n        }\n        bool _5970;\n        if (!_5963)\n        {\n            _5970 = _5940 < 0.0f;\n        }\n        else\n        {\n            _5970 = _5963;\n        }\n        bool _5977;\n        if (!_5970)\n        {\n            _5977 = _5940 >= 1.0f;\n        }\n        else\n        {\n            _5977 = _5970;\n        }\n        if (_5977)\n        {\n            break;\n        }\n        float4 _6001 = fa_screen_tex.Load(int3(clamp(int2(float2(_5936, _5940) * _711_fa_ct_a.zw), int2(0, 0), int2(_711_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6001.w < 0.5f)\n        {\n            continue;\n        }\n        float _6019 = (dot(_711_fa_ct_fwd.xyz, _5902) + _711_fa_ct_fwd.w) - _6001.x;\n        if ((_6019 > _5866) && (_6019 < _5871))\n        {\n            occ = max(occ, (1.0f - (_5894 * _5894)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5936, 0.5f - _5935), min(_5940, 1.0f - _5940))));\n        }\n    }\n    return 1.0f - (occ * _5851);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6189 = fa_baked_keep(param);\n    if (_6189 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11369 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11369;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6215 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11371 = _6215.color;\n    float _11372 = _6215.attenuation;\n    float _11373 = _6215.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6219 = shadow_always || fa_light_is_area;\n    bool _6226;\n    if (!_6219)\n    {\n        _6226 = _2386_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6226 = _6219;\n    }\n    bool _6235;\n    if (!_6226)\n    {\n        _6235 = dot(seen, _6215.direction) > 0.0f;\n    }\n    else\n    {\n        _6235 = _6226;\n    }\n    bool _6244;\n    if (!_6235)\n    {\n        _6244 = dot(coat, _6215.direction) > 0.0f;\n    }\n    else\n    {\n        _6244 = _6235;\n    }\n    bool _6251;\n    if (_6244)\n    {\n        _6251 = _6215.type == 0;\n    }\n    else\n    {\n        _6251 = _6244;\n    }\n    if (_6251 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6215.direction;\n        float _6262 = fa_shadow_factor(param_5, param_6);\n        _11373 = _6262;\n        _11371 = (_11371 * _6262) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6279;\n        if (_6244)\n        {\n            _6279 = _6215.type != 0;\n        }\n        else\n        {\n            _6279 = _6244;\n        }\n        bool _6285;\n        if (_6279)\n        {\n            _6285 = _11372 > 0.0f;\n        }\n        else\n        {\n            _6285 = _6279;\n        }\n        if (_6285)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6215.direction;\n            float _6304 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11373 = _6304;\n            _11371 = (_11371 * _6304) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6323;\n    if (_6244)\n    {\n        _6323 = _711_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6323 = _6244;\n    }\n    bool _6329;\n    if (_6323)\n    {\n        _6329 = _11372 > 0.0f;\n    }\n    else\n    {\n        _6329 = _6323;\n    }\n    if (_6329)\n    {\n        float _6336;\n        if (_6215.type == 0)\n        {\n            _6336 = 1000000000.0f;\n        }\n        else\n        {\n            _6336 = _6215._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6215.direction;\n        float param_18 = _6336;\n        float _6354 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11373 *= _6354;\n        _11371 *= _6354;\n    }\n    float _6367 = _11372;\n    float _6368 = _6367 * _6189;\n    _11372 = _6368;\n    float3 _6372 = _11371;\n    float3 _6373 = _6372 * _6189;\n    _11371 = _6373;\n    LightSample _11388 = { _6215.direction, _6373, _6368, _11373, _6215._distance, _6215.type };\n    return _11388;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2386_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2386_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4670 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4673;\n            if (_4670 == 0)\n            {\n                _4673 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4681;\n                if (_4670 == 1)\n                {\n                    _4681 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4689;\n                    if (_4670 == 2)\n                    {\n                        _4689 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4697;\n                        if (_4670 == 3)\n                        {\n                            _4697 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4707 = (_4670 == 4).xxx;\n                            _4697 = float3(_4707.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4707.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4707.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4689 = _4697;\n                    }\n                    _4681 = _4689;\n                }\n                _4673 = _4681;\n            }\n            paint = lerp(_4673, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4729 = int(_2386_fa_shadow_cfg.x + 0.5f);\n    float _4739 = dot(world - _2386_fa_shadow_eye.xyz, _2386_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4742 = _4729 > 0;\n    bool _4751;\n    if (_4742)\n    {\n        int param = _4729 - 1;\n        _4751 = _4739 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4751 = _4742;\n    }\n    if (_4751)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4755 = _4729 > 1;\n        bool _4762;\n        if (_4755)\n        {\n            _4762 = _4739 > _2386_fa_shadow_split.x;\n        }\n        else\n        {\n            _4762 = _4755;\n        }\n        if (_4762)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4766 = _4729 > 2;\n        bool _4773;\n        if (_4766)\n        {\n            _4773 = _4739 > _2386_fa_shadow_split.y;\n        }\n        else\n        {\n            _4773 = _4766;\n        }\n        if (_4773)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4777 = _4729 > 3;\n        bool _4784;\n        if (_4777)\n        {\n            _4784 = _4739 > _2386_fa_shadow_split.z;\n        }\n        else\n        {\n            _4784 = _4777;\n        }\n        if (_4784)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_711_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10269 = int(fa_pv_info.x + 0.5f);\n    float3 _10273;\n    if (_10269 == 0)\n    {\n        _10273 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10280;\n        if (_10269 == 1)\n        {\n            _10280 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10290 = (_10269 == 2).xxx;\n            _10280 = float3(_10290.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10290.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10290.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10273 = _10280;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10273 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6838 = int2(frag) & int2(3, 3);\n    int _6841 = _6838.x;\n    int _6844 = _6838.y;\n    int _6845 = _6844 & 1;\n    int _6858 = _6844 >> 1;\n    return (float((4 * ((2 * ((_6841 & 1) ^ _6845)) + _6845)) + ((2 * ((_6841 >> 1) ^ _6858)) + _6858)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6881 = _711_fa_retro.z > 0.5f;\n    if (_6881)\n    {\n        float3 param = c;\n        float3 _6886 = fa_linear_to_srgb(param);\n        c = _6886;\n    }\n    float _6891 = exp2(_711_fa_retro.x) - 1.0f;\n    float _6896;\n    if (_711_fa_retro.y > 0.5f)\n    {\n        float _6906;\n        if (gl_FragCoord.x >= _711_fa_stereo_px.x)\n        {\n            _6906 = _711_fa_stereo_px.x;\n        }\n        else\n        {\n            _6906 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6906, 0.0f);\n        _6896 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6896 = 0.5f;\n    }\n    c = floor((c * _6891) + _6896.xxx) / _6891.xxx;\n    if (_6881)\n    {\n        float3 param_2 = c;\n        float3 _6936 = fa_srgb_to_linear(param_2);\n        c = _6936;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11074 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11074 = -_11074;\n    }\n    float2 param = fa_uv;\n    float2 _10523 = fa_retro_uv(param);\n    bool _10530 = _711_fa_stereo_px.x > 0.0f;\n    bool _10538;\n    if (_10530)\n    {\n        _10538 = gl_FragCoord.x >= _711_fa_stereo_px.x;\n    }\n    else\n    {\n        _10538 = _10530;\n    }\n    float4 _10539;\n    if (_10538)\n    {\n        _10539 = _711_fa_camera_pos_r;\n    }\n    else\n    {\n        _10539 = _711_fa_camera_pos;\n    }\n    float3 _10551 = normalize(_10539.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11087 = { fa_world_pos, _11074, fa_world_tangent, _10523, fa_vertex_color, _10551, gl_FrontFacing };\n    SurfaceInput param_2 = _11087;\n    Surface _10559 = fa_standard_surface(param_2);\n    float3 _11113 = _10559.albedo;\n    float _11114 = _10559.alpha;\n    float3 _11115 = _10559.normal;\n    float _11116 = _10559.metallic;\n    float _11117 = _10559.roughness;\n    float _11118 = _10559.occlusion;\n    float3 _11119 = _10559.emission;\n    float _11120 = _10559.clearcoat;\n    float _11121 = _10559.clearcoat_roughness;\n    float3 _11122 = _10559.sheen_color;\n    float _11123 = _10559.sheen_roughness;\n    float _11124 = _10559.anisotropy;\n    float _11125 = _10559.anisotropy_rotation;\n    float _11126 = _10559.specular;\n    float _11127 = _10559.ior;\n    float3 _11128 = _10559.specular_color;\n    float _11129 = _10559.transmission;\n    float _11130 = _10559.thickness;\n    float3 _11131 = _10559.attenuation_color;\n    float _11132 = _10559.attenuation_distance;\n    float _11133 = _10559.hair;\n    float _11134 = _10559.hair_shift;\n    float _11135 = _10559.hair_secondary_shift;\n    float3 _11136 = _10559.hair_secondary_color;\n    float _11137 = _10559.hair_wrap;\n    float2 _11138 = _10559.hair_flow;\n    SurfaceInput _11095 = { fa_world_pos, _11074, fa_world_tangent, _10523, fa_vertex_color, _10551, gl_FrontFacing };\n    SurfaceInput param_3 = _11095;\n    Surface param_4 = _10559;\n    surface(param_3, param_4);\n    _11113 = param_4.albedo;\n    _11114 = param_4.alpha;\n    _11115 = param_4.normal;\n    _11116 = param_4.metallic;\n    _11117 = param_4.roughness;\n    _11118 = param_4.occlusion;\n    _11119 = param_4.emission;\n    _11120 = param_4.clearcoat;\n    _11121 = param_4.clearcoat_roughness;\n    _11122 = param_4.sheen_color;\n    _11123 = param_4.sheen_roughness;\n    _11124 = param_4.anisotropy;\n    _11125 = param_4.anisotropy_rotation;\n    _11126 = param_4.specular;\n    _11127 = param_4.ior;\n    _11128 = param_4.specular_color;\n    _11129 = param_4.transmission;\n    _11130 = param_4.thickness;\n    _11131 = param_4.attenuation_color;\n    _11132 = param_4.attenuation_distance;\n    _11133 = param_4.hair;\n    _11134 = param_4.hair_shift;\n    _11135 = param_4.hair_secondary_shift;\n    _11136 = param_4.hair_secondary_color;\n    _11137 = param_4.hair_wrap;\n    _11138 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11074;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11113 = param_7;\n    _11115 = param_8;\n    if (_711_fa_emissive.w < 0.5f)\n    {\n        Surface _11244 = { _11113, _11114, _11115, _11116, _11117, _11118, _11119, _11120, _11121, _11122, _11123, _11124, _11125, _11126, _11127, _11128, _11129, _11130, _11131, _11132, _11133, _11134, _11135, _11136, _11137, _11138 };\n        Surface param_9 = _11244;\n        float3 param_10 = _11074;\n        fa_apply_weather(param_9, param_10);\n        _11113 = param_9.albedo;\n        _11114 = param_9.alpha;\n        _11115 = param_9.normal;\n        _11116 = param_9.metallic;\n        _11117 = param_9.roughness;\n        _11118 = param_9.occlusion;\n        _11119 = param_9.emission;\n        _11120 = param_9.clearcoat;\n        _11121 = param_9.clearcoat_roughness;\n        _11122 = param_9.sheen_color;\n        _11123 = param_9.sheen_roughness;\n        _11124 = param_9.anisotropy;\n        _11125 = param_9.anisotropy_rotation;\n        _11126 = param_9.specular;\n        _11127 = param_9.ior;\n        _11128 = param_9.specular_color;\n        _11129 = param_9.transmission;\n        _11130 = param_9.thickness;\n        _11131 = param_9.attenuation_color;\n        _11132 = param_9.attenuation_distance;\n        _11133 = param_9.hair;\n        _11134 = param_9.hair_shift;\n        _11135 = param_9.hair_secondary_shift;\n        _11136 = param_9.hair_secondary_color;\n        _11137 = param_9.hair_wrap;\n        _11138 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_711_fa_emissive.w > 0.5f)\n    {\n        result = _11113;\n    }\n    else\n    {\n        float3 _10610 = _11115;\n        float3 _10611 = normalize(_10610);\n        bool _10617 = _711_fa_pv.y > 0.5f;\n        bool _10623;\n        if (_10617)\n        {\n            _10623 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _10623 = _10617;\n        }\n        if (_10623)\n        {\n            float3 param_11 = _10611;\n            float3 param_12 = _10551;\n            fa_pv_apply(param_11, param_12);\n        }\n        _11115 = _10611;\n        float3 param_13 = _10611;\n        SurfaceInput _11103 = { fa_world_pos, _11074, fa_world_tangent, _10523, fa_vertex_color, _10551, gl_FrontFacing };\n        SurfaceInput param_14 = _11103;\n        Surface _11297 = { _11113, _11114, _11115, _11116, _11117, _11118, _11119, _11120, _11121, _11122, _11123, _11124, _11125, _11126, _11127, _11128, _11129, _11130, _11131, _11132, _11133, _11134, _11135, _11136, _11137, _11138 };\n        Surface param_15 = _11297;\n        float3 param_16 = fa_indirect_diffuse(param_13);\n        float3 lit = ambient(param_14, param_15, param_16);\n        int _10646 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _10646; ln++)\n        {\n            int param_17 = ln;\n            int _10659 = fa_cl_light(param_17);\n            int param_18 = _10659;\n            if (fa_baked_keep(param_18) <= 0.0f)\n            {\n                continue;\n            }\n            int param_19 = _10659;\n            float3 param_20 = fa_world_pos;\n            float3 param_21 = _11074;\n            float3 param_22 = _11074;\n            float3 param_23 = _11074;\n            bool param_24 = true;\n            LightSample _10680 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput _11111 = { fa_world_pos, _11074, fa_world_tangent, _10523, fa_vertex_color, _10551, gl_FrontFacing };\n            SurfaceInput param_25 = _11111;\n            Surface _11324 = { _11113, _11114, _11115, _11116, _11117, _11118, _11119, _11120, _11121, _11122, _11123, _11124, _11125, _11126, _11127, _11128, _11129, _11130, _11131, _11132, _11133, _11134, _11135, _11136, _11137, _11138 };\n            Surface param_26 = _11324;\n            LightSample param_27 = _10680;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    float3 _10695 = result;\n    float3 _10696 = _10695 + _11119;\n    result = _10696;\n    float3 param_28 = _10696;\n    float3 param_29 = fa_world_pos;\n    float3 _10702 = fa_shadow_debug(param_28, param_29);\n    result = _10702;\n    float3 param_30 = _10702;\n    result = fa_pv_debug(param_30);\n    bool _10708 = _711_fa_fog.w > 0.0f;\n    bool _10715;\n    if (!_10708)\n    {\n        _10715 = _711_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10715 = _10708;\n    }\n    if (_10715)\n    {\n        bool _10731;\n        if (_10530)\n        {\n            _10731 = gl_FragCoord.x >= _711_fa_stereo_px.x;\n        }\n        else\n        {\n            _10731 = _10530;\n        }\n        float4 _10732;\n        if (_10731)\n        {\n            _10732 = _711_fa_camera_pos_r;\n        }\n        else\n        {\n            _10732 = _711_fa_camera_pos;\n        }\n        float3 _10742 = fa_world_pos - _10732.xyz;\n        float _10748 = dot(_10742, _711_fa_fog_c.xyz);\n        bool _10752 = _711_fa_fog_c.w > 0.5f;\n        float _10753;\n        if (_10752)\n        {\n            _10753 = _10748;\n        }\n        else\n        {\n            _10753 = length(_10742);\n        }\n        float _10765 = _10753 - _711_fa_fog_b.x;\n        if (_10765 > 0.0f)\n        {\n            float _10774 = _711_fa_fog.w * _10765;\n            float tau = _10774 * _10774;\n            if (_711_fa_fog_b.y > 0.0f)\n            {\n                float _10790;\n                if (_10752)\n                {\n                    _10790 = fa_world_pos.y - (_711_fa_fog_c.y * _10748);\n                }\n                else\n                {\n                    bool _10810;\n                    if (_10530)\n                    {\n                        _10810 = gl_FragCoord.x >= _711_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10810 = _10530;\n                    }\n                    float4 _10811;\n                    if (_10810)\n                    {\n                        _10811 = _711_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10811 = _711_fa_camera_pos;\n                    }\n                    _10790 = _10811.y;\n                }\n                float _10830 = lerp(_10790, fa_world_pos.y, clamp(_711_fa_fog_b.x / _10753, 0.0f, 1.0f));\n                float _10834 = fa_world_pos.y - _10830;\n                float _10839 = _10830 - _711_fa_fog_b.z;\n                float _10844 = fa_world_pos.y - _711_fa_fog_b.z;\n                bool _10847 = _10839 <= 0.0f;\n                bool _10848 = !_10847;\n                bool _10854;\n                if (_10848)\n                {\n                    _10854 = _711_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10854 = _10847;\n                }\n                float _10855;\n                if (_10854)\n                {\n                    _10855 = _711_fa_fog_b.y;\n                }\n                else\n                {\n                    _10855 = _711_fa_fog_b.y * exp(-min(_711_fa_fog_b.w * _10839, 80.0f));\n                }\n                bool _10882;\n                if (_10848)\n                {\n                    _10882 = _711_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10882 = _10847;\n                }\n                float _10883;\n                if (_10882)\n                {\n                    _10883 = _711_fa_fog_b.y * _10839;\n                }\n                else\n                {\n                    _10883 = (_711_fa_fog_b.y * (1.0f - exp(-min(_711_fa_fog_b.w * _10839, 80.0f)))) / _711_fa_fog_b.w;\n                }\n                bool _10908 = _10844 <= 0.0f;\n                bool _10915;\n                if (!_10908)\n                {\n                    _10915 = _711_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10915 = _10908;\n                }\n                float _10916;\n                if (_10915)\n                {\n                    _10916 = _711_fa_fog_b.y * _10844;\n                }\n                else\n                {\n                    _10916 = (_711_fa_fog_b.y * (1.0f - exp(-min(_711_fa_fog_b.w * _10844, 80.0f)))) / _711_fa_fog_b.w;\n                }\n                float _10943;\n                if (abs(_10834) < 0.001000000047497451305389404296875f)\n                {\n                    _10943 = _10855;\n                }\n                else\n                {\n                    _10943 = (_10916 - _10883) / _10834;\n                }\n                tau += (_10765 * max(_10943, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_711_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10753 - _711_fa_retro_b.x) / max(_711_fa_retro_b.y - _711_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _711_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_711_fa_retro.x > 0.0f)\n    {\n        float3 param_31 = result;\n        float3 _11013 = fa_retro_depth(param_31);\n        result = _11013;\n    }\n    fa_frag_color = float4(result, _11114);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_711",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2386",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_711",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2386",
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
            "inst_name": "_711",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2386",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_711",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2386",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _653_fa_camera_pos : packoffset(c0);\n    float4 _653_fa_ambient : packoffset(c1);\n    float4 _653_fa_base_color : packoffset(c2);\n    float4 _653_fa_emissive : packoffset(c3);\n    float4 _653_fa_model_emissive : packoffset(c4);\n    float4 _653_fa_pbr : packoffset(c5);\n    float4 _653_fa_maps : packoffset(c6);\n    float4 _653_fa_fog : packoffset(c7);\n    float4 _653_fa_fog_b : packoffset(c8);\n    float4 _653_fa_fog_c : packoffset(c9);\n    float4 _653_fa_counts : packoffset(c10);\n    float4 _653_fa_env_sky : packoffset(c11);\n    float4 _653_fa_env_horizon : packoffset(c12);\n    float4 _653_fa_time : packoffset(c13);\n    float4 _653_fa_cl_vpx : packoffset(c14);\n    float4 _653_fa_cl_vpy : packoffset(c15);\n    float4 _653_fa_cl_vpw : packoffset(c16);\n    float4 _653_fa_cl_fwd : packoffset(c17);\n    float4 _653_fa_cl_grid : packoffset(c18);\n    float4 _653_fa_cl_info : packoffset(c19);\n    float4 _653_fa_layers_a : packoffset(c20);\n    float4 _653_fa_layers_b : packoffset(c21);\n    float4 _653_fa_layers_c : packoffset(c22);\n    float4 _653_fa_layers_d : packoffset(c23);\n    float4 _653_fa_ct_a : packoffset(c24);\n    float4 _653_fa_ct_b : packoffset(c25);\n    float4 _653_fa_ct_vpx : packoffset(c26);\n    float4 _653_fa_ct_vpy : packoffset(c27);\n    float4 _653_fa_ct_vpw : packoffset(c28);\n    float4 _653_fa_ct_fwd : packoffset(c29);\n    float4 _653_fa_tr_a : packoffset(c30);\n    float4 _653_fa_tr_b : packoffset(c31);\n    float4 _653_fa_probe_sh[9] : packoffset(c32);\n    float4 _653_fa_atlas : packoffset(c41);\n    float4 _653_fa_rpa_tile : packoffset(c42);\n    float4 _653_fa_rpa_pos : packoffset(c43);\n    float4 _653_fa_rpa_bx : packoffset(c44);\n    float4 _653_fa_rpa_by : packoffset(c45);\n    float4 _653_fa_rpa_bz : packoffset(c46);\n    float4 _653_fa_rpb_tile : packoffset(c47);\n    float4 _653_fa_rpb_pos : packoffset(c48);\n    float4 _653_fa_rpb_bx : packoffset(c49);\n    float4 _653_fa_rpb_by : packoffset(c50);\n    float4 _653_fa_rpb_bz : packoffset(c51);\n    float4 _653_fa_gi : packoffset(c52);\n    float4 _653_fa_gi_px : packoffset(c53);\n    float4 _653_fa_pv : packoffset(c54);\n    float4 _653_fa_retro : packoffset(c55);\n    float4 _653_fa_retro_b : packoffset(c56);\n    float4 _653_fa_layers_e : packoffset(c57);\n    float4 _653_fa_layers_f : packoffset(c58);\n    float4 _653_fa_leaf_a : packoffset(c59);\n    float4 _653_fa_leaf_b : packoffset(c60);\n    float4 _653_fa_weather : packoffset(c61);\n    float4 _653_fa_weather2 : packoffset(c62);\n    float4 _653_fa_vt[5] : packoffset(c63);\n    float4 _653_fa_weather3 : packoffset(c68);\n    float4 _653_fa_weather4 : packoffset(c69);\n    float4 _653_fa_camera_pos_r : packoffset(c70);\n    float4 _653_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _659;\n    if (_653_fa_retro_b.z > 0.5f)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0f)\n    {\n        _200 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    float4 _219 = fa_vt_texel(param);\n    float2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    float2 _243 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _246 = frac(uv);\n    float2 _261 = min(floor((_246 * _243) * 0.0078125f.xx), ceil(_243 * 0.0078125f.xx) - 1.0f.xx);\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    float4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0f, 0.0f);\n    float _329 = floor(_324 * 0.000244140625f);\n    float _334 = _324 - (_329 * 4096.0f);\n    float _339 = floor(_334 * 0.015625f);\n    float2 _355 = max(floor(info.yz * exp2(-_329)), 1.0f.xx);\n    return float4((((float2(_334 - (_339 * 64.0f), _339) * 136.0f) + 4.0f.xx) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _355 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _412 = dx * info.yz;\n    float2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _458 = clamp((0.5f * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0f, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _488 = dx * tap.zw;\n    float2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0f)\n    {\n        _505 = 4.0f / _501;\n    }\n    else\n    {\n        _505 = 1.0f;\n    }\n    return float4(_488 * _505, _493 * _505);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _547 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _553 = min(_547, 128.0f.xx - _547);\n    float3 _568 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _578 = (min(_553.x, _553.y) < 2.0f).xxx;\n    return float4(float3(_578.x ? 0.0f.xxx.x : _568.x, _578.y ? 0.0f.xxx.y : _568.y, _578.z ? 0.0f.xxx.z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    float3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    float3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    float3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _686 = ddx(i.uv);\n    float2 _690 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_653_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _653_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _686;\n        float2 param_3 = _690;\n        float param_4 = _653_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _686;\n        float2 param_9 = _690;\n        float4 param_10 = param_5;\n        float param_11 = _653_fa_vt[0].w;\n        float4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _686;\n        float2 param_13 = _690;\n        float4 param_14 = param_6;\n        float param_15 = _653_fa_vt[0].w;\n        float4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _732.xy, _732.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _743.xy, _743.zw), param_7.xxxx);\n        if (_653_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _653_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_19 = _653_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _802 = fa_tex_fix(param_21, param_22);\n    float4 _1953 = base_t;\n    _1953.x = _802.x;\n    _1953.y = _802.y;\n    _1953.z = _802.z;\n    base_t = _1953;\n    float4 _817 = (_1953 * _653_fa_base_color) * i.vertex_color;\n    float3 _1885 = i.world_normal;\n    float2 _1908 = 0.0f.xx;\n    if (_653_fa_maps.z > 0.5f)\n    {\n        float2 _839 = ddx(i.uv);\n        float2 _843 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_653_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _653_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _839;\n            float2 param_26 = _843;\n            float param_27 = _653_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _839;\n            float2 param_32 = _843;\n            float4 param_33 = param_28;\n            float param_34 = _653_fa_vt[1].w;\n            float4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _839;\n            float2 param_36 = _843;\n            float4 param_37 = param_29;\n            float param_38 = _653_fa_vt[1].w;\n            float4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _882.xy, _882.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _893.xy, _893.zw), param_30.xxxx);\n            if (_653_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _653_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n        }\n        float param_42 = _653_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _952 = fa_tex_fix(param_44, param_45);\n        float3 m = (_952 * 2.0f) - 1.0f.xxx;\n        bool _959 = _653_fa_layers_f.w > 0.5f;\n        bool _966;\n        if (_959)\n        {\n            _966 = _653_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1908 = m.xy;\n        }\n        else\n        {\n            float3 _975 = m;\n            float2 _977 = _975.xy * _653_fa_maps.x;\n            float3 _1962 = _975;\n            _1962.x = _977.x;\n            _1962.y = _977.y;\n            m = _1962;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1962;\n            _1885 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _991 = ddx(i.uv);\n    float2 _995 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_653_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _653_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _991;\n        float2 param_51 = _995;\n        float param_52 = _653_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _991;\n        float2 param_57 = _995;\n        float4 param_58 = param_53;\n        float param_59 = _653_fa_vt[2].w;\n        float4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _991;\n        float2 param_61 = _995;\n        float4 param_62 = param_54;\n        float param_63 = _653_fa_vt[2].w;\n        float4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1034.xy, _1034.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1045.xy, _1045.zw), param_55.xxxx);\n        if (_653_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _653_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_67 = _653_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1103 = fa_tex_fix(param_69, param_70);\n    float4 _1966 = mrt;\n    _1966.x = _1103.x;\n    _1966.y = _1103.y;\n    _1966.z = _1103.z;\n    mrt = _1966;\n    float2 _1129 = ddx(i.uv);\n    float2 _1133 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_653_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _653_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1129;\n        float2 param_74 = _1133;\n        float param_75 = _653_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1129;\n        float2 param_80 = _1133;\n        float4 param_81 = param_76;\n        float param_82 = _653_fa_vt[3].w;\n        float4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1129;\n        float2 param_84 = _1133;\n        float4 param_85 = param_77;\n        float param_86 = _653_fa_vt[3].w;\n        float4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1172.xy, _1172.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1183.xy, _1183.zw), param_78.xxxx);\n        if (_653_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _653_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_90 = _653_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1243 = fa_tex_fix(param_92, param_93);\n    float2 _1255 = ddx(i.uv);\n    float2 _1259 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_653_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _653_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1255;\n        float2 param_97 = _1259;\n        float param_98 = _653_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1255;\n        float2 param_103 = _1259;\n        float4 param_104 = param_99;\n        float param_105 = _653_fa_vt[4].w;\n        float4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1255;\n        float2 param_107 = _1259;\n        float4 param_108 = param_100;\n        float param_109 = _653_fa_vt[4].w;\n        float4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1298.xy, _1298.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1309.xy, _1309.zw), param_101.xxxx);\n        if (_653_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _653_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_113 = _653_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1373 = fa_tex_fix(param_115, param_116);\n    float _1890 = _653_fa_layers_a.x;\n    float _1891 = _653_fa_layers_a.y;\n    float _1894 = _653_fa_layers_a.z;\n    float _1893 = _653_fa_layers_b.w;\n    float _1896 = _653_fa_layers_c.x;\n    if (_653_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_653_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1890 *= _1243.y;\n            _1891 *= _1243.z;\n            _1893 *= occ_t.w;\n        }\n        if (_653_fa_layers_c.z > 1.5f)\n        {\n            _1894 *= mrt.x;\n            _1896 *= mrt.w;\n        }\n    }\n    Surface _1935 = { _817.xyz, _817.w, _1885, clamp(_653_fa_pbr.x * _1103.z, 0.0f, 1.0f), clamp(_653_fa_pbr.y * _1103.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_653_fa_maps.y * (_1243.x - 1.0f)), _653_fa_emissive.xyz + (_653_fa_model_emissive.xyz * _1373), _1890, _1891, _653_fa_layers_b.xyz, _1893, _1894, _653_fa_layers_a.w, _1896, _653_fa_layers_c.y, _653_fa_layers_d.xyz, _653_fa_tr_a.x, _653_fa_tr_a.y, _653_fa_tr_b.xyz, _653_fa_tr_a.z, _653_fa_layers_e.x, _653_fa_layers_e.y, _653_fa_layers_e.z, _653_fa_layers_f.xyz, _653_fa_layers_e.w, _1908 };\n    return _1935;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1756 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1756 = -_1756;\n    }\n    float2 param = fa_uv;\n    float2 _1541 = fa_retro_uv(param);\n    bool _1549 = _653_fa_stereo_px.x > 0.0f;\n    bool _1557;\n    if (_1549)\n    {\n        _1557 = gl_FragCoord.x >= _653_fa_stereo_px.x;\n    }\n    else\n    {\n        _1557 = _1549;\n    }\n    float4 _1558;\n    if (_1557)\n    {\n        _1558 = _653_fa_camera_pos_r;\n    }\n    else\n    {\n        _1558 = _653_fa_camera_pos;\n    }\n    float3 _1571 = normalize(_1558.xyz - fa_world_pos);\n    SurfaceInput _1769 = { fa_world_pos, _1756, fa_world_tangent, _1541, fa_vertex_color, _1571, gl_FrontFacing };\n    SurfaceInput param_1 = _1769;\n    SurfaceInput _1777 = { fa_world_pos, _1756, fa_world_tangent, _1541, fa_vertex_color, _1571, gl_FrontFacing };\n    SurfaceInput param_2 = _1777;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1586 = normalize(param_3.normal);\n    float3 _1601 = normalize(float3(dot(fa_pre_r0, _1586), dot(fa_pre_r1, _1586), dot(fa_pre_r2, _1586)));\n    float _1613 = _1601.z;\n    float2 e = _1601.xy / ((abs(_1601.x) + abs(_1601.y)) + abs(_1613)).xx;\n    if (_1613 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1656 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1663;\n    if (_1656)\n    {\n        _1663 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1663 = _1656;\n    }\n    if (_1663)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
