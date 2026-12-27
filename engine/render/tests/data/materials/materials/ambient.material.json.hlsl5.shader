{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _652_fa_camera_pos : packoffset(c0);\n    float4 _652_fa_ambient : packoffset(c1);\n    float4 _652_fa_base_color : packoffset(c2);\n    float4 _652_fa_emissive : packoffset(c3);\n    float4 _652_fa_model_emissive : packoffset(c4);\n    float4 _652_fa_pbr : packoffset(c5);\n    float4 _652_fa_maps : packoffset(c6);\n    float4 _652_fa_fog : packoffset(c7);\n    float4 _652_fa_fog_b : packoffset(c8);\n    float4 _652_fa_fog_c : packoffset(c9);\n    float4 _652_fa_counts : packoffset(c10);\n    float4 _652_fa_env_sky : packoffset(c11);\n    float4 _652_fa_env_horizon : packoffset(c12);\n    float4 _652_fa_time : packoffset(c13);\n    float4 _652_fa_cl_vpx : packoffset(c14);\n    float4 _652_fa_cl_vpy : packoffset(c15);\n    float4 _652_fa_cl_vpw : packoffset(c16);\n    float4 _652_fa_cl_fwd : packoffset(c17);\n    float4 _652_fa_cl_grid : packoffset(c18);\n    float4 _652_fa_cl_info : packoffset(c19);\n    float4 _652_fa_layers_a : packoffset(c20);\n    float4 _652_fa_layers_b : packoffset(c21);\n    float4 _652_fa_layers_c : packoffset(c22);\n    float4 _652_fa_layers_d : packoffset(c23);\n    float4 _652_fa_ct_a : packoffset(c24);\n    float4 _652_fa_ct_b : packoffset(c25);\n    float4 _652_fa_ct_vpx : packoffset(c26);\n    float4 _652_fa_ct_vpy : packoffset(c27);\n    float4 _652_fa_ct_vpw : packoffset(c28);\n    float4 _652_fa_ct_fwd : packoffset(c29);\n    float4 _652_fa_tr_a : packoffset(c30);\n    float4 _652_fa_tr_b : packoffset(c31);\n    float4 _652_fa_probe_sh[9] : packoffset(c32);\n    float4 _652_fa_atlas : packoffset(c41);\n    float4 _652_fa_rpa_tile : packoffset(c42);\n    float4 _652_fa_rpa_pos : packoffset(c43);\n    float4 _652_fa_rpa_bx : packoffset(c44);\n    float4 _652_fa_rpa_by : packoffset(c45);\n    float4 _652_fa_rpa_bz : packoffset(c46);\n    float4 _652_fa_rpb_tile : packoffset(c47);\n    float4 _652_fa_rpb_pos : packoffset(c48);\n    float4 _652_fa_rpb_bx : packoffset(c49);\n    float4 _652_fa_rpb_by : packoffset(c50);\n    float4 _652_fa_rpb_bz : packoffset(c51);\n    float4 _652_fa_gi : packoffset(c52);\n    float4 _652_fa_gi_px : packoffset(c53);\n    float4 _652_fa_retro : packoffset(c54);\n    float4 _652_fa_retro_b : packoffset(c55);\n    float4 _652_fa_layers_e : packoffset(c56);\n    float4 _652_fa_layers_f : packoffset(c57);\n    float4 _652_fa_leaf_a : packoffset(c58);\n    float4 _652_fa_leaf_b : packoffset(c59);\n    float4 _652_fa_weather : packoffset(c60);\n    float4 _652_fa_weather2 : packoffset(c61);\n    float4 _652_fa_vt[5] : packoffset(c62);\n    float4 _652_fa_weather3 : packoffset(c67);\n    float4 _652_fa_weather4 : packoffset(c68);\n    float4 _652_fa_camera_pos_r : packoffset(c69);\n    float4 _652_fa_stereo_px : packoffset(c70);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2331_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2331_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2331_fa_shadow_info[4] : packoffset(c20);\n    float4 _2331_fa_shadow_split : packoffset(c24);\n    float4 _2331_fa_shadow_cfg : packoffset(c25);\n    float4 _2331_fa_shadow_bias : packoffset(c26);\n    float4 _2331_fa_shadow_eye : packoffset(c27);\n    float4 _2331_fa_shadow_fwd : packoffset(c28);\n    float4 _2331_fa_shadow_lcfg : packoffset(c29);\n    float4 _2331_fa_vsm_win[12] : packoffset(c30);\n    float4 _2331_fa_vsm_ax : packoffset(c42);\n    float4 _2331_fa_vsm_ay : packoffset(c43);\n    float4 _2331_fa_vsm_az : packoffset(c44);\n    float4 _2331_fa_vsm_sel : packoffset(c45);\n    float4 _2331_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6672;\n    if (_652_fa_retro_b.z > 0.5f)\n    {\n        _6672 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6672 = uv;\n    }\n    return _6672;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1593 = _652_fa_cl_info.x < 0.0f;\n    bool _1600;\n    if (!_1593)\n    {\n        _1600 = _652_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1600 = _1593;\n    }\n    bool _1608;\n    if (!_1600)\n    {\n        _1608 = _652_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1608 = _1600;\n    }\n    bool _1615;\n    if (!_1608)\n    {\n        _1615 = _652_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1615 = _1608;\n    }\n    bool _1622;\n    if (!_1615)\n    {\n        _1622 = _652_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1622 = _1615;\n    }\n    if (_1622)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1632 = float4(world_pos, 1.0f);\n    float _1638 = dot(_652_fa_cl_vpw, _1632);\n    if (!(_1638 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1660 = float2(dot(_652_fa_cl_vpx, _1632), dot(_652_fa_cl_vpy, _1632)) / _1638.xx;\n    int _1664 = int(_652_fa_cl_grid.x);\n    int _1668 = int(_652_fa_cl_grid.y);\n    int param = (int(_652_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_652_fa_cl_fwd.xyz, world_pos) + _652_fa_cl_fwd.w, _652_fa_cl_grid.w) / _652_fa_cl_grid.w) * _652_fa_cl_grid.z)), 0, int(_652_fa_cl_info.y) - 1) * _1668) + clamp(int(floor(((_1660.y * 0.5f) + 0.5f) * _652_fa_cl_grid.y)), 0, _1668 - 1)) * _1664)) + clamp(int(floor(((_1660.x * 0.5f) + 0.5f) * _652_fa_cl_grid.x)), 0, _1664 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1744 = fa_cluster_texel(param);\n    return int2(int(_1744.x), int(_1744.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5990 = dot(_652_fa_ct_fwd.xyz, world_pos) + _652_fa_ct_fwd.w;\n    float _5993 = fwidth(_5990);\n    bool _5996 = _652_fa_ct_b.y > 0.5f;\n    bool _6003;\n    if (!_5996)\n    {\n        _6003 = _652_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6003 = _5996;\n    }\n    if (_6003)\n    {\n        fa_rt_slope = min(1.5f * _5993, 0.100000001490116119384765625f * _5990);\n    }\n    fa_cl_ndir = int(_652_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6018 = fa_cluster_lookup(param);\n    fa_cl_slot = _6018.x;\n    fa_cl_local = _6018.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6249;\n    if (info.x < 0.0f)\n    {\n        _6249 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6249 = info.x;\n    }\n    int _6260 = int(_6249);\n    int param = _6260 + (level >> 1);\n    float4 _6267 = fa_vt_texel(param);\n    float2 _6272;\n    if ((level & 1) == 0)\n    {\n        _6272 = _6267.xy;\n    }\n    else\n    {\n        _6272 = _6267.zw;\n    }\n    float2 _6290 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6293 = frac(uv);\n    float2 _6307 = min(floor((_6293 * _6290) * 0.0078125f.xx), ceil(_6290 * 0.0078125f.xx) - 1.0f.xx);\n    int _6323 = (int(_6272.x) + (int(_6307.y) * int(_6272.y))) + int(_6307.x);\n    int param_1 = (_6260 + 8) + (_6323 >> 2);\n    float4 _6331 = fa_vt_texel(param_1);\n    int _6334 = _6323 & 3;\n    float _6338;\n    if (_6334 == 0)\n    {\n        _6338 = _6331.x;\n    }\n    else\n    {\n        float _6346;\n        if (_6334 == 1)\n        {\n            _6346 = _6331.y;\n        }\n        else\n        {\n            float _6354;\n            if (_6334 == 2)\n            {\n                _6354 = _6331.z;\n            }\n            else\n            {\n                _6354 = _6331.w;\n            }\n            _6346 = _6354;\n        }\n        _6338 = _6346;\n    }\n    float _6368 = max(_6338 - 1.0f, 0.0f);\n    float _6373 = floor(_6368 * 0.000244140625f);\n    float _6378 = _6368 - (_6373 * 4096.0f);\n    float _6382 = floor(_6378 * 0.015625f);\n    float2 _6398 = max(floor(info.yz * exp2(-_6373)), 1.0f.xx);\n    return float4((((float2(_6378 - (_6382 * 64.0f), _6382) * 136.0f) + 4.0f.xx) + clamp((_6293 * _6398) - (min(floor(_6307 * exp2(float(level) - _6373)), ceil(_6398 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6398 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _6451 = dx * info.yz;\n    float2 _6456 = dy * info.yz;\n    float _6460 = dot(_6451, _6451);\n    float _6464 = dot(_6456, _6456);\n    float _6485 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _6494 = clamp((0.5f * log2(max(max(min(_6460, _6464), max(_6460, _6464) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _6485);\n    float _6497 = floor(_6494);\n    weight = _6494 - _6497;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6497);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_6497 + 1.0f, _6485));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _6524 = dx * tap.zw;\n    float2 _6529 = dy * tap.zw;\n    float _6537 = max(length(_6524), length(_6529)) * side;\n    float _6541;\n    if (_6537 > 4.0f)\n    {\n        _6541 = 4.0f / _6537;\n    }\n    else\n    {\n        _6541 = 1.0f;\n    }\n    return float4(_6524 * _6541, _6529 * _6541);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _6583 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _6589 = min(_6583, 128.0f.xx - _6583);\n    float3 _6603 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _6611 = (min(_6589.x, _6589.y) < 2.0f).xxx;\n    return float4(float3(_6611.x ? 0.0f.xxx.x : _6603.x, _6611.y ? 0.0f.xxx.y : _6603.y, _6611.z ? 0.0f.xxx.z : _6603.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6656 = fa_linear_to_srgb(param);\n        c = _6656;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6664 = fa_srgb_to_linear(param_1);\n            c = _6664;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _458;\n    if (i.front_facing)\n    {\n        _458 = i.world_normal;\n    }\n    else\n    {\n        _458 = -i.world_normal;\n    }\n    float3 _482 = normalize(i.world_tangent.xyz - (_458 * dot(_458, i.world_tangent.xyz)));\n    float3 _509 = normalize(((_482 * m.x) + ((cross(_458, _482) * i.world_tangent.w) * m.y)) + (_458 * m.z));\n    float3 _512;\n    if (i.front_facing)\n    {\n        _512 = _509;\n    }\n    else\n    {\n        _512 = -_509;\n    }\n    return _512;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _6801 = ddx(i.uv);\n    float2 _6805 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_652_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _652_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _6801;\n        float2 param_3 = _6805;\n        float param_4 = _652_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _6801;\n        float2 param_9 = _6805;\n        float4 param_10 = param_5;\n        float param_11 = _652_fa_vt[0].w;\n        float4 _6845 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _6801;\n        float2 param_13 = _6805;\n        float4 param_14 = param_6;\n        float param_15 = _652_fa_vt[0].w;\n        float4 _6856 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _6845.xy, _6845.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _6856.xy, _6856.zw), param_7.xxxx);\n        if (_652_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _652_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    }\n    float param_19 = _652_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _6915 = fa_tex_fix(param_21, param_22);\n    float4 _10218 = base_t;\n    _10218.x = _6915.x;\n    _10218.y = _6915.y;\n    _10218.z = _6915.z;\n    base_t = _10218;\n    float4 _6929 = (_10218 * _652_fa_base_color) * i.vertex_color;\n    float3 _9947 = i.world_normal;\n    float2 _9970 = 0.0f.xx;\n    if (_652_fa_maps.z > 0.5f)\n    {\n        float2 _6949 = ddx(i.uv);\n        float2 _6953 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_652_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _652_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _6949;\n            float2 param_26 = _6953;\n            float param_27 = _652_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _6949;\n            float2 param_32 = _6953;\n            float4 param_33 = param_28;\n            float param_34 = _652_fa_vt[1].w;\n            float4 _6992 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _6949;\n            float2 param_36 = _6953;\n            float4 param_37 = param_29;\n            float param_38 = _652_fa_vt[1].w;\n            float4 _7003 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _6992.xy, _6992.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7003.xy, _7003.zw), param_30.xxxx);\n            if (_652_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _652_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n        }\n        float param_42 = _652_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7062 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7062 * 2.0f) - 1.0f.xxx;\n        bool _7069 = _652_fa_layers_f.w > 0.5f;\n        bool _7076;\n        if (_7069)\n        {\n            _7076 = _652_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7076 = _7069;\n        }\n        if (_7076)\n        {\n            _9970 = m.xy;\n        }\n        else\n        {\n            float3 _7085 = m;\n            float2 _7087 = _7085.xy * _652_fa_maps.x;\n            float3 _10227 = _7085;\n            _10227.x = _7087.x;\n            _10227.y = _7087.y;\n            m = _10227;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _10227;\n            _9947 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7101 = ddx(i.uv);\n    float2 _7105 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_652_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _652_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7101;\n        float2 param_51 = _7105;\n        float param_52 = _652_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7101;\n        float2 param_57 = _7105;\n        float4 param_58 = param_53;\n        float param_59 = _652_fa_vt[2].w;\n        float4 _7144 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7101;\n        float2 param_61 = _7105;\n        float4 param_62 = param_54;\n        float param_63 = _652_fa_vt[2].w;\n        float4 _7155 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7144.xy, _7144.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7155.xy, _7155.zw), param_55.xxxx);\n        if (_652_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _652_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    }\n    float param_67 = _652_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7213 = fa_tex_fix(param_69, param_70);\n    float4 _10231 = mrt;\n    _10231.x = _7213.x;\n    _10231.y = _7213.y;\n    _10231.z = _7213.z;\n    mrt = _10231;\n    float2 _7237 = ddx(i.uv);\n    float2 _7241 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_652_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _652_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7237;\n        float2 param_74 = _7241;\n        float param_75 = _652_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7237;\n        float2 param_80 = _7241;\n        float4 param_81 = param_76;\n        float param_82 = _652_fa_vt[3].w;\n        float4 _7280 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7237;\n        float2 param_84 = _7241;\n        float4 param_85 = param_77;\n        float param_86 = _652_fa_vt[3].w;\n        float4 _7291 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7280.xy, _7280.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7291.xy, _7291.zw), param_78.xxxx);\n        if (_652_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _652_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    }\n    float param_90 = _652_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7350 = fa_tex_fix(param_92, param_93);\n    float2 _7362 = ddx(i.uv);\n    float2 _7366 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_652_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _652_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7362;\n        float2 param_97 = _7366;\n        float param_98 = _652_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7362;\n        float2 param_103 = _7366;\n        float4 param_104 = param_99;\n        float param_105 = _652_fa_vt[4].w;\n        float4 _7405 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7362;\n        float2 param_107 = _7366;\n        float4 param_108 = param_100;\n        float param_109 = _652_fa_vt[4].w;\n        float4 _7416 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7405.xy, _7405.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7416.xy, _7416.zw), param_101.xxxx);\n        if (_652_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _652_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    }\n    float param_113 = _652_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7480 = fa_tex_fix(param_115, param_116);\n    float _9952 = _652_fa_layers_a.x;\n    float _9953 = _652_fa_layers_a.y;\n    float _9956 = _652_fa_layers_a.z;\n    float _9955 = _652_fa_layers_b.w;\n    float _9958 = _652_fa_layers_c.x;\n    if (_652_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_652_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _9952 *= _7350.y;\n            _9953 *= _7350.z;\n            _9955 *= occ_t.w;\n        }\n        if (_652_fa_layers_c.z > 1.5f)\n        {\n            _9956 *= mrt.x;\n            _9958 *= mrt.w;\n        }\n    }\n    Surface _9997 = { _6929.xyz, _6929.w, _9947, clamp(_652_fa_pbr.x * _7213.z, 0.0f, 1.0f), clamp(_652_fa_pbr.y * _7213.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_652_fa_maps.y * (_7350.x - 1.0f)), _652_fa_emissive.xyz + (_652_fa_model_emissive.xyz * _7480), _9952, _9953, _652_fa_layers_b.xyz, _9955, _9956, _652_fa_layers_a.w, _9958, _652_fa_layers_c.y, _652_fa_layers_d.xyz, _652_fa_tr_a.x, _652_fa_tr_a.y, _652_fa_tr_b.xyz, _652_fa_tr_a.z, _652_fa_layers_e.x, _652_fa_layers_e.y, _652_fa_layers_e.z, _652_fa_layers_f.xyz, _652_fa_layers_e.w, _9970 };\n    return _9997;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1824 = rect.zw - rect.xy;\n    float2 _1828 = _1824 * atlas;\n    float2 _1832 = ddx * _1828;\n    float2 _1836 = ddy * _1828;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1824), clamp(0.5f * log2(max(max(dot(_1832, _1832), dot(_1836, _1836)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1869 = _652_fa_counts.y < 0.5f;\n    bool _1876;\n    if (!_1869)\n    {\n        _1876 = _652_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1876 = _1869;\n    }\n    if (_1876)\n    {\n        return;\n    }\n    float3 _1882 = ddx(world_pos);\n    float3 _1885 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1889 = fa_cluster_texel(param);\n    int _1893 = int(_1889.w);\n    if (_1893 < 1)\n    {\n        return;\n    }\n    int _1903 = int(_652_fa_counts.y + 0.5f);\n    int param_1 = _1903;\n    float4 _1907 = fa_light_texel(param_1);\n    float2 _1910 = _1907.yz;\n    int _1914 = int(_1907.w);\n    int param_2 = _1903 + 1;\n    float4 _1919 = fa_light_texel(param_2);\n    float _1920 = _1919.x;\n    int _1926 = int(_652_fa_counts.w + 0.5f) - 1;\n    int _1930 = int(_1889.z);\n    float3 _2195;\n    for (int k = 0; k < _1893; k++)\n    {\n        int _1943 = _1930 + k;\n        int param_3 = _1914 + (_1943 >> 2);\n        int _1960 = (_1903 + 2) + (int(fa_light_texel(param_3)[_1943 & 3]) * 7);\n        int param_4 = _1960 + 6;\n        float4 _1965 = fa_light_texel(param_4);\n        if (((int(_1965.w + 0.5f) >> _1926) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1960;\n        float4 _1980 = fa_light_texel(param_5);\n        int param_6 = _1960 + 1;\n        float4 _1985 = fa_light_texel(param_6);\n        int param_7 = _1960 + 2;\n        float4 _1990 = fa_light_texel(param_7);\n        float3 _1993 = _1980.xyz;\n        float _1998 = dot(_1993, world_pos) + _1980.w;\n        float3 _2000 = _1985.xyz;\n        float _2005 = dot(_2000, world_pos) + _1985.w;\n        float3 _2007 = _1990.xyz;\n        float _2012 = dot(_2007, world_pos) + _1990.w;\n        bool _2017 = abs(_1998) > 0.5f;\n        bool _2025;\n        if (!_2017)\n        {\n            _2025 = abs(_2005) > 0.5f;\n        }\n        else\n        {\n            _2025 = _2017;\n        }\n        bool _2033;\n        if (!_2025)\n        {\n            _2033 = abs(_2012) > 0.5f;\n        }\n        else\n        {\n            _2033 = _2025;\n        }\n        if (_2033)\n        {\n            continue;\n        }\n        float _2048 = clamp(dot(geo_normal, normalize(_2007)) * _1965.z, 0.0f, 1.0f);\n        if (_2048 <= 0.0f)\n        {\n            continue;\n        }\n        float _2068 = (clamp((0.5f - abs(_2012)) * 10.0f, 0.0f, 1.0f) * _2048) * _1965.x;\n        float2 _2076 = float2(_1998 + 0.5f, 0.5f - _2005);\n        float2 _2086 = float2(dot(_1993, _1882), dot(_2000, _1882));\n        float2 _2096 = float2(dot(_1993, _1885), dot(_2000, _1885));\n        int param_8 = _1960 + 5;\n        float4 _2101 = fa_light_texel(param_8);\n        int param_9 = _1960 + 3;\n        float4 _2106 = fa_light_texel(param_9);\n        int param_10 = _1960 + 4;\n        float4 _2111 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2101.xyz;\n        bool _2121 = _2106.z > _2106.x;\n        if (_2121)\n        {\n            float4 param_11 = _2106;\n            float2 param_12 = _2076;\n            float2 param_13 = _1910;\n            float2 param_14 = _2086;\n            float2 param_15 = _2096;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1920 > 0.5f) && (_1920 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2147 = fa_dc_to_linear(param_16);\n                float4 _10048 = tx;\n                _10048.x = _2147.x;\n                _10048.y = _2147.y;\n                _10048.z = _2147.z;\n                tx = _10048;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2068 * tex_a) * _2101.w, 0.0f, 1.0f).xxx);\n        if (_2111.z > _2111.x)\n        {\n            float4 param_17 = _2111;\n            float2 param_18 = _2076;\n            float2 param_19 = _1910;\n            float2 param_20 = _2086;\n            float2 param_21 = _2096;\n            float4 _2191 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1920 > 1.5f)\n            {\n                float3 param_22 = _2191.xyz;\n                float3 _2201 = fa_dc_to_srgb(param_22);\n                _2195 = _2201;\n            }\n            else\n            {\n                _2195 = _2191.xyz;\n            }\n            float3 _2210 = (_2195 * 2.0f) - 1.0f.xxx;\n            float2 _2215 = _2210.xy * _1965.y;\n            float3 _2237 = (normalize(_1993) * _2215.x) + (normalize(_2000) * _2215.y);\n            float3 _2240 = normalize(normal);\n            normal = normalize(lerp(_2240, normalize((_2240 * max(_2210.z, 0.0500000007450580596923828125f)) + (_2237 - (_2240 * dot(_2240, _2237)))), clamp(_2068 * (_2121 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _7815 = ix < org.x;\n    bool _7824;\n    if (!_7815)\n    {\n        _7824 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7824 = _7815;\n    }\n    bool _7832;\n    if (!_7824)\n    {\n        _7832 = iz < org.y;\n    }\n    else\n    {\n        _7832 = _7824;\n    }\n    bool _7841;\n    if (!_7832)\n    {\n        _7841 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7841 = _7832;\n    }\n    if (_7841)\n    {\n        return 0.0f;\n    }\n    int _7851 = ((ix & 31) * 32) + (iz & 31);\n    int _7856 = base + (_7851 >> 2);\n    float4 _7867 = fa_light_tex.Load(int3(int2(_7856 & 1023, _7856 >> 10), 0));\n    int _7870 = _7851 & 3;\n    float _7874;\n    if (_7870 == 0)\n    {\n        _7874 = _7867.x;\n    }\n    else\n    {\n        float _7882;\n        if (_7870 == 1)\n        {\n            _7882 = _7867.y;\n        }\n        else\n        {\n            float _7890;\n            if (_7870 == 2)\n            {\n                _7890 = _7867.z;\n            }\n            else\n            {\n                _7890 = _7867.w;\n            }\n            _7882 = _7890;\n        }\n        _7874 = _7882;\n    }\n    return float(y < (_7874 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_652_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _7920 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _7925 = _7920.xz - 0.5f.xx;\n    float2 _7928 = floor(_7925);\n    float2 _7932 = _7925 - _7928;\n    int _7936 = int(_7928.x);\n    int _7940 = int(_7928.y);\n    int _7944 = int(_652_fa_weather3.x);\n    int2 _7952 = int2(int(_652_fa_weather3.y), int(_652_fa_weather3.z));\n    int param = _7936;\n    int param_1 = _7940;\n    float _7960 = _7920.y;\n    float param_2 = _7960;\n    int param_3 = _7944;\n    int2 param_4 = _7952;\n    int _7968 = _7936 + 1;\n    int param_5 = _7968;\n    int param_6 = _7940;\n    float param_7 = _7960;\n    int param_8 = _7944;\n    int2 param_9 = _7952;\n    int _7982 = _7940 + 1;\n    int param_10 = _7936;\n    int param_11 = _7982;\n    float param_12 = _7960;\n    int param_13 = _7944;\n    int2 param_14 = _7952;\n    int param_15 = _7968;\n    int param_16 = _7982;\n    float param_17 = _7960;\n    int param_18 = _7944;\n    int2 param_19 = _7952;\n    float _8012 = _7932.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8012), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8012), _7932.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _652_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7602 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7612 = _7602 + dot(_7602, _7602.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7612.x + _7612.y) * _7612.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _7626 = floor(p);\n    float2 _7629 = frac(p);\n    float2 _7637 = (_7629 * _7629) * (3.0f.xx - (_7629 * 2.0f));\n    float2 _7642 = mod(_7626, period.xx);\n    float2 _7649 = mod(_7626 + 1.0f.xx, period.xx);\n    float2 param = _7642;\n    float2 param_1 = float2(_7649.x, _7642.y);\n    float _7661 = _7637.x;\n    float2 param_2 = float2(_7642.x, _7649.y);\n    float2 param_3 = _7649;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _7661), lerp(fa_hash21(param_2), fa_hash21(param_3), _7661), _7637.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _7704 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_7704 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _7712 = xz * 3.0f;\n    float2 _7718 = mod(floor(_7712), 3840.0f.xx);\n    float2 param = _7718 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _7736 = frac(_7712) - 0.5f.xx;\n    float2 param_1 = _7718 + 3.0f.xx;\n    float2 param_2 = _7718 + 29.0f.xx;\n    float2 _7754 = _7736 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _7718 + 17.0f.xx;\n    float _7766 = frac((_652_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7769 = length(_7754);\n    float _7774 = _7769 - (_7766 * 0.3499999940395355224609375f);\n    return (_7754 / max(_7769, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7774 * 70.0f) * (((1.0f - _7766) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7774)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_7736.x), abs(_7736.y))))) * _7704);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8028 = clamp(_652_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8028;\n    float _8032 = clamp(_652_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8032;\n    float _8036 = clamp(_652_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8036;\n    if (((_8028 <= 0.0f) && (_8032 <= 0.0f)) && (_8036 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8054 = 1.0f - fa_shelter(param);\n    float _8056 = wet;\n    float _8057 = _8056 * _8054;\n    wet = _8057;\n    float _8059 = snow;\n    float _8060 = _8059 * _8054;\n    snow = _8060;\n    float _8062 = pud;\n    float _8063 = _8062 * _8054;\n    pud = _8063;\n    if (((_8057 <= 0.0f) && (_8060 <= 0.0f)) && (_8063 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8078 = s.normal;\n    float _8082 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8078).y);\n    float _8085 = s.metallic;\n    float _8087 = 1.0f - clamp(_8085, 0.0f, 1.0f);\n    float _8091 = 1.0f - _8082;\n    float _8092 = wet * _8091;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8092) * _8087));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8092);\n    float _8115 = (0.300000011920928955078125f * _8092) * _8087;\n    if (_8115 > s.clearcoat)\n    {\n        s.clearcoat = _8115;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8128;\n    if (pud > 0.0f)\n    {\n        _8128 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8128 = 0.0f;\n    }\n    if (_8128 > 0.0f)\n    {\n        float2 _8146 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8146 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8146 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8180 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8128) * _8091;\n        if (_8180 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8180.xxx);\n            float _8195 = clamp(_652_fa_weather2.x, 0.0f, 1.0f);\n            if (_8195 > 0.0f)\n            {\n                float2 param_5 = _8146;\n                float param_6 = _8195;\n                float param_7 = fa_footprint;\n                float2 _8207 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8207.x, 0.0f, _8207.y) * _8180);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8180));\n            s.metallic *= (1.0f - _8180);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8180);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8180);\n            s.clearcoat = max(s.clearcoat, _8180);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_652_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8082 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8091;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8082);\n    s.clearcoat *= _8091;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5452_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5452_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_652_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5393 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5393;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_652_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5509 = (1.0f - _652_fa_rpa_tile.w) - _652_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5514 = _652_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5509 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5514)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _652_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5509;\n            }\n        }\n        else\n        {\n            amb = _652_fa_ambient.xyz * _5509;\n        }\n    }\n    bool _5565 = _652_fa_rpa_tile.w > 0.0f;\n    if (_5565)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _652_fa_rpa_tile.xy;\n            float param_4 = _652_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _652_fa_rpa_tile.w);\n        }\n    }\n    bool _5596 = _652_fa_rpb_tile.w > 0.0f;\n    if (_5596)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _652_fa_rpb_tile.xy;\n            float param_7 = _652_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _652_fa_rpb_tile.w);\n        }\n    }\n    if ((_5514 || _5565) || _5596)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5413 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5416 = _5413.x;\n    float _5418 = _5413.z;\n    float2 e = float2(_5416, _5418);\n    if (_5413.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5418)) * ((_5416 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5416)) * ((_5418 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8296 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8301 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8306 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8311 = fa_light_texel(param_3);\n    bool _8314 = _8311.z < 0.5f;\n    bool _8322;\n    if (!_8314)\n    {\n        _8322 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8322 = _8314;\n    }\n    if (_8322)\n    {\n        return 0.0f.xxx;\n    }\n    float _8329 = max(_8296.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8332 = _8301.xyz;\n    float3 _8336 = _8296.xyz;\n    float3 _8340 = (fa_world_pos - _8336) / _8329.xxx;\n    float3 _8349 = min(_8340 + 0.5f.xxx, (_8332 - 0.5f.xxx) - _8340);\n    float _8358 = min(_8349.x, min(_8349.y, _8349.z));\n    if (!(_8358 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8373 = _8332 - 1.0f.xxx;\n    float3 _8374 = clamp(_8340, 0.0f.xxx, _8373);\n    float3 _8382 = min(floor(_8374), max(_8332 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8386 = _8374 - _8382;\n    float3 _8398 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8329));\n    int _8403 = int(_8306.y + 0.5f);\n    float _8408 = 0.3257350027561187744140625f * n.y;\n    float _8412 = 0.3257350027561187744140625f * n.z;\n    float _8416 = 0.3257350027561187744140625f * n.x;\n    float _8423 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8430 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8439 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8446 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8459 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8466 = 8 + int(_8311.w);\n    float _8493;\n    float _8506;\n    float _8520;\n    for (int k = 0; k < _8466; k++)\n    {\n        float _8479 = float(k & 1);\n        float _8483 = float((k >> 1) & 1);\n        float _8487 = float((k >> 2) & 1);\n        if (_8479 > 0.5f)\n        {\n            _8493 = _8386.x;\n        }\n        else\n        {\n            _8493 = 1.0f - _8386.x;\n        }\n        if (_8483 > 0.5f)\n        {\n            _8506 = _8386.y;\n        }\n        else\n        {\n            _8506 = 1.0f - _8386.y;\n        }\n        if (_8487 > 0.5f)\n        {\n            _8520 = _8386.z;\n        }\n        else\n        {\n            _8520 = 1.0f - _8386.z;\n        }\n        float _8530 = (_8493 * _8506) * _8520;\n        if (!(_8530 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8543 = min(_8382 + float3(_8479, _8483, _8487), _8373);\n        int _8563 = int(((_8306.x + _8543.x) + (_8301.x * (_8543.y + (_8301.y * _8543.z)))) + 0.5f);\n        float2 _8577 = float2(float(_8563 % _8403) * 10.0f, 1024.0f + (float(_8563 / _8403) * 11.0f));\n        float2 param_4 = _8577 + float2(9.5f, 10.5f);\n        float4 _8585 = fa_gi_fetch(param_4);\n        bool _8588 = _8585.y < 0.5f;\n        bool _8597;\n        if (!_8588)\n        {\n            _8597 = _8585.x > _8311.y;\n        }\n        else\n        {\n            _8597 = _8588;\n        }\n        if (_8597)\n        {\n            continue;\n        }\n        float3 _8609 = _8398 - (_8336 + (_8543 * _8329));\n        float _8612 = length(_8609);\n        float3 _8618 = _8609 / max(_8612, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8628 = max(9.9999997473787516355514526367188e-05f, (dot(-_8618, n) + 1.0f) * 0.5f);\n        float w = _8530 * (_8628 * _8628);\n        float3 param_5 = _8618;\n        float2 param_6 = (_8577 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8648 = fa_gi_fetch(param_6);\n        float _8655 = _8612 / max(_8306.z, 9.9999997473787516355514526367188e-05f);\n        float _8658 = _8648.x;\n        if (_8655 > _8658)\n        {\n            float _8671 = max(_8648.y - (_8658 * _8658), 0.0f);\n            float _8676 = _8655 - _8658;\n            float _8685 = _8671 / max(_8671 + (_8676 * _8676), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8685 * _8685) * _8685);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8577 + float2(0.5f, 10.5f);\n        float2 param_8 = _8577 + float2(1.5f, 10.5f);\n        float2 param_9 = _8577 + float2(2.5f, 10.5f);\n        float2 param_10 = _8577 + float2(3.5f, 10.5f);\n        float2 param_11 = _8577 + float2(4.5f, 10.5f);\n        float2 param_12 = _8577 + float2(5.5f, 10.5f);\n        float2 param_13 = _8577 + float2(6.5f, 10.5f);\n        float2 param_14 = _8577 + float2(7.5f, 10.5f);\n        float2 param_15 = _8577 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8408)) + (fa_gi_fetch(param_9).xyz * _8412)) + (fa_gi_fetch(param_10).xyz * _8416)) + (fa_gi_fetch(param_11).xyz * _8423)) + (fa_gi_fetch(param_12).xyz * _8430)) + (fa_gi_fetch(param_13).xyz * _8439)) + (fa_gi_fetch(param_14).xyz * _8446)) + (fa_gi_fetch(param_15).xyz * _8459)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8358 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8812;\n    if (_652_fa_gi.z > 0.5f)\n    {\n        _8812 = _8311.x;\n    }\n    else\n    {\n        _8812 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8306.w * _8812);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _8833 = _652_fa_stereo_px.x > 0.0f;\n    bool _8841;\n    if (_8833)\n    {\n        _8841 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n    }\n    else\n    {\n        _8841 = _8833;\n    }\n    float4 _8842;\n    if (_8841)\n    {\n        _8842 = _652_fa_camera_pos_r;\n    }\n    else\n    {\n        _8842 = _652_fa_camera_pos;\n    }\n    float3 _8854 = normalize(_8842.xyz - fa_world_pos);\n    int _8859 = int(_652_fa_gi.x + 0.5f);\n    int _8864 = int(_652_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _8864) && (k < 8); k++)\n    {\n        int param = _8859 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _8854;\n        float3 _8889 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8894 = param_3 * left;\n        acc += (_8889 * _8894);\n        left -= _8894;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_652_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _8923 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8923;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_652_fa_gi_px.x > 0.5f)\n    {\n        float4 _8964 = float4(fa_world_pos, 1.0f);\n        float2 _8983 = float2(dot(_652_fa_ct_vpx, _8964), dot(_652_fa_ct_vpy, _8964)) / max(dot(_652_fa_ct_vpw, _8964), 9.9999997473787516355514526367188e-05f).xx;\n        float _8992;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _8992 = (_8983.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8992 = 0.5f - (_8983.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_8983.x * 0.5f) + 0.5f, _8992) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_652_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _652_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_652_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    return float3(0.0f, ambientColor.y, 0.0f);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_652_fa_cl_info.x) + int(_652_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_652_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5923;\n    if (fa_lm.z > 0.5f)\n    {\n        _5923 = 0.0f;\n    }\n    else\n    {\n        _5923 = 1.0f - clamp(_652_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5936 = _652_fa_gi_px.y > 0.5f;\n    if ((_5923 >= 1.0f) && (!_5936))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _5951 = fa_light_texel(param_1);\n    bool _5966;\n    if (_5936)\n    {\n        _5966 = (int(_5951.y + 0.5f) & (int(_652_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _5966 = _5936;\n    }\n    if (_5966)\n    {\n        return 0.0f;\n    }\n    bool _5971 = _5923 < 1.0f;\n    bool _5977;\n    if (_5971)\n    {\n        _5977 = _5951.w > 0.5f;\n    }\n    else\n    {\n        _5977 = _5971;\n    }\n    return _5977 ? _5923 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _820 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _833 = (c - (ru * hx)) - p;\n        float3 _839 = ru * (2.0f * hx);\n        float _845 = max(dot(_839, _839), 9.9999999392252902907785028219223e-09f);\n        float _849 = dot(_833, _839);\n        float t = clamp((-_849) / _845, 0.0f, 1.0f);\n        if (_820)\n        {\n            float _864 = dot(r, _839);\n            float _870 = _845 - (_864 * _864);\n            if (abs(_870) > (9.9999997473787516355514526367188e-06f * _845))\n            {\n                t = clamp(((dot(r, _833) * _864) - _849) / _870, 0.0f, 1.0f);\n            }\n        }\n        return (p + _833) + (_839 * t);\n    }\n    float3 q = p;\n    float _902 = dot(r, axis);\n    bool _910;\n    if (_820)\n    {\n        _910 = abs(_902) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _910 = _820;\n    }\n    if (_910)\n    {\n        float _920 = dot(c - p, axis) / _902;\n        if (_920 > 0.0f)\n        {\n            q = p + (r * _920);\n        }\n    }\n    float3 _933 = q - c;\n    float2 xy = float2(dot(_933, ru), dot(_933, uu));\n    if (shape > 0.5f)\n    {\n        float _948 = length(xy);\n        if (_948 > hx)\n        {\n            xy *= (hx / _948);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _700_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _700_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _739 = dot(d, right);\n    float _743 = dot(d, up);\n    float _754;\n    if (((_739 * _739) + (_743 * _743)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _754 = atan2(_743, _739) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _754 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_754 - floor(_754)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _524 = abs(d);\n    float _526 = _524.x;\n    float _528 = _524.y;\n    bool _529 = _526 >= _528;\n    bool _537;\n    if (_529)\n    {\n        _537 = _526 >= _524.z;\n    }\n    else\n    {\n        _537 = _529;\n    }\n    int _538;\n    if (_537)\n    {\n        _538 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _552;\n        if (_528 >= _524.z)\n        {\n            _552 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _552 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _538 = _552;\n    }\n    return _538;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _986 = fa_light_base(param);\n    bool _990 = _652_fa_ambient.w > 4.5f;\n    int param_1 = _986;\n    float4 _994 = fa_light_texel(param_1);\n    int param_2 = _986 + 1;\n    float4 _999 = fa_light_texel(param_2);\n    float _1002 = _999.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1014 = _990 && (_1002 > 2.5f);\n    fa_light_is_area = _1014;\n    bool _1016 = _1002 < 0.5f;\n    float3 l;\n    if (_1016)\n    {\n        l = normalize(_994.xyz);\n        if (_990)\n        {\n            int param_3 = _986 + 6;\n            float4 _1030 = fa_light_texel(param_3);\n            if (_1030.z > 0.5f)\n            {\n                int param_4 = _986 + 4;\n                float4 _1040 = fa_light_texel(param_4);\n                int param_5 = _986 + 5;\n                float4 _1045 = fa_light_texel(param_5);\n                float2 param_6 = _1030.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1040.xyz) * _1040.w, (-dot(world_pos, _1045.xyz)) * _1045.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1075 = _994.xyz;\n        float3 _1077 = _1075 - world_pos;\n        float3 to_light = _1077;\n        float _1080 = length(_1077);\n        float reach = _1080;\n        bool front = true;\n        if (_1014)\n        {\n            int param_8 = _986 + 7;\n            reach = max(_1080 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _986 + 4;\n            float4 _1104 = fa_light_texel(param_9);\n            int param_10 = _986 + 5;\n            float4 _1109 = fa_light_texel(param_10);\n            int param_11 = _986 + 6;\n            float4 _1114 = fa_light_texel(param_11);\n            float _1115 = _1114.w;\n            int param_12 = _986 + 2;\n            float3 _1122 = normalize(fa_light_texel(param_12).xyz);\n            bool _1124 = _1115 > 1.5f;\n            bool _1132;\n            if (!_1124)\n            {\n                _1132 = dot(_1122, to_light) < 0.0f;\n            }\n            else\n            {\n                _1132 = _1124;\n            }\n            front = _1132;\n            float3 r = 0.0f.xxx;\n            bool _1139 = _652_fa_stereo_px.x > 0.0f;\n            bool _1150;\n            if (_1139)\n            {\n                _1150 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n            }\n            else\n            {\n                _1150 = _1139;\n            }\n            float4 _1151;\n            if (_1150)\n            {\n                _1151 = _652_fa_camera_pos_r;\n            }\n            else\n            {\n                _1151 = _652_fa_camera_pos;\n            }\n            float3 _1164 = _1151.xyz - world_pos;\n            bool _1168 = dot(n, n) > 0.5f;\n            bool _1176;\n            if (_1168)\n            {\n                _1176 = dot(_1164, _1164) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1176 = _1168;\n            }\n            if (_1176)\n            {\n                r = reflect(-normalize(_1164), normalize(n));\n            }\n            float3 param_13 = _1075;\n            float3 param_14 = _1122;\n            float3 param_15 = _1104.xyz;\n            float3 param_16 = _1109.xyz;\n            float param_17 = _1104.w;\n            float param_18 = _1109.w;\n            float param_19 = _1115;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1212 = length(to_light);\n        dist = _1212;\n        l = to_light / max(_1212, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1226 = reach / max(_994.w, 0.001000000047497451305389404296875f);\n        float _1232 = clamp(1.0f - (_1226 * _1226), 0.0f, 1.0f);\n        float _1234;\n        if (front)\n        {\n            _1234 = _1232 * _1232;\n        }\n        else\n        {\n            _1234 = 0.0f;\n        }\n        atten = _1234;\n        bool _1245 = _1002 < 2.5f;\n        if ((_1002 > 1.5f) && _1245)\n        {\n            int param_22 = _986 + 2;\n            float4 _1253 = fa_light_texel(param_22);\n            float _1263 = _1253.w;\n            int param_23 = _986 + 3;\n            float4 _1268 = fa_light_texel(param_23);\n            float _1269 = _1268.x;\n            float cos_inner = _1269;\n            if (_1269 > 1.5f)\n            {\n                cos_inner = lerp(_1263, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1263, cos_inner, dot(-l, normalize(_1253.xyz)));\n        }\n        if (_990 && (_1002 < 1.5f))\n        {\n            int param_24 = _986 + 6;\n            float4 _1293 = fa_light_texel(param_24);\n            if (_1293.z > 0.5f)\n            {\n                float3 _1301 = -to_light;\n                int param_25 = _986 + 4;\n                int param_26 = _986 + 5;\n                float3 _1315 = fa_light_texel(param_25).xyz;\n                float3 _1319 = fa_light_texel(param_26).xyz;\n                float3 _1328 = float3(dot(_1301, _1315), dot(_1301, _1319), dot(_1301, cross(_1315, _1319)));\n                float3 param_27 = _1328;\n                int _1332 = fa_cube_face(param_27);\n                int param_28 = _1332;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1359 = float2(dot(_1328, cross(param_29, param_30)), dot(_1328, param_30)) / max(dot(_1328, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1363 = _1332 / 3;\n                float2 param_31 = _1293.xy + (float2(float(_1332 - (_1363 * 3)), float(_1363)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1359.x), 0.5f - (0.5f * _1359.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _986 + 7;\n            float4 _1393 = fa_light_texel(param_33);\n            if (_1393.z > 0.5f)\n            {\n                int param_34 = _986 + 2;\n                int param_35 = _986 + 4;\n                int param_36 = _986 + 5;\n                float2 param_37 = _1393.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_990 && _1245)\n            {\n                int param_42 = _986 + 6;\n                float4 _1440 = fa_light_texel(param_42);\n                int param_43 = _986 + 7;\n                float4 _1445 = fa_light_texel(param_43);\n                bool _1448 = _1440.z > 0.5f;\n                bool _1455;\n                if (!_1448)\n                {\n                    _1455 = _1445.z > 0.5f;\n                }\n                else\n                {\n                    _1455 = _1448;\n                }\n                if (_1455)\n                {\n                    int param_44 = _986 + 2;\n                    float4 _1462 = fa_light_texel(param_44);\n                    float3 _1466 = normalize(_1462.xyz);\n                    int param_45 = _986 + 4;\n                    float4 _1471 = fa_light_texel(param_45);\n                    int param_46 = _986 + 5;\n                    float4 _1476 = fa_light_texel(param_46);\n                    if (_1448)\n                    {\n                        float3 _1484 = -to_light;\n                        float _1491 = _1462.w;\n                        float _1507 = 0.5f / max(dot(_1484, _1466) * (sqrt(max(1.0f - (_1491 * _1491), 0.0f)) / max(_1491, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1440.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1484, _1471.xyz) * _1507), 0.5f - (dot(_1484, _1476.xyz) * _1507));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1445.z > 0.5f)\n                    {\n                        float2 param_49 = _1445.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1466;\n                        float3 param_52 = _1471.xyz;\n                        float3 param_53 = _1476.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9901 = _999.xyz * atten;\n    if (_990)\n    {\n        _9901 *= fa_light_tint;\n    }\n    int _1575;\n    if (_1016)\n    {\n        _1575 = 0;\n    }\n    else\n    {\n        _1575 = ((_1002 > 1.5f) && (_1002 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _9912 = { l, _9901, atten, 1.0f, dist, _1575 };\n    return _9912;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4936 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4939 = _4936.w > 0.5f;\n    bool _4949;\n    if (_4939)\n    {\n        _4949 = abs(d - _4936.x) <= tol;\n    }\n    else\n    {\n        _4949 = _4939;\n    }\n    if (_4949)\n    {\n        best = min(best, mod(floor(_4936.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3166 = int(face.y + 0.5f);\n    int _3177 = 32 >> _3166;\n    int _3180 = 32 >> ((want < _3166) ? _3166 : want);\n    int n = _3180;\n    float2 _3192 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3204 = int2(clamp(floor(_3192 * float(_3180)), 0.0f.xx, float(_3180 - 1).xx));\n    int2 page = _3204;\n    int _3222 = (((((_3177 * _3177) - (_3180 * _3180)) * 4) / 3) + (_3204.y * _3180)) + _3204.x;\n    int param = int(face.x + 0.5f) + (_3222 >> 2);\n    float4 _3232 = fa_light_texel(param);\n    int _3235 = _3222 & 3;\n    float _3239;\n    if (_3235 == 0)\n    {\n        _3239 = _3232.x;\n    }\n    else\n    {\n        float _3247;\n        if (_3235 == 1)\n        {\n            _3247 = _3232.y;\n        }\n        else\n        {\n            float _3255;\n            if (_3235 == 2)\n            {\n                _3255 = _3232.z;\n            }\n            else\n            {\n                _3255 = _3232.w;\n            }\n            _3247 = _3255;\n        }\n        _3239 = _3247;\n    }\n    if (_3239 < 0.5f)\n    {\n        return -1;\n    }\n    int _3274 = int(_3239 + 0.5f);\n    int _3278 = (_3274 >> 14) & 15;\n    int _3280 = 32 >> _3278;\n    n = _3280;\n    float _3283 = float(_3280);\n    page = int2(clamp(floor(_3192 * _3283), 0.0f.xx, float(_3280 - 1).xx));\n    int _3295 = (_3274 & 16383) - 1;\n    int _3300 = int(_2331_fa_vsm_az.w + 0.5f);\n    float _3311 = ((2.0f * face.z) * q.z) / (_3283 * 128.0f);\n    float _3316;\n    if (biases.y > 0.0f)\n    {\n        _3316 = biases.y;\n    }\n    else\n    {\n        _3316 = 1.5f * _3311;\n    }\n    float3 _3330 = q + (dq * _3316);\n    float _3338 = _3330.z;\n    int _3358 = _3295 / _3300;\n    float2 _3368 = float2(float(_3295 - (_3358 * _3300)), float(_3358)) * 136.0f;\n    uv = ((_3368 + 4.0f.xx) + clamp(((((_3330.xy / ((2.0f * face.z) * max(_3338, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2331_fa_vsm_atlas.xy;\n    rect = float4((_3368 + 0.5f.xx) / _2331_fa_vsm_atlas.xy, (_3368 + 135.5f.xx) / _2331_fa_vsm_atlas.xy);\n    float _3398;\n    if (biases.x > 0.0f)\n    {\n        _3398 = biases.x;\n    }\n    else\n    {\n        _3398 = 1.5f * _3311;\n    }\n    z = float4(_3338 - (_3398 * (1.0f + (0.5f * biases.z))), _3311, (_3311 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3274 >> 18);\n    return _3278;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2378 = fa_shadow_depth(param, param_1);\n    float _2382;\n    if (conv.x < 0.5f)\n    {\n        _2382 = _2378;\n    }\n    else\n    {\n        _2382 = (conv.y * conv.z) / (conv.z - (_2378 * (conv.z - conv.y)));\n    }\n    return _2382;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2280;\n    if (gl_FragCoord.x >= _652_fa_stereo_px.x)\n    {\n        _2280 = _652_fa_stereo_px.x;\n    }\n    else\n    {\n        _2280 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2280, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2428 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2434 = float2(cos(_2428), sin(_2428));\n    float2 dir = _2434;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2443;\n        if (k < 0.0f)\n        {\n            _2443 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2443 = k;\n        }\n        float _2466 = clamp((_2443 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2484 = sqrt((float(i) + 0.5f) * 0.0625f) * _2466;\n            float2 param_3 = uv + (dir * (_2331_fa_shadow_bias.zw * _2484));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2498 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2498 < (zr - (_2484 * plane)))\n            {\n                sum += _2498;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2526 = sum / cnt;\n        float _2536;\n        if (k < 0.0f)\n        {\n            _2536 = (-k) / max(_2526, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2536 = k;\n        }\n        fa_shadow_want = ((max(zr - _2526, 0.0f) * unit) * _2536) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2434;\n    }\n    float lit = 0.0f;\n    int _2570 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2570; i_1++)\n    {\n        float _2589 = sqrt((float(i_1) + 0.5f) / float(_2570)) * radius;\n        float2 param_7 = uv + (dir * (_2331_fa_shadow_bias.zw * _2589));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2589 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2570);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3432 = _652_fa_pbr.z < 0.5f;\n    bool _3439;\n    if (!_3432)\n    {\n        _3439 = _2331_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3439 = _3432;\n    }\n    if (_3439)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2331_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3452 = fa_light_texel(param);\n    float _3453 = _3452.x;\n    if (_3453 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3462 = int(_3453 + 0.5f);\n    int param_1 = _3462;\n    float4 _3466 = fa_light_texel(param_1);\n    int param_2 = _3462 + 1;\n    float4 _3471 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3474 = _3466.y;\n    if (_3474 > 0.0f)\n    {\n        float _3491 = 1.0f - smoothstep(0.75f * _3474, _3474, length(world - _2331_fa_shadow_eye.xyz));\n        fade = _3491;\n        if (_3491 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3499 = _3466.x;\n    bool _3500 = _3499 > 2.5f;\n    int face = 0;\n    bool _3504 = _3499 > 3.5f;\n    bool _3516;\n    if (!_3504)\n    {\n        bool _3509 = !_3500;\n        bool _3515;\n        if (_3509)\n        {\n            _3515 = _3499 > 1.5f;\n        }\n        else\n        {\n            _3515 = _3509;\n        }\n        _3516 = _3515;\n    }\n    else\n    {\n        _3516 = _3504;\n    }\n    if (_3516)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3530 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3536 = sqrt(1.0f - (_3530 * _3530));\n    int _3541 = int(_3466.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3500)\n    {\n        int param_4 = _3462 + 2;\n        float4 _3560 = fa_light_texel(param_4);\n        int param_5 = (_3462 + 3) + face;\n        float4 _3567 = fa_light_texel(param_5);\n        if (_3567.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3578 = world - lpos;\n        float3 axis;\n        if (_3504)\n        {\n            int param_6 = face;\n            float3 param_7 = _3578;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3536;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3462 + 4;\n            float3 _3608 = fa_light_texel(param_12).xyz;\n            int param_13 = _3462 + 5;\n            float3 _3614 = fa_light_texel(param_13).xyz;\n            int param_14 = _3462 + 6;\n            float3 _3620 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3578, _3608), dot(_3578, _3614), dot(_3578, _3620));\n            float3 _3640 = float3(dot(n, _3608), dot(n, _3614), dot(n, _3620));\n            axis = _3640;\n            dq = _3640 * _3536;\n        }\n        planes = _3560.xy;\n        bool _3650 = q.z < _3560.x;\n        bool _3659;\n        if (!_3650)\n        {\n            _3659 = q.z > planes.y;\n        }\n        else\n        {\n            _3659 = _3650;\n        }\n        bool _3672;\n        if (!_3659)\n        {\n            _3672 = abs(q.x) > (_3560.w * q.z);\n        }\n        else\n        {\n            _3672 = _3659;\n        }\n        bool _3685;\n        if (!_3672)\n        {\n            _3685 = abs(q.y) > (_3560.w * q.z);\n        }\n        else\n        {\n            _3685 = _3672;\n        }\n        if (_3685)\n        {\n            return 1.0f;\n        }\n        float _3692 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3471.xy, min(sqrt(1.0f - (_3692 * _3692)) / max(abs(dot(n, _3578)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3567.xy, _3560.w, 0.0f);\n        int _3765 = clamp(int(floor(log2(max(max((_2331_fa_vsm_sel.x * dot(world - _2331_fa_shadow_eye.xyz, _2331_fa_shadow_fwd.xyz)) + _2331_fa_vsm_sel.y, 0.0f) / max(_3560.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3471.z)), int(_3567.z + 0.5f), 5);\n        own = _3765;\n        bool _3770 = (_3541 == 2) && (_3765 < 5);\n        wide = _3770;\n        tries = _3770 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3779 = (_3462 + 2) + (face * 6);\n        int param_15 = _3779;\n        int param_16 = _3779 + 1;\n        int param_17 = _3779 + 3;\n        float4 _3793 = fa_light_texel(param_17);\n        int param_18 = _3779 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3779 + 5;\n        float4 _3802 = fa_light_texel(param_19);\n        float _3814 = _3802.x * max(dot(_3793, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3831 = clamp(dot(n, _3793.xyz), -1.0f, 1.0f);\n        float _3850 = min(sqrt(1.0f - (_3831 * _3831)) / max(abs(dot(n, world - lpos)) / max(dot(_3793, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3853 = _3471.y;\n        float _3855;\n        if (_3853 > 0.0f)\n        {\n            _3855 = _3853;\n        }\n        else\n        {\n            _3855 = 1.5f * _3814;\n        }\n        float4 _3875 = float4(world + (n * (_3855 * _3536)), 1.0f);\n        float _3879 = dot(_3793, _3875);\n        if (_3879 < _3802.y)\n        {\n            return 1.0f;\n        }\n        float2 _3896 = float2(dot(fa_light_texel(param_15), _3875), dot(fa_light_texel(param_16), _3875)) / _3879.xx;\n        uv = _3896;\n        bool _3901 = _3896.x < rect.x;\n        bool _3910;\n        if (!_3901)\n        {\n            _3910 = uv.x > rect.z;\n        }\n        else\n        {\n            _3910 = _3901;\n        }\n        bool _3919;\n        if (!_3910)\n        {\n            _3919 = uv.y < rect.y;\n        }\n        else\n        {\n            _3919 = _3910;\n        }\n        bool _3928;\n        if (!_3919)\n        {\n            _3928 = uv.y > rect.w;\n        }\n        else\n        {\n            _3928 = _3919;\n        }\n        if (_3928)\n        {\n            return 1.0f;\n        }\n        float _3934 = _3471.x;\n        float _3936;\n        if (_3934 > 0.0f)\n        {\n            _3936 = _3934;\n        }\n        else\n        {\n            _3936 = 1.5f * _3814;\n        }\n        z = float4(_3879 - (_3936 * (1.0f + (0.5f * _3850))), _3814, (_3814 * min(_3850, 3.0f)) * 0.5f, 0.0f);\n        planes = _3802.yz;\n    }\n    float s = -1.0f;\n    int _3976;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4008;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3500)\n        {\n            if (wide)\n            {\n                _3976 = min((own + 2), 5);\n            }\n            else\n            {\n                _3976 = own;\n            }\n            int param_20 = _3976;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3997 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3997;\n            if (_3997 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4008 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4008 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3541;\n        float param_37 = _3466.w;\n        float param_38 = _4008;\n        float _4051 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4051 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4051;\n        if (_3500)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4071;\n    if (s < 0.0f)\n    {\n        _4071 = 1.0f;\n    }\n    else\n    {\n        _4071 = lerp(1.0f, s, fade);\n    }\n    return _4071;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4969 = _652_fa_ct_b.w > 0.5f;\n    bool _4975;\n    if (_4969)\n    {\n        _4975 = _652_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4975 = _4969;\n    }\n    bool _4981;\n    if (_4975)\n    {\n        _4981 = _2331_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4981 = _4975;\n    }\n    if (_4981)\n    {\n        int param = (int(_2331_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4993 = fa_light_texel(param);\n        float _4994 = _4993.z;\n        if (_4994 > 0.5f)\n        {\n            traced = true;\n            float _5007 = dot(_652_fa_ct_fwd.xyz, world) + _652_fa_ct_fwd.w;\n            float _5013 = ((0.00200000009499490261077880859375f * _5007) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5019 = float4(world, 1.0f);\n            float _5024 = dot(_652_fa_ct_vpw, _5019);\n            if (_5024 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5041 = float2(dot(_652_fa_ct_vpx, _5019), dot(_652_fa_ct_vpy, _5019)) / _5024.xx;\n                float _5046 = (_5041.x * 0.5f) + 0.5f;\n                float _5050;\n                if (_652_fa_ct_a.y > 0.5f)\n                {\n                    _5050 = (_5041.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5050 = 0.5f - (_5041.y * 0.5f);\n                }\n                bool _5066 = _5046 >= 0.0f;\n                bool _5072;\n                if (_5066)\n                {\n                    _5072 = _5046 < 1.0f;\n                }\n                else\n                {\n                    _5072 = _5066;\n                }\n                bool _5078;\n                if (_5072)\n                {\n                    _5078 = _5050 >= 0.0f;\n                }\n                else\n                {\n                    _5078 = _5072;\n                }\n                bool _5084;\n                if (_5078)\n                {\n                    _5084 = _5050 < 1.0f;\n                }\n                else\n                {\n                    _5084 = _5078;\n                }\n                if (_5084)\n                {\n                    int2 _5091 = int2(_652_fa_ct_a.zw);\n                    int2 _5102 = clamp(int2(float2(_5046, _5050) * _652_fa_ct_a.zw), int2(0, 0), _5091 - int2(1, 1));\n                    float _5106;\n                    if (_4994 < 1.5f)\n                    {\n                        _5106 = 1.0f;\n                    }\n                    else\n                    {\n                        _5106 = (_4994 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5121 = fa_screen_tex.Load(int3(_5102, 0));\n                    bool _5124 = _5121.w > 0.5f;\n                    bool _5134;\n                    if (_5124)\n                    {\n                        _5134 = abs(_5007 - _5121.x) <= _5013;\n                    }\n                    else\n                    {\n                        _5134 = _5124;\n                    }\n                    if (_5134)\n                    {\n                        best = mod(floor(_5121.z / _5106), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5102 + int2(-1, -1);\n                        int2 param_2 = _5091;\n                        float param_3 = _5007;\n                        float param_4 = _5013;\n                        float param_5 = _5106;\n                        float param_6 = best;\n                        float _5159 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5159;\n                        int2 param_7 = _5102 + int2(0, -1);\n                        int2 param_8 = _5091;\n                        float param_9 = _5007;\n                        float param_10 = _5013;\n                        float param_11 = _5106;\n                        float param_12 = _5159;\n                        float _5174 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5174;\n                        int2 param_13 = _5102 + int2(1, -1);\n                        int2 param_14 = _5091;\n                        float param_15 = _5007;\n                        float param_16 = _5013;\n                        float param_17 = _5106;\n                        float param_18 = _5174;\n                        float _5189 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5189;\n                        int2 param_19 = _5102 + int2(-1, 0);\n                        int2 param_20 = _5091;\n                        float param_21 = _5007;\n                        float param_22 = _5013;\n                        float param_23 = _5106;\n                        float param_24 = _5189;\n                        float _5204 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5204;\n                        int2 param_25 = _5102 + int2(1, 0);\n                        int2 param_26 = _5091;\n                        float param_27 = _5007;\n                        float param_28 = _5013;\n                        float param_29 = _5106;\n                        float param_30 = _5204;\n                        float _5219 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5219;\n                        int2 param_31 = _5102 + int2(-1, 1);\n                        int2 param_32 = _5091;\n                        float param_33 = _5007;\n                        float param_34 = _5013;\n                        float param_35 = _5106;\n                        float param_36 = _5219;\n                        float _5234 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5234;\n                        int2 param_37 = _5102 + int2(0, 1);\n                        int2 param_38 = _5091;\n                        float param_39 = _5007;\n                        float param_40 = _5013;\n                        float param_41 = _5106;\n                        float param_42 = _5234;\n                        float _5249 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5249;\n                        int2 param_43 = _5102 + int2(1, 1);\n                        int2 param_44 = _5091;\n                        float param_45 = _5007;\n                        float param_46 = _5013;\n                        float param_47 = _5106;\n                        float param_48 = _5249;\n                        float _5264 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5264;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5267 = !traced;\n    bool _5274;\n    if (!_5267)\n    {\n        _5274 = _652_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5274 = _5267;\n    }\n    if (_5274)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5287 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5287;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2319;\n    if (i == 0)\n    {\n        _2319 = _2331_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2337;\n        if (i == 1)\n        {\n            _2337 = _2331_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2345;\n            if (i == 2)\n            {\n                _2345 = _2331_fa_shadow_split.z;\n            }\n            else\n            {\n                _2345 = _2331_fa_shadow_split.w;\n            }\n            _2337 = _2345;\n        }\n        _2319 = _2337;\n    }\n    return _2319;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2635 = max(_2331_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2640 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2646 = sqrt(1.0f - (_2640 * _2640));\n    float _2654 = min(_2646 / max(_2640, 0.20000000298023223876953125f), 4.0f);\n    float _2659;\n    if (_2331_fa_shadow_bias.y > 0.0f)\n    {\n        _2659 = _2331_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2659 = 1.5f * _2331_fa_shadow_info[ci].x;\n    }\n    float4 _2684 = mul(float4(world + (n * (_2659 * _2646)), 1.0f), _2331_fa_shadow_mat[ci]);\n    rect = _2331_fa_shadow_rect[ci];\n    uv = _2684.xy;\n    z = 0.0f.xxxx;\n    float _2692 = _2684.x;\n    bool _2695 = _2692 < rect.x;\n    bool _2704;\n    if (!_2695)\n    {\n        _2704 = _2692 > rect.z;\n    }\n    else\n    {\n        _2704 = _2695;\n    }\n    bool _2713;\n    if (!_2704)\n    {\n        _2713 = _2684.y < rect.y;\n    }\n    else\n    {\n        _2713 = _2704;\n    }\n    bool _2722;\n    if (!_2713)\n    {\n        _2722 = _2684.y > rect.w;\n    }\n    else\n    {\n        _2722 = _2713;\n    }\n    bool _2729;\n    if (!_2722)\n    {\n        _2729 = _2684.z > 1.0f;\n    }\n    else\n    {\n        _2729 = _2722;\n    }\n    if (_2729)\n    {\n        return false;\n    }\n    float _2738;\n    if (_2331_fa_shadow_bias.x > 0.0f)\n    {\n        _2738 = _2331_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2738 = 1.5f * _2331_fa_shadow_info[ci].x;\n    }\n    z = float4(_2684.z - ((_2738 * (1.0f + (0.5f * _2654))) / _2635), _2331_fa_shadow_info[ci].x, _2635, ((_2331_fa_shadow_info[ci].x * min(_2654, 3.0f)) * 0.5f) / _2635);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2331_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2788 = fa_vsm_texel(param);\n    int _2791 = entry & 3;\n    float _2794;\n    if (_2791 == 0)\n    {\n        _2794 = _2788.x;\n    }\n    else\n    {\n        float _2802;\n        if (_2791 == 1)\n        {\n            _2802 = _2788.y;\n        }\n        else\n        {\n            float _2810;\n            if (_2791 == 2)\n            {\n                _2810 = _2788.z;\n            }\n            else\n            {\n                _2810 = _2788.w;\n            }\n            _2802 = _2810;\n        }\n        _2794 = _2802;\n    }\n    return _2794;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2837 = 0.125f * exp2(float(level));\n    float _2843 = exp2(float(got - level));\n    float _2866 = _2837 * _2843;\n    return float4(_2331_fa_vsm_win[got].xy + (floor((page + floor(((_2331_fa_vsm_win[level].xy - _2331_fa_vsm_win[got].xy) / _2837.xx) + 0.5f.xx)) / _2843.xx) * _2866), _2866, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2885 = 0.125f * exp2(float(level));\n    float2 _2894 = floor((at - _2331_fa_vsm_win[level].xy) / _2885.xx);\n    float _2896 = _2894.x;\n    bool _2897 = _2896 < 0.0f;\n    bool _2904;\n    if (!_2897)\n    {\n        _2904 = _2894.y < 0.0f;\n    }\n    else\n    {\n        _2904 = _2897;\n    }\n    bool _2911;\n    if (!_2904)\n    {\n        _2911 = _2896 >= 64.0f;\n    }\n    else\n    {\n        _2911 = _2904;\n    }\n    bool _2918;\n    if (!_2911)\n    {\n        _2918 = _2894.y >= 64.0f;\n    }\n    else\n    {\n        _2918 = _2911;\n    }\n    if (_2918)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2934 = (int2(_2331_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2894)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2934.y * 64) + _2934.x;\n    float _2946 = fa_vsm_entry(param, param_1);\n    if (_2946 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2958 = (int(_2946 + 0.5f) >> 14) & 15;\n    if (_2958 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2958;\n        float2 param_4 = _2894;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2946);\n    }\n    return float4(_2331_fa_vsm_win[level].xy + (_2894 * _2885), _2885, _2946);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2995 = int(found.w + 0.5f);\n    int _3003 = (_2995 & 16383) - 1;\n    int _3009 = int(_2331_fa_vsm_az.w + 0.5f);\n    float _3013 = found.z * 0.0078125f;\n    float _3018;\n    if (_2331_fa_shadow_bias.y > 0.0f)\n    {\n        _3018 = _2331_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3018 = found.z * 0.01171875f;\n    }\n    float _3031 = _3018 * b.z;\n    int _3057 = _3003 / _3009;\n    float2 _3068 = float2(float(_3003 - (_3057 * _3009)), float(_3057)) * 136.0f;\n    uv = ((_3068 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3031)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2331_fa_vsm_atlas.xy;\n    rect = float4((_3068 + 0.5f.xx) / _2331_fa_vsm_atlas.xy, (_3068 + 135.5f.xx) / _2331_fa_vsm_atlas.xy);\n    float _3102 = max(_2331_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3107;\n    if (_2331_fa_shadow_bias.x > 0.0f)\n    {\n        _3107 = _2331_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3107 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3031)) - _2331_fa_vsm_ax.w) * _2331_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3107 * (1.0f + (0.5f * b.w))) / _3102), _3013, _3102, ((_3013 * min(b.w, 3.0f)) * 0.5f) / _3102);\n    fa_vsm_fresh = float(_2995 >> 18);\n    return (_2995 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_652_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4091 = int(_2331_fa_shadow_cfg.x + 0.5f);\n    if (_4091 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4100 = _2331_fa_shadow_lcfg.y > 0.5f;\n    float _4110 = dot(world - _2331_fa_shadow_eye.xyz, _2331_fa_shadow_fwd.xyz);\n    float _4113;\n    if (_4100)\n    {\n        _4113 = _2331_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4091 - 1;\n        _4113 = fa_shadow_split_at(param);\n    }\n    if (_4110 > _4113)\n    {\n        return 1.0f;\n    }\n    int _4135 = int(_2331_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4100)\n    {\n        int _4152 = int(_2331_fa_vsm_sel.w + 0.5f);\n        float _4167 = log2(max(((_2331_fa_vsm_sel.x * _4110) + _2331_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2331_fa_vsm_sel.z;\n        int _4172 = clamp(int(floor(_4167)), 0, _4152);\n        own = _4172;\n        if (((_2331_fa_shadow_cfg.y > 0.0f) && (_4167 > 0.0f)) && (_4172 < _4152))\n        {\n            t = clamp((frac(_4167) - (1.0f - _2331_fa_shadow_cfg.y)) / _2331_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4197 = (_4135 == 2) && (own < _4152);\n        wide = _4197;\n        int _4199;\n        if (_4197)\n        {\n            _4199 = min((own + 2), _4152);\n        }\n        else\n        {\n            _4199 = own;\n        }\n        m = _4199;\n        end = _4152 + 1;\n        tries = _4152 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4215 = _4091 > 1;\n        bool _4222;\n        if (_4215)\n        {\n            _4222 = _4110 > _2331_fa_shadow_split.x;\n        }\n        else\n        {\n            _4222 = _4215;\n        }\n        if (_4222)\n        {\n            m = 1;\n        }\n        bool _4226 = _4091 > 2;\n        bool _4233;\n        if (_4226)\n        {\n            _4233 = _4110 > _2331_fa_shadow_split.y;\n        }\n        else\n        {\n            _4233 = _4226;\n        }\n        if (_4233)\n        {\n            m = 2;\n        }\n        bool _4237 = _4091 > 3;\n        bool _4244;\n        if (_4237)\n        {\n            _4244 = _4110 > _2331_fa_shadow_split.z;\n        }\n        else\n        {\n            _4244 = _4237;\n        }\n        if (_4244)\n        {\n            m = 3;\n        }\n        int _4248 = min(_4091, 4);\n        end = _4248;\n        tries = _4248;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4100)\n    {\n        pa = float4(dot(world, _2331_fa_vsm_ax.xyz), dot(world, _2331_fa_vsm_ay.xyz), dot(n, _2331_fa_vsm_ax.xyz), dot(n, _2331_fa_vsm_ay.xyz));\n        float _4284 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4290 = sqrt(1.0f - (_4284 * _4284));\n        pb = float4(dot(world, _2331_fa_vsm_az.xyz), dot(n, _2331_fa_vsm_az.xyz), _4290, min(_4290 / max(_4284, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4383;\n    int _4454;\n    float _4482;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4100)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4337 = fa_vsm_page_at(param_1, param_2);\n            float _4339 = _4337.w;\n            bool _4340 = _4339 >= 0.0f;\n            has = _4340;\n            none = (_4339 > (-1.5f)) && (!_4340);\n            if (_4340)\n            {\n                float4 param_3 = _4337;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4360 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4360;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4376 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4376;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4383 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4383 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4135;\n            float param_25 = _2331_fa_shadow_cfg.w;\n            float param_26 = _4383;\n            float _4425 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4425;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4454 = end;\n            }\n            else\n            {\n                _4454 = m + 1;\n            }\n            m = _4454;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4100)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2331_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4482 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4482 = _2331_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4501 = _2331_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4482, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4110 - (fa_shadow_split_at(param_29) - _4501)) / _4501, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4100)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4100)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4550 = max(_2331_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2331_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4110 - (_2331_fa_shadow_split.x - _4550)) / _4550, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4571;\n        if ((found + 1) < _4091)\n        {\n            _4571 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4571 = 1.0f;\n        }\n        s = lerp(s, _4571, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4743 = _652_fa_ct_b.y > 0.5f;\n    bool _4749;\n    if (_4743)\n    {\n        _4749 = _652_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4749 = _4743;\n    }\n    if (_4749)\n    {\n        float _4763 = dot(_652_fa_ct_fwd.xyz, fa_world_pos) + _652_fa_ct_fwd.w;\n        float4 _4771 = float4(fa_world_pos, 1.0f);\n        float _4777 = dot(_652_fa_ct_vpw, _4771);\n        if (_4777 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4796 = float2(dot(_652_fa_ct_vpx, _4771), dot(_652_fa_ct_vpy, _4771)) / _4777.xx;\n            float _4801 = (_4796.x * 0.5f) + 0.5f;\n            float _4805;\n            if (_652_fa_ct_a.y > 0.5f)\n            {\n                _4805 = (_4796.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4805 = 0.5f - (_4796.y * 0.5f);\n            }\n            bool _4821 = _4801 >= 0.0f;\n            bool _4827;\n            if (_4821)\n            {\n                _4827 = _4801 < 1.0f;\n            }\n            else\n            {\n                _4827 = _4821;\n            }\n            bool _4833;\n            if (_4827)\n            {\n                _4833 = _4805 >= 0.0f;\n            }\n            else\n            {\n                _4833 = _4827;\n            }\n            bool _4839;\n            if (_4833)\n            {\n                _4839 = _4805 < 1.0f;\n            }\n            else\n            {\n                _4839 = _4833;\n            }\n            if (_4839)\n            {\n                float4 _4864 = fa_screen_tex.Load(int3(clamp(int2(float2(_4801, _4805) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4867 = _4864.w > 0.5f;\n                bool _4883;\n                if (_4867)\n                {\n                    _4883 = abs(_4763 - _4864.x) <= (((0.00200000009499490261077880859375f * _4763) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4883 = _4867;\n                }\n                if (_4883)\n                {\n                    rt_hit = true;\n                    rt_vis = _4864.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4890 = !rt_hit;\n    bool _4897;\n    if (!_4890)\n    {\n        _4897 = _652_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4897 = _4890;\n    }\n    if (_4897)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4906 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4906;\n    }\n    if (rt_hit)\n    {\n        float _4913;\n        if (_652_fa_ct_b.z > 0.5f)\n        {\n            _4913 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4913 = rt_vis;\n        }\n        return _4913;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5649 = _652_fa_ct_a.x < 0.5f;\n    bool _5656;\n    if (!_5649)\n    {\n        _5656 = _2331_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5656 = _5649;\n    }\n    if (_5656)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2331_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5669 = fa_light_texel(param);\n    float _5670 = _5669.y;\n    float len = _5670;\n    if (_5670 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5680 = _652_fa_stereo_px.x > 0.0f;\n    bool _5688;\n    if (_5680)\n    {\n        _5688 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n    }\n    else\n    {\n        _5688 = _5680;\n    }\n    float4 _5689;\n    if (_5688)\n    {\n        _5689 = _652_fa_camera_pos_r;\n    }\n    else\n    {\n        _5689 = _652_fa_camera_pos;\n    }\n    float _5700 = length(world - _5689.xyz);\n    float _5709 = 1.0f - smoothstep(0.5f * _652_fa_ct_b.x, _652_fa_ct_b.x, _5700);\n    if (_5709 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5715 = len;\n    float _5718 = min(_5715, 0.89999997615814208984375f * dist);\n    len = _5718;\n    float _5724 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5700);\n    float _5729 = _5724 + (0.5f * _5718);\n    float3 _5735 = world + (gn * _5724);\n    float _5737 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5798;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5752 = (float(k) + _5737) * 0.083333335816860198974609375f;\n        float3 _5760 = _5735 + (l * (_5752 * len));\n        float4 _5766 = float4(_5760, 1.0f);\n        float _5771 = dot(_652_fa_ct_vpw, _5766);\n        if (_5771 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5789 = float2(dot(_652_fa_ct_vpx, _5766), dot(_652_fa_ct_vpy, _5766)) / _5771.xx;\n        float _5793 = _5789.x * 0.5f;\n        float _5794 = _5793 + 0.5f;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _5798 = (_5789.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5798 = 0.5f - (_5789.y * 0.5f);\n        }\n        bool _5814 = _5794 < 0.0f;\n        bool _5821;\n        if (!_5814)\n        {\n            _5821 = _5794 >= 1.0f;\n        }\n        else\n        {\n            _5821 = _5814;\n        }\n        bool _5828;\n        if (!_5821)\n        {\n            _5828 = _5798 < 0.0f;\n        }\n        else\n        {\n            _5828 = _5821;\n        }\n        bool _5835;\n        if (!_5828)\n        {\n            _5835 = _5798 >= 1.0f;\n        }\n        else\n        {\n            _5835 = _5828;\n        }\n        if (_5835)\n        {\n            break;\n        }\n        float4 _5859 = fa_screen_tex.Load(int3(clamp(int2(float2(_5794, _5798) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5859.w < 0.5f)\n        {\n            continue;\n        }\n        float _5877 = (dot(_652_fa_ct_fwd.xyz, _5760) + _652_fa_ct_fwd.w) - _5859.x;\n        if ((_5877 > _5724) && (_5877 < _5729))\n        {\n            occ = max(occ, (1.0f - (_5752 * _5752)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5794, 0.5f - _5793), min(_5798, 1.0f - _5798))));\n        }\n    }\n    return 1.0f - (occ * _5709);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6044 = fa_baked_keep(param);\n    if (_6044 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _9925 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _9925;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6070 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _9927 = _6070.color;\n    float _9928 = _6070.attenuation;\n    float _9929 = _6070.shadow;\n    bool _6074 = shadow_always || fa_light_is_area;\n    bool _6081;\n    if (!_6074)\n    {\n        _6081 = _2331_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6081 = _6074;\n    }\n    bool _6090;\n    if (!_6081)\n    {\n        _6090 = dot(seen, _6070.direction) > 0.0f;\n    }\n    else\n    {\n        _6090 = _6081;\n    }\n    bool _6099;\n    if (!_6090)\n    {\n        _6099 = dot(coat, _6070.direction) > 0.0f;\n    }\n    else\n    {\n        _6099 = _6090;\n    }\n    bool _6106;\n    if (_6099)\n    {\n        _6106 = _6070.type == 0;\n    }\n    else\n    {\n        _6106 = _6099;\n    }\n    if (_6106 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6070.direction;\n        float _6117 = fa_shadow_factor(param_5, param_6);\n        _9929 = _6117;\n        _9927 *= _6117;\n    }\n    else\n    {\n        bool _6132;\n        if (_6099)\n        {\n            _6132 = _6070.type != 0;\n        }\n        else\n        {\n            _6132 = _6099;\n        }\n        bool _6138;\n        if (_6132)\n        {\n            _6138 = _9928 > 0.0f;\n        }\n        else\n        {\n            _6138 = _6132;\n        }\n        if (_6138)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6070.direction;\n            float _6157 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9929 = _6157;\n            _9927 *= _6157;\n        }\n    }\n    bool _6171;\n    if (_6099)\n    {\n        _6171 = _652_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6171 = _6099;\n    }\n    bool _6177;\n    if (_6171)\n    {\n        _6177 = _9928 > 0.0f;\n    }\n    else\n    {\n        _6177 = _6171;\n    }\n    if (_6177)\n    {\n        float _6184;\n        if (_6070.type == 0)\n        {\n            _6184 = 1000000000.0f;\n        }\n        else\n        {\n            _6184 = _6070._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6070.direction;\n        float param_18 = _6184;\n        float _6202 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9929 *= _6202;\n        _9927 *= _6202;\n    }\n    float _6215 = _9928;\n    float _6216 = _6215 * _6044;\n    _9928 = _6216;\n    float3 _6220 = _9927;\n    float3 _6221 = _6220 * _6044;\n    _9927 = _6221;\n    LightSample _9944 = { _6070.direction, _6221, _6216, _9929, _6070._distance, _6070.type };\n    return _9944;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2331_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2331_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4615 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4618;\n            if (_4615 == 0)\n            {\n                _4618 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4626;\n                if (_4615 == 1)\n                {\n                    _4626 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4634;\n                    if (_4615 == 2)\n                    {\n                        _4634 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4642;\n                        if (_4615 == 3)\n                        {\n                            _4642 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4652 = (_4615 == 4).xxx;\n                            _4642 = float3(_4652.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4652.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4652.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4634 = _4642;\n                    }\n                    _4626 = _4634;\n                }\n                _4618 = _4626;\n            }\n            paint = lerp(_4618, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4674 = int(_2331_fa_shadow_cfg.x + 0.5f);\n    float _4684 = dot(world - _2331_fa_shadow_eye.xyz, _2331_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4687 = _4674 > 0;\n    bool _4696;\n    if (_4687)\n    {\n        int param = _4674 - 1;\n        _4696 = _4684 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4696 = _4687;\n    }\n    if (_4696)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4700 = _4674 > 1;\n        bool _4707;\n        if (_4700)\n        {\n            _4707 = _4684 > _2331_fa_shadow_split.x;\n        }\n        else\n        {\n            _4707 = _4700;\n        }\n        if (_4707)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4711 = _4674 > 2;\n        bool _4718;\n        if (_4711)\n        {\n            _4718 = _4684 > _2331_fa_shadow_split.y;\n        }\n        else\n        {\n            _4718 = _4711;\n        }\n        if (_4718)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4722 = _4674 > 3;\n        bool _4729;\n        if (_4722)\n        {\n            _4729 = _4684 > _2331_fa_shadow_split.z;\n        }\n        else\n        {\n            _4729 = _4722;\n        }\n        if (_4729)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6688 = int2(frag) & int2(3, 3);\n    int _6691 = _6688.x;\n    int _6694 = _6688.y;\n    int _6695 = _6694 & 1;\n    int _6708 = _6694 >> 1;\n    return (float((4 * ((2 * ((_6691 & 1) ^ _6695)) + _6695)) + ((2 * ((_6691 >> 1) ^ _6708)) + _6708)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6731 = _652_fa_retro.z > 0.5f;\n    if (_6731)\n    {\n        float3 param = c;\n        float3 _6736 = fa_linear_to_srgb(param);\n        c = _6736;\n    }\n    float _6741 = exp2(_652_fa_retro.x) - 1.0f;\n    float _6746;\n    if (_652_fa_retro.y > 0.5f)\n    {\n        float _6756;\n        if (gl_FragCoord.x >= _652_fa_stereo_px.x)\n        {\n            _6756 = _652_fa_stereo_px.x;\n        }\n        else\n        {\n            _6756 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6756, 0.0f);\n        _6746 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6746 = 0.5f;\n    }\n    c = floor((c * _6741) + _6746.xxx) / _6741.xxx;\n    if (_6731)\n    {\n        float3 param_2 = c;\n        float3 _6786 = fa_srgb_to_linear(param_2);\n        c = _6786;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _9630 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9630 = -_9630;\n    }\n    float2 param = fa_uv;\n    float2 _9098 = fa_retro_uv(param);\n    bool _9105 = _652_fa_stereo_px.x > 0.0f;\n    bool _9113;\n    if (_9105)\n    {\n        _9113 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n    }\n    else\n    {\n        _9113 = _9105;\n    }\n    float4 _9114;\n    if (_9113)\n    {\n        _9114 = _652_fa_camera_pos_r;\n    }\n    else\n    {\n        _9114 = _652_fa_camera_pos;\n    }\n    float3 _9126 = normalize(_9114.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _9643 = { fa_world_pos, _9630, fa_world_tangent, _9098, fa_vertex_color, _9126, gl_FrontFacing };\n    SurfaceInput param_2 = _9643;\n    Surface _9134 = fa_standard_surface(param_2);\n    float3 _9669 = _9134.albedo;\n    float _9670 = _9134.alpha;\n    float3 _9671 = _9134.normal;\n    float _9672 = _9134.metallic;\n    float _9673 = _9134.roughness;\n    float _9674 = _9134.occlusion;\n    float3 _9675 = _9134.emission;\n    float _9676 = _9134.clearcoat;\n    float _9677 = _9134.clearcoat_roughness;\n    float3 _9678 = _9134.sheen_color;\n    float _9679 = _9134.sheen_roughness;\n    float _9680 = _9134.anisotropy;\n    float _9681 = _9134.anisotropy_rotation;\n    float _9682 = _9134.specular;\n    float _9683 = _9134.ior;\n    float3 _9684 = _9134.specular_color;\n    float _9685 = _9134.transmission;\n    float _9686 = _9134.thickness;\n    float3 _9687 = _9134.attenuation_color;\n    float _9688 = _9134.attenuation_distance;\n    float _9689 = _9134.hair;\n    float _9690 = _9134.hair_shift;\n    float _9691 = _9134.hair_secondary_shift;\n    float3 _9692 = _9134.hair_secondary_color;\n    float _9693 = _9134.hair_wrap;\n    float2 _9694 = _9134.hair_flow;\n    SurfaceInput _9651 = { fa_world_pos, _9630, fa_world_tangent, _9098, fa_vertex_color, _9126, gl_FrontFacing };\n    SurfaceInput param_3 = _9651;\n    Surface param_4 = _9134;\n    surface(param_3, param_4);\n    _9669 = param_4.albedo;\n    _9670 = param_4.alpha;\n    _9671 = param_4.normal;\n    _9672 = param_4.metallic;\n    _9673 = param_4.roughness;\n    _9674 = param_4.occlusion;\n    _9675 = param_4.emission;\n    _9676 = param_4.clearcoat;\n    _9677 = param_4.clearcoat_roughness;\n    _9678 = param_4.sheen_color;\n    _9679 = param_4.sheen_roughness;\n    _9680 = param_4.anisotropy;\n    _9681 = param_4.anisotropy_rotation;\n    _9682 = param_4.specular;\n    _9683 = param_4.ior;\n    _9684 = param_4.specular_color;\n    _9685 = param_4.transmission;\n    _9686 = param_4.thickness;\n    _9687 = param_4.attenuation_color;\n    _9688 = param_4.attenuation_distance;\n    _9689 = param_4.hair;\n    _9690 = param_4.hair_shift;\n    _9691 = param_4.hair_secondary_shift;\n    _9692 = param_4.hair_secondary_color;\n    _9693 = param_4.hair_wrap;\n    _9694 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _9630;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9669 = param_7;\n    _9671 = param_8;\n    if (_652_fa_emissive.w < 0.5f)\n    {\n        Surface _9800 = { _9669, _9670, _9671, _9672, _9673, _9674, _9675, _9676, _9677, _9678, _9679, _9680, _9681, _9682, _9683, _9684, _9685, _9686, _9687, _9688, _9689, _9690, _9691, _9692, _9693, _9694 };\n        Surface param_9 = _9800;\n        float3 param_10 = _9630;\n        fa_apply_weather(param_9, param_10);\n        _9669 = param_9.albedo;\n        _9670 = param_9.alpha;\n        _9671 = param_9.normal;\n        _9672 = param_9.metallic;\n        _9673 = param_9.roughness;\n        _9674 = param_9.occlusion;\n        _9675 = param_9.emission;\n        _9676 = param_9.clearcoat;\n        _9677 = param_9.clearcoat_roughness;\n        _9678 = param_9.sheen_color;\n        _9679 = param_9.sheen_roughness;\n        _9680 = param_9.anisotropy;\n        _9681 = param_9.anisotropy_rotation;\n        _9682 = param_9.specular;\n        _9683 = param_9.ior;\n        _9684 = param_9.specular_color;\n        _9685 = param_9.transmission;\n        _9686 = param_9.thickness;\n        _9687 = param_9.attenuation_color;\n        _9688 = param_9.attenuation_distance;\n        _9689 = param_9.hair;\n        _9690 = param_9.hair_shift;\n        _9691 = param_9.hair_secondary_shift;\n        _9692 = param_9.hair_secondary_color;\n        _9693 = param_9.hair_wrap;\n        _9694 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_652_fa_emissive.w > 0.5f)\n    {\n        result = _9669;\n    }\n    else\n    {\n        float3 _9185 = _9671;\n        float3 _9186 = normalize(_9185);\n        _9671 = _9186;\n        float3 param_11 = _9186;\n        SurfaceInput _9659 = { fa_world_pos, _9630, fa_world_tangent, _9098, fa_vertex_color, _9126, gl_FrontFacing };\n        SurfaceInput param_12 = _9659;\n        Surface _9853 = { _9669, _9670, _9671, _9672, _9673, _9674, _9675, _9676, _9677, _9678, _9679, _9680, _9681, _9682, _9683, _9684, _9685, _9686, _9687, _9688, _9689, _9690, _9691, _9692, _9693, _9694 };\n        Surface param_13 = _9853;\n        float3 param_14 = fa_indirect_diffuse(param_11);\n        float3 lit = ambient(param_12, param_13, param_14);\n        int _9205 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9205; ln++)\n        {\n            int param_15 = ln;\n            int _9218 = fa_cl_light(param_15);\n            int param_16 = _9218;\n            if (fa_baked_keep(param_16) <= 0.0f)\n            {\n                continue;\n            }\n            int param_17 = _9218;\n            float3 param_18 = fa_world_pos;\n            float3 param_19 = _9630;\n            float3 param_20 = _9630;\n            float3 param_21 = _9630;\n            bool param_22 = true;\n            LightSample _9239 = fa_light_shadowed(param_17, param_18, param_19, param_20, param_21, param_22);\n            SurfaceInput _9667 = { fa_world_pos, _9630, fa_world_tangent, _9098, fa_vertex_color, _9126, gl_FrontFacing };\n            SurfaceInput param_23 = _9667;\n            Surface _9880 = { _9669, _9670, _9671, _9672, _9673, _9674, _9675, _9676, _9677, _9678, _9679, _9680, _9681, _9682, _9683, _9684, _9685, _9686, _9687, _9688, _9689, _9690, _9691, _9692, _9693, _9694 };\n            Surface param_24 = _9880;\n            LightSample param_25 = _9239;\n            lit += light(param_23, param_24, param_25);\n        }\n        result = lit;\n    }\n    float3 _9254 = result;\n    float3 _9255 = _9254 + _9675;\n    result = _9255;\n    float3 param_26 = _9255;\n    float3 param_27 = fa_world_pos;\n    result = fa_shadow_debug(param_26, param_27);\n    bool _9264 = _652_fa_fog.w > 0.0f;\n    bool _9271;\n    if (!_9264)\n    {\n        _9271 = _652_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9271 = _9264;\n    }\n    if (_9271)\n    {\n        bool _9287;\n        if (_9105)\n        {\n            _9287 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n        }\n        else\n        {\n            _9287 = _9105;\n        }\n        float4 _9288;\n        if (_9287)\n        {\n            _9288 = _652_fa_camera_pos_r;\n        }\n        else\n        {\n            _9288 = _652_fa_camera_pos;\n        }\n        float3 _9298 = fa_world_pos - _9288.xyz;\n        float _9304 = dot(_9298, _652_fa_fog_c.xyz);\n        bool _9308 = _652_fa_fog_c.w > 0.5f;\n        float _9309;\n        if (_9308)\n        {\n            _9309 = _9304;\n        }\n        else\n        {\n            _9309 = length(_9298);\n        }\n        float _9321 = _9309 - _652_fa_fog_b.x;\n        if (_9321 > 0.0f)\n        {\n            float _9330 = _652_fa_fog.w * _9321;\n            float tau = _9330 * _9330;\n            if (_652_fa_fog_b.y > 0.0f)\n            {\n                float _9346;\n                if (_9308)\n                {\n                    _9346 = fa_world_pos.y - (_652_fa_fog_c.y * _9304);\n                }\n                else\n                {\n                    bool _9366;\n                    if (_9105)\n                    {\n                        _9366 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9366 = _9105;\n                    }\n                    float4 _9367;\n                    if (_9366)\n                    {\n                        _9367 = _652_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9367 = _652_fa_camera_pos;\n                    }\n                    _9346 = _9367.y;\n                }\n                float _9386 = lerp(_9346, fa_world_pos.y, clamp(_652_fa_fog_b.x / _9309, 0.0f, 1.0f));\n                float _9390 = fa_world_pos.y - _9386;\n                float _9395 = _9386 - _652_fa_fog_b.z;\n                float _9400 = fa_world_pos.y - _652_fa_fog_b.z;\n                bool _9403 = _9395 <= 0.0f;\n                bool _9404 = !_9403;\n                bool _9410;\n                if (_9404)\n                {\n                    _9410 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9410 = _9403;\n                }\n                float _9411;\n                if (_9410)\n                {\n                    _9411 = _652_fa_fog_b.y;\n                }\n                else\n                {\n                    _9411 = _652_fa_fog_b.y * exp(-min(_652_fa_fog_b.w * _9395, 80.0f));\n                }\n                bool _9438;\n                if (_9404)\n                {\n                    _9438 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9438 = _9403;\n                }\n                float _9439;\n                if (_9438)\n                {\n                    _9439 = _652_fa_fog_b.y * _9395;\n                }\n                else\n                {\n                    _9439 = (_652_fa_fog_b.y * (1.0f - exp(-min(_652_fa_fog_b.w * _9395, 80.0f)))) / _652_fa_fog_b.w;\n                }\n                bool _9464 = _9400 <= 0.0f;\n                bool _9471;\n                if (!_9464)\n                {\n                    _9471 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9471 = _9464;\n                }\n                float _9472;\n                if (_9471)\n                {\n                    _9472 = _652_fa_fog_b.y * _9400;\n                }\n                else\n                {\n                    _9472 = (_652_fa_fog_b.y * (1.0f - exp(-min(_652_fa_fog_b.w * _9400, 80.0f)))) / _652_fa_fog_b.w;\n                }\n                float _9499;\n                if (abs(_9390) < 0.001000000047497451305389404296875f)\n                {\n                    _9499 = _9411;\n                }\n                else\n                {\n                    _9499 = (_9472 - _9439) / _9390;\n                }\n                tau += (_9321 * max(_9499, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_652_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9309 - _652_fa_retro_b.x) / max(_652_fa_retro_b.y - _652_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _652_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_652_fa_retro.x > 0.0f)\n    {\n        float3 param_28 = result;\n        float3 _9569 = fa_retro_depth(param_28);\n        result = _9569;\n    }\n    fa_frag_color = float4(result, _9670);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2331",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2331",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2331",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2331",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _649_fa_camera_pos : packoffset(c0);\n    float4 _649_fa_ambient : packoffset(c1);\n    float4 _649_fa_base_color : packoffset(c2);\n    float4 _649_fa_emissive : packoffset(c3);\n    float4 _649_fa_model_emissive : packoffset(c4);\n    float4 _649_fa_pbr : packoffset(c5);\n    float4 _649_fa_maps : packoffset(c6);\n    float4 _649_fa_fog : packoffset(c7);\n    float4 _649_fa_fog_b : packoffset(c8);\n    float4 _649_fa_fog_c : packoffset(c9);\n    float4 _649_fa_counts : packoffset(c10);\n    float4 _649_fa_env_sky : packoffset(c11);\n    float4 _649_fa_env_horizon : packoffset(c12);\n    float4 _649_fa_time : packoffset(c13);\n    float4 _649_fa_cl_vpx : packoffset(c14);\n    float4 _649_fa_cl_vpy : packoffset(c15);\n    float4 _649_fa_cl_vpw : packoffset(c16);\n    float4 _649_fa_cl_fwd : packoffset(c17);\n    float4 _649_fa_cl_grid : packoffset(c18);\n    float4 _649_fa_cl_info : packoffset(c19);\n    float4 _649_fa_layers_a : packoffset(c20);\n    float4 _649_fa_layers_b : packoffset(c21);\n    float4 _649_fa_layers_c : packoffset(c22);\n    float4 _649_fa_layers_d : packoffset(c23);\n    float4 _649_fa_ct_a : packoffset(c24);\n    float4 _649_fa_ct_b : packoffset(c25);\n    float4 _649_fa_ct_vpx : packoffset(c26);\n    float4 _649_fa_ct_vpy : packoffset(c27);\n    float4 _649_fa_ct_vpw : packoffset(c28);\n    float4 _649_fa_ct_fwd : packoffset(c29);\n    float4 _649_fa_tr_a : packoffset(c30);\n    float4 _649_fa_tr_b : packoffset(c31);\n    float4 _649_fa_probe_sh[9] : packoffset(c32);\n    float4 _649_fa_atlas : packoffset(c41);\n    float4 _649_fa_rpa_tile : packoffset(c42);\n    float4 _649_fa_rpa_pos : packoffset(c43);\n    float4 _649_fa_rpa_bx : packoffset(c44);\n    float4 _649_fa_rpa_by : packoffset(c45);\n    float4 _649_fa_rpa_bz : packoffset(c46);\n    float4 _649_fa_rpb_tile : packoffset(c47);\n    float4 _649_fa_rpb_pos : packoffset(c48);\n    float4 _649_fa_rpb_bx : packoffset(c49);\n    float4 _649_fa_rpb_by : packoffset(c50);\n    float4 _649_fa_rpb_bz : packoffset(c51);\n    float4 _649_fa_gi : packoffset(c52);\n    float4 _649_fa_gi_px : packoffset(c53);\n    float4 _649_fa_retro : packoffset(c54);\n    float4 _649_fa_retro_b : packoffset(c55);\n    float4 _649_fa_layers_e : packoffset(c56);\n    float4 _649_fa_layers_f : packoffset(c57);\n    float4 _649_fa_leaf_a : packoffset(c58);\n    float4 _649_fa_leaf_b : packoffset(c59);\n    float4 _649_fa_weather : packoffset(c60);\n    float4 _649_fa_weather2 : packoffset(c61);\n    float4 _649_fa_vt[5] : packoffset(c62);\n    float4 _649_fa_weather3 : packoffset(c67);\n    float4 _649_fa_weather4 : packoffset(c68);\n    float4 _649_fa_camera_pos_r : packoffset(c69);\n    float4 _649_fa_stereo_px : packoffset(c70);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _655;\n    if (_649_fa_retro_b.z > 0.5f)\n    {\n        _655 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _655 = uv;\n    }\n    return _655;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _195;\n    if (info.x < 0.0f)\n    {\n        _195 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _195 = info.x;\n    }\n    int _207 = int(_195);\n    int param = _207 + (level >> 1);\n    float4 _214 = fa_vt_texel(param);\n    float2 _219;\n    if ((level & 1) == 0)\n    {\n        _219 = _214.xy;\n    }\n    else\n    {\n        _219 = _214.zw;\n    }\n    float2 _238 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _241 = frac(uv);\n    float2 _256 = min(floor((_241 * _238) * 0.0078125f.xx), ceil(_238 * 0.0078125f.xx) - 1.0f.xx);\n    int _272 = (int(_219.x) + (int(_256.y) * int(_219.y))) + int(_256.x);\n    int param_1 = (_207 + 8) + (_272 >> 2);\n    float4 _281 = fa_vt_texel(param_1);\n    int _285 = _272 & 3;\n    float _289;\n    if (_285 == 0)\n    {\n        _289 = _281.x;\n    }\n    else\n    {\n        float _297;\n        if (_285 == 1)\n        {\n            _297 = _281.y;\n        }\n        else\n        {\n            float _305;\n            if (_285 == 2)\n            {\n                _305 = _281.z;\n            }\n            else\n            {\n                _305 = _281.w;\n            }\n            _297 = _305;\n        }\n        _289 = _297;\n    }\n    float _319 = max(_289 - 1.0f, 0.0f);\n    float _324 = floor(_319 * 0.000244140625f);\n    float _329 = _319 - (_324 * 4096.0f);\n    float _334 = floor(_329 * 0.015625f);\n    float2 _350 = max(floor(info.yz * exp2(-_324)), 1.0f.xx);\n    return float4((((float2(_329 - (_334 * 64.0f), _334) * 136.0f) + 4.0f.xx) + clamp((_241 * _350) - (min(floor(_256 * exp2(float(level) - _324)), ceil(_350 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _350 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _407 = dx * info.yz;\n    float2 _412 = dy * info.yz;\n    float _416 = dot(_407, _407);\n    float _420 = dot(_412, _412);\n    float _442 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _453 = clamp((0.5f * log2(max(max(min(_416, _420), max(_416, _420) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _442);\n    float _456 = floor(_453);\n    weight = _453 - _456;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_456);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_456 + 1.0f, _442));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _483 = dx * tap.zw;\n    float2 _488 = dy * tap.zw;\n    float _496 = max(length(_483), length(_488)) * side;\n    float _500;\n    if (_496 > 4.0f)\n    {\n        _500 = 4.0f / _496;\n    }\n    else\n    {\n        _500 = 1.0f;\n    }\n    return float4(_483 * _500, _488 * _500);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _542 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _548 = min(_542, 128.0f.xx - _542);\n    float3 _563 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _574 = (min(_548.x, _548.y) < 2.0f).xxx;\n    return float4(float3(_574.x ? 0.0f.xxx.x : _563.x, _574.y ? 0.0f.xxx.y : _563.y, _574.z ? 0.0f.xxx.z : _563.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _631 = fa_linear_to_srgb(param);\n        c = _631;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _639 = fa_srgb_to_linear(param_1);\n            c = _639;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _103;\n    if (i.front_facing)\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    float3 _127 = normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    float3 _155 = normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    float3 _158;\n    if (i.front_facing)\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _682 = ddx(i.uv);\n    float2 _686 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_649_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _649_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _682;\n        float2 param_3 = _686;\n        float param_4 = _649_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _682;\n        float2 param_9 = _686;\n        float4 param_10 = param_5;\n        float param_11 = _649_fa_vt[0].w;\n        float4 _728 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _682;\n        float2 param_13 = _686;\n        float4 param_14 = param_6;\n        float param_15 = _649_fa_vt[0].w;\n        float4 _739 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _728.xy, _728.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _739.xy, _739.zw), param_7.xxxx);\n        if (_649_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _649_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_19 = _649_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _798 = fa_tex_fix(param_21, param_22);\n    float4 _1949 = base_t;\n    _1949.x = _798.x;\n    _1949.y = _798.y;\n    _1949.z = _798.z;\n    base_t = _1949;\n    float4 _813 = (_1949 * _649_fa_base_color) * i.vertex_color;\n    float3 _1881 = i.world_normal;\n    float2 _1904 = 0.0f.xx;\n    if (_649_fa_maps.z > 0.5f)\n    {\n        float2 _835 = ddx(i.uv);\n        float2 _839 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_649_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _649_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _835;\n            float2 param_26 = _839;\n            float param_27 = _649_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _835;\n            float2 param_32 = _839;\n            float4 param_33 = param_28;\n            float param_34 = _649_fa_vt[1].w;\n            float4 _878 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _835;\n            float2 param_36 = _839;\n            float4 param_37 = param_29;\n            float param_38 = _649_fa_vt[1].w;\n            float4 _889 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _878.xy, _878.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _889.xy, _889.zw), param_30.xxxx);\n            if (_649_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _649_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n        }\n        float param_42 = _649_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _948 = fa_tex_fix(param_44, param_45);\n        float3 m = (_948 * 2.0f) - 1.0f.xxx;\n        bool _955 = _649_fa_layers_f.w > 0.5f;\n        bool _962;\n        if (_955)\n        {\n            _962 = _649_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _962 = _955;\n        }\n        if (_962)\n        {\n            _1904 = m.xy;\n        }\n        else\n        {\n            float3 _971 = m;\n            float2 _973 = _971.xy * _649_fa_maps.x;\n            float3 _1958 = _971;\n            _1958.x = _973.x;\n            _1958.y = _973.y;\n            m = _1958;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1958;\n            _1881 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _987 = ddx(i.uv);\n    float2 _991 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_649_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _649_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _987;\n        float2 param_51 = _991;\n        float param_52 = _649_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _987;\n        float2 param_57 = _991;\n        float4 param_58 = param_53;\n        float param_59 = _649_fa_vt[2].w;\n        float4 _1030 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _987;\n        float2 param_61 = _991;\n        float4 param_62 = param_54;\n        float param_63 = _649_fa_vt[2].w;\n        float4 _1041 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1030.xy, _1030.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1041.xy, _1041.zw), param_55.xxxx);\n        if (_649_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _649_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_67 = _649_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1099 = fa_tex_fix(param_69, param_70);\n    float4 _1962 = mrt;\n    _1962.x = _1099.x;\n    _1962.y = _1099.y;\n    _1962.z = _1099.z;\n    mrt = _1962;\n    float2 _1125 = ddx(i.uv);\n    float2 _1129 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_649_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _649_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1125;\n        float2 param_74 = _1129;\n        float param_75 = _649_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1125;\n        float2 param_80 = _1129;\n        float4 param_81 = param_76;\n        float param_82 = _649_fa_vt[3].w;\n        float4 _1168 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1125;\n        float2 param_84 = _1129;\n        float4 param_85 = param_77;\n        float param_86 = _649_fa_vt[3].w;\n        float4 _1179 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1168.xy, _1168.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1179.xy, _1179.zw), param_78.xxxx);\n        if (_649_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _649_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_90 = _649_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1239 = fa_tex_fix(param_92, param_93);\n    float2 _1251 = ddx(i.uv);\n    float2 _1255 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_649_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _649_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1251;\n        float2 param_97 = _1255;\n        float param_98 = _649_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1251;\n        float2 param_103 = _1255;\n        float4 param_104 = param_99;\n        float param_105 = _649_fa_vt[4].w;\n        float4 _1294 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1251;\n        float2 param_107 = _1255;\n        float4 param_108 = param_100;\n        float param_109 = _649_fa_vt[4].w;\n        float4 _1305 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1294.xy, _1294.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1305.xy, _1305.zw), param_101.xxxx);\n        if (_649_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _649_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_113 = _649_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1369 = fa_tex_fix(param_115, param_116);\n    float _1886 = _649_fa_layers_a.x;\n    float _1887 = _649_fa_layers_a.y;\n    float _1890 = _649_fa_layers_a.z;\n    float _1889 = _649_fa_layers_b.w;\n    float _1892 = _649_fa_layers_c.x;\n    if (_649_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_649_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1886 *= _1239.y;\n            _1887 *= _1239.z;\n            _1889 *= occ_t.w;\n        }\n        if (_649_fa_layers_c.z > 1.5f)\n        {\n            _1890 *= mrt.x;\n            _1892 *= mrt.w;\n        }\n    }\n    Surface _1931 = { _813.xyz, _813.w, _1881, clamp(_649_fa_pbr.x * _1099.z, 0.0f, 1.0f), clamp(_649_fa_pbr.y * _1099.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_649_fa_maps.y * (_1239.x - 1.0f)), _649_fa_emissive.xyz + (_649_fa_model_emissive.xyz * _1369), _1886, _1887, _649_fa_layers_b.xyz, _1889, _1890, _649_fa_layers_a.w, _1892, _649_fa_layers_c.y, _649_fa_layers_d.xyz, _649_fa_tr_a.x, _649_fa_tr_a.y, _649_fa_tr_b.xyz, _649_fa_tr_a.z, _649_fa_layers_e.x, _649_fa_layers_e.y, _649_fa_layers_e.z, _649_fa_layers_f.xyz, _649_fa_layers_e.w, _1904 };\n    return _1931;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1752 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1752 = -_1752;\n    }\n    float2 param = fa_uv;\n    float2 _1537 = fa_retro_uv(param);\n    bool _1545 = _649_fa_stereo_px.x > 0.0f;\n    bool _1553;\n    if (_1545)\n    {\n        _1553 = gl_FragCoord.x >= _649_fa_stereo_px.x;\n    }\n    else\n    {\n        _1553 = _1545;\n    }\n    float4 _1554;\n    if (_1553)\n    {\n        _1554 = _649_fa_camera_pos_r;\n    }\n    else\n    {\n        _1554 = _649_fa_camera_pos;\n    }\n    float3 _1567 = normalize(_1554.xyz - fa_world_pos);\n    SurfaceInput _1765 = { fa_world_pos, _1752, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing };\n    SurfaceInput param_1 = _1765;\n    SurfaceInput _1773 = { fa_world_pos, _1752, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing };\n    SurfaceInput param_2 = _1773;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1582 = normalize(param_3.normal);\n    float3 _1597 = normalize(float3(dot(fa_pre_r0, _1582), dot(fa_pre_r1, _1582), dot(fa_pre_r2, _1582)));\n    float _1609 = _1597.z;\n    float2 e = _1597.xy / ((abs(_1597.x) + abs(_1597.y)) + abs(_1609)).xx;\n    if (_1609 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1652 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1659;\n    if (_1652)\n    {\n        _1659 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
