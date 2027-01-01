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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _1030_fa_camera_pos : packoffset(c0);\n    float4 _1030_fa_ambient : packoffset(c1);\n    float4 _1030_fa_base_color : packoffset(c2);\n    float4 _1030_fa_emissive : packoffset(c3);\n    float4 _1030_fa_model_emissive : packoffset(c4);\n    float4 _1030_fa_pbr : packoffset(c5);\n    float4 _1030_fa_maps : packoffset(c6);\n    float4 _1030_fa_fog : packoffset(c7);\n    float4 _1030_fa_fog_b : packoffset(c8);\n    float4 _1030_fa_fog_c : packoffset(c9);\n    float4 _1030_fa_counts : packoffset(c10);\n    float4 _1030_fa_env_sky : packoffset(c11);\n    float4 _1030_fa_env_horizon : packoffset(c12);\n    float4 _1030_fa_time : packoffset(c13);\n    float4 _1030_fa_cl_vpx : packoffset(c14);\n    float4 _1030_fa_cl_vpy : packoffset(c15);\n    float4 _1030_fa_cl_vpw : packoffset(c16);\n    float4 _1030_fa_cl_fwd : packoffset(c17);\n    float4 _1030_fa_cl_grid : packoffset(c18);\n    float4 _1030_fa_cl_info : packoffset(c19);\n    float4 _1030_fa_layers_a : packoffset(c20);\n    float4 _1030_fa_layers_b : packoffset(c21);\n    float4 _1030_fa_layers_c : packoffset(c22);\n    float4 _1030_fa_layers_d : packoffset(c23);\n    float4 _1030_fa_ct_a : packoffset(c24);\n    float4 _1030_fa_ct_b : packoffset(c25);\n    float4 _1030_fa_ct_vpx : packoffset(c26);\n    float4 _1030_fa_ct_vpy : packoffset(c27);\n    float4 _1030_fa_ct_vpw : packoffset(c28);\n    float4 _1030_fa_ct_fwd : packoffset(c29);\n    float4 _1030_fa_tr_a : packoffset(c30);\n    float4 _1030_fa_tr_b : packoffset(c31);\n    float4 _1030_fa_probe_sh[9] : packoffset(c32);\n    float4 _1030_fa_atlas : packoffset(c41);\n    float4 _1030_fa_rpa_tile : packoffset(c42);\n    float4 _1030_fa_rpa_pos : packoffset(c43);\n    float4 _1030_fa_rpa_bx : packoffset(c44);\n    float4 _1030_fa_rpa_by : packoffset(c45);\n    float4 _1030_fa_rpa_bz : packoffset(c46);\n    float4 _1030_fa_rpb_tile : packoffset(c47);\n    float4 _1030_fa_rpb_pos : packoffset(c48);\n    float4 _1030_fa_rpb_bx : packoffset(c49);\n    float4 _1030_fa_rpb_by : packoffset(c50);\n    float4 _1030_fa_rpb_bz : packoffset(c51);\n    float4 _1030_fa_gi : packoffset(c52);\n    float4 _1030_fa_gi_px : packoffset(c53);\n    float4 _1030_fa_pv : packoffset(c54);\n    float4 _1030_fa_retro : packoffset(c55);\n    float4 _1030_fa_retro_b : packoffset(c56);\n    float4 _1030_fa_layers_e : packoffset(c57);\n    float4 _1030_fa_layers_f : packoffset(c58);\n    float4 _1030_fa_leaf_a : packoffset(c59);\n    float4 _1030_fa_leaf_b : packoffset(c60);\n    float4 _1030_fa_weather : packoffset(c61);\n    float4 _1030_fa_weather2 : packoffset(c62);\n    float4 _1030_fa_vt[5] : packoffset(c63);\n    float4 _1030_fa_weather3 : packoffset(c68);\n    float4 _1030_fa_weather4 : packoffset(c69);\n    float4 _1030_fa_camera_pos_r : packoffset(c70);\n    float4 _1030_fa_stereo_px : packoffset(c71);\n    float4 _1030_fa_fg0 : packoffset(c72);\n    float4 _1030_fa_fg1 : packoffset(c73);\n    float4 _1030_fa_fg_rect : packoffset(c74);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2820_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2820_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2820_fa_shadow_info[4] : packoffset(c20);\n    float4 _2820_fa_shadow_split : packoffset(c24);\n    float4 _2820_fa_shadow_cfg : packoffset(c25);\n    float4 _2820_fa_shadow_bias : packoffset(c26);\n    float4 _2820_fa_shadow_eye : packoffset(c27);\n    float4 _2820_fa_shadow_fwd : packoffset(c28);\n    float4 _2820_fa_shadow_lcfg : packoffset(c29);\n    float4 _2820_fa_vsm_win[12] : packoffset(c30);\n    float4 _2820_fa_vsm_ax : packoffset(c42);\n    float4 _2820_fa_vsm_ay : packoffset(c43);\n    float4 _2820_fa_vsm_az : packoffset(c44);\n    float4 _2820_fa_vsm_sel : packoffset(c45);\n    float4 _2820_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_screen_tex : register(t11);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_tex : register(t7);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7255;\n    if (_1030_fa_retro_b.z > 0.5f)\n    {\n        _7255 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7255 = uv;\n    }\n    return _7255;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _2083 = _1030_fa_cl_info.x < 0.0f;\n    bool _2090;\n    if (!_2083)\n    {\n        _2090 = _1030_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _2090 = _2083;\n    }\n    bool _2098;\n    if (!_2090)\n    {\n        _2098 = _1030_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _2098 = _2090;\n    }\n    bool _2105;\n    if (!_2098)\n    {\n        _2105 = _1030_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _2105 = _2098;\n    }\n    bool _2112;\n    if (!_2105)\n    {\n        _2112 = _1030_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _2112 = _2105;\n    }\n    if (_2112)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _2121 = float4(world_pos, 1.0f);\n    float _2127 = dot(_1030_fa_cl_vpw, _2121);\n    if (!(_2127 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2149 = float2(dot(_1030_fa_cl_vpx, _2121), dot(_1030_fa_cl_vpy, _2121)) / _2127.xx;\n    int _2153 = int(_1030_fa_cl_grid.x);\n    int _2157 = int(_1030_fa_cl_grid.y);\n    int param = (int(_1030_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_1030_fa_cl_fwd.xyz, world_pos) + _1030_fa_cl_fwd.w, _1030_fa_cl_grid.w) / _1030_fa_cl_grid.w) * _1030_fa_cl_grid.z)), 0, int(_1030_fa_cl_info.y) - 1) * _2157) + clamp(int(floor(((_2149.y * 0.5f) + 0.5f) * _1030_fa_cl_grid.y)), 0, _2157 - 1)) * _2153)) + clamp(int(floor(((_2149.x * 0.5f) + 0.5f) * _1030_fa_cl_grid.x)), 0, _2153 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2233 = fa_cluster_texel(param);\n    return int2(int(_2233.x), int(_2233.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6567 = dot(_1030_fa_ct_fwd.xyz, world_pos) + _1030_fa_ct_fwd.w;\n    float _6570 = fwidth(_6567);\n    bool _6573 = _1030_fa_ct_b.y > 0.5f;\n    bool _6580;\n    if (!_6573)\n    {\n        _6580 = _1030_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6580 = _6573;\n    }\n    if (_6580)\n    {\n        fa_rt_slope = min(1.5f * _6570, 0.100000001490116119384765625f * _6567);\n    }\n    fa_cl_ndir = int(_1030_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6595 = fa_cluster_lookup(param);\n    fa_cl_slot = _6595.x;\n    fa_cl_local = _6595.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6833;\n    if (info.x < 0.0f)\n    {\n        _6833 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6833 = info.x;\n    }\n    int _6844 = int(_6833);\n    int param = _6844 + (level >> 1);\n    float4 _6851 = fa_vt_texel(param);\n    float2 _6856;\n    if ((level & 1) == 0)\n    {\n        _6856 = _6851.xy;\n    }\n    else\n    {\n        _6856 = _6851.zw;\n    }\n    float2 _6874 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6877 = frac(uv);\n    float2 _6891 = min(floor((_6877 * _6874) * 0.0078125f.xx), ceil(_6874 * 0.0078125f.xx) - 1.0f.xx);\n    int _6907 = (int(_6856.x) + (int(_6891.y) * int(_6856.y))) + int(_6891.x);\n    int param_1 = (_6844 + 8) + (_6907 >> 2);\n    float4 _6915 = fa_vt_texel(param_1);\n    int _6918 = _6907 & 3;\n    float _6922;\n    if (_6918 == 0)\n    {\n        _6922 = _6915.x;\n    }\n    else\n    {\n        float _6930;\n        if (_6918 == 1)\n        {\n            _6930 = _6915.y;\n        }\n        else\n        {\n            float _6938;\n            if (_6918 == 2)\n            {\n                _6938 = _6915.z;\n            }\n            else\n            {\n                _6938 = _6915.w;\n            }\n            _6930 = _6938;\n        }\n        _6922 = _6930;\n    }\n    float _6952 = max(_6922 - 1.0f, 0.0f);\n    float _6956 = floor(_6952 * 0.000244140625f);\n    float _6961 = _6952 - (_6956 * 4096.0f);\n    float _6965 = floor(_6961 * 0.015625f);\n    float2 _6981 = max(floor(info.yz * exp2(-_6956)), 1.0f.xx);\n    return float4((((float2(_6961 - (_6965 * 64.0f), _6965) * 136.0f) + 4.0f.xx) + clamp((_6877 * _6981) - (min(floor(_6891 * exp2(float(level) - _6956)), ceil(_6981 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6981 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _7034 = dx * info.yz;\n    float2 _7039 = dy * info.yz;\n    float _7043 = dot(_7034, _7034);\n    float _7047 = dot(_7039, _7039);\n    float _7068 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _7077 = clamp((0.5f * log2(max(max(min(_7043, _7047), max(_7043, _7047) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _7068);\n    float _7080 = floor(_7077);\n    weight = _7077 - _7080;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7080);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_7080 + 1.0f, _7068));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _7107 = dx * tap.zw;\n    float2 _7112 = dy * tap.zw;\n    float _7120 = max(length(_7107), length(_7112)) * side;\n    float _7124;\n    if (_7120 > 4.0f)\n    {\n        _7124 = 4.0f / _7120;\n    }\n    else\n    {\n        _7124 = 1.0f;\n    }\n    return float4(_7107 * _7124, _7112 * _7124);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _7166 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _7172 = min(_7166, 128.0f.xx - _7166);\n    float3 _7186 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _7194 = (min(_7172.x, _7172.y) < 2.0f).xxx;\n    return float4(float3(_7194.x ? 0.0f.xxx.x : _7186.x, _7194.y ? 0.0f.xxx.y : _7186.y, _7194.z ? 0.0f.xxx.z : _7186.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7239 = fa_linear_to_srgb(param);\n        c = _7239;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7247 = fa_srgb_to_linear(param_1);\n            c = _7247;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _842;\n    if (i.front_facing)\n    {\n        _842 = i.world_normal;\n    }\n    else\n    {\n        _842 = -i.world_normal;\n    }\n    float3 _865 = normalize(i.world_tangent.xyz - (_842 * dot(_842, i.world_tangent.xyz)));\n    float3 _888 = normalize(((_865 * m.x) + ((cross(_842, _865) * i.world_tangent.w) * m.y)) + (_842 * m.z));\n    float3 _891;\n    if (i.front_facing)\n    {\n        _891 = _888;\n    }\n    else\n    {\n        _891 = -_888;\n    }\n    return _891;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _7384 = ddx(i.uv);\n    float2 _7388 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_1030_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _1030_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _7384;\n        float2 param_3 = _7388;\n        float param_4 = _1030_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _7384;\n        float2 param_9 = _7388;\n        float4 param_10 = param_5;\n        float param_11 = _1030_fa_vt[0].w;\n        float4 _7428 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _7384;\n        float2 param_13 = _7388;\n        float4 param_14 = param_6;\n        float param_15 = _1030_fa_vt[0].w;\n        float4 _7439 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _7428.xy, _7428.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _7439.xy, _7439.zw), param_7.xxxx);\n        if (_1030_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _1030_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _1030_fa_env_horizon.w);\n    }\n    float param_19 = _1030_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7498 = fa_tex_fix(param_21, param_22);\n    float4 _12909 = base_t;\n    _12909.x = _7498.x;\n    _12909.y = _7498.y;\n    _12909.z = _7498.z;\n    base_t = _12909;\n    float4 _7512 = (_12909 * _1030_fa_base_color) * i.vertex_color;\n    float3 _12616 = i.world_normal;\n    float2 _12639 = 0.0f.xx;\n    if (_1030_fa_maps.z > 0.5f)\n    {\n        float2 _7532 = ddx(i.uv);\n        float2 _7536 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_1030_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _1030_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7532;\n            float2 param_26 = _7536;\n            float param_27 = _1030_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _7532;\n            float2 param_32 = _7536;\n            float4 param_33 = param_28;\n            float param_34 = _1030_fa_vt[1].w;\n            float4 _7575 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7532;\n            float2 param_36 = _7536;\n            float4 param_37 = param_29;\n            float param_38 = _1030_fa_vt[1].w;\n            float4 _7586 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _7575.xy, _7575.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7586.xy, _7586.zw), param_30.xxxx);\n            if (_1030_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _1030_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _1030_fa_env_horizon.w);\n        }\n        float param_42 = _1030_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7645 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7645 * 2.0f) - 1.0f.xxx;\n        bool _7652 = _1030_fa_layers_f.w > 0.5f;\n        bool _7659;\n        if (_7652)\n        {\n            _7659 = _1030_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7659 = _7652;\n        }\n        if (_7659)\n        {\n            _12639 = m.xy;\n        }\n        else\n        {\n            float3 _7668 = m;\n            float2 _7670 = _7668.xy * _1030_fa_maps.x;\n            float3 _12918 = _7668;\n            _12918.x = _7670.x;\n            _12918.y = _7670.y;\n            m = _12918;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12918;\n            _12616 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7684 = ddx(i.uv);\n    float2 _7688 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_1030_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _1030_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7684;\n        float2 param_51 = _7688;\n        float param_52 = _1030_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7684;\n        float2 param_57 = _7688;\n        float4 param_58 = param_53;\n        float param_59 = _1030_fa_vt[2].w;\n        float4 _7727 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7684;\n        float2 param_61 = _7688;\n        float4 param_62 = param_54;\n        float param_63 = _1030_fa_vt[2].w;\n        float4 _7738 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7727.xy, _7727.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7738.xy, _7738.zw), param_55.xxxx);\n        if (_1030_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _1030_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _1030_fa_env_horizon.w);\n    }\n    float param_67 = _1030_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7796 = fa_tex_fix(param_69, param_70);\n    float4 _12922 = mrt;\n    _12922.x = _7796.x;\n    _12922.y = _7796.y;\n    _12922.z = _7796.z;\n    mrt = _12922;\n    float2 _7820 = ddx(i.uv);\n    float2 _7824 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_1030_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _1030_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7820;\n        float2 param_74 = _7824;\n        float param_75 = _1030_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7820;\n        float2 param_80 = _7824;\n        float4 param_81 = param_76;\n        float param_82 = _1030_fa_vt[3].w;\n        float4 _7863 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7820;\n        float2 param_84 = _7824;\n        float4 param_85 = param_77;\n        float param_86 = _1030_fa_vt[3].w;\n        float4 _7874 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7863.xy, _7863.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7874.xy, _7874.zw), param_78.xxxx);\n        if (_1030_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _1030_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _1030_fa_env_horizon.w);\n    }\n    float param_90 = _1030_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7933 = fa_tex_fix(param_92, param_93);\n    float2 _7945 = ddx(i.uv);\n    float2 _7949 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_1030_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _1030_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7945;\n        float2 param_97 = _7949;\n        float param_98 = _1030_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7945;\n        float2 param_103 = _7949;\n        float4 param_104 = param_99;\n        float param_105 = _1030_fa_vt[4].w;\n        float4 _7988 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7945;\n        float2 param_107 = _7949;\n        float4 param_108 = param_100;\n        float param_109 = _1030_fa_vt[4].w;\n        float4 _7999 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7988.xy, _7988.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7999.xy, _7999.zw), param_101.xxxx);\n        if (_1030_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _1030_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _1030_fa_env_horizon.w);\n    }\n    if (_1030_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _1030_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8069 = fa_tex_fix(param_115, param_116);\n    float _12621 = _1030_fa_layers_a.x;\n    float _12622 = _1030_fa_layers_a.y;\n    float _12625 = _1030_fa_layers_a.z;\n    float _12624 = _1030_fa_layers_b.w;\n    float _12627 = _1030_fa_layers_c.x;\n    if (_1030_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_1030_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12621 *= _7933.y;\n            _12622 *= _7933.z;\n            _12624 *= occ_t.w;\n        }\n        if (_1030_fa_layers_c.z > 1.5f)\n        {\n            _12625 *= mrt.x;\n            _12627 *= mrt.w;\n        }\n    }\n    Surface _12666 = { _7512.xyz, _7512.w, _12616, clamp(_1030_fa_pbr.x * _7796.z, 0.0f, 1.0f), clamp(_1030_fa_pbr.y * _7796.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_1030_fa_maps.y * (_7933.x - 1.0f)), _1030_fa_emissive.xyz + (_1030_fa_model_emissive.xyz * _8069), _12621, _12622, _1030_fa_layers_b.xyz, _12624, _12625, _1030_fa_layers_a.w, _12627, _1030_fa_layers_c.y, _1030_fa_layers_d.xyz, _1030_fa_tr_a.x, _1030_fa_tr_a.y, _1030_fa_tr_b.xyz, _1030_fa_tr_a.z, _1030_fa_layers_e.x, _1030_fa_layers_e.y, _1030_fa_layers_e.z, _1030_fa_layers_f.xyz, _1030_fa_layers_e.w, _12639 };\n    return _12666;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _10940 = fa_light_texel(param);\n    float2 _10945;\n    if ((level & 1) == 0)\n    {\n        _10945 = _10940.xy;\n    }\n    else\n    {\n        _10945 = _10940.zw;\n    }\n    float2 _10963 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10977 = min(floor((uv * _10963) * 0.0078125f.xx), ceil(_10963 * 0.0078125f.xx) - 1.0f.xx);\n    int _10993 = (int(_10945.x) + (int(_10977.y) * int(_10945.y))) + int(_10977.x);\n    int param_1 = (base_levels + 8) + (_10993 >> 2);\n    float4 _11001 = fa_light_texel(param_1);\n    int _11004 = _10993 & 3;\n    float _11008;\n    if (_11004 == 0)\n    {\n        _11008 = _11001.x;\n    }\n    else\n    {\n        float _11016;\n        if (_11004 == 1)\n        {\n            _11016 = _11001.y;\n        }\n        else\n        {\n            float _11024;\n            if (_11004 == 2)\n            {\n                _11024 = _11001.z;\n            }\n            else\n            {\n                _11024 = _11001.w;\n            }\n            _11016 = _11024;\n        }\n        _11008 = _11016;\n    }\n    float _11038 = max(_11008 - 1.0f, 0.0f);\n    float _11042 = floor(_11038 * 0.000244140625f);\n    float _11047 = _11038 - (_11042 * 4096.0f);\n    float _11051 = floor(_11047 * 0.015625f);\n    float2 _11067 = max(floor(g0.yz * exp2(-_11042)), 1.0f.xx);\n    return float4(((float2(_11047 - (_11051 * 64.0f), _11051) * 136.0f) + 4.0f.xx) + clamp((uv * _11067) - (min(floor(_10977 * exp2(float(level) - _11042)), ceil(_11067 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _11067);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _11114 = int(_1030_fa_retro_b.w + 0.5f);\n    int param = _11114 - 1;\n    float4 _11119 = fa_light_texel(param);\n    int param_1 = _11114;\n    float4 _11124 = fa_light_texel(param_1);\n    int param_2 = _11114 + 1;\n    float4 _11129 = fa_light_texel(param_2);\n    int param_3 = _11114 + 2;\n    float4 _11134 = fa_light_texel(param_3);\n    int param_4 = _11114 + 3;\n    float4 _11139 = fa_light_texel(param_4);\n    int param_5 = _11114 + 4;\n    float4 _11144 = fa_light_texel(param_5);\n    float4 _11150 = float4(world, 1.0f);\n    float _11157 = dot(_11124, _11150);\n    float3 _11164 = ddx(world);\n    float3 _11167 = ddy(world);\n    float2 _11172 = _11139.xy;\n    float2 _11175 = (float3(dot(_11119, _11150), _11157, dot(_11129, _11150)).xz * _11172) + 0.5f.xx;\n    bool _11179 = any(bool2(_11175.x < 0.0f.xx.x, _11175.y < 0.0f.xx.y));\n    bool _11186;\n    if (!_11179)\n    {\n        _11186 = any(bool2(_11175.x > 1.0f.xx.x, _11175.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _11186 = _11179;\n    }\n    if (_11186)\n    {\n        return;\n    }\n    float3 _11192 = _11119.xyz;\n    float3 _11196 = _11129.xyz;\n    float2 _11204 = _11134.yz;\n    float2 _11205 = (float2(dot(_11192, _11164), dot(_11196, _11164)) * _11172) * _11204;\n    float2 _11221 = (float2(dot(_11192, _11167), dot(_11196, _11167)) * _11172) * _11204;\n    float _11225 = dot(_11205, _11205);\n    float _11229 = dot(_11221, _11221);\n    float4 param_6 = _11134;\n    int param_7 = int(_11134.x + 0.5f);\n    float2 param_8 = _11175;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_11225, _11229), max(_11225, _11229) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _11139.z - 1.0f));\n    float4 _11262 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _11267 = _11262.xy - 0.5f.xx;\n    float2 _11270 = floor(_11267);\n    int2 _11271 = int2(_11270);\n    float2 _11282 = _11267 - _11270;\n    float4 _11289 = fa_emissive_tex.Load(int3(_11271, 0));\n    float4 _11297 = fa_emissive_tex.Load(int3(_11271 + int2(1, 0), 0));\n    float4 _11305 = fa_emissive_tex.Load(int3(_11271 + int2(0, 1), 0));\n    float4 _11313 = fa_emissive_tex.Load(int3(_11271 + int2(1, 1), 0));\n    int2 _11320 = _11271 + int2(int(_11134.w + 0.5f), 0);\n    float4 _11322 = fa_emissive_tex.Load(int3(_11320, 0));\n    float4 _11332 = fa_emissive_tex.Load(int3(_11320 + int2(1, 0), 0));\n    float4 _11342 = fa_emissive_tex.Load(int3(_11320 + int2(0, 1), 0));\n    float4 _11352 = fa_emissive_tex.Load(int3(_11320 + int2(1, 1), 0));\n    float _11363 = ((_11289.w * 65280.0f) + (_11322.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11372 = ((_11297.w * 65280.0f) + (_11332.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11381 = ((_11305.w * 65280.0f) + (_11342.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11390 = ((_11313.w * 65280.0f) + (_11352.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11397 = _11282.x;\n    float _11405 = _11282.y;\n    float _11408 = _11144.y;\n    float _11423 = 1.0f - smoothstep(0.0f, _1030_fa_leaf_b.w, (_11157 - (_11144.x + (lerp(lerp(_11363, _11372, _11397), lerp(_11381, _11390, _11397), _11405) * _11408))) * _11144.z);\n    if (_11423 <= 0.0f)\n    {\n        return;\n    }\n    float4 _11434 = _11397.xxxx;\n    float4 _11444 = _11405.xxxx;\n    float4 _11445 = lerp(lerp(_11289, _11297, _11434), lerp(_11305, _11313, _11434), _11444);\n    float4 _11462 = lerp(lerp(_11322, _11332, _11434), lerp(_11342, _11352, _11434), _11444);\n    float2 _11472 = 1.0f.xx / max(_11172 * _11262.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _11510 = (_11462.xy * 2.0f) - 1.0f.xx;\n    float3 _11530 = (normalize(float3(-((lerp(_11372 - _11363, _11390 - _11381, _11405) * _11408) / _11472.x), 1.0f, -((lerp(_11381 - _11363, _11390 - _11372, _11397) * _11408) / _11472.y))) * sqrt(max(1.0f - dot(_11510, _11510), 0.0f))) + float3(_11510.x, 0.0f, _11510.y);\n    float3 _11555;\n    if (_11139.w > 0.5f)\n    {\n        float3 param_10 = _11445.xyz;\n        float param_11 = 1.0f;\n        float3 _11562 = fa_tex_fix(param_10, param_11);\n        _11555 = _11562;\n    }\n    else\n    {\n        _11555 = _11445.xyz;\n    }\n    float3 _11568 = _11423.xxx;\n    s.albedo = lerp(s.albedo, _11555, _11568);\n    s.normal = normalize(lerp(s.normal, normalize(((_11192 * _11530.x) + (_11124.xyz * _11530.y)) + (_11196 * _11530.z)), _11568));\n    s.roughness = lerp(s.roughness, _11462.z, _11423);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2313 = rect.zw - rect.xy;\n    float2 _2317 = _2313 * atlas;\n    float2 _2321 = ddx * _2317;\n    float2 _2325 = ddy * _2317;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2313), clamp(0.5f * log2(max(max(dot(_2321, _2321), dot(_2325, _2325)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2358 = _1030_fa_counts.y < 0.5f;\n    bool _2365;\n    if (!_2358)\n    {\n        _2365 = _1030_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2365 = _2358;\n    }\n    if (_2365)\n    {\n        return;\n    }\n    float3 _2371 = ddx(world_pos);\n    float3 _2374 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2378 = fa_cluster_texel(param);\n    int _2382 = int(_2378.w);\n    if (_2382 < 1)\n    {\n        return;\n    }\n    int _2392 = int(_1030_fa_counts.y + 0.5f);\n    int param_1 = _2392;\n    float4 _2396 = fa_light_texel(param_1);\n    float2 _2399 = _2396.yz;\n    int _2403 = int(_2396.w);\n    int param_2 = _2392 + 1;\n    float4 _2408 = fa_light_texel(param_2);\n    float _2409 = _2408.x;\n    int _2415 = int(_1030_fa_counts.w + 0.5f) - 1;\n    int _2419 = int(_2378.z);\n    float3 _2684;\n    for (int k = 0; k < _2382; k++)\n    {\n        int _2432 = _2419 + k;\n        int param_3 = _2403 + (_2432 >> 2);\n        int _2449 = (_2392 + 2) + (int(fa_light_texel(param_3)[_2432 & 3]) * 7);\n        int param_4 = _2449 + 6;\n        float4 _2454 = fa_light_texel(param_4);\n        if (((int(_2454.w + 0.5f) >> _2415) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2449;\n        float4 _2469 = fa_light_texel(param_5);\n        int param_6 = _2449 + 1;\n        float4 _2474 = fa_light_texel(param_6);\n        int param_7 = _2449 + 2;\n        float4 _2479 = fa_light_texel(param_7);\n        float3 _2482 = _2469.xyz;\n        float _2487 = dot(_2482, world_pos) + _2469.w;\n        float3 _2489 = _2474.xyz;\n        float _2494 = dot(_2489, world_pos) + _2474.w;\n        float3 _2496 = _2479.xyz;\n        float _2501 = dot(_2496, world_pos) + _2479.w;\n        bool _2506 = abs(_2487) > 0.5f;\n        bool _2514;\n        if (!_2506)\n        {\n            _2514 = abs(_2494) > 0.5f;\n        }\n        else\n        {\n            _2514 = _2506;\n        }\n        bool _2522;\n        if (!_2514)\n        {\n            _2522 = abs(_2501) > 0.5f;\n        }\n        else\n        {\n            _2522 = _2514;\n        }\n        if (_2522)\n        {\n            continue;\n        }\n        float _2537 = clamp(dot(geo_normal, normalize(_2496)) * _2454.z, 0.0f, 1.0f);\n        if (_2537 <= 0.0f)\n        {\n            continue;\n        }\n        float _2557 = (clamp((0.5f - abs(_2501)) * 10.0f, 0.0f, 1.0f) * _2537) * _2454.x;\n        float2 _2565 = float2(_2487 + 0.5f, 0.5f - _2494);\n        float2 _2575 = float2(dot(_2482, _2371), dot(_2489, _2371));\n        float2 _2585 = float2(dot(_2482, _2374), dot(_2489, _2374));\n        int param_8 = _2449 + 5;\n        float4 _2590 = fa_light_texel(param_8);\n        int param_9 = _2449 + 3;\n        float4 _2595 = fa_light_texel(param_9);\n        int param_10 = _2449 + 4;\n        float4 _2600 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2590.xyz;\n        bool _2610 = _2595.z > _2595.x;\n        if (_2610)\n        {\n            float4 param_11 = _2595;\n            float2 param_12 = _2565;\n            float2 param_13 = _2399;\n            float2 param_14 = _2575;\n            float2 param_15 = _2585;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2409 > 0.5f) && (_2409 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2636 = fa_dc_to_linear(param_16);\n                float4 _12735 = tx;\n                _12735.x = _2636.x;\n                _12735.y = _2636.y;\n                _12735.z = _2636.z;\n                tx = _12735;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2557 * tex_a) * _2590.w, 0.0f, 1.0f).xxx);\n        if (_2600.z > _2600.x)\n        {\n            float4 param_17 = _2600;\n            float2 param_18 = _2565;\n            float2 param_19 = _2399;\n            float2 param_20 = _2575;\n            float2 param_21 = _2585;\n            float4 _2680 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2409 > 1.5f)\n            {\n                float3 param_22 = _2680.xyz;\n                float3 _2690 = fa_dc_to_srgb(param_22);\n                _2684 = _2690;\n            }\n            else\n            {\n                _2684 = _2680.xyz;\n            }\n            float3 _2699 = (_2684 * 2.0f) - 1.0f.xxx;\n            float2 _2704 = _2699.xy * _2454.y;\n            float3 _2726 = (normalize(_2482) * _2704.x) + (normalize(_2489) * _2704.y);\n            float3 _2729 = normalize(normal);\n            normal = normalize(lerp(_2729, normalize((_2729 * max(_2699.z, 0.0500000007450580596923828125f)) + (_2726 - (_2729 * dot(_2729, _2726)))), clamp(_2557 * (_2610 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8404 = ix < org.x;\n    bool _8413;\n    if (!_8404)\n    {\n        _8413 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8413 = _8404;\n    }\n    bool _8421;\n    if (!_8413)\n    {\n        _8421 = iz < org.y;\n    }\n    else\n    {\n        _8421 = _8413;\n    }\n    bool _8430;\n    if (!_8421)\n    {\n        _8430 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8430 = _8421;\n    }\n    if (_8430)\n    {\n        return 0.0f;\n    }\n    int _8440 = ((ix & 31) * 32) + (iz & 31);\n    int _8445 = base + (_8440 >> 2);\n    float4 _8456 = fa_light_tex.Load(int3(int2(_8445 & 1023, _8445 >> 10), 0));\n    int _8459 = _8440 & 3;\n    float _8463;\n    if (_8459 == 0)\n    {\n        _8463 = _8456.x;\n    }\n    else\n    {\n        float _8471;\n        if (_8459 == 1)\n        {\n            _8471 = _8456.y;\n        }\n        else\n        {\n            float _8479;\n            if (_8459 == 2)\n            {\n                _8479 = _8456.z;\n            }\n            else\n            {\n                _8479 = _8456.w;\n            }\n            _8471 = _8479;\n        }\n        _8463 = _8471;\n    }\n    return float(y < (_8463 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_1030_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8509 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8514 = _8509.xz - 0.5f.xx;\n    float2 _8517 = floor(_8514);\n    float2 _8521 = _8514 - _8517;\n    int _8525 = int(_8517.x);\n    int _8529 = int(_8517.y);\n    int _8533 = int(_1030_fa_weather3.x);\n    int2 _8541 = int2(int(_1030_fa_weather3.y), int(_1030_fa_weather3.z));\n    int param = _8525;\n    int param_1 = _8529;\n    float _8549 = _8509.y;\n    float param_2 = _8549;\n    int param_3 = _8533;\n    int2 param_4 = _8541;\n    int _8557 = _8525 + 1;\n    int param_5 = _8557;\n    int param_6 = _8529;\n    float param_7 = _8549;\n    int param_8 = _8533;\n    int2 param_9 = _8541;\n    int _8571 = _8529 + 1;\n    int param_10 = _8525;\n    int param_11 = _8571;\n    float param_12 = _8549;\n    int param_13 = _8533;\n    int2 param_14 = _8541;\n    int param_15 = _8557;\n    int param_16 = _8571;\n    float param_17 = _8549;\n    int param_18 = _8533;\n    int2 param_19 = _8541;\n    float _8601 = _8521.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8601), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8601), _8521.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _1030_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8191 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8201 = _8191 + dot(_8191, _8191.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8201.x + _8201.y) * _8201.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8215 = floor(p);\n    float2 _8218 = frac(p);\n    float2 _8226 = (_8218 * _8218) * (3.0f.xx - (_8218 * 2.0f));\n    float2 _8231 = mod(_8215, period.xx);\n    float2 _8238 = mod(_8215 + 1.0f.xx, period.xx);\n    float2 param = _8231;\n    float2 param_1 = float2(_8238.x, _8231.y);\n    float _8250 = _8226.x;\n    float2 param_2 = float2(_8231.x, _8238.y);\n    float2 param_3 = _8238;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8250), lerp(fa_hash21(param_2), fa_hash21(param_3), _8250), _8226.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8293 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8293 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8301 = xz * 3.0f;\n    float2 _8307 = mod(floor(_8301), 3840.0f.xx);\n    float2 param = _8307 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8325 = frac(_8301) - 0.5f.xx;\n    float2 param_1 = _8307 + 3.0f.xx;\n    float2 param_2 = _8307 + 29.0f.xx;\n    float2 _8343 = _8325 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8307 + 17.0f.xx;\n    float _8355 = frac((_1030_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8358 = length(_8343);\n    float _8363 = _8358 - (_8355 * 0.3499999940395355224609375f);\n    return (_8343 / max(_8358, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8363 * 70.0f) * (((1.0f - _8355) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8363)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8325.x), abs(_8325.y))))) * _8293);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8617 = clamp(_1030_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8617;\n    float _8621 = clamp(_1030_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8621;\n    float _8625 = clamp(_1030_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8625;\n    if (((_8617 <= 0.0f) && (_8621 <= 0.0f)) && (_8625 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8643 = 1.0f - fa_shelter(param);\n    float _8645 = wet;\n    float _8646 = _8645 * _8643;\n    wet = _8646;\n    float _8648 = snow;\n    float _8649 = _8648 * _8643;\n    snow = _8649;\n    float _8651 = pud;\n    float _8652 = _8651 * _8643;\n    pud = _8652;\n    if (((_8646 <= 0.0f) && (_8649 <= 0.0f)) && (_8652 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8667 = s.normal;\n    float _8671 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8667).y);\n    float _8674 = s.metallic;\n    float _8676 = 1.0f - clamp(_8674, 0.0f, 1.0f);\n    float _8680 = 1.0f - _8671;\n    float _8681 = wet * _8680;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8681) * _8676));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8681);\n    float _8704 = (0.300000011920928955078125f * _8681) * _8676;\n    if (_8704 > s.clearcoat)\n    {\n        s.clearcoat = _8704;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8717;\n    if (pud > 0.0f)\n    {\n        _8717 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8717 = 0.0f;\n    }\n    if (_8717 > 0.0f)\n    {\n        float2 _8735 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8735 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8735 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8768 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8717) * _8680;\n        if (_8768 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8768.xxx);\n            float _8783 = clamp(_1030_fa_weather2.x, 0.0f, 1.0f);\n            if (_8783 > 0.0f)\n            {\n                float2 param_5 = _8735;\n                float param_6 = _8783;\n                float param_7 = fa_footprint;\n                float2 _8795 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8795.x, 0.0f, _8795.y) * _8768);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8768));\n            s.metallic *= (1.0f - _8768);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8768);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8768);\n            s.clearcoat = max(s.clearcoat, _8768);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_1030_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8671 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8680;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8671);\n    s.clearcoat *= _8680;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9503 = float(3 << rootLevel);\n    float span = _9503;\n    float3 _9509 = floor(rel / _9503.xxx);\n    bool _9512 = any(bool3(_9509.x < 0.0f.xxx.x, _9509.y < 0.0f.xxx.y, _9509.z < 0.0f.xxx.z));\n    bool _9520;\n    if (!_9512)\n    {\n        _9520 = any(bool3(_9509.x >= dims.x, _9509.y >= dims.y, _9509.z >= dims.z));\n    }\n    else\n    {\n        _9520 = _9512;\n    }\n    if (_9520)\n    {\n        return 0;\n    }\n    int _9540 = int((_9509.x + (dims.x * (_9509.y + (dims.y * _9509.z)))) + 0.5f);\n    int param = base + (_9540 / 4);\n    int code = int(fa_light_texel(param)[_9540 & 3]);\n    float3 org = _9509 * span;\n    int _9558 = rootLevel + 2;\n    for (int k = 0; (k < _9558) && (code > 0); k++)\n    {\n        float _9571 = span;\n        float _9572 = _9571 * 0.5f;\n        span = _9572;\n        float3 _9574 = org;\n        float3 _9579 = step(_9574 + _9572.xxx, rel);\n        org = _9574 + (_9579 * _9572);\n        int _9597 = int(((_9579.x + (2.0f * _9579.y)) + (4.0f * _9579.z)) + 0.5f);\n        int param_1 = (base + code) + (_9597 / 4);\n        code = int(fa_light_texel(param_1)[_9597 & 3]);\n    }\n    int _9614;\n    if (code < 0)\n    {\n        _9614 = -code;\n    }\n    else\n    {\n        _9614 = 0;\n    }\n    return _9614;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6026_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6026_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5987 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5990 = _5987.x;\n    float _5992 = _5987.z;\n    float2 e = float2(_5990, _5992);\n    if (_5987.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5992)) * ((_5990 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5990)) * ((_5992 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9629 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9637 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9645 = fa_light_texel(param_2);\n    float _9649 = max(_9629.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9657 = (fa_world_pos - _9629.xyz) / _9649.xxx;\n    int _9664 = region + int(_9645.x + 0.5f);\n    int param_3 = _9664;\n    float3 param_4 = _9657;\n    float3 param_5 = _9637.xyz;\n    int param_6 = int(_9637.w + 0.5f);\n    int _9678 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9678 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9692 = _9657 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9696 = _9664 + _9678;\n    int param_7 = _9696;\n    float4 _9698 = fa_light_texel(param_7);\n    bool _9702 = _9698.x < 0.0f;\n    int _9705;\n    if (_9702)\n    {\n        _9705 = min(int(_9698.y + 0.5f), 8);\n    }\n    else\n    {\n        _9705 = 1;\n    }\n    float _9719 = 0.3257350027561187744140625f * n.y;\n    float _9723 = 0.3257350027561187744140625f * n.z;\n    float _9727 = 0.3257350027561187744140625f * n.x;\n    float _9734 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9741 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9750 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9757 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9770 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _9780 = 8 + int(_9645.w);\n    int _9792;\n    float _9948;\n    float _9961;\n    float _9975;\n    for (int i = 0; i < _9705; i++)\n    {\n        if (_9702)\n        {\n            int param_8 = (_9696 + 1) + (i / 4);\n            _9792 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9792 = _9678;\n        }\n        float4 brick = _9698;\n        if (_9702)\n        {\n            int param_9 = _9664 + _9792;\n            brick = fa_light_texel(param_9);\n        }\n        int _9825 = int(brick.x + 0.5f);\n        int _9828 = _9825 & 15;\n        float _9832 = float(1 << _9828);\n        bool _9835 = !_9702;\n        bool _9841;\n        if (_9835)\n        {\n            _9841 = (_9825 & 16) != 0;\n        }\n        else\n        {\n            _9841 = _9835;\n        }\n        bool _9845 = (_9825 & 32) != 0;\n        float3 spot = _9657;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9702)\n        {\n            float3 _9854 = spot;\n            float3 _9863 = clamp(_9854, brick.yzw, brick.yzw + (3.0f * _9832).xxx);\n            float _9870 = 1.0f - (length(_9854 - _9863) / _9832);\n            within = _9870;\n            spot = _9863;\n            if (!(_9870 > 0.0f))\n            {\n                continue;\n            }\n            float _9880 = 1.0f - within;\n            pull = within / max(_9880 * _9880, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9649 * _9832;\n            info.x = float(_9828);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9907 = (spot - brick.yzw) / _9832.xxx;\n        float3 _9910 = floor(_9907);\n        float3 _9911 = clamp(_9910, 0.0f.xxx, 2.0f.xxx);\n        float3 _9916 = clamp(_9907 - _9911, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _9780; k++)\n        {\n            float _9934 = float(k & 1);\n            float _9938 = float((k >> 1) & 1);\n            float _9942 = float((k >> 2) & 1);\n            if (_9934 > 0.5f)\n            {\n                _9948 = _9916.x;\n            }\n            else\n            {\n                _9948 = 1.0f - _9916.x;\n            }\n            if (_9938 > 0.5f)\n            {\n                _9961 = _9916.y;\n            }\n            else\n            {\n                _9961 = 1.0f - _9916.y;\n            }\n            if (_9942 > 0.5f)\n            {\n                _9975 = _9916.z;\n            }\n            else\n            {\n                _9975 = 1.0f - _9916.z;\n            }\n            float w = (_9948 * _9961) * _9975;\n            float3 _9989 = _9911 + float3(_9934, _9938, _9942);\n            int _10002 = int(((_9989.x + (4.0f * _9989.y)) + (16.0f * _9989.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9664 + _9792) + 1) + (_10002 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10022 = int(blocks[_10002 & 3]);\n            if (_10022 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_10022 < 0))\n            {\n                continue;\n            }\n            float2 _10049 = float2(float(_10022 % 102) * 10.0f, 1024.0f + (float(_10022 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9845)\n            {\n                float2 param_11 = _10049 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _10072 = ((_9692 - (brick.yzw + (_9989 * _9832))) * _9649) - moved;\n            float _10075 = length(_10072);\n            if (_10075 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _10084 = _10072 / _10075.xxx;\n                float _10091 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_10084, n)) * 0.5f);\n                w *= (_10091 * _10091);\n                if (!_9841)\n                {\n                    float3 param_12 = _10084;\n                    float2 param_13 = (_10049 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _10112 = fa_gi_fetch(param_13);\n                    float _10119 = min(_10075 / _9645.y, 1.0f);\n                    float _10122 = _10112.x;\n                    if (_10119 > _10122)\n                    {\n                        float _10135 = max(_10112.y - (_10122 * _10122), 0.0f);\n                        float _10140 = _10119 - _10122;\n                        float _10149 = _10135 / max(_10135 + (_10140 * _10140), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_10149 * _10149) * _10149);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _10049 + float2(0.5f, 10.5f);\n            float4 _10169 = fa_gi_fetch(param_14);\n            float2 param_15 = _10049 + float2(1.5f, 10.5f);\n            float4 _10174 = fa_gi_fetch(param_15);\n            float2 param_16 = _10049 + float2(2.5f, 10.5f);\n            float4 _10179 = fa_gi_fetch(param_16);\n            float2 param_17 = _10049 + float2(3.5f, 10.5f);\n            float4 _10184 = fa_gi_fetch(param_17);\n            float2 param_18 = _10049 + float2(4.5f, 10.5f);\n            float4 _10189 = fa_gi_fetch(param_18);\n            float2 param_19 = _10049 + float2(5.5f, 10.5f);\n            float4 _10194 = fa_gi_fetch(param_19);\n            float2 param_20 = _10049 + float2(6.5f, 10.5f);\n            here += ((((((((((_10169.xyz * 0.2820948064327239990234375f) + (float3(_10169.w, _10174.xy) * _9719)) + (float3(_10174.zw, _10179.x) * _9723)) + (_10179.yzw * _9727)) + (_10184.xyz * _9734)) + (float3(_10184.w, _10189.xy) * _9741)) + (float3(_10189.zw, _10194.x) * _9750)) + (_10194.yzw * _9757)) + (fa_gi_fetch(param_20).xyz * _9770)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _10285 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_10285 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_10285 / total));\n        weights += _10285;\n        if (_9835 || (_10285 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9910, 1.0f.xxx), 2.0f);\n        }\n        if (_9702 && (_10285 > strongest))\n        {\n            strongest = _10285;\n            spacing = _9649 * _9832;\n            info.x = float(_9828);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9645.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _10359 = !moving;\n    bool _10366;\n    if (_10359)\n    {\n        _10366 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10366 = _10359;\n    }\n    if (_10366)\n    {\n        return;\n    }\n    float4 _10371 = slot;\n    float _10373 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10371;\n    spacing = _10373;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _10382 = left * layer.w;\n    bool _10385 = !(left > 0.001000000047497451305389404296875f);\n    bool _10392;\n    if (!_10385)\n    {\n        _10392 = !(_10382 > 0.0f);\n    }\n    else\n    {\n        _10392 = _10385;\n    }\n    if (_10392)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10382);\n    left -= _10382;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _10410 = int(_1030_fa_pv.x + 0.5f);\n    int _10415 = int(_1030_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10415) && (i < 8); i++)\n    {\n        int param = _10410;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10458 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10458;\n        if (!(_10458.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10415 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_1030_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5967 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5967;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_1030_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6083 = (1.0f - _1030_fa_rpa_tile.w) - _1030_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6088 = _1030_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6083 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6088)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1030_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6083;\n            }\n        }\n        else\n        {\n            amb = _1030_fa_ambient.xyz * _6083;\n        }\n    }\n    bool _6139 = _1030_fa_rpa_tile.w > 0.0f;\n    if (_6139)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1030_fa_rpa_tile.xy;\n            float param_4 = _1030_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _1030_fa_rpa_tile.w);\n        }\n    }\n    bool _6170 = _1030_fa_rpb_tile.w > 0.0f;\n    if (_6170)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1030_fa_rpb_tile.xy;\n            float param_7 = _1030_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _1030_fa_rpb_tile.w);\n        }\n    }\n    if ((_6088 || _6139) || _6170)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8884 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8889 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8894 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8899 = fa_light_texel(param_3);\n    bool _8902 = _8899.z < 0.5f;\n    bool _8910;\n    if (!_8902)\n    {\n        _8910 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8910 = _8902;\n    }\n    if (_8910)\n    {\n        return 0.0f.xxx;\n    }\n    float _8917 = max(_8884.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8920 = _8889.xyz;\n    float3 _8924 = _8884.xyz;\n    float3 _8928 = (fa_world_pos - _8924) / _8917.xxx;\n    float3 _8937 = min(_8928 + 0.5f.xxx, (_8920 - 0.5f.xxx) - _8928);\n    float _8946 = min(_8937.x, min(_8937.y, _8937.z));\n    if (!(_8946 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8961 = _8920 - 1.0f.xxx;\n    float3 _8962 = clamp(_8928, 0.0f.xxx, _8961);\n    float3 _8970 = min(floor(_8962), max(_8920 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8974 = _8962 - _8970;\n    float3 _8986 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8917));\n    int _8991 = int(_8894.y + 0.5f);\n    float _8996 = 0.3257350027561187744140625f * n.y;\n    float _9000 = 0.3257350027561187744140625f * n.z;\n    float _9004 = 0.3257350027561187744140625f * n.x;\n    float _9011 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9018 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9027 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9034 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9047 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9054 = 8 + int(_8899.w);\n    float _9081;\n    float _9094;\n    float _9108;\n    for (int k = 0; k < _9054; k++)\n    {\n        float _9067 = float(k & 1);\n        float _9071 = float((k >> 1) & 1);\n        float _9075 = float((k >> 2) & 1);\n        if (_9067 > 0.5f)\n        {\n            _9081 = _8974.x;\n        }\n        else\n        {\n            _9081 = 1.0f - _8974.x;\n        }\n        if (_9071 > 0.5f)\n        {\n            _9094 = _8974.y;\n        }\n        else\n        {\n            _9094 = 1.0f - _8974.y;\n        }\n        if (_9075 > 0.5f)\n        {\n            _9108 = _8974.z;\n        }\n        else\n        {\n            _9108 = 1.0f - _8974.z;\n        }\n        float _9118 = (_9081 * _9094) * _9108;\n        if (!(_9118 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9131 = min(_8970 + float3(_9067, _9071, _9075), _8961);\n        int _9151 = int(((_8894.x + _9131.x) + (_8889.x * (_9131.y + (_8889.y * _9131.z)))) + 0.5f);\n        float2 _9165 = float2(float(_9151 % _8991) * 10.0f, 1024.0f + (float(_9151 / _8991) * 11.0f));\n        float2 param_4 = _9165 + float2(9.5f, 10.5f);\n        float4 _9173 = fa_gi_fetch(param_4);\n        bool _9176 = _9173.y < 0.5f;\n        bool _9185;\n        if (!_9176)\n        {\n            _9185 = _9173.x > _8899.y;\n        }\n        else\n        {\n            _9185 = _9176;\n        }\n        if (_9185)\n        {\n            continue;\n        }\n        float3 _9197 = _8986 - (_8924 + (_9131 * _8917));\n        float _9200 = length(_9197);\n        float3 _9206 = _9197 / max(_9200, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9216 = max(9.9999997473787516355514526367188e-05f, (dot(-_9206, n) + 1.0f) * 0.5f);\n        float w = _9118 * (_9216 * _9216);\n        float3 param_5 = _9206;\n        float2 param_6 = (_9165 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9236 = fa_gi_fetch(param_6);\n        float _9243 = _9200 / max(_8894.z, 9.9999997473787516355514526367188e-05f);\n        float _9246 = _9236.x;\n        if (_9243 > _9246)\n        {\n            float _9259 = max(_9236.y - (_9246 * _9246), 0.0f);\n            float _9264 = _9243 - _9246;\n            float _9273 = _9259 / max(_9259 + (_9264 * _9264), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9273 * _9273) * _9273);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9165 + float2(0.5f, 10.5f);\n        float2 param_8 = _9165 + float2(1.5f, 10.5f);\n        float2 param_9 = _9165 + float2(2.5f, 10.5f);\n        float2 param_10 = _9165 + float2(3.5f, 10.5f);\n        float2 param_11 = _9165 + float2(4.5f, 10.5f);\n        float2 param_12 = _9165 + float2(5.5f, 10.5f);\n        float2 param_13 = _9165 + float2(6.5f, 10.5f);\n        float2 param_14 = _9165 + float2(7.5f, 10.5f);\n        float2 param_15 = _9165 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8996)) + (fa_gi_fetch(param_9).xyz * _9000)) + (fa_gi_fetch(param_10).xyz * _9004)) + (fa_gi_fetch(param_11).xyz * _9011)) + (fa_gi_fetch(param_12).xyz * _9018)) + (fa_gi_fetch(param_13).xyz * _9027)) + (fa_gi_fetch(param_14).xyz * _9034)) + (fa_gi_fetch(param_15).xyz * _9047)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8946 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9400;\n    if (_1030_fa_gi.z > 0.5f)\n    {\n        _9400 = _8899.x;\n    }\n    else\n    {\n        _9400 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8894.w * _9400);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _9420 = _1030_fa_stereo_px.x > 0.0f;\n    bool _9428;\n    if (_9420)\n    {\n        _9428 = gl_FragCoord.x >= _1030_fa_stereo_px.x;\n    }\n    else\n    {\n        _9428 = _9420;\n    }\n    float4 _9429;\n    if (_9428)\n    {\n        _9429 = _1030_fa_camera_pos_r;\n    }\n    else\n    {\n        _9429 = _1030_fa_camera_pos;\n    }\n    float3 _9441 = normalize(_9429.xyz - fa_world_pos);\n    int _9446 = int(_1030_fa_gi.x + 0.5f);\n    int _9451 = int(_1030_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9451) && (k < 8); k++)\n    {\n        int param = _9446 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9441;\n        float3 _9476 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9481 = param_3 * left;\n        acc += (_9476 * _9481);\n        left -= _9481;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _10759 = 1.0f - fa_pv_cover;\n    float left = _10759;\n    if ((_1030_fa_gi.y > 0.5f) && (_10759 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10774 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10774;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_1030_fa_gi_px.x > 0.5f)\n    {\n        float4 _10815 = float4(fa_world_pos, 1.0f);\n        float2 _10834 = float2(dot(_1030_fa_ct_vpx, _10815), dot(_1030_fa_ct_vpy, _10815)) / max(dot(_1030_fa_ct_vpw, _10815), 9.9999997473787516355514526367188e-05f).xx;\n        float _10843;\n        if (_1030_fa_ct_a.y > 0.5f)\n        {\n            _10843 = (_10834.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10843 = 0.5f - (_10834.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_10834.x * 0.5f) + 0.5f, _10843) * _1030_fa_ct_a.zw), int2(0, 0), int2(_1030_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_1030_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1030_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_1030_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    return float3(0.0f, ambientColor.y, 0.0f);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_1030_fa_cl_info.x) + int(_1030_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_1030_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6497;\n    if (fa_lm.z > 0.5f)\n    {\n        _6497 = 0.0f;\n    }\n    else\n    {\n        _6497 = (1.0f - clamp(_1030_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _6513 = _1030_fa_gi_px.y > 0.5f;\n    if ((_6497 >= 1.0f) && (!_6513))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _6528 = fa_light_texel(param_1);\n    bool _6543;\n    if (_6513)\n    {\n        _6543 = (int(_6528.y + 0.5f) & (int(_1030_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _6543 = _6513;\n    }\n    if (_6543)\n    {\n        return 0.0f;\n    }\n    bool _6548 = _6497 < 1.0f;\n    bool _6554;\n    if (_6548)\n    {\n        _6554 = _6528.w > 0.5f;\n    }\n    else\n    {\n        _6554 = _6548;\n    }\n    return _6554 ? _6497 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1277 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1290 = (c - (ru * hx)) - p;\n        float3 _1296 = ru * (2.0f * hx);\n        float _1302 = max(dot(_1296, _1296), 9.9999999392252902907785028219223e-09f);\n        float _1306 = dot(_1290, _1296);\n        float t = clamp((-_1306) / _1302, 0.0f, 1.0f);\n        if (_1277)\n        {\n            float _1321 = dot(r, _1296);\n            float _1327 = _1302 - (_1321 * _1321);\n            if (abs(_1327) > (9.9999997473787516355514526367188e-06f * _1302))\n            {\n                t = clamp(((dot(r, _1290) * _1321) - _1306) / _1327, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1290) + (_1296 * t);\n    }\n    float3 q = p;\n    float _1359 = dot(r, axis);\n    bool _1366;\n    if (_1277)\n    {\n        _1366 = abs(_1359) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1366 = _1277;\n    }\n    if (_1366)\n    {\n        float _1376 = dot(c - p, axis) / _1359;\n        if (_1376 > 0.0f)\n        {\n            q = p + (r * _1376);\n        }\n    }\n    float3 _1389 = q - c;\n    float2 xy = float2(dot(_1389, ru), dot(_1389, uu));\n    if (shape > 0.5f)\n    {\n        float _1404 = length(xy);\n        if (_1404 > hx)\n        {\n            xy *= (hx / _1404);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1072_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1072_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1197 = dot(d, right);\n    float _1201 = dot(d, up);\n    float _1212;\n    if (((_1197 * _1197) + (_1201 * _1201)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1212 = atan2(_1201, _1197) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1212 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1212 - floor(_1212)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _903 = abs(d);\n    float _905 = _903.x;\n    float _907 = _903.y;\n    bool _908 = _905 >= _907;\n    bool _916;\n    if (_908)\n    {\n        _916 = _905 >= _903.z;\n    }\n    else\n    {\n        _916 = _908;\n    }\n    int _917;\n    if (_916)\n    {\n        _917 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _930;\n        if (_907 >= _903.z)\n        {\n            _930 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _930 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _917 = _930;\n    }\n    return _917;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat3 fa_cloud_shadow(float4 e, float2 centre, float3 p, float3 l)\n{\n    float2 _1123 = ((p.xz - ((l.xz / max(l.y, 0.07999999821186065673828125f).xx) * p.y)) * float2(e.w, -e.w)) + 0.5f.xx;\n    float2 _1136 = abs(_1123 - ((centre * float2(e.w, -e.w)) + 0.5f.xx));\n    float _1142 = floor(e.z * 0.000244140625f);\n    float2 param = float2(e.z - (_1142 * 4096.0f), _1142);\n    float2 param_1 = frac(_1123);\n    return lerp(lerp(fa_cookie_sample(param, param_1), e.x.xxx, clamp((max(_1136.x, _1136.y) - 0.4199999868869781494140625f) * 12.5f, 0.0f, 1.0f).xxx), 1.0f.xxx, clamp((p.y - e.y) * 0.0024999999441206455230712890625f, 0.0f, 1.0f).xxx);\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1442 = fa_light_base(param);\n    bool _1446 = _1030_fa_ambient.w > 4.5f;\n    int param_1 = _1442;\n    float4 _1450 = fa_light_texel(param_1);\n    int param_2 = _1442 + 1;\n    float4 _1455 = fa_light_texel(param_2);\n    float _1458 = _1455.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1468 = _1446 && (_1458 > 2.5f);\n    fa_light_is_area = _1468;\n    bool _1470 = _1458 < 0.5f;\n    float3 l;\n    if (_1470)\n    {\n        l = normalize(_1450.xyz);\n        if (_1446)\n        {\n            int param_3 = _1442 + 6;\n            float4 _1484 = fa_light_texel(param_3);\n            float _1486 = _1484.z;\n            if (_1486 > 0.5f)\n            {\n                int param_4 = _1442 + 4;\n                float4 _1494 = fa_light_texel(param_4);\n                int param_5 = _1442 + 5;\n                float4 _1499 = fa_light_texel(param_5);\n                bool _1520 = _1486 < 1.5f;\n                bool _1527;\n                if (!_1520)\n                {\n                    _1527 = _1486 > 2.5f;\n                }\n                else\n                {\n                    _1527 = _1520;\n                }\n                if (_1527)\n                {\n                    float2 param_6 = _1484.xy;\n                    float2 param_7 = frac(float2(dot(world_pos, _1494.xyz) * _1494.w, (-dot(world_pos, _1499.xyz)) * _1499.w) + 0.5f.xx);\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1486 > 1.5f)\n                {\n                    int param_8 = _1442 + 7;\n                    int param_9 = _1442 + 2;\n                    float4 param_10 = fa_light_texel(param_8);\n                    float2 param_11 = float2(_1484.w, fa_light_texel(param_9).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1567 = _1450.xyz;\n        float3 _1569 = _1567 - world_pos;\n        float3 to_light = _1569;\n        float _1572 = length(_1569);\n        float reach = _1572;\n        bool front = true;\n        if (_1468)\n        {\n            int param_14 = _1442 + 7;\n            reach = max(_1572 - fa_light_texel(param_14).w, 0.0f);\n            int param_15 = _1442 + 4;\n            float4 _1595 = fa_light_texel(param_15);\n            int param_16 = _1442 + 5;\n            float4 _1600 = fa_light_texel(param_16);\n            int param_17 = _1442 + 6;\n            float4 _1605 = fa_light_texel(param_17);\n            float _1606 = _1605.w;\n            int param_18 = _1442 + 2;\n            float3 _1613 = normalize(fa_light_texel(param_18).xyz);\n            bool _1615 = _1606 > 1.5f;\n            bool _1623;\n            if (!_1615)\n            {\n                _1623 = dot(_1613, to_light) < 0.0f;\n            }\n            else\n            {\n                _1623 = _1615;\n            }\n            front = _1623;\n            float3 r = 0.0f.xxx;\n            bool _1629 = _1030_fa_stereo_px.x > 0.0f;\n            bool _1640;\n            if (_1629)\n            {\n                _1640 = gl_FragCoord.x >= _1030_fa_stereo_px.x;\n            }\n            else\n            {\n                _1640 = _1629;\n            }\n            float4 _1641;\n            if (_1640)\n            {\n                _1641 = _1030_fa_camera_pos_r;\n            }\n            else\n            {\n                _1641 = _1030_fa_camera_pos;\n            }\n            float3 _1654 = _1641.xyz - world_pos;\n            bool _1658 = dot(n, n) > 0.5f;\n            bool _1666;\n            if (_1658)\n            {\n                _1666 = dot(_1654, _1654) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1666 = _1658;\n            }\n            if (_1666)\n            {\n                r = reflect(-normalize(_1654), normalize(n));\n            }\n            float3 param_19 = _1567;\n            float3 param_20 = _1613;\n            float3 param_21 = _1595.xyz;\n            float3 param_22 = _1600.xyz;\n            float param_23 = _1595.w;\n            float param_24 = _1600.w;\n            float param_25 = _1606;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1702 = length(to_light);\n        dist = _1702;\n        l = to_light / max(_1702, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1716 = reach / max(_1450.w, 0.001000000047497451305389404296875f);\n        float _1722 = clamp(1.0f - (_1716 * _1716), 0.0f, 1.0f);\n        float _1724;\n        if (front)\n        {\n            _1724 = _1722 * _1722;\n        }\n        else\n        {\n            _1724 = 0.0f;\n        }\n        atten = _1724;\n        bool _1735 = _1458 < 2.5f;\n        if ((_1458 > 1.5f) && _1735)\n        {\n            int param_28 = _1442 + 2;\n            float4 _1743 = fa_light_texel(param_28);\n            float _1753 = _1743.w;\n            int param_29 = _1442 + 3;\n            float4 _1758 = fa_light_texel(param_29);\n            float _1759 = _1758.x;\n            float cos_inner = _1759;\n            if (_1759 > 1.5f)\n            {\n                cos_inner = lerp(_1753, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1753, cos_inner, dot(-l, normalize(_1743.xyz)));\n        }\n        if (_1446 && (_1458 < 1.5f))\n        {\n            int param_30 = _1442 + 6;\n            float4 _1783 = fa_light_texel(param_30);\n            if (_1783.z > 0.5f)\n            {\n                float3 _1791 = -to_light;\n                int param_31 = _1442 + 4;\n                int param_32 = _1442 + 5;\n                float3 _1805 = fa_light_texel(param_31).xyz;\n                float3 _1809 = fa_light_texel(param_32).xyz;\n                float3 _1818 = float3(dot(_1791, _1805), dot(_1791, _1809), dot(_1791, cross(_1805, _1809)));\n                float3 param_33 = _1818;\n                int _1822 = fa_cube_face(param_33);\n                int param_34 = _1822;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _1849 = float2(dot(_1818, cross(param_35, param_36)), dot(_1818, param_36)) / max(dot(_1818, param_35), 9.9999997473787516355514526367188e-05f).xx;\n                int _1853 = _1822 / 3;\n                float2 param_37 = _1783.xy + (float2(float(_1822 - (_1853 * 3)), float(_1853)) * 256.0f);\n                float2 param_38 = float2(0.5f + (0.5f * _1849.x), 0.5f - (0.5f * _1849.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1442 + 7;\n            float4 _1883 = fa_light_texel(param_39);\n            if (_1883.z > 0.5f)\n            {\n                int param_40 = _1442 + 2;\n                int param_41 = _1442 + 4;\n                int param_42 = _1442 + 5;\n                float2 param_43 = _1883.xy;\n                float3 param_44 = -l;\n                float3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                float3 param_46 = fa_light_texel(param_41).xyz;\n                float3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1446 && _1735)\n            {\n                int param_48 = _1442 + 6;\n                float4 _1930 = fa_light_texel(param_48);\n                int param_49 = _1442 + 7;\n                float4 _1935 = fa_light_texel(param_49);\n                bool _1938 = _1930.z > 0.5f;\n                bool _1945;\n                if (!_1938)\n                {\n                    _1945 = _1935.z > 0.5f;\n                }\n                else\n                {\n                    _1945 = _1938;\n                }\n                if (_1945)\n                {\n                    int param_50 = _1442 + 2;\n                    float4 _1952 = fa_light_texel(param_50);\n                    float3 _1956 = normalize(_1952.xyz);\n                    int param_51 = _1442 + 4;\n                    float4 _1961 = fa_light_texel(param_51);\n                    int param_52 = _1442 + 5;\n                    float4 _1966 = fa_light_texel(param_52);\n                    if (_1938)\n                    {\n                        float3 _1974 = -to_light;\n                        float _1981 = _1952.w;\n                        float _1997 = 0.5f / max(dot(_1974, _1956) * (sqrt(max(1.0f - (_1981 * _1981), 0.0f)) / max(_1981, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_53 = _1930.xy;\n                        float2 param_54 = float2(0.5f + (dot(_1974, _1961.xyz) * _1997), 0.5f - (dot(_1974, _1966.xyz) * _1997));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1935.z > 0.5f)\n                    {\n                        float2 param_55 = _1935.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _1956;\n                        float3 param_58 = _1961.xyz;\n                        float3 param_59 = _1966.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12570 = _1455.xyz * atten;\n    if (_1446)\n    {\n        _12570 *= fa_light_tint;\n    }\n    int _2065;\n    if (_1470)\n    {\n        _2065 = 0;\n    }\n    else\n    {\n        _2065 = ((_1458 > 1.5f) && (_1458 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12581 = { l, _12570, atten, 1.0f, dist, _2065 };\n    return _12581;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5457 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5464 = fa_screen_tex.Load(int3(_5457, 0));\n    bool _5467 = _5464.w > 0.5f;\n    bool _5477;\n    if (_5467)\n    {\n        _5477 = abs(d - _5464.x) <= tol;\n    }\n    else\n    {\n        _5477 = _5467;\n    }\n    if (_5477)\n    {\n        best = min(best, mod(floor(_5464.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5457;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3654 = int(face.y + 0.5f);\n    int _3665 = 32 >> _3654;\n    int _3668 = 32 >> ((want < _3654) ? _3654 : want);\n    int n = _3668;\n    float2 _3680 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3692 = int2(clamp(floor(_3680 * float(_3668)), 0.0f.xx, float(_3668 - 1).xx));\n    int2 page = _3692;\n    int _3710 = (((((_3665 * _3665) - (_3668 * _3668)) * 4) / 3) + (_3692.y * _3668)) + _3692.x;\n    int param = int(face.x + 0.5f) + (_3710 >> 2);\n    float4 _3720 = fa_light_texel(param);\n    int _3723 = _3710 & 3;\n    float _3727;\n    if (_3723 == 0)\n    {\n        _3727 = _3720.x;\n    }\n    else\n    {\n        float _3735;\n        if (_3723 == 1)\n        {\n            _3735 = _3720.y;\n        }\n        else\n        {\n            float _3743;\n            if (_3723 == 2)\n            {\n                _3743 = _3720.z;\n            }\n            else\n            {\n                _3743 = _3720.w;\n            }\n            _3735 = _3743;\n        }\n        _3727 = _3735;\n    }\n    if (_3727 < 0.5f)\n    {\n        return -1;\n    }\n    int _3762 = int(_3727 + 0.5f);\n    int _3766 = (_3762 >> 14) & 15;\n    int _3768 = 32 >> _3766;\n    n = _3768;\n    float _3771 = float(_3768);\n    page = int2(clamp(floor(_3680 * _3771), 0.0f.xx, float(_3768 - 1).xx));\n    int _3783 = (_3762 & 16383) - 1;\n    int _3788 = int(_2820_fa_vsm_az.w + 0.5f);\n    float _3799 = ((2.0f * face.z) * q.z) / (_3771 * 128.0f);\n    float _3804;\n    if (biases.y > 0.0f)\n    {\n        _3804 = biases.y;\n    }\n    else\n    {\n        _3804 = 1.5f * _3799;\n    }\n    float3 _3818 = q + (dq * _3804);\n    float _3826 = _3818.z;\n    int _3846 = _3783 / _3788;\n    float2 _3856 = float2(float(_3783 - (_3846 * _3788)), float(_3846)) * 136.0f;\n    uv = ((_3856 + 4.0f.xx) + clamp(((((_3818.xy / ((2.0f * face.z) * max(_3826, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2820_fa_vsm_atlas.xy;\n    rect = float4((_3856 + 0.5f.xx) / _2820_fa_vsm_atlas.xy, (_3856 + 135.5f.xx) / _2820_fa_vsm_atlas.xy);\n    float _3886;\n    if (biases.x > 0.0f)\n    {\n        _3886 = biases.x;\n    }\n    else\n    {\n        _3886 = 1.5f * _3799;\n    }\n    z = float4(_3826 - (_3886 * (1.0f + (0.5f * biases.z))), _3799, (_3799 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3762 >> 18);\n    return _3766;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2867 = fa_shadow_depth(param, param_1);\n    float _2871;\n    if (conv.x < 0.5f)\n    {\n        _2871 = _2867;\n    }\n    else\n    {\n        _2871 = (conv.y * conv.z) / (conv.z - (_2867 * (conv.z - conv.y)));\n    }\n    return _2871;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2769;\n    if (gl_FragCoord.x >= _1030_fa_stereo_px.x)\n    {\n        _2769 = _1030_fa_stereo_px.x;\n    }\n    else\n    {\n        _2769 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2769, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2917 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2923 = float2(cos(_2917), sin(_2917));\n    float2 dir = _2923;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2932;\n        if (k < 0.0f)\n        {\n            _2932 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2932 = k;\n        }\n        float _2955 = clamp((_2932 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2973 = sqrt((float(i) + 0.5f) * 0.0625f) * _2955;\n            float2 param_3 = uv + (dir * (_2820_fa_shadow_bias.zw * _2973));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2987 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2987 < (zr - (_2973 * plane)))\n            {\n                sum += _2987;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _3015 = sum / cnt;\n        float _3025;\n        if (k < 0.0f)\n        {\n            _3025 = (-k) / max(_3015, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _3025 = k;\n        }\n        fa_shadow_want = ((max(zr - _3015, 0.0f) * unit) * _3025) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2923;\n    }\n    float lit = 0.0f;\n    int _3059 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3059; i_1++)\n    {\n        float _3078 = sqrt((float(i_1) + 0.5f) / float(_3059)) * radius;\n        float2 param_7 = uv + (dir * (_2820_fa_shadow_bias.zw * _3078));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3078 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3059);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3920 = _1030_fa_pbr.z < 0.5f;\n    bool _3927;\n    if (!_3920)\n    {\n        _3927 = _2820_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3927 = _3920;\n    }\n    if (_3927)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2820_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3940 = fa_light_texel(param);\n    float _3941 = _3940.x;\n    if (_3941 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3950 = int(_3941 + 0.5f);\n    int param_1 = _3950;\n    float4 _3954 = fa_light_texel(param_1);\n    int param_2 = _3950 + 1;\n    float4 _3959 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3962 = _3954.y;\n    if (_3962 > 0.0f)\n    {\n        float _3979 = 1.0f - smoothstep(0.75f * _3962, _3962, length(world - _2820_fa_shadow_eye.xyz));\n        fade = _3979;\n        if (_3979 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3987 = _3954.x;\n    bool _3988 = _3987 > 2.5f;\n    int face = 0;\n    bool _3992 = _3987 > 3.5f;\n    bool _4004;\n    if (!_3992)\n    {\n        bool _3997 = !_3988;\n        bool _4003;\n        if (_3997)\n        {\n            _4003 = _3987 > 1.5f;\n        }\n        else\n        {\n            _4003 = _3997;\n        }\n        _4004 = _4003;\n    }\n    else\n    {\n        _4004 = _3992;\n    }\n    if (_4004)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4018 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _4024 = sqrt(1.0f - (_4018 * _4018));\n    int _4029 = int(_3954.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3988)\n    {\n        int param_4 = _3950 + 2;\n        float4 _4048 = fa_light_texel(param_4);\n        int param_5 = (_3950 + 3) + face;\n        float4 _4055 = fa_light_texel(param_5);\n        if (_4055.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _4066 = world - lpos;\n        float3 axis;\n        if (_3992)\n        {\n            int param_6 = face;\n            float3 param_7 = _4066;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4024;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3950 + 4;\n            float3 _4096 = fa_light_texel(param_12).xyz;\n            int param_13 = _3950 + 5;\n            float3 _4102 = fa_light_texel(param_13).xyz;\n            int param_14 = _3950 + 6;\n            float3 _4108 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_4066, _4096), dot(_4066, _4102), dot(_4066, _4108));\n            float3 _4128 = float3(dot(n, _4096), dot(n, _4102), dot(n, _4108));\n            axis = _4128;\n            dq = _4128 * _4024;\n        }\n        planes = _4048.xy;\n        bool _4138 = q.z < _4048.x;\n        bool _4147;\n        if (!_4138)\n        {\n            _4147 = q.z > planes.y;\n        }\n        else\n        {\n            _4147 = _4138;\n        }\n        bool _4160;\n        if (!_4147)\n        {\n            _4160 = abs(q.x) > (_4048.w * q.z);\n        }\n        else\n        {\n            _4160 = _4147;\n        }\n        bool _4173;\n        if (!_4160)\n        {\n            _4173 = abs(q.y) > (_4048.w * q.z);\n        }\n        else\n        {\n            _4173 = _4160;\n        }\n        if (_4173)\n        {\n            return 1.0f;\n        }\n        float _4180 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3959.xy, min(sqrt(1.0f - (_4180 * _4180)) / max(abs(dot(n, _4066)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_4055.xy, _4048.w, 0.0f);\n        int _4253 = clamp(int(floor(log2(max(max((_2820_fa_vsm_sel.x * dot(world - _2820_fa_shadow_eye.xyz, _2820_fa_shadow_fwd.xyz)) + _2820_fa_vsm_sel.y, 0.0f) / max(_4048.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3959.z)), int(_4055.z + 0.5f), 5);\n        own = _4253;\n        bool _4258 = (_4029 == 2) && (_4253 < 5);\n        wide = _4258;\n        tries = _4258 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4267 = (_3950 + 2) + (face * 6);\n        int param_15 = _4267;\n        int param_16 = _4267 + 1;\n        int param_17 = _4267 + 3;\n        float4 _4281 = fa_light_texel(param_17);\n        int param_18 = _4267 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4267 + 5;\n        float4 _4290 = fa_light_texel(param_19);\n        float _4302 = _4290.x * max(dot(_4281, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4319 = clamp(dot(n, _4281.xyz), -1.0f, 1.0f);\n        float _4338 = min(sqrt(1.0f - (_4319 * _4319)) / max(abs(dot(n, world - lpos)) / max(dot(_4281, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4341 = _3959.y;\n        float _4343;\n        if (_4341 > 0.0f)\n        {\n            _4343 = _4341;\n        }\n        else\n        {\n            _4343 = 1.5f * _4302;\n        }\n        float4 _4363 = float4(world + (n * (_4343 * _4024)), 1.0f);\n        float _4367 = dot(_4281, _4363);\n        if (_4367 < _4290.y)\n        {\n            return 1.0f;\n        }\n        float2 _4384 = float2(dot(fa_light_texel(param_15), _4363), dot(fa_light_texel(param_16), _4363)) / _4367.xx;\n        uv = _4384;\n        bool _4389 = _4384.x < rect.x;\n        bool _4398;\n        if (!_4389)\n        {\n            _4398 = uv.x > rect.z;\n        }\n        else\n        {\n            _4398 = _4389;\n        }\n        bool _4407;\n        if (!_4398)\n        {\n            _4407 = uv.y < rect.y;\n        }\n        else\n        {\n            _4407 = _4398;\n        }\n        bool _4416;\n        if (!_4407)\n        {\n            _4416 = uv.y > rect.w;\n        }\n        else\n        {\n            _4416 = _4407;\n        }\n        if (_4416)\n        {\n            return 1.0f;\n        }\n        float _4422 = _3959.x;\n        float _4424;\n        if (_4422 > 0.0f)\n        {\n            _4424 = _4422;\n        }\n        else\n        {\n            _4424 = 1.5f * _4302;\n        }\n        z = float4(_4367 - (_4424 * (1.0f + (0.5f * _4338))), _4302, (_4302 * min(_4338, 3.0f)) * 0.5f, 0.0f);\n        planes = _4290.yz;\n    }\n    float s = -1.0f;\n    int _4464;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4496;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3988)\n        {\n            if (wide)\n            {\n                _4464 = min((own + 2), 5);\n            }\n            else\n            {\n                _4464 = own;\n            }\n            int param_20 = _4464;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4485 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4485;\n            if (_4485 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4496 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4496 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _4029;\n        float param_37 = _3954.w;\n        float param_38 = _4496;\n        float _4539 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4539 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4539;\n        if (_3988)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4559;\n    if (s < 0.0f)\n    {\n        _4559 = 1.0f;\n    }\n    else\n    {\n        _4559 = lerp(1.0f, s, fade);\n    }\n    return _4559;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5497 = _1030_fa_ct_b.w > 0.5f;\n    bool _5503;\n    if (_5497)\n    {\n        _5503 = _1030_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5503 = _5497;\n    }\n    bool _5509;\n    if (_5503)\n    {\n        _5509 = _2820_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5509 = _5503;\n    }\n    if (_5509)\n    {\n        int param = (int(_2820_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5521 = fa_light_texel(param);\n        float _5522 = _5521.z;\n        if (_5522 > 0.5f)\n        {\n            traced = true;\n            float _5535 = dot(_1030_fa_ct_fwd.xyz, world) + _1030_fa_ct_fwd.w;\n            float _5540 = fa_rt_slope;\n            float _5541 = ((0.00200000009499490261077880859375f * _5535) + 0.00999999977648258209228515625f) + _5540;\n            float4 _5547 = float4(world, 1.0f);\n            float _5552 = dot(_1030_fa_ct_vpw, _5547);\n            if (_5552 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5569 = float2(dot(_1030_fa_ct_vpx, _5547), dot(_1030_fa_ct_vpy, _5547)) / _5552.xx;\n                float _5574 = (_5569.x * 0.5f) + 0.5f;\n                float _5578;\n                if (_1030_fa_ct_a.y > 0.5f)\n                {\n                    _5578 = (_5569.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5578 = 0.5f - (_5569.y * 0.5f);\n                }\n                bool _5594 = _5574 >= 0.0f;\n                bool _5600;\n                if (_5594)\n                {\n                    _5600 = _5574 < 1.0f;\n                }\n                else\n                {\n                    _5600 = _5594;\n                }\n                bool _5606;\n                if (_5600)\n                {\n                    _5606 = _5578 >= 0.0f;\n                }\n                else\n                {\n                    _5606 = _5600;\n                }\n                bool _5612;\n                if (_5606)\n                {\n                    _5612 = _5578 < 1.0f;\n                }\n                else\n                {\n                    _5612 = _5606;\n                }\n                if (_5612)\n                {\n                    int2 _5619 = int2(_1030_fa_ct_a.zw);\n                    int2 _5630 = clamp(int2(float2(_5574, _5578) * _1030_fa_ct_a.zw), int2(0, 0), _5619 - int2(1, 1));\n                    bool _5633 = _5522 < 1.5f;\n                    float _5634;\n                    if (_5633)\n                    {\n                        _5634 = 1.0f;\n                    }\n                    else\n                    {\n                        _5634 = (_5522 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5648 = fa_screen_tex.Load(int3(_5630, 0));\n                    bool _5651 = _5648.w > 0.5f;\n                    bool _5661;\n                    if (_5651)\n                    {\n                        _5661 = abs(_5535 - _5648.x) <= _5541;\n                    }\n                    else\n                    {\n                        _5661 = _5651;\n                    }\n                    if (_5661)\n                    {\n                        best = mod(floor(_5648.z / _5634), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5630;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5630 + int2(-1, -1);\n                        int2 param_2 = _5619;\n                        float param_3 = _5535;\n                        float param_4 = _5541;\n                        float param_5 = _5634;\n                        float param_6 = best;\n                        float _5686 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5686;\n                        int2 param_7 = _5630 + int2(0, -1);\n                        int2 param_8 = _5619;\n                        float param_9 = _5535;\n                        float param_10 = _5541;\n                        float param_11 = _5634;\n                        float param_12 = _5686;\n                        float _5701 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5701;\n                        int2 param_13 = _5630 + int2(1, -1);\n                        int2 param_14 = _5619;\n                        float param_15 = _5535;\n                        float param_16 = _5541;\n                        float param_17 = _5634;\n                        float param_18 = _5701;\n                        float _5716 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5716;\n                        int2 param_19 = _5630 + int2(-1, 0);\n                        int2 param_20 = _5619;\n                        float param_21 = _5535;\n                        float param_22 = _5541;\n                        float param_23 = _5634;\n                        float param_24 = _5716;\n                        float _5731 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5731;\n                        int2 param_25 = _5630 + int2(1, 0);\n                        int2 param_26 = _5619;\n                        float param_27 = _5535;\n                        float param_28 = _5541;\n                        float param_29 = _5634;\n                        float param_30 = _5731;\n                        float _5746 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5746;\n                        int2 param_31 = _5630 + int2(-1, 1);\n                        int2 param_32 = _5619;\n                        float param_33 = _5535;\n                        float param_34 = _5541;\n                        float param_35 = _5634;\n                        float param_36 = _5746;\n                        float _5761 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5761;\n                        int2 param_37 = _5630 + int2(0, 1);\n                        int2 param_38 = _5619;\n                        float param_39 = _5535;\n                        float param_40 = _5541;\n                        float param_41 = _5634;\n                        float param_42 = _5761;\n                        float _5776 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5776;\n                        int2 param_43 = _5630 + int2(1, 1);\n                        int2 param_44 = _5619;\n                        float param_45 = _5535;\n                        float param_46 = _5541;\n                        float param_47 = _5634;\n                        float param_48 = _5776;\n                        float _5791 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5791;\n                    }\n                    if ((_1030_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5810 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5619.x, 0), 0));\n                        float _5814;\n                        if (_5633)\n                        {\n                            _5814 = _5810.y;\n                        }\n                        else\n                        {\n                            float _5822;\n                            if (_5522 < 2.5f)\n                            {\n                                _5822 = _5810.z;\n                            }\n                            else\n                            {\n                                _5822 = _5810.w;\n                            }\n                            _5814 = _5822;\n                        }\n                        if (_5814 < 16777214.0f)\n                        {\n                            float param_49 = _5814;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5841 = !traced;\n    bool _5848;\n    if (!_5841)\n    {\n        _5848 = _1030_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5848 = _5841;\n    }\n    if (_5848)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5861 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5861;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2808;\n    if (i == 0)\n    {\n        _2808 = _2820_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2826;\n        if (i == 1)\n        {\n            _2826 = _2820_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2834;\n            if (i == 2)\n            {\n                _2834 = _2820_fa_shadow_split.z;\n            }\n            else\n            {\n                _2834 = _2820_fa_shadow_split.w;\n            }\n            _2826 = _2834;\n        }\n        _2808 = _2826;\n    }\n    return _2808;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _3124 = max(_2820_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _3129 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3135 = sqrt(1.0f - (_3129 * _3129));\n    float _3143 = min(_3135 / max(_3129, 0.20000000298023223876953125f), 4.0f);\n    float _3148;\n    if (_2820_fa_shadow_bias.y > 0.0f)\n    {\n        _3148 = _2820_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3148 = 1.5f * _2820_fa_shadow_info[ci].x;\n    }\n    float4 _3173 = mul(float4(world + (n * (_3148 * _3135)), 1.0f), _2820_fa_shadow_mat[ci]);\n    rect = _2820_fa_shadow_rect[ci];\n    uv = _3173.xy;\n    z = 0.0f.xxxx;\n    float _3181 = _3173.x;\n    bool _3184 = _3181 < rect.x;\n    bool _3193;\n    if (!_3184)\n    {\n        _3193 = _3181 > rect.z;\n    }\n    else\n    {\n        _3193 = _3184;\n    }\n    bool _3202;\n    if (!_3193)\n    {\n        _3202 = _3173.y < rect.y;\n    }\n    else\n    {\n        _3202 = _3193;\n    }\n    bool _3211;\n    if (!_3202)\n    {\n        _3211 = _3173.y > rect.w;\n    }\n    else\n    {\n        _3211 = _3202;\n    }\n    bool _3218;\n    if (!_3211)\n    {\n        _3218 = _3173.z > 1.0f;\n    }\n    else\n    {\n        _3218 = _3211;\n    }\n    if (_3218)\n    {\n        return false;\n    }\n    float _3227;\n    if (_2820_fa_shadow_bias.x > 0.0f)\n    {\n        _3227 = _2820_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3227 = 1.5f * _2820_fa_shadow_info[ci].x;\n    }\n    z = float4(_3173.z - ((_3227 * (1.0f + (0.5f * _3143))) / _3124), _2820_fa_shadow_info[ci].x, _3124, ((_2820_fa_shadow_info[ci].x * min(_3143, 3.0f)) * 0.5f) / _3124);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2820_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3277 = fa_vsm_texel(param);\n    int _3280 = entry & 3;\n    float _3283;\n    if (_3280 == 0)\n    {\n        _3283 = _3277.x;\n    }\n    else\n    {\n        float _3291;\n        if (_3280 == 1)\n        {\n            _3291 = _3277.y;\n        }\n        else\n        {\n            float _3299;\n            if (_3280 == 2)\n            {\n                _3299 = _3277.z;\n            }\n            else\n            {\n                _3299 = _3277.w;\n            }\n            _3291 = _3299;\n        }\n        _3283 = _3291;\n    }\n    return _3283;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3326 = 0.125f * exp2(float(level));\n    float _3332 = exp2(float(got - level));\n    float _3355 = _3326 * _3332;\n    return float4(_2820_fa_vsm_win[got].xy + (floor((page + floor(((_2820_fa_vsm_win[level].xy - _2820_fa_vsm_win[got].xy) / _3326.xx) + 0.5f.xx)) / _3332.xx) * _3355), _3355, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3374 = 0.125f * exp2(float(level));\n    float2 _3383 = floor((at - _2820_fa_vsm_win[level].xy) / _3374.xx);\n    float _3385 = _3383.x;\n    bool _3386 = _3385 < 0.0f;\n    bool _3393;\n    if (!_3386)\n    {\n        _3393 = _3383.y < 0.0f;\n    }\n    else\n    {\n        _3393 = _3386;\n    }\n    bool _3400;\n    if (!_3393)\n    {\n        _3400 = _3385 >= 64.0f;\n    }\n    else\n    {\n        _3400 = _3393;\n    }\n    bool _3407;\n    if (!_3400)\n    {\n        _3407 = _3383.y >= 64.0f;\n    }\n    else\n    {\n        _3407 = _3400;\n    }\n    if (_3407)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3423 = (int2(_2820_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3383)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3423.y * 64) + _3423.x;\n    float _3435 = fa_vsm_entry(param, param_1);\n    if (_3435 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3447 = (int(_3435 + 0.5f) >> 14) & 15;\n    if (_3447 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3447;\n        float2 param_4 = _3383;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3435);\n    }\n    return float4(_2820_fa_vsm_win[level].xy + (_3383 * _3374), _3374, _3435);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3484 = int(found.w + 0.5f);\n    int _3492 = (_3484 & 16383) - 1;\n    int _3498 = int(_2820_fa_vsm_az.w + 0.5f);\n    float _3502 = found.z * 0.0078125f;\n    float _3507;\n    if (_2820_fa_shadow_bias.y > 0.0f)\n    {\n        _3507 = _2820_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3507 = found.z * 0.01171875f;\n    }\n    float _3520 = _3507 * b.z;\n    int _3546 = _3492 / _3498;\n    float2 _3557 = float2(float(_3492 - (_3546 * _3498)), float(_3546)) * 136.0f;\n    uv = ((_3557 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3520)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2820_fa_vsm_atlas.xy;\n    rect = float4((_3557 + 0.5f.xx) / _2820_fa_vsm_atlas.xy, (_3557 + 135.5f.xx) / _2820_fa_vsm_atlas.xy);\n    float _3591 = max(_2820_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3596;\n    if (_2820_fa_shadow_bias.x > 0.0f)\n    {\n        _3596 = _2820_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3596 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3520)) - _2820_fa_vsm_ax.w) * _2820_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3596 * (1.0f + (0.5f * b.w))) / _3591), _3502, _3591, ((_3502 * min(b.w, 3.0f)) * 0.5f) / _3591);\n    fa_vsm_fresh = float(_3484 >> 18);\n    return (_3484 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_1030_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4579 = int(_2820_fa_shadow_cfg.x + 0.5f);\n    if (_4579 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4588 = _2820_fa_shadow_lcfg.y > 0.5f;\n    float _4598 = dot(world - _2820_fa_shadow_eye.xyz, _2820_fa_shadow_fwd.xyz);\n    float _4601;\n    if (_4588)\n    {\n        _4601 = _2820_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4579 - 1;\n        _4601 = fa_shadow_split_at(param);\n    }\n    if (_4598 > _4601)\n    {\n        return 1.0f;\n    }\n    int _4623 = int(_2820_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4588)\n    {\n        int _4640 = int(_2820_fa_vsm_sel.w + 0.5f);\n        float _4655 = log2(max(((_2820_fa_vsm_sel.x * _4598) + _2820_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2820_fa_vsm_sel.z;\n        int _4660 = clamp(int(floor(_4655)), 0, _4640);\n        own = _4660;\n        if (((_2820_fa_shadow_cfg.y > 0.0f) && (_4655 > 0.0f)) && (_4660 < _4640))\n        {\n            t = clamp((frac(_4655) - (1.0f - _2820_fa_shadow_cfg.y)) / _2820_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4685 = (_4623 == 2) && (own < _4640);\n        wide = _4685;\n        int _4687;\n        if (_4685)\n        {\n            _4687 = min((own + 2), _4640);\n        }\n        else\n        {\n            _4687 = own;\n        }\n        m = _4687;\n        end = _4640 + 1;\n        tries = _4640 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4703 = _4579 > 1;\n        bool _4710;\n        if (_4703)\n        {\n            _4710 = _4598 > _2820_fa_shadow_split.x;\n        }\n        else\n        {\n            _4710 = _4703;\n        }\n        if (_4710)\n        {\n            m = 1;\n        }\n        bool _4714 = _4579 > 2;\n        bool _4721;\n        if (_4714)\n        {\n            _4721 = _4598 > _2820_fa_shadow_split.y;\n        }\n        else\n        {\n            _4721 = _4714;\n        }\n        if (_4721)\n        {\n            m = 2;\n        }\n        bool _4725 = _4579 > 3;\n        bool _4732;\n        if (_4725)\n        {\n            _4732 = _4598 > _2820_fa_shadow_split.z;\n        }\n        else\n        {\n            _4732 = _4725;\n        }\n        if (_4732)\n        {\n            m = 3;\n        }\n        int _4736 = min(_4579, 4);\n        end = _4736;\n        tries = _4736;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4588)\n    {\n        pa = float4(dot(world, _2820_fa_vsm_ax.xyz), dot(world, _2820_fa_vsm_ay.xyz), dot(n, _2820_fa_vsm_ax.xyz), dot(n, _2820_fa_vsm_ay.xyz));\n        float _4772 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4778 = sqrt(1.0f - (_4772 * _4772));\n        pb = float4(dot(world, _2820_fa_vsm_az.xyz), dot(n, _2820_fa_vsm_az.xyz), _4778, min(_4778 / max(_4772, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4871;\n    int _4942;\n    float _4970;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4588)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4825 = fa_vsm_page_at(param_1, param_2);\n            float _4827 = _4825.w;\n            bool _4828 = _4827 >= 0.0f;\n            has = _4828;\n            none = (_4827 > (-1.5f)) && (!_4828);\n            if (_4828)\n            {\n                float4 param_3 = _4825;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4848 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4848;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4864 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4864;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4871 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4871 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4623;\n            float param_25 = _2820_fa_shadow_cfg.w;\n            float param_26 = _4871;\n            float _4913 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4913;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4942 = end;\n            }\n            else\n            {\n                _4942 = m + 1;\n            }\n            m = _4942;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4588)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2820_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4970 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4970 = _2820_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4989 = _2820_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4970, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4598 - (fa_shadow_split_at(param_29) - _4989)) / _4989, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4588)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4588)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _5038 = max(_2820_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2820_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4598 - (_2820_fa_shadow_split.x - _5038)) / _5038, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _5059;\n        if ((found + 1) < _4579)\n        {\n            _5059 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _5059 = 1.0f;\n        }\n        s = lerp(s, _5059, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5249 = _1030_fa_ct_b.y > 0.5f;\n    bool _5255;\n    if (_5249)\n    {\n        _5255 = _1030_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5255 = _5249;\n    }\n    if (_5255)\n    {\n        float _5269 = dot(_1030_fa_ct_fwd.xyz, fa_world_pos) + _1030_fa_ct_fwd.w;\n        float4 _5277 = float4(fa_world_pos, 1.0f);\n        float _5283 = dot(_1030_fa_ct_vpw, _5277);\n        if (_5283 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5302 = float2(dot(_1030_fa_ct_vpx, _5277), dot(_1030_fa_ct_vpy, _5277)) / _5283.xx;\n            float _5307 = (_5302.x * 0.5f) + 0.5f;\n            float _5311;\n            if (_1030_fa_ct_a.y > 0.5f)\n            {\n                _5311 = (_5302.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5311 = 0.5f - (_5302.y * 0.5f);\n            }\n            bool _5327 = _5307 >= 0.0f;\n            bool _5333;\n            if (_5327)\n            {\n                _5333 = _5307 < 1.0f;\n            }\n            else\n            {\n                _5333 = _5327;\n            }\n            bool _5339;\n            if (_5333)\n            {\n                _5339 = _5311 >= 0.0f;\n            }\n            else\n            {\n                _5339 = _5333;\n            }\n            bool _5345;\n            if (_5339)\n            {\n                _5345 = _5311 < 1.0f;\n            }\n            else\n            {\n                _5345 = _5339;\n            }\n            if (_5345)\n            {\n                int2 _5361 = clamp(int2(float2(_5307, _5311) * _1030_fa_ct_a.zw), int2(0, 0), int2(_1030_fa_ct_a.zw) - int2(1, 1));\n                float4 _5368 = fa_screen_tex.Load(int3(_5361, 0));\n                bool _5371 = _5368.w > 0.5f;\n                bool _5387;\n                if (_5371)\n                {\n                    _5387 = abs(_5269 - _5368.x) <= (((0.00200000009499490261077880859375f * _5269) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5387 = _5371;\n                }\n                if (_5387)\n                {\n                    rt_hit = true;\n                    rt_vis = _5368.y;\n                    if (_1030_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5407 = fa_screen_tex.Load(int3(_5361 + int2(int(_1030_fa_ct_a.z), 0), 0));\n                        float _5408 = _5407.x;\n                        if (_5408 < 16777214.0f)\n                        {\n                            float param = _5408;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5421 = _1030_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5421)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5434 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5434;\n    }\n    if (rt_hit)\n    {\n        float _5439;\n        if (_5421)\n        {\n            _5439 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5439 = rt_vis;\n        }\n        return _5439;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6223 = _1030_fa_ct_a.x < 0.5f;\n    bool _6230;\n    if (!_6223)\n    {\n        _6230 = _2820_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6230 = _6223;\n    }\n    if (_6230)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2820_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6243 = fa_light_texel(param);\n    float _6244 = _6243.y;\n    float len = _6244;\n    if (_6244 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6254 = _1030_fa_stereo_px.x > 0.0f;\n    bool _6262;\n    if (_6254)\n    {\n        _6262 = gl_FragCoord.x >= _1030_fa_stereo_px.x;\n    }\n    else\n    {\n        _6262 = _6254;\n    }\n    float4 _6263;\n    if (_6262)\n    {\n        _6263 = _1030_fa_camera_pos_r;\n    }\n    else\n    {\n        _6263 = _1030_fa_camera_pos;\n    }\n    float _6274 = length(world - _6263.xyz);\n    float _6283 = 1.0f - smoothstep(0.5f * _1030_fa_ct_b.x, _1030_fa_ct_b.x, _6274);\n    if (_6283 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6289 = len;\n    float _6292 = min(_6289, 0.89999997615814208984375f * dist);\n    len = _6292;\n    float _6298 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6274);\n    float _6303 = _6298 + (0.5f * _6292);\n    float3 _6309 = world + (gn * _6298);\n    float _6311 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6372;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6326 = (float(k) + _6311) * 0.083333335816860198974609375f;\n        float3 _6334 = _6309 + (l * (_6326 * len));\n        float4 _6340 = float4(_6334, 1.0f);\n        float _6345 = dot(_1030_fa_ct_vpw, _6340);\n        if (_6345 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6363 = float2(dot(_1030_fa_ct_vpx, _6340), dot(_1030_fa_ct_vpy, _6340)) / _6345.xx;\n        float _6367 = _6363.x * 0.5f;\n        float _6368 = _6367 + 0.5f;\n        if (_1030_fa_ct_a.y > 0.5f)\n        {\n            _6372 = (_6363.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6372 = 0.5f - (_6363.y * 0.5f);\n        }\n        bool _6388 = _6368 < 0.0f;\n        bool _6395;\n        if (!_6388)\n        {\n            _6395 = _6368 >= 1.0f;\n        }\n        else\n        {\n            _6395 = _6388;\n        }\n        bool _6402;\n        if (!_6395)\n        {\n            _6402 = _6372 < 0.0f;\n        }\n        else\n        {\n            _6402 = _6395;\n        }\n        bool _6409;\n        if (!_6402)\n        {\n            _6409 = _6372 >= 1.0f;\n        }\n        else\n        {\n            _6409 = _6402;\n        }\n        if (_6409)\n        {\n            break;\n        }\n        float4 _6433 = fa_screen_tex.Load(int3(clamp(int2(float2(_6368, _6372) * _1030_fa_ct_a.zw), int2(0, 0), int2(_1030_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6433.w < 0.5f)\n        {\n            continue;\n        }\n        float _6451 = (dot(_1030_fa_ct_fwd.xyz, _6334) + _1030_fa_ct_fwd.w) - _6433.x;\n        if ((_6451 > _6298) && (_6451 < _6303))\n        {\n            occ = max(occ, (1.0f - (_6326 * _6326)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6368, 0.5f - _6367), min(_6372, 1.0f - _6372))));\n        }\n    }\n    return 1.0f - (occ * _6283);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6621 = fa_baked_keep(param);\n    if (_6621 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12594 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12594;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6647 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12596 = _6647.color;\n    float _12597 = _6647.attenuation;\n    float _12598 = _6647.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6651 = shadow_always || fa_light_is_area;\n    bool _6658;\n    if (!_6651)\n    {\n        _6658 = _2820_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6658 = _6651;\n    }\n    bool _6667;\n    if (!_6658)\n    {\n        _6667 = dot(seen, _6647.direction) > 0.0f;\n    }\n    else\n    {\n        _6667 = _6658;\n    }\n    bool _6676;\n    if (!_6667)\n    {\n        _6676 = dot(coat, _6647.direction) > 0.0f;\n    }\n    else\n    {\n        _6676 = _6667;\n    }\n    bool _6683;\n    if (_6676)\n    {\n        _6683 = _6647.type == 0;\n    }\n    else\n    {\n        _6683 = _6676;\n    }\n    if (_6683 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6647.direction;\n        float _6694 = fa_shadow_factor(param_5, param_6);\n        _12598 = _6694;\n        _12596 = (_12596 * _6694) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6711;\n        if (_6676)\n        {\n            _6711 = _6647.type != 0;\n        }\n        else\n        {\n            _6711 = _6676;\n        }\n        bool _6717;\n        if (_6711)\n        {\n            _6717 = _12597 > 0.0f;\n        }\n        else\n        {\n            _6717 = _6711;\n        }\n        if (_6717)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6647.direction;\n            float _6736 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12598 = _6736;\n            _12596 = (_12596 * _6736) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6755;\n    if (_6676)\n    {\n        _6755 = _1030_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6755 = _6676;\n    }\n    bool _6761;\n    if (_6755)\n    {\n        _6761 = _12597 > 0.0f;\n    }\n    else\n    {\n        _6761 = _6755;\n    }\n    if (_6761)\n    {\n        float _6768;\n        if (_6647.type == 0)\n        {\n            _6768 = 1000000000.0f;\n        }\n        else\n        {\n            _6768 = _6647._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6647.direction;\n        float param_18 = _6768;\n        float _6786 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12598 *= _6786;\n        _12596 *= _6786;\n    }\n    float _6799 = _12597;\n    float _6800 = _6799 * _6621;\n    _12597 = _6800;\n    float3 _6804 = _12596;\n    float3 _6805 = _6804 * _6621;\n    _12596 = _6805;\n    LightSample _12613 = { _6647.direction, _6805, _6800, _12598, _6647._distance, _6647.type };\n    return _12613;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2820_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2820_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _5103 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5106;\n            if (_5103 == 0)\n            {\n                _5106 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _5114;\n                if (_5103 == 1)\n                {\n                    _5114 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _5122;\n                    if (_5103 == 2)\n                    {\n                        _5122 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _5130;\n                        if (_5103 == 3)\n                        {\n                            _5130 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _5140 = (_5103 == 4).xxx;\n                            _5130 = float3(_5140.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _5140.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _5140.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _5122 = _5130;\n                    }\n                    _5114 = _5122;\n                }\n                _5106 = _5114;\n            }\n            paint = lerp(_5106, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5162 = int(_2820_fa_shadow_cfg.x + 0.5f);\n    float _5172 = dot(world - _2820_fa_shadow_eye.xyz, _2820_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5175 = _5162 > 0;\n    bool _5184;\n    if (_5175)\n    {\n        int param = _5162 - 1;\n        _5184 = _5172 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5184 = _5175;\n    }\n    if (_5184)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5188 = _5162 > 1;\n        bool _5195;\n        if (_5188)\n        {\n            _5195 = _5172 > _2820_fa_shadow_split.x;\n        }\n        else\n        {\n            _5195 = _5188;\n        }\n        if (_5195)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5199 = _5162 > 2;\n        bool _5206;\n        if (_5199)\n        {\n            _5206 = _5172 > _2820_fa_shadow_split.y;\n        }\n        else\n        {\n            _5206 = _5199;\n        }\n        if (_5206)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5210 = _5162 > 3;\n        bool _5217;\n        if (_5210)\n        {\n            _5217 = _5172 > _2820_fa_shadow_split.z;\n        }\n        else\n        {\n            _5217 = _5210;\n        }\n        if (_5217)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_1030_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10707 = int(fa_pv_info.x + 0.5f);\n    float3 _10711;\n    if (_10707 == 0)\n    {\n        _10711 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10718;\n        if (_10707 == 1)\n        {\n            _10718 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10728 = (_10707 == 2).xxx;\n            _10718 = float3(_10728.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10728.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10728.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10711 = _10718;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10711 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _553 = int(g0.w);\n    float2 _567 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _570 = int2(_567);\n    int2 _581 = min((_570 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _586 = _567 - float2(_570);\n    int2 _612 = int2((k - ((k / _553) * _553)) * int(g0.x), ((k / _553) * int(g0.y)) + int(g1.w));\n    float4 _643 = _586.x.xxxx;\n    return lerp(lerp(fa_screen_tex.Load(int3(_612 + _570, 0)), fa_screen_tex.Load(int3(_612 + int2(_581.x, _570.y), 0)), _643), lerp(fa_screen_tex.Load(int3(_612 + int2(_570.x, _581.y), 0)), fa_screen_tex.Load(int3(_612 + _581, 0)), _643), _586.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _689 = clamp(r, 0.0f, g1.y);\n    float _694;\n    if (_689 < g1.x)\n    {\n        _694 = _689 / g1.x;\n    }\n    else\n    {\n        _694 = 1.0f + (((g0.z - 1.0f) * log(_689 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _719 = g0.z - 1.0f;\n    int _721 = int(clamp(floor(_694), 0.0f, _719));\n    float _725;\n    if (_721 == 0)\n    {\n        _725 = 0.0f;\n    }\n    else\n    {\n        _725 = g1.x * exp((g1.z * float(_721 - 1)) / _719);\n    }\n    float _763 = clamp((_689 - _725) / max((g1.x * exp((g1.z * float(_721)) / _719)) - _725, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_721 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _721 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _721;\n    float2 param_7 = s;\n    float4 _789 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _792 = _789.w;\n    float _796 = max(_792 - lo.w, 0.0f);\n    float _800;\n    if (_796 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _804 = -_796;\n        _800 = (1.0f - exp(_804 * _763)) / (1.0f - exp(_804));\n    }\n    else\n    {\n        _800 = _763;\n    }\n    return float4(lerp(lo.xyz, _789.xyz, _800.xxx), exp(-lerp(lo.w, _792, _763)));\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7271 = int2(frag) & int2(3, 3);\n    int _7274 = _7271.x;\n    int _7277 = _7271.y;\n    int _7278 = _7277 & 1;\n    int _7291 = _7277 >> 1;\n    return (float((4 * ((2 * ((_7274 & 1) ^ _7278)) + _7278)) + ((2 * ((_7274 >> 1) ^ _7291)) + _7291)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7314 = _1030_fa_retro.z > 0.5f;\n    if (_7314)\n    {\n        float3 param = c;\n        float3 _7319 = fa_linear_to_srgb(param);\n        c = _7319;\n    }\n    float _7324 = exp2(_1030_fa_retro.x) - 1.0f;\n    float _7329;\n    if (_1030_fa_retro.y > 0.5f)\n    {\n        float _7339;\n        if (gl_FragCoord.x >= _1030_fa_stereo_px.x)\n        {\n            _7339 = _1030_fa_stereo_px.x;\n        }\n        else\n        {\n            _7339 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7339, 0.0f);\n        _7329 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7329 = 0.5f;\n    }\n    c = floor((c * _7324) + _7329.xxx) / _7324.xxx;\n    if (_7314)\n    {\n        float3 param_2 = c;\n        float3 _7369 = fa_srgb_to_linear(param_2);\n        c = _7369;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12246 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12246 = -_12246;\n    }\n    float2 param = fa_uv;\n    float2 _11615 = fa_retro_uv(param);\n    bool _11622 = _1030_fa_stereo_px.x > 0.0f;\n    bool _11630;\n    if (_11622)\n    {\n        _11630 = gl_FragCoord.x >= _1030_fa_stereo_px.x;\n    }\n    else\n    {\n        _11630 = _11622;\n    }\n    float4 _11631;\n    if (_11630)\n    {\n        _11631 = _1030_fa_camera_pos_r;\n    }\n    else\n    {\n        _11631 = _1030_fa_camera_pos;\n    }\n    float3 _11643 = normalize(_11631.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12259 = { fa_world_pos, _12246, fa_world_tangent, _11615, fa_vertex_color, _11643, gl_FrontFacing };\n    SurfaceInput param_2 = _12259;\n    Surface _11651 = fa_standard_surface(param_2);\n    float3 _12285 = _11651.albedo;\n    float _12286 = _11651.alpha;\n    float3 _12287 = _11651.normal;\n    float _12288 = _11651.metallic;\n    float _12289 = _11651.roughness;\n    float _12290 = _11651.occlusion;\n    float3 _12291 = _11651.emission;\n    float _12292 = _11651.clearcoat;\n    float _12293 = _11651.clearcoat_roughness;\n    float3 _12294 = _11651.sheen_color;\n    float _12295 = _11651.sheen_roughness;\n    float _12296 = _11651.anisotropy;\n    float _12297 = _11651.anisotropy_rotation;\n    float _12298 = _11651.specular;\n    float _12299 = _11651.ior;\n    float3 _12300 = _11651.specular_color;\n    float _12301 = _11651.transmission;\n    float _12302 = _11651.thickness;\n    float3 _12303 = _11651.attenuation_color;\n    float _12304 = _11651.attenuation_distance;\n    float _12305 = _11651.hair;\n    float _12306 = _11651.hair_shift;\n    float _12307 = _11651.hair_secondary_shift;\n    float3 _12308 = _11651.hair_secondary_color;\n    float _12309 = _11651.hair_wrap;\n    float2 _12310 = _11651.hair_flow;\n    SurfaceInput _12267 = { fa_world_pos, _12246, fa_world_tangent, _11615, fa_vertex_color, _11643, gl_FrontFacing };\n    SurfaceInput param_3 = _12267;\n    Surface param_4 = _11651;\n    surface(param_3, param_4);\n    _12285 = param_4.albedo;\n    _12286 = param_4.alpha;\n    _12287 = param_4.normal;\n    _12288 = param_4.metallic;\n    _12289 = param_4.roughness;\n    _12290 = param_4.occlusion;\n    _12291 = param_4.emission;\n    _12292 = param_4.clearcoat;\n    _12293 = param_4.clearcoat_roughness;\n    _12294 = param_4.sheen_color;\n    _12295 = param_4.sheen_roughness;\n    _12296 = param_4.anisotropy;\n    _12297 = param_4.anisotropy_rotation;\n    _12298 = param_4.specular;\n    _12299 = param_4.ior;\n    _12300 = param_4.specular_color;\n    _12301 = param_4.transmission;\n    _12302 = param_4.thickness;\n    _12303 = param_4.attenuation_color;\n    _12304 = param_4.attenuation_distance;\n    _12305 = param_4.hair;\n    _12306 = param_4.hair_shift;\n    _12307 = param_4.hair_secondary_shift;\n    _12308 = param_4.hair_secondary_color;\n    _12309 = param_4.hair_wrap;\n    _12310 = param_4.hair_flow;\n    if (_1030_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _12416 = { _12285, _12286, _12287, _12288, _12289, _12290, _12291, _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310 };\n        Surface param_6 = _12416;\n        fa_ground_blend(param_5, param_6);\n        _12285 = param_6.albedo;\n        _12286 = param_6.alpha;\n        _12287 = param_6.normal;\n        _12288 = param_6.metallic;\n        _12289 = param_6.roughness;\n        _12290 = param_6.occlusion;\n        _12291 = param_6.emission;\n        _12292 = param_6.clearcoat;\n        _12293 = param_6.clearcoat_roughness;\n        _12294 = param_6.sheen_color;\n        _12295 = param_6.sheen_roughness;\n        _12296 = param_6.anisotropy;\n        _12297 = param_6.anisotropy_rotation;\n        _12298 = param_6.specular;\n        _12299 = param_6.ior;\n        _12300 = param_6.specular_color;\n        _12301 = param_6.transmission;\n        _12302 = param_6.thickness;\n        _12303 = param_6.attenuation_color;\n        _12304 = param_6.attenuation_distance;\n        _12305 = param_6.hair;\n        _12306 = param_6.hair_shift;\n        _12307 = param_6.hair_secondary_shift;\n        _12308 = param_6.hair_secondary_color;\n        _12309 = param_6.hair_wrap;\n        _12310 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _12246;\n    float3 param_9 = _12285;\n    float3 param_10 = _12287;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12285 = param_9;\n    _12287 = param_10;\n    if (_1030_fa_emissive.w < 0.5f)\n    {\n        Surface _12469 = { _12285, _12286, _12287, _12288, _12289, _12290, _12291, _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310 };\n        Surface param_11 = _12469;\n        float3 param_12 = _12246;\n        fa_apply_weather(param_11, param_12);\n        _12285 = param_11.albedo;\n        _12286 = param_11.alpha;\n        _12287 = param_11.normal;\n        _12288 = param_11.metallic;\n        _12289 = param_11.roughness;\n        _12290 = param_11.occlusion;\n        _12291 = param_11.emission;\n        _12292 = param_11.clearcoat;\n        _12293 = param_11.clearcoat_roughness;\n        _12294 = param_11.sheen_color;\n        _12295 = param_11.sheen_roughness;\n        _12296 = param_11.anisotropy;\n        _12297 = param_11.anisotropy_rotation;\n        _12298 = param_11.specular;\n        _12299 = param_11.ior;\n        _12300 = param_11.specular_color;\n        _12301 = param_11.transmission;\n        _12302 = param_11.thickness;\n        _12303 = param_11.attenuation_color;\n        _12304 = param_11.attenuation_distance;\n        _12305 = param_11.hair;\n        _12306 = param_11.hair_shift;\n        _12307 = param_11.hair_secondary_shift;\n        _12308 = param_11.hair_secondary_color;\n        _12309 = param_11.hair_wrap;\n        _12310 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_1030_fa_emissive.w > 0.5f)\n    {\n        result = _12285;\n    }\n    else\n    {\n        float3 _11714 = _12287;\n        float3 _11715 = normalize(_11714);\n        bool _11721 = _1030_fa_pv.y > 0.5f;\n        bool _11727;\n        if (_11721)\n        {\n            _11727 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11727 = _11721;\n        }\n        if (_11727)\n        {\n            float3 param_13 = _11715;\n            float3 param_14 = _11643;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12287 = _11715;\n        float3 param_15 = _11715;\n        SurfaceInput _12275 = { fa_world_pos, _12246, fa_world_tangent, _11615, fa_vertex_color, _11643, gl_FrontFacing };\n        SurfaceInput param_16 = _12275;\n        Surface _12522 = { _12285, _12286, _12287, _12288, _12289, _12290, _12291, _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310 };\n        Surface param_17 = _12522;\n        float3 param_18 = fa_indirect_diffuse(param_15);\n        float3 lit = ambient(param_16, param_17, param_18);\n        int _11750 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11750; ln++)\n        {\n            int param_19 = ln;\n            int _11763 = fa_cl_light(param_19);\n            int param_20 = _11763;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _11763;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _12246;\n            float3 param_24 = _12246;\n            float3 param_25 = _12246;\n            bool param_26 = true;\n            LightSample _11784 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput _12283 = { fa_world_pos, _12246, fa_world_tangent, _11615, fa_vertex_color, _11643, gl_FrontFacing };\n            SurfaceInput param_27 = _12283;\n            Surface _12549 = { _12285, _12286, _12287, _12288, _12289, _12290, _12291, _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310 };\n            Surface param_28 = _12549;\n            LightSample param_29 = _11784;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    float3 _11799 = result;\n    float3 _11800 = _11799 + _12291;\n    result = _11800;\n    float3 param_30 = _11800;\n    float3 param_31 = fa_world_pos;\n    float3 _11806 = fa_shadow_debug(param_30, param_31);\n    result = _11806;\n    float3 param_32 = _11806;\n    result = fa_pv_debug(param_32);\n    bool _11812 = _1030_fa_fog.w > 0.0f;\n    bool _11819;\n    if (!_11812)\n    {\n        _11819 = _1030_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11819 = _11812;\n    }\n    if (_11819)\n    {\n        bool _11835;\n        if (_11622)\n        {\n            _11835 = gl_FragCoord.x >= _1030_fa_stereo_px.x;\n        }\n        else\n        {\n            _11835 = _11622;\n        }\n        float4 _11836;\n        if (_11835)\n        {\n            _11836 = _1030_fa_camera_pos_r;\n        }\n        else\n        {\n            _11836 = _1030_fa_camera_pos;\n        }\n        float3 _11846 = fa_world_pos - _11836.xyz;\n        float _11852 = dot(_11846, _1030_fa_fog_c.xyz);\n        bool _11856 = _1030_fa_fog_c.w > 0.5f;\n        float _11857;\n        if (_11856)\n        {\n            _11857 = _11852;\n        }\n        else\n        {\n            _11857 = length(_11846);\n        }\n        float _11869 = _11857 - _1030_fa_fog_b.x;\n        if (_11869 > 0.0f)\n        {\n            float _11878 = _1030_fa_fog.w * _11869;\n            float tau = _11878 * _11878;\n            if (_1030_fa_fog_b.y > 0.0f)\n            {\n                float _11894;\n                if (_11856)\n                {\n                    _11894 = fa_world_pos.y - (_1030_fa_fog_c.y * _11852);\n                }\n                else\n                {\n                    bool _11914;\n                    if (_11622)\n                    {\n                        _11914 = gl_FragCoord.x >= _1030_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11914 = _11622;\n                    }\n                    float4 _11915;\n                    if (_11914)\n                    {\n                        _11915 = _1030_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11915 = _1030_fa_camera_pos;\n                    }\n                    _11894 = _11915.y;\n                }\n                float _11934 = lerp(_11894, fa_world_pos.y, clamp(_1030_fa_fog_b.x / _11857, 0.0f, 1.0f));\n                float _11938 = fa_world_pos.y - _11934;\n                float _11943 = _11934 - _1030_fa_fog_b.z;\n                float _11948 = fa_world_pos.y - _1030_fa_fog_b.z;\n                bool _11951 = _11943 <= 0.0f;\n                bool _11952 = !_11951;\n                bool _11958;\n                if (_11952)\n                {\n                    _11958 = _1030_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11958 = _11951;\n                }\n                float _11959;\n                if (_11958)\n                {\n                    _11959 = _1030_fa_fog_b.y;\n                }\n                else\n                {\n                    _11959 = _1030_fa_fog_b.y * exp(-min(_1030_fa_fog_b.w * _11943, 80.0f));\n                }\n                bool _11986;\n                if (_11952)\n                {\n                    _11986 = _1030_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11986 = _11951;\n                }\n                float _11987;\n                if (_11986)\n                {\n                    _11987 = _1030_fa_fog_b.y * _11943;\n                }\n                else\n                {\n                    _11987 = (_1030_fa_fog_b.y * (1.0f - exp(-min(_1030_fa_fog_b.w * _11943, 80.0f)))) / _1030_fa_fog_b.w;\n                }\n                bool _12012 = _11948 <= 0.0f;\n                bool _12019;\n                if (!_12012)\n                {\n                    _12019 = _1030_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12019 = _12012;\n                }\n                float _12020;\n                if (_12019)\n                {\n                    _12020 = _1030_fa_fog_b.y * _11948;\n                }\n                else\n                {\n                    _12020 = (_1030_fa_fog_b.y * (1.0f - exp(-min(_1030_fa_fog_b.w * _11948, 80.0f)))) / _1030_fa_fog_b.w;\n                }\n                float _12047;\n                if (abs(_11938) < 0.001000000047497451305389404296875f)\n                {\n                    _12047 = _11959;\n                }\n                else\n                {\n                    _12047 = (_12020 - _11987) / _11938;\n                }\n                tau += (_11869 * max(_12047, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_1030_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11857 - _1030_fa_retro_b.x) / max(_1030_fa_retro_b.y - _1030_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _1030_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_1030_fa_fg0.x > 0.0f)\n    {\n        bool _12141;\n        if (_11622)\n        {\n            _12141 = gl_FragCoord.x >= _1030_fa_stereo_px.x;\n        }\n        else\n        {\n            _12141 = _11622;\n        }\n        float4 _12142;\n        if (_12141)\n        {\n            _12142 = _1030_fa_camera_pos_r;\n        }\n        else\n        {\n            _12142 = _1030_fa_camera_pos;\n        }\n        float4 param_33 = _1030_fa_fg0;\n        float4 param_34 = _1030_fa_fg1;\n        float2 param_35 = (gl_FragCoord.xy - _1030_fa_fg_rect.xy) * _1030_fa_fg_rect.zw;\n        float param_36 = length(fa_world_pos - _12142.xyz);\n        float4 _12162 = fa_fog_read(param_33, param_34, param_35, param_36);\n        result = (((result - fa_fog_behind) * _12162.w) + (_12162.xyz * clamp(1.0f - fa_fog_behind_k, 0.0f, 1.0f))) + fa_fog_behind;\n    }\n    if (_1030_fa_retro.x > 0.0f)\n    {\n        float3 param_37 = result;\n        float3 _12185 = fa_retro_depth(param_37);\n        result = _12185;\n    }\n    fa_frag_color = float4(result, _12286);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_1030",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2820",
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
            "inst_name": "_1030",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2820",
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
            "inst_name": "_1030",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2820",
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
            "inst_name": "_1030",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2820",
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
