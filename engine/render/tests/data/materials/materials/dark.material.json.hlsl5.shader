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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _1024_fa_camera_pos : packoffset(c0);\n    float4 _1024_fa_ambient : packoffset(c1);\n    float4 _1024_fa_base_color : packoffset(c2);\n    float4 _1024_fa_emissive : packoffset(c3);\n    float4 _1024_fa_model_emissive : packoffset(c4);\n    float4 _1024_fa_pbr : packoffset(c5);\n    float4 _1024_fa_maps : packoffset(c6);\n    float4 _1024_fa_fog : packoffset(c7);\n    float4 _1024_fa_fog_b : packoffset(c8);\n    float4 _1024_fa_fog_c : packoffset(c9);\n    float4 _1024_fa_counts : packoffset(c10);\n    float4 _1024_fa_env_sky : packoffset(c11);\n    float4 _1024_fa_env_horizon : packoffset(c12);\n    float4 _1024_fa_time : packoffset(c13);\n    float4 _1024_fa_cl_vpx : packoffset(c14);\n    float4 _1024_fa_cl_vpy : packoffset(c15);\n    float4 _1024_fa_cl_vpw : packoffset(c16);\n    float4 _1024_fa_cl_fwd : packoffset(c17);\n    float4 _1024_fa_cl_grid : packoffset(c18);\n    float4 _1024_fa_cl_info : packoffset(c19);\n    float4 _1024_fa_layers_a : packoffset(c20);\n    float4 _1024_fa_layers_b : packoffset(c21);\n    float4 _1024_fa_layers_c : packoffset(c22);\n    float4 _1024_fa_layers_d : packoffset(c23);\n    float4 _1024_fa_ct_a : packoffset(c24);\n    float4 _1024_fa_ct_b : packoffset(c25);\n    float4 _1024_fa_ct_vpx : packoffset(c26);\n    float4 _1024_fa_ct_vpy : packoffset(c27);\n    float4 _1024_fa_ct_vpw : packoffset(c28);\n    float4 _1024_fa_ct_fwd : packoffset(c29);\n    float4 _1024_fa_tr_a : packoffset(c30);\n    float4 _1024_fa_tr_b : packoffset(c31);\n    float4 _1024_fa_probe_sh[9] : packoffset(c32);\n    float4 _1024_fa_atlas : packoffset(c41);\n    float4 _1024_fa_rpa_tile : packoffset(c42);\n    float4 _1024_fa_rpa_pos : packoffset(c43);\n    float4 _1024_fa_rpa_bx : packoffset(c44);\n    float4 _1024_fa_rpa_by : packoffset(c45);\n    float4 _1024_fa_rpa_bz : packoffset(c46);\n    float4 _1024_fa_rpb_tile : packoffset(c47);\n    float4 _1024_fa_rpb_pos : packoffset(c48);\n    float4 _1024_fa_rpb_bx : packoffset(c49);\n    float4 _1024_fa_rpb_by : packoffset(c50);\n    float4 _1024_fa_rpb_bz : packoffset(c51);\n    float4 _1024_fa_gi : packoffset(c52);\n    float4 _1024_fa_gi_px : packoffset(c53);\n    float4 _1024_fa_pv : packoffset(c54);\n    float4 _1024_fa_retro : packoffset(c55);\n    float4 _1024_fa_retro_b : packoffset(c56);\n    float4 _1024_fa_layers_e : packoffset(c57);\n    float4 _1024_fa_layers_f : packoffset(c58);\n    float4 _1024_fa_leaf_a : packoffset(c59);\n    float4 _1024_fa_leaf_b : packoffset(c60);\n    float4 _1024_fa_weather : packoffset(c61);\n    float4 _1024_fa_weather2 : packoffset(c62);\n    float4 _1024_fa_vt[5] : packoffset(c63);\n    float4 _1024_fa_weather3 : packoffset(c68);\n    float4 _1024_fa_weather4 : packoffset(c69);\n    float4 _1024_fa_camera_pos_r : packoffset(c70);\n    float4 _1024_fa_stereo_px : packoffset(c71);\n    float4 _1024_fa_fg0 : packoffset(c72);\n    float4 _1024_fa_fg1 : packoffset(c73);\n    float4 _1024_fa_fg_rect : packoffset(c74);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2814_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2814_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2814_fa_shadow_info[4] : packoffset(c20);\n    float4 _2814_fa_shadow_split : packoffset(c24);\n    float4 _2814_fa_shadow_cfg : packoffset(c25);\n    float4 _2814_fa_shadow_bias : packoffset(c26);\n    float4 _2814_fa_shadow_eye : packoffset(c27);\n    float4 _2814_fa_shadow_fwd : packoffset(c28);\n    float4 _2814_fa_shadow_lcfg : packoffset(c29);\n    float4 _2814_fa_vsm_win[12] : packoffset(c30);\n    float4 _2814_fa_vsm_ax : packoffset(c42);\n    float4 _2814_fa_vsm_ay : packoffset(c43);\n    float4 _2814_fa_vsm_az : packoffset(c44);\n    float4 _2814_fa_vsm_sel : packoffset(c45);\n    float4 _2814_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_screen_tex : register(t11);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_tex : register(t7);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7244;\n    if (_1024_fa_retro_b.z > 0.5f)\n    {\n        _7244 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7244 = uv;\n    }\n    return _7244;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _2077 = _1024_fa_cl_info.x < 0.0f;\n    bool _2084;\n    if (!_2077)\n    {\n        _2084 = _1024_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _2084 = _2077;\n    }\n    bool _2092;\n    if (!_2084)\n    {\n        _2092 = _1024_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _2092 = _2084;\n    }\n    bool _2099;\n    if (!_2092)\n    {\n        _2099 = _1024_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _2099 = _2092;\n    }\n    bool _2106;\n    if (!_2099)\n    {\n        _2106 = _1024_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _2106 = _2099;\n    }\n    if (_2106)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _2115 = float4(world_pos, 1.0f);\n    float _2121 = dot(_1024_fa_cl_vpw, _2115);\n    if (!(_2121 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2143 = float2(dot(_1024_fa_cl_vpx, _2115), dot(_1024_fa_cl_vpy, _2115)) / _2121.xx;\n    int _2147 = int(_1024_fa_cl_grid.x);\n    int _2151 = int(_1024_fa_cl_grid.y);\n    int param = (int(_1024_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_1024_fa_cl_fwd.xyz, world_pos) + _1024_fa_cl_fwd.w, _1024_fa_cl_grid.w) / _1024_fa_cl_grid.w) * _1024_fa_cl_grid.z)), 0, int(_1024_fa_cl_info.y) - 1) * _2151) + clamp(int(floor(((_2143.y * 0.5f) + 0.5f) * _1024_fa_cl_grid.y)), 0, _2151 - 1)) * _2147)) + clamp(int(floor(((_2143.x * 0.5f) + 0.5f) * _1024_fa_cl_grid.x)), 0, _2147 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2227 = fa_cluster_texel(param);\n    return int2(int(_2227.x), int(_2227.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6561 = dot(_1024_fa_ct_fwd.xyz, world_pos) + _1024_fa_ct_fwd.w;\n    float _6564 = fwidth(_6561);\n    bool _6567 = _1024_fa_ct_b.y > 0.5f;\n    bool _6574;\n    if (!_6567)\n    {\n        _6574 = _1024_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6574 = _6567;\n    }\n    if (_6574)\n    {\n        fa_rt_slope = min(1.5f * _6564, 0.100000001490116119384765625f * _6561);\n    }\n    fa_cl_ndir = int(_1024_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6589 = fa_cluster_lookup(param);\n    fa_cl_slot = _6589.x;\n    fa_cl_local = _6589.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6822;\n    if (info.x < 0.0f)\n    {\n        _6822 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6822 = info.x;\n    }\n    int _6833 = int(_6822);\n    int param = _6833 + (level >> 1);\n    float4 _6840 = fa_vt_texel(param);\n    float2 _6845;\n    if ((level & 1) == 0)\n    {\n        _6845 = _6840.xy;\n    }\n    else\n    {\n        _6845 = _6840.zw;\n    }\n    float2 _6863 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6866 = frac(uv);\n    float2 _6880 = min(floor((_6866 * _6863) * 0.0078125f.xx), ceil(_6863 * 0.0078125f.xx) - 1.0f.xx);\n    int _6896 = (int(_6845.x) + (int(_6880.y) * int(_6845.y))) + int(_6880.x);\n    int param_1 = (_6833 + 8) + (_6896 >> 2);\n    float4 _6904 = fa_vt_texel(param_1);\n    int _6907 = _6896 & 3;\n    float _6911;\n    if (_6907 == 0)\n    {\n        _6911 = _6904.x;\n    }\n    else\n    {\n        float _6919;\n        if (_6907 == 1)\n        {\n            _6919 = _6904.y;\n        }\n        else\n        {\n            float _6927;\n            if (_6907 == 2)\n            {\n                _6927 = _6904.z;\n            }\n            else\n            {\n                _6927 = _6904.w;\n            }\n            _6919 = _6927;\n        }\n        _6911 = _6919;\n    }\n    float _6941 = max(_6911 - 1.0f, 0.0f);\n    float _6945 = floor(_6941 * 0.000244140625f);\n    float _6950 = _6941 - (_6945 * 4096.0f);\n    float _6954 = floor(_6950 * 0.015625f);\n    float2 _6970 = max(floor(info.yz * exp2(-_6945)), 1.0f.xx);\n    return float4((((float2(_6950 - (_6954 * 64.0f), _6954) * 136.0f) + 4.0f.xx) + clamp((_6866 * _6970) - (min(floor(_6880 * exp2(float(level) - _6945)), ceil(_6970 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6970 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _7023 = dx * info.yz;\n    float2 _7028 = dy * info.yz;\n    float _7032 = dot(_7023, _7023);\n    float _7036 = dot(_7028, _7028);\n    float _7057 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _7066 = clamp((0.5f * log2(max(max(min(_7032, _7036), max(_7032, _7036) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _7057);\n    float _7069 = floor(_7066);\n    weight = _7066 - _7069;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7069);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_7069 + 1.0f, _7057));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _7096 = dx * tap.zw;\n    float2 _7101 = dy * tap.zw;\n    float _7109 = max(length(_7096), length(_7101)) * side;\n    float _7113;\n    if (_7109 > 4.0f)\n    {\n        _7113 = 4.0f / _7109;\n    }\n    else\n    {\n        _7113 = 1.0f;\n    }\n    return float4(_7096 * _7113, _7101 * _7113);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _7155 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _7161 = min(_7155, 128.0f.xx - _7155);\n    float3 _7175 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _7183 = (min(_7161.x, _7161.y) < 2.0f).xxx;\n    return float4(float3(_7183.x ? 0.0f.xxx.x : _7175.x, _7183.y ? 0.0f.xxx.y : _7175.y, _7183.z ? 0.0f.xxx.z : _7175.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7228 = fa_linear_to_srgb(param);\n        c = _7228;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7236 = fa_srgb_to_linear(param_1);\n            c = _7236;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _836;\n    if (i.front_facing)\n    {\n        _836 = i.world_normal;\n    }\n    else\n    {\n        _836 = -i.world_normal;\n    }\n    float3 _859 = normalize(i.world_tangent.xyz - (_836 * dot(_836, i.world_tangent.xyz)));\n    float3 _882 = normalize(((_859 * m.x) + ((cross(_836, _859) * i.world_tangent.w) * m.y)) + (_836 * m.z));\n    float3 _885;\n    if (i.front_facing)\n    {\n        _885 = _882;\n    }\n    else\n    {\n        _885 = -_882;\n    }\n    return _885;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _7373 = ddx(i.uv);\n    float2 _7377 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_1024_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _1024_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _7373;\n        float2 param_3 = _7377;\n        float param_4 = _1024_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _7373;\n        float2 param_9 = _7377;\n        float4 param_10 = param_5;\n        float param_11 = _1024_fa_vt[0].w;\n        float4 _7417 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _7373;\n        float2 param_13 = _7377;\n        float4 param_14 = param_6;\n        float param_15 = _1024_fa_vt[0].w;\n        float4 _7428 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _7417.xy, _7417.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _7428.xy, _7428.zw), param_7.xxxx);\n        if (_1024_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _1024_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _1024_fa_env_horizon.w);\n    }\n    float param_19 = _1024_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7487 = fa_tex_fix(param_21, param_22);\n    float4 _12863 = base_t;\n    _12863.x = _7487.x;\n    _12863.y = _7487.y;\n    _12863.z = _7487.z;\n    base_t = _12863;\n    float4 _7501 = (_12863 * _1024_fa_base_color) * i.vertex_color;\n    float3 _12570 = i.world_normal;\n    float2 _12593 = 0.0f.xx;\n    if (_1024_fa_maps.z > 0.5f)\n    {\n        float2 _7521 = ddx(i.uv);\n        float2 _7525 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_1024_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _1024_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7521;\n            float2 param_26 = _7525;\n            float param_27 = _1024_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _7521;\n            float2 param_32 = _7525;\n            float4 param_33 = param_28;\n            float param_34 = _1024_fa_vt[1].w;\n            float4 _7564 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7521;\n            float2 param_36 = _7525;\n            float4 param_37 = param_29;\n            float param_38 = _1024_fa_vt[1].w;\n            float4 _7575 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _7564.xy, _7564.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7575.xy, _7575.zw), param_30.xxxx);\n            if (_1024_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _1024_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _1024_fa_env_horizon.w);\n        }\n        float param_42 = _1024_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7634 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7634 * 2.0f) - 1.0f.xxx;\n        bool _7641 = _1024_fa_layers_f.w > 0.5f;\n        bool _7648;\n        if (_7641)\n        {\n            _7648 = _1024_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7648 = _7641;\n        }\n        if (_7648)\n        {\n            _12593 = m.xy;\n        }\n        else\n        {\n            float3 _7657 = m;\n            float2 _7659 = _7657.xy * _1024_fa_maps.x;\n            float3 _12872 = _7657;\n            _12872.x = _7659.x;\n            _12872.y = _7659.y;\n            m = _12872;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12872;\n            _12570 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7673 = ddx(i.uv);\n    float2 _7677 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_1024_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _1024_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7673;\n        float2 param_51 = _7677;\n        float param_52 = _1024_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7673;\n        float2 param_57 = _7677;\n        float4 param_58 = param_53;\n        float param_59 = _1024_fa_vt[2].w;\n        float4 _7716 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7673;\n        float2 param_61 = _7677;\n        float4 param_62 = param_54;\n        float param_63 = _1024_fa_vt[2].w;\n        float4 _7727 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7716.xy, _7716.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7727.xy, _7727.zw), param_55.xxxx);\n        if (_1024_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _1024_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _1024_fa_env_horizon.w);\n    }\n    float param_67 = _1024_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7785 = fa_tex_fix(param_69, param_70);\n    float4 _12876 = mrt;\n    _12876.x = _7785.x;\n    _12876.y = _7785.y;\n    _12876.z = _7785.z;\n    mrt = _12876;\n    float2 _7809 = ddx(i.uv);\n    float2 _7813 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_1024_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _1024_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7809;\n        float2 param_74 = _7813;\n        float param_75 = _1024_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7809;\n        float2 param_80 = _7813;\n        float4 param_81 = param_76;\n        float param_82 = _1024_fa_vt[3].w;\n        float4 _7852 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7809;\n        float2 param_84 = _7813;\n        float4 param_85 = param_77;\n        float param_86 = _1024_fa_vt[3].w;\n        float4 _7863 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7852.xy, _7852.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7863.xy, _7863.zw), param_78.xxxx);\n        if (_1024_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _1024_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _1024_fa_env_horizon.w);\n    }\n    float param_90 = _1024_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7922 = fa_tex_fix(param_92, param_93);\n    float2 _7934 = ddx(i.uv);\n    float2 _7938 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_1024_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _1024_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7934;\n        float2 param_97 = _7938;\n        float param_98 = _1024_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7934;\n        float2 param_103 = _7938;\n        float4 param_104 = param_99;\n        float param_105 = _1024_fa_vt[4].w;\n        float4 _7977 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7934;\n        float2 param_107 = _7938;\n        float4 param_108 = param_100;\n        float param_109 = _1024_fa_vt[4].w;\n        float4 _7988 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7977.xy, _7977.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7988.xy, _7988.zw), param_101.xxxx);\n        if (_1024_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _1024_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _1024_fa_env_horizon.w);\n    }\n    if (_1024_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _1024_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8058 = fa_tex_fix(param_115, param_116);\n    float _12575 = _1024_fa_layers_a.x;\n    float _12576 = _1024_fa_layers_a.y;\n    float _12579 = _1024_fa_layers_a.z;\n    float _12578 = _1024_fa_layers_b.w;\n    float _12581 = _1024_fa_layers_c.x;\n    if (_1024_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_1024_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12575 *= _7922.y;\n            _12576 *= _7922.z;\n            _12578 *= occ_t.w;\n        }\n        if (_1024_fa_layers_c.z > 1.5f)\n        {\n            _12579 *= mrt.x;\n            _12581 *= mrt.w;\n        }\n    }\n    Surface _12620 = { _7501.xyz, _7501.w, _12570, clamp(_1024_fa_pbr.x * _7785.z, 0.0f, 1.0f), clamp(_1024_fa_pbr.y * _7785.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_1024_fa_maps.y * (_7922.x - 1.0f)), _1024_fa_emissive.xyz + (_1024_fa_model_emissive.xyz * _8058), _12575, _12576, _1024_fa_layers_b.xyz, _12578, _12579, _1024_fa_layers_a.w, _12581, _1024_fa_layers_c.y, _1024_fa_layers_d.xyz, _1024_fa_tr_a.x, _1024_fa_tr_a.y, _1024_fa_tr_b.xyz, _1024_fa_tr_a.z, _1024_fa_layers_e.x, _1024_fa_layers_e.y, _1024_fa_layers_e.z, _1024_fa_layers_f.xyz, _1024_fa_layers_e.w, _12593 };\n    return _12620;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _10929 = fa_light_texel(param);\n    float2 _10934;\n    if ((level & 1) == 0)\n    {\n        _10934 = _10929.xy;\n    }\n    else\n    {\n        _10934 = _10929.zw;\n    }\n    float2 _10952 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10966 = min(floor((uv * _10952) * 0.0078125f.xx), ceil(_10952 * 0.0078125f.xx) - 1.0f.xx);\n    int _10982 = (int(_10934.x) + (int(_10966.y) * int(_10934.y))) + int(_10966.x);\n    int param_1 = (base_levels + 8) + (_10982 >> 2);\n    float4 _10990 = fa_light_texel(param_1);\n    int _10993 = _10982 & 3;\n    float _10997;\n    if (_10993 == 0)\n    {\n        _10997 = _10990.x;\n    }\n    else\n    {\n        float _11005;\n        if (_10993 == 1)\n        {\n            _11005 = _10990.y;\n        }\n        else\n        {\n            float _11013;\n            if (_10993 == 2)\n            {\n                _11013 = _10990.z;\n            }\n            else\n            {\n                _11013 = _10990.w;\n            }\n            _11005 = _11013;\n        }\n        _10997 = _11005;\n    }\n    float _11027 = max(_10997 - 1.0f, 0.0f);\n    float _11031 = floor(_11027 * 0.000244140625f);\n    float _11036 = _11027 - (_11031 * 4096.0f);\n    float _11040 = floor(_11036 * 0.015625f);\n    float2 _11056 = max(floor(g0.yz * exp2(-_11031)), 1.0f.xx);\n    return float4(((float2(_11036 - (_11040 * 64.0f), _11040) * 136.0f) + 4.0f.xx) + clamp((uv * _11056) - (min(floor(_10966 * exp2(float(level) - _11031)), ceil(_11056 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _11056);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _11103 = int(_1024_fa_retro_b.w + 0.5f);\n    int param = _11103 - 1;\n    float4 _11108 = fa_light_texel(param);\n    int param_1 = _11103;\n    float4 _11113 = fa_light_texel(param_1);\n    int param_2 = _11103 + 1;\n    float4 _11118 = fa_light_texel(param_2);\n    int param_3 = _11103 + 2;\n    float4 _11123 = fa_light_texel(param_3);\n    int param_4 = _11103 + 3;\n    float4 _11128 = fa_light_texel(param_4);\n    int param_5 = _11103 + 4;\n    float4 _11133 = fa_light_texel(param_5);\n    float4 _11139 = float4(world, 1.0f);\n    float _11146 = dot(_11113, _11139);\n    float3 _11153 = ddx(world);\n    float3 _11156 = ddy(world);\n    float2 _11161 = _11128.xy;\n    float2 _11164 = (float3(dot(_11108, _11139), _11146, dot(_11118, _11139)).xz * _11161) + 0.5f.xx;\n    bool _11168 = any(bool2(_11164.x < 0.0f.xx.x, _11164.y < 0.0f.xx.y));\n    bool _11175;\n    if (!_11168)\n    {\n        _11175 = any(bool2(_11164.x > 1.0f.xx.x, _11164.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _11175 = _11168;\n    }\n    if (_11175)\n    {\n        return;\n    }\n    float3 _11181 = _11108.xyz;\n    float3 _11185 = _11118.xyz;\n    float2 _11193 = _11123.yz;\n    float2 _11194 = (float2(dot(_11181, _11153), dot(_11185, _11153)) * _11161) * _11193;\n    float2 _11210 = (float2(dot(_11181, _11156), dot(_11185, _11156)) * _11161) * _11193;\n    float _11214 = dot(_11194, _11194);\n    float _11218 = dot(_11210, _11210);\n    float4 param_6 = _11123;\n    int param_7 = int(_11123.x + 0.5f);\n    float2 param_8 = _11164;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_11214, _11218), max(_11214, _11218) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _11128.z - 1.0f));\n    float4 _11251 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _11256 = _11251.xy - 0.5f.xx;\n    float2 _11259 = floor(_11256);\n    int2 _11260 = int2(_11259);\n    float2 _11271 = _11256 - _11259;\n    float4 _11278 = fa_emissive_tex.Load(int3(_11260, 0));\n    float4 _11286 = fa_emissive_tex.Load(int3(_11260 + int2(1, 0), 0));\n    float4 _11294 = fa_emissive_tex.Load(int3(_11260 + int2(0, 1), 0));\n    float4 _11302 = fa_emissive_tex.Load(int3(_11260 + int2(1, 1), 0));\n    int2 _11309 = _11260 + int2(int(_11123.w + 0.5f), 0);\n    float4 _11311 = fa_emissive_tex.Load(int3(_11309, 0));\n    float4 _11321 = fa_emissive_tex.Load(int3(_11309 + int2(1, 0), 0));\n    float4 _11331 = fa_emissive_tex.Load(int3(_11309 + int2(0, 1), 0));\n    float4 _11341 = fa_emissive_tex.Load(int3(_11309 + int2(1, 1), 0));\n    float _11352 = ((_11278.w * 65280.0f) + (_11311.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11361 = ((_11286.w * 65280.0f) + (_11321.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11370 = ((_11294.w * 65280.0f) + (_11331.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11379 = ((_11302.w * 65280.0f) + (_11341.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11386 = _11271.x;\n    float _11394 = _11271.y;\n    float _11397 = _11133.y;\n    float _11412 = 1.0f - smoothstep(0.0f, _1024_fa_leaf_b.w, (_11146 - (_11133.x + (lerp(lerp(_11352, _11361, _11386), lerp(_11370, _11379, _11386), _11394) * _11397))) * _11133.z);\n    if (_11412 <= 0.0f)\n    {\n        return;\n    }\n    float4 _11423 = _11386.xxxx;\n    float4 _11433 = _11394.xxxx;\n    float4 _11434 = lerp(lerp(_11278, _11286, _11423), lerp(_11294, _11302, _11423), _11433);\n    float4 _11451 = lerp(lerp(_11311, _11321, _11423), lerp(_11331, _11341, _11423), _11433);\n    float2 _11461 = 1.0f.xx / max(_11161 * _11251.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _11499 = (_11451.xy * 2.0f) - 1.0f.xx;\n    float3 _11519 = (normalize(float3(-((lerp(_11361 - _11352, _11379 - _11370, _11394) * _11397) / _11461.x), 1.0f, -((lerp(_11370 - _11352, _11379 - _11361, _11386) * _11397) / _11461.y))) * sqrt(max(1.0f - dot(_11499, _11499), 0.0f))) + float3(_11499.x, 0.0f, _11499.y);\n    float3 _11544;\n    if (_11128.w > 0.5f)\n    {\n        float3 param_10 = _11434.xyz;\n        float param_11 = 1.0f;\n        float3 _11551 = fa_tex_fix(param_10, param_11);\n        _11544 = _11551;\n    }\n    else\n    {\n        _11544 = _11434.xyz;\n    }\n    float3 _11557 = _11412.xxx;\n    s.albedo = lerp(s.albedo, _11544, _11557);\n    s.normal = normalize(lerp(s.normal, normalize(((_11181 * _11519.x) + (_11113.xyz * _11519.y)) + (_11185 * _11519.z)), _11557));\n    s.roughness = lerp(s.roughness, _11451.z, _11412);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2307 = rect.zw - rect.xy;\n    float2 _2311 = _2307 * atlas;\n    float2 _2315 = ddx * _2311;\n    float2 _2319 = ddy * _2311;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2307), clamp(0.5f * log2(max(max(dot(_2315, _2315), dot(_2319, _2319)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2352 = _1024_fa_counts.y < 0.5f;\n    bool _2359;\n    if (!_2352)\n    {\n        _2359 = _1024_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2359 = _2352;\n    }\n    if (_2359)\n    {\n        return;\n    }\n    float3 _2365 = ddx(world_pos);\n    float3 _2368 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2372 = fa_cluster_texel(param);\n    int _2376 = int(_2372.w);\n    if (_2376 < 1)\n    {\n        return;\n    }\n    int _2386 = int(_1024_fa_counts.y + 0.5f);\n    int param_1 = _2386;\n    float4 _2390 = fa_light_texel(param_1);\n    float2 _2393 = _2390.yz;\n    int _2397 = int(_2390.w);\n    int param_2 = _2386 + 1;\n    float4 _2402 = fa_light_texel(param_2);\n    float _2403 = _2402.x;\n    int _2409 = int(_1024_fa_counts.w + 0.5f) - 1;\n    int _2413 = int(_2372.z);\n    float3 _2678;\n    for (int k = 0; k < _2376; k++)\n    {\n        int _2426 = _2413 + k;\n        int param_3 = _2397 + (_2426 >> 2);\n        int _2443 = (_2386 + 2) + (int(fa_light_texel(param_3)[_2426 & 3]) * 7);\n        int param_4 = _2443 + 6;\n        float4 _2448 = fa_light_texel(param_4);\n        if (((int(_2448.w + 0.5f) >> _2409) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2443;\n        float4 _2463 = fa_light_texel(param_5);\n        int param_6 = _2443 + 1;\n        float4 _2468 = fa_light_texel(param_6);\n        int param_7 = _2443 + 2;\n        float4 _2473 = fa_light_texel(param_7);\n        float3 _2476 = _2463.xyz;\n        float _2481 = dot(_2476, world_pos) + _2463.w;\n        float3 _2483 = _2468.xyz;\n        float _2488 = dot(_2483, world_pos) + _2468.w;\n        float3 _2490 = _2473.xyz;\n        float _2495 = dot(_2490, world_pos) + _2473.w;\n        bool _2500 = abs(_2481) > 0.5f;\n        bool _2508;\n        if (!_2500)\n        {\n            _2508 = abs(_2488) > 0.5f;\n        }\n        else\n        {\n            _2508 = _2500;\n        }\n        bool _2516;\n        if (!_2508)\n        {\n            _2516 = abs(_2495) > 0.5f;\n        }\n        else\n        {\n            _2516 = _2508;\n        }\n        if (_2516)\n        {\n            continue;\n        }\n        float _2531 = clamp(dot(geo_normal, normalize(_2490)) * _2448.z, 0.0f, 1.0f);\n        if (_2531 <= 0.0f)\n        {\n            continue;\n        }\n        float _2551 = (clamp((0.5f - abs(_2495)) * 10.0f, 0.0f, 1.0f) * _2531) * _2448.x;\n        float2 _2559 = float2(_2481 + 0.5f, 0.5f - _2488);\n        float2 _2569 = float2(dot(_2476, _2365), dot(_2483, _2365));\n        float2 _2579 = float2(dot(_2476, _2368), dot(_2483, _2368));\n        int param_8 = _2443 + 5;\n        float4 _2584 = fa_light_texel(param_8);\n        int param_9 = _2443 + 3;\n        float4 _2589 = fa_light_texel(param_9);\n        int param_10 = _2443 + 4;\n        float4 _2594 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2584.xyz;\n        bool _2604 = _2589.z > _2589.x;\n        if (_2604)\n        {\n            float4 param_11 = _2589;\n            float2 param_12 = _2559;\n            float2 param_13 = _2393;\n            float2 param_14 = _2569;\n            float2 param_15 = _2579;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2403 > 0.5f) && (_2403 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2630 = fa_dc_to_linear(param_16);\n                float4 _12689 = tx;\n                _12689.x = _2630.x;\n                _12689.y = _2630.y;\n                _12689.z = _2630.z;\n                tx = _12689;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2551 * tex_a) * _2584.w, 0.0f, 1.0f).xxx);\n        if (_2594.z > _2594.x)\n        {\n            float4 param_17 = _2594;\n            float2 param_18 = _2559;\n            float2 param_19 = _2393;\n            float2 param_20 = _2569;\n            float2 param_21 = _2579;\n            float4 _2674 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2403 > 1.5f)\n            {\n                float3 param_22 = _2674.xyz;\n                float3 _2684 = fa_dc_to_srgb(param_22);\n                _2678 = _2684;\n            }\n            else\n            {\n                _2678 = _2674.xyz;\n            }\n            float3 _2693 = (_2678 * 2.0f) - 1.0f.xxx;\n            float2 _2698 = _2693.xy * _2448.y;\n            float3 _2720 = (normalize(_2476) * _2698.x) + (normalize(_2483) * _2698.y);\n            float3 _2723 = normalize(normal);\n            normal = normalize(lerp(_2723, normalize((_2723 * max(_2693.z, 0.0500000007450580596923828125f)) + (_2720 - (_2723 * dot(_2723, _2720)))), clamp(_2551 * (_2604 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8393 = ix < org.x;\n    bool _8402;\n    if (!_8393)\n    {\n        _8402 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8402 = _8393;\n    }\n    bool _8410;\n    if (!_8402)\n    {\n        _8410 = iz < org.y;\n    }\n    else\n    {\n        _8410 = _8402;\n    }\n    bool _8419;\n    if (!_8410)\n    {\n        _8419 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8419 = _8410;\n    }\n    if (_8419)\n    {\n        return 0.0f;\n    }\n    int _8429 = ((ix & 31) * 32) + (iz & 31);\n    int _8434 = base + (_8429 >> 2);\n    float4 _8445 = fa_light_tex.Load(int3(int2(_8434 & 1023, _8434 >> 10), 0));\n    int _8448 = _8429 & 3;\n    float _8452;\n    if (_8448 == 0)\n    {\n        _8452 = _8445.x;\n    }\n    else\n    {\n        float _8460;\n        if (_8448 == 1)\n        {\n            _8460 = _8445.y;\n        }\n        else\n        {\n            float _8468;\n            if (_8448 == 2)\n            {\n                _8468 = _8445.z;\n            }\n            else\n            {\n                _8468 = _8445.w;\n            }\n            _8460 = _8468;\n        }\n        _8452 = _8460;\n    }\n    return float(y < (_8452 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_1024_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8498 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8503 = _8498.xz - 0.5f.xx;\n    float2 _8506 = floor(_8503);\n    float2 _8510 = _8503 - _8506;\n    int _8514 = int(_8506.x);\n    int _8518 = int(_8506.y);\n    int _8522 = int(_1024_fa_weather3.x);\n    int2 _8530 = int2(int(_1024_fa_weather3.y), int(_1024_fa_weather3.z));\n    int param = _8514;\n    int param_1 = _8518;\n    float _8538 = _8498.y;\n    float param_2 = _8538;\n    int param_3 = _8522;\n    int2 param_4 = _8530;\n    int _8546 = _8514 + 1;\n    int param_5 = _8546;\n    int param_6 = _8518;\n    float param_7 = _8538;\n    int param_8 = _8522;\n    int2 param_9 = _8530;\n    int _8560 = _8518 + 1;\n    int param_10 = _8514;\n    int param_11 = _8560;\n    float param_12 = _8538;\n    int param_13 = _8522;\n    int2 param_14 = _8530;\n    int param_15 = _8546;\n    int param_16 = _8560;\n    float param_17 = _8538;\n    int param_18 = _8522;\n    int2 param_19 = _8530;\n    float _8590 = _8510.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8590), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8590), _8510.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _1024_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8180 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8190 = _8180 + dot(_8180, _8180.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8190.x + _8190.y) * _8190.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8204 = floor(p);\n    float2 _8207 = frac(p);\n    float2 _8215 = (_8207 * _8207) * (3.0f.xx - (_8207 * 2.0f));\n    float2 _8220 = mod(_8204, period.xx);\n    float2 _8227 = mod(_8204 + 1.0f.xx, period.xx);\n    float2 param = _8220;\n    float2 param_1 = float2(_8227.x, _8220.y);\n    float _8239 = _8215.x;\n    float2 param_2 = float2(_8220.x, _8227.y);\n    float2 param_3 = _8227;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8239), lerp(fa_hash21(param_2), fa_hash21(param_3), _8239), _8215.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8282 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8282 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8290 = xz * 3.0f;\n    float2 _8296 = mod(floor(_8290), 3840.0f.xx);\n    float2 param = _8296 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8314 = frac(_8290) - 0.5f.xx;\n    float2 param_1 = _8296 + 3.0f.xx;\n    float2 param_2 = _8296 + 29.0f.xx;\n    float2 _8332 = _8314 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8296 + 17.0f.xx;\n    float _8344 = frac((_1024_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8347 = length(_8332);\n    float _8352 = _8347 - (_8344 * 0.3499999940395355224609375f);\n    return (_8332 / max(_8347, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8352 * 70.0f) * (((1.0f - _8344) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8352)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8314.x), abs(_8314.y))))) * _8282);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8606 = clamp(_1024_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8606;\n    float _8610 = clamp(_1024_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8610;\n    float _8614 = clamp(_1024_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8614;\n    if (((_8606 <= 0.0f) && (_8610 <= 0.0f)) && (_8614 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8632 = 1.0f - fa_shelter(param);\n    float _8634 = wet;\n    float _8635 = _8634 * _8632;\n    wet = _8635;\n    float _8637 = snow;\n    float _8638 = _8637 * _8632;\n    snow = _8638;\n    float _8640 = pud;\n    float _8641 = _8640 * _8632;\n    pud = _8641;\n    if (((_8635 <= 0.0f) && (_8638 <= 0.0f)) && (_8641 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8656 = s.normal;\n    float _8660 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8656).y);\n    float _8663 = s.metallic;\n    float _8665 = 1.0f - clamp(_8663, 0.0f, 1.0f);\n    float _8669 = 1.0f - _8660;\n    float _8670 = wet * _8669;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8670) * _8665));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8670);\n    float _8693 = (0.300000011920928955078125f * _8670) * _8665;\n    if (_8693 > s.clearcoat)\n    {\n        s.clearcoat = _8693;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8706;\n    if (pud > 0.0f)\n    {\n        _8706 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8706 = 0.0f;\n    }\n    if (_8706 > 0.0f)\n    {\n        float2 _8724 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8724 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8724 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8757 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8706) * _8669;\n        if (_8757 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8757.xxx);\n            float _8772 = clamp(_1024_fa_weather2.x, 0.0f, 1.0f);\n            if (_8772 > 0.0f)\n            {\n                float2 param_5 = _8724;\n                float param_6 = _8772;\n                float param_7 = fa_footprint;\n                float2 _8784 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8784.x, 0.0f, _8784.y) * _8757);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8757));\n            s.metallic *= (1.0f - _8757);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8757);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8757);\n            s.clearcoat = max(s.clearcoat, _8757);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_1024_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8660 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8669;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8660);\n    s.clearcoat *= _8669;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9492 = float(3 << rootLevel);\n    float span = _9492;\n    float3 _9498 = floor(rel / _9492.xxx);\n    bool _9501 = any(bool3(_9498.x < 0.0f.xxx.x, _9498.y < 0.0f.xxx.y, _9498.z < 0.0f.xxx.z));\n    bool _9509;\n    if (!_9501)\n    {\n        _9509 = any(bool3(_9498.x >= dims.x, _9498.y >= dims.y, _9498.z >= dims.z));\n    }\n    else\n    {\n        _9509 = _9501;\n    }\n    if (_9509)\n    {\n        return 0;\n    }\n    int _9529 = int((_9498.x + (dims.x * (_9498.y + (dims.y * _9498.z)))) + 0.5f);\n    int param = base + (_9529 / 4);\n    int code = int(fa_light_texel(param)[_9529 & 3]);\n    float3 org = _9498 * span;\n    int _9547 = rootLevel + 2;\n    for (int k = 0; (k < _9547) && (code > 0); k++)\n    {\n        float _9560 = span;\n        float _9561 = _9560 * 0.5f;\n        span = _9561;\n        float3 _9563 = org;\n        float3 _9568 = step(_9563 + _9561.xxx, rel);\n        org = _9563 + (_9568 * _9561);\n        int _9586 = int(((_9568.x + (2.0f * _9568.y)) + (4.0f * _9568.z)) + 0.5f);\n        int param_1 = (base + code) + (_9586 / 4);\n        code = int(fa_light_texel(param_1)[_9586 & 3]);\n    }\n    int _9603;\n    if (code < 0)\n    {\n        _9603 = -code;\n    }\n    else\n    {\n        _9603 = 0;\n    }\n    return _9603;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6020_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6020_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5981 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5984 = _5981.x;\n    float _5986 = _5981.z;\n    float2 e = float2(_5984, _5986);\n    if (_5981.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5986)) * ((_5984 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5984)) * ((_5986 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9618 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9626 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9634 = fa_light_texel(param_2);\n    float _9638 = max(_9618.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9646 = (fa_world_pos - _9618.xyz) / _9638.xxx;\n    int _9653 = region + int(_9634.x + 0.5f);\n    int param_3 = _9653;\n    float3 param_4 = _9646;\n    float3 param_5 = _9626.xyz;\n    int param_6 = int(_9626.w + 0.5f);\n    int _9667 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9667 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9681 = _9646 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9685 = _9653 + _9667;\n    int param_7 = _9685;\n    float4 _9687 = fa_light_texel(param_7);\n    bool _9691 = _9687.x < 0.0f;\n    int _9694;\n    if (_9691)\n    {\n        _9694 = min(int(_9687.y + 0.5f), 8);\n    }\n    else\n    {\n        _9694 = 1;\n    }\n    float _9708 = 0.3257350027561187744140625f * n.y;\n    float _9712 = 0.3257350027561187744140625f * n.z;\n    float _9716 = 0.3257350027561187744140625f * n.x;\n    float _9723 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9730 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9739 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9746 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9759 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _9769 = 8 + int(_9634.w);\n    int _9781;\n    float _9937;\n    float _9950;\n    float _9964;\n    for (int i = 0; i < _9694; i++)\n    {\n        if (_9691)\n        {\n            int param_8 = (_9685 + 1) + (i / 4);\n            _9781 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9781 = _9667;\n        }\n        float4 brick = _9687;\n        if (_9691)\n        {\n            int param_9 = _9653 + _9781;\n            brick = fa_light_texel(param_9);\n        }\n        int _9814 = int(brick.x + 0.5f);\n        int _9817 = _9814 & 15;\n        float _9821 = float(1 << _9817);\n        bool _9824 = !_9691;\n        bool _9830;\n        if (_9824)\n        {\n            _9830 = (_9814 & 16) != 0;\n        }\n        else\n        {\n            _9830 = _9824;\n        }\n        bool _9834 = (_9814 & 32) != 0;\n        float3 spot = _9646;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9691)\n        {\n            float3 _9843 = spot;\n            float3 _9852 = clamp(_9843, brick.yzw, brick.yzw + (3.0f * _9821).xxx);\n            float _9859 = 1.0f - (length(_9843 - _9852) / _9821);\n            within = _9859;\n            spot = _9852;\n            if (!(_9859 > 0.0f))\n            {\n                continue;\n            }\n            float _9869 = 1.0f - within;\n            pull = within / max(_9869 * _9869, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9638 * _9821;\n            info.x = float(_9817);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9896 = (spot - brick.yzw) / _9821.xxx;\n        float3 _9899 = floor(_9896);\n        float3 _9900 = clamp(_9899, 0.0f.xxx, 2.0f.xxx);\n        float3 _9905 = clamp(_9896 - _9900, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _9769; k++)\n        {\n            float _9923 = float(k & 1);\n            float _9927 = float((k >> 1) & 1);\n            float _9931 = float((k >> 2) & 1);\n            if (_9923 > 0.5f)\n            {\n                _9937 = _9905.x;\n            }\n            else\n            {\n                _9937 = 1.0f - _9905.x;\n            }\n            if (_9927 > 0.5f)\n            {\n                _9950 = _9905.y;\n            }\n            else\n            {\n                _9950 = 1.0f - _9905.y;\n            }\n            if (_9931 > 0.5f)\n            {\n                _9964 = _9905.z;\n            }\n            else\n            {\n                _9964 = 1.0f - _9905.z;\n            }\n            float w = (_9937 * _9950) * _9964;\n            float3 _9978 = _9900 + float3(_9923, _9927, _9931);\n            int _9991 = int(((_9978.x + (4.0f * _9978.y)) + (16.0f * _9978.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9653 + _9781) + 1) + (_9991 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10011 = int(blocks[_9991 & 3]);\n            if (_10011 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_10011 < 0))\n            {\n                continue;\n            }\n            float2 _10038 = float2(float(_10011 % 102) * 10.0f, 1024.0f + (float(_10011 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9834)\n            {\n                float2 param_11 = _10038 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _10061 = ((_9681 - (brick.yzw + (_9978 * _9821))) * _9638) - moved;\n            float _10064 = length(_10061);\n            if (_10064 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _10073 = _10061 / _10064.xxx;\n                float _10080 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_10073, n)) * 0.5f);\n                w *= (_10080 * _10080);\n                if (!_9830)\n                {\n                    float3 param_12 = _10073;\n                    float2 param_13 = (_10038 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _10101 = fa_gi_fetch(param_13);\n                    float _10108 = min(_10064 / _9634.y, 1.0f);\n                    float _10111 = _10101.x;\n                    if (_10108 > _10111)\n                    {\n                        float _10124 = max(_10101.y - (_10111 * _10111), 0.0f);\n                        float _10129 = _10108 - _10111;\n                        float _10138 = _10124 / max(_10124 + (_10129 * _10129), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_10138 * _10138) * _10138);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _10038 + float2(0.5f, 10.5f);\n            float4 _10158 = fa_gi_fetch(param_14);\n            float2 param_15 = _10038 + float2(1.5f, 10.5f);\n            float4 _10163 = fa_gi_fetch(param_15);\n            float2 param_16 = _10038 + float2(2.5f, 10.5f);\n            float4 _10168 = fa_gi_fetch(param_16);\n            float2 param_17 = _10038 + float2(3.5f, 10.5f);\n            float4 _10173 = fa_gi_fetch(param_17);\n            float2 param_18 = _10038 + float2(4.5f, 10.5f);\n            float4 _10178 = fa_gi_fetch(param_18);\n            float2 param_19 = _10038 + float2(5.5f, 10.5f);\n            float4 _10183 = fa_gi_fetch(param_19);\n            float2 param_20 = _10038 + float2(6.5f, 10.5f);\n            here += ((((((((((_10158.xyz * 0.2820948064327239990234375f) + (float3(_10158.w, _10163.xy) * _9708)) + (float3(_10163.zw, _10168.x) * _9712)) + (_10168.yzw * _9716)) + (_10173.xyz * _9723)) + (float3(_10173.w, _10178.xy) * _9730)) + (float3(_10178.zw, _10183.x) * _9739)) + (_10183.yzw * _9746)) + (fa_gi_fetch(param_20).xyz * _9759)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _10274 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_10274 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_10274 / total));\n        weights += _10274;\n        if (_9824 || (_10274 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9899, 1.0f.xxx), 2.0f);\n        }\n        if (_9691 && (_10274 > strongest))\n        {\n            strongest = _10274;\n            spacing = _9638 * _9821;\n            info.x = float(_9817);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9634.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _10348 = !moving;\n    bool _10355;\n    if (_10348)\n    {\n        _10355 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10355 = _10348;\n    }\n    if (_10355)\n    {\n        return;\n    }\n    float4 _10360 = slot;\n    float _10362 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10360;\n    spacing = _10362;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _10371 = left * layer.w;\n    bool _10374 = !(left > 0.001000000047497451305389404296875f);\n    bool _10381;\n    if (!_10374)\n    {\n        _10381 = !(_10371 > 0.0f);\n    }\n    else\n    {\n        _10381 = _10374;\n    }\n    if (_10381)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10371);\n    left -= _10371;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _10399 = int(_1024_fa_pv.x + 0.5f);\n    int _10404 = int(_1024_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10404) && (i < 8); i++)\n    {\n        int param = _10399;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10447 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10447;\n        if (!(_10447.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10404 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_1024_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5961 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5961;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_1024_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6077 = (1.0f - _1024_fa_rpa_tile.w) - _1024_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6082 = _1024_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6077 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6082)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1024_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6077;\n            }\n        }\n        else\n        {\n            amb = _1024_fa_ambient.xyz * _6077;\n        }\n    }\n    bool _6133 = _1024_fa_rpa_tile.w > 0.0f;\n    if (_6133)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1024_fa_rpa_tile.xy;\n            float param_4 = _1024_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _1024_fa_rpa_tile.w);\n        }\n    }\n    bool _6164 = _1024_fa_rpb_tile.w > 0.0f;\n    if (_6164)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1024_fa_rpb_tile.xy;\n            float param_7 = _1024_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _1024_fa_rpb_tile.w);\n        }\n    }\n    if ((_6082 || _6133) || _6164)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8873 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8878 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8883 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8888 = fa_light_texel(param_3);\n    bool _8891 = _8888.z < 0.5f;\n    bool _8899;\n    if (!_8891)\n    {\n        _8899 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8899 = _8891;\n    }\n    if (_8899)\n    {\n        return 0.0f.xxx;\n    }\n    float _8906 = max(_8873.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8909 = _8878.xyz;\n    float3 _8913 = _8873.xyz;\n    float3 _8917 = (fa_world_pos - _8913) / _8906.xxx;\n    float3 _8926 = min(_8917 + 0.5f.xxx, (_8909 - 0.5f.xxx) - _8917);\n    float _8935 = min(_8926.x, min(_8926.y, _8926.z));\n    if (!(_8935 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8950 = _8909 - 1.0f.xxx;\n    float3 _8951 = clamp(_8917, 0.0f.xxx, _8950);\n    float3 _8959 = min(floor(_8951), max(_8909 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8963 = _8951 - _8959;\n    float3 _8975 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8906));\n    int _8980 = int(_8883.y + 0.5f);\n    float _8985 = 0.3257350027561187744140625f * n.y;\n    float _8989 = 0.3257350027561187744140625f * n.z;\n    float _8993 = 0.3257350027561187744140625f * n.x;\n    float _9000 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9007 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9016 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9023 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9036 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9043 = 8 + int(_8888.w);\n    float _9070;\n    float _9083;\n    float _9097;\n    for (int k = 0; k < _9043; k++)\n    {\n        float _9056 = float(k & 1);\n        float _9060 = float((k >> 1) & 1);\n        float _9064 = float((k >> 2) & 1);\n        if (_9056 > 0.5f)\n        {\n            _9070 = _8963.x;\n        }\n        else\n        {\n            _9070 = 1.0f - _8963.x;\n        }\n        if (_9060 > 0.5f)\n        {\n            _9083 = _8963.y;\n        }\n        else\n        {\n            _9083 = 1.0f - _8963.y;\n        }\n        if (_9064 > 0.5f)\n        {\n            _9097 = _8963.z;\n        }\n        else\n        {\n            _9097 = 1.0f - _8963.z;\n        }\n        float _9107 = (_9070 * _9083) * _9097;\n        if (!(_9107 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9120 = min(_8959 + float3(_9056, _9060, _9064), _8950);\n        int _9140 = int(((_8883.x + _9120.x) + (_8878.x * (_9120.y + (_8878.y * _9120.z)))) + 0.5f);\n        float2 _9154 = float2(float(_9140 % _8980) * 10.0f, 1024.0f + (float(_9140 / _8980) * 11.0f));\n        float2 param_4 = _9154 + float2(9.5f, 10.5f);\n        float4 _9162 = fa_gi_fetch(param_4);\n        bool _9165 = _9162.y < 0.5f;\n        bool _9174;\n        if (!_9165)\n        {\n            _9174 = _9162.x > _8888.y;\n        }\n        else\n        {\n            _9174 = _9165;\n        }\n        if (_9174)\n        {\n            continue;\n        }\n        float3 _9186 = _8975 - (_8913 + (_9120 * _8906));\n        float _9189 = length(_9186);\n        float3 _9195 = _9186 / max(_9189, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9205 = max(9.9999997473787516355514526367188e-05f, (dot(-_9195, n) + 1.0f) * 0.5f);\n        float w = _9107 * (_9205 * _9205);\n        float3 param_5 = _9195;\n        float2 param_6 = (_9154 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9225 = fa_gi_fetch(param_6);\n        float _9232 = _9189 / max(_8883.z, 9.9999997473787516355514526367188e-05f);\n        float _9235 = _9225.x;\n        if (_9232 > _9235)\n        {\n            float _9248 = max(_9225.y - (_9235 * _9235), 0.0f);\n            float _9253 = _9232 - _9235;\n            float _9262 = _9248 / max(_9248 + (_9253 * _9253), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9262 * _9262) * _9262);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9154 + float2(0.5f, 10.5f);\n        float2 param_8 = _9154 + float2(1.5f, 10.5f);\n        float2 param_9 = _9154 + float2(2.5f, 10.5f);\n        float2 param_10 = _9154 + float2(3.5f, 10.5f);\n        float2 param_11 = _9154 + float2(4.5f, 10.5f);\n        float2 param_12 = _9154 + float2(5.5f, 10.5f);\n        float2 param_13 = _9154 + float2(6.5f, 10.5f);\n        float2 param_14 = _9154 + float2(7.5f, 10.5f);\n        float2 param_15 = _9154 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8985)) + (fa_gi_fetch(param_9).xyz * _8989)) + (fa_gi_fetch(param_10).xyz * _8993)) + (fa_gi_fetch(param_11).xyz * _9000)) + (fa_gi_fetch(param_12).xyz * _9007)) + (fa_gi_fetch(param_13).xyz * _9016)) + (fa_gi_fetch(param_14).xyz * _9023)) + (fa_gi_fetch(param_15).xyz * _9036)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8935 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9389;\n    if (_1024_fa_gi.z > 0.5f)\n    {\n        _9389 = _8888.x;\n    }\n    else\n    {\n        _9389 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8883.w * _9389);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _9409 = _1024_fa_stereo_px.x > 0.0f;\n    bool _9417;\n    if (_9409)\n    {\n        _9417 = gl_FragCoord.x >= _1024_fa_stereo_px.x;\n    }\n    else\n    {\n        _9417 = _9409;\n    }\n    float4 _9418;\n    if (_9417)\n    {\n        _9418 = _1024_fa_camera_pos_r;\n    }\n    else\n    {\n        _9418 = _1024_fa_camera_pos;\n    }\n    float3 _9430 = normalize(_9418.xyz - fa_world_pos);\n    int _9435 = int(_1024_fa_gi.x + 0.5f);\n    int _9440 = int(_1024_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9440) && (k < 8); k++)\n    {\n        int param = _9435 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9430;\n        float3 _9465 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9470 = param_3 * left;\n        acc += (_9465 * _9470);\n        left -= _9470;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _10748 = 1.0f - fa_pv_cover;\n    float left = _10748;\n    if ((_1024_fa_gi.y > 0.5f) && (_10748 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10763 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10763;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_1024_fa_gi_px.x > 0.5f)\n    {\n        float4 _10804 = float4(fa_world_pos, 1.0f);\n        float2 _10823 = float2(dot(_1024_fa_ct_vpx, _10804), dot(_1024_fa_ct_vpy, _10804)) / max(dot(_1024_fa_ct_vpw, _10804), 9.9999997473787516355514526367188e-05f).xx;\n        float _10832;\n        if (_1024_fa_ct_a.y > 0.5f)\n        {\n            _10832 = (_10823.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10832 = 0.5f - (_10823.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_10823.x * 0.5f) + 0.5f, _10832) * _1024_fa_ct_a.zw), int2(0, 0), int2(_1024_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_1024_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1024_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_1024_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_1024_fa_cl_info.x) + int(_1024_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_1024_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6491;\n    if (fa_lm.z > 0.5f)\n    {\n        _6491 = 0.0f;\n    }\n    else\n    {\n        _6491 = (1.0f - clamp(_1024_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _6507 = _1024_fa_gi_px.y > 0.5f;\n    if ((_6491 >= 1.0f) && (!_6507))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _6522 = fa_light_texel(param_1);\n    bool _6537;\n    if (_6507)\n    {\n        _6537 = (int(_6522.y + 0.5f) & (int(_1024_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _6537 = _6507;\n    }\n    if (_6537)\n    {\n        return 0.0f;\n    }\n    bool _6542 = _6491 < 1.0f;\n    bool _6548;\n    if (_6542)\n    {\n        _6548 = _6522.w > 0.5f;\n    }\n    else\n    {\n        _6548 = _6542;\n    }\n    return _6548 ? _6491 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1271 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1284 = (c - (ru * hx)) - p;\n        float3 _1290 = ru * (2.0f * hx);\n        float _1296 = max(dot(_1290, _1290), 9.9999999392252902907785028219223e-09f);\n        float _1300 = dot(_1284, _1290);\n        float t = clamp((-_1300) / _1296, 0.0f, 1.0f);\n        if (_1271)\n        {\n            float _1315 = dot(r, _1290);\n            float _1321 = _1296 - (_1315 * _1315);\n            if (abs(_1321) > (9.9999997473787516355514526367188e-06f * _1296))\n            {\n                t = clamp(((dot(r, _1284) * _1315) - _1300) / _1321, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1284) + (_1290 * t);\n    }\n    float3 q = p;\n    float _1353 = dot(r, axis);\n    bool _1360;\n    if (_1271)\n    {\n        _1360 = abs(_1353) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1360 = _1271;\n    }\n    if (_1360)\n    {\n        float _1370 = dot(c - p, axis) / _1353;\n        if (_1370 > 0.0f)\n        {\n            q = p + (r * _1370);\n        }\n    }\n    float3 _1383 = q - c;\n    float2 xy = float2(dot(_1383, ru), dot(_1383, uu));\n    if (shape > 0.5f)\n    {\n        float _1398 = length(xy);\n        if (_1398 > hx)\n        {\n            xy *= (hx / _1398);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1066_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1066_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1191 = dot(d, right);\n    float _1195 = dot(d, up);\n    float _1206;\n    if (((_1191 * _1191) + (_1195 * _1195)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1206 = atan2(_1195, _1191) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1206 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1206 - floor(_1206)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _897 = abs(d);\n    float _899 = _897.x;\n    float _901 = _897.y;\n    bool _902 = _899 >= _901;\n    bool _910;\n    if (_902)\n    {\n        _910 = _899 >= _897.z;\n    }\n    else\n    {\n        _910 = _902;\n    }\n    int _911;\n    if (_910)\n    {\n        _911 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _924;\n        if (_901 >= _897.z)\n        {\n            _924 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _924 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _911 = _924;\n    }\n    return _911;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat3 fa_cloud_shadow(float4 e, float2 centre, float3 p, float3 l)\n{\n    float2 _1117 = ((p.xz - ((l.xz / max(l.y, 0.07999999821186065673828125f).xx) * p.y)) * float2(e.w, -e.w)) + 0.5f.xx;\n    float2 _1130 = abs(_1117 - ((centre * float2(e.w, -e.w)) + 0.5f.xx));\n    float _1136 = floor(e.z * 0.000244140625f);\n    float2 param = float2(e.z - (_1136 * 4096.0f), _1136);\n    float2 param_1 = frac(_1117);\n    return lerp(lerp(fa_cookie_sample(param, param_1), e.x.xxx, clamp((max(_1130.x, _1130.y) - 0.4199999868869781494140625f) * 12.5f, 0.0f, 1.0f).xxx), 1.0f.xxx, clamp((p.y - e.y) * 0.0024999999441206455230712890625f, 0.0f, 1.0f).xxx);\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1436 = fa_light_base(param);\n    bool _1440 = _1024_fa_ambient.w > 4.5f;\n    int param_1 = _1436;\n    float4 _1444 = fa_light_texel(param_1);\n    int param_2 = _1436 + 1;\n    float4 _1449 = fa_light_texel(param_2);\n    float _1452 = _1449.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1462 = _1440 && (_1452 > 2.5f);\n    fa_light_is_area = _1462;\n    bool _1464 = _1452 < 0.5f;\n    float3 l;\n    if (_1464)\n    {\n        l = normalize(_1444.xyz);\n        if (_1440)\n        {\n            int param_3 = _1436 + 6;\n            float4 _1478 = fa_light_texel(param_3);\n            float _1480 = _1478.z;\n            if (_1480 > 0.5f)\n            {\n                int param_4 = _1436 + 4;\n                float4 _1488 = fa_light_texel(param_4);\n                int param_5 = _1436 + 5;\n                float4 _1493 = fa_light_texel(param_5);\n                bool _1514 = _1480 < 1.5f;\n                bool _1521;\n                if (!_1514)\n                {\n                    _1521 = _1480 > 2.5f;\n                }\n                else\n                {\n                    _1521 = _1514;\n                }\n                if (_1521)\n                {\n                    float2 param_6 = _1478.xy;\n                    float2 param_7 = frac(float2(dot(world_pos, _1488.xyz) * _1488.w, (-dot(world_pos, _1493.xyz)) * _1493.w) + 0.5f.xx);\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1480 > 1.5f)\n                {\n                    int param_8 = _1436 + 7;\n                    int param_9 = _1436 + 2;\n                    float4 param_10 = fa_light_texel(param_8);\n                    float2 param_11 = float2(_1478.w, fa_light_texel(param_9).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1561 = _1444.xyz;\n        float3 _1563 = _1561 - world_pos;\n        float3 to_light = _1563;\n        float _1566 = length(_1563);\n        float reach = _1566;\n        bool front = true;\n        if (_1462)\n        {\n            int param_14 = _1436 + 7;\n            reach = max(_1566 - fa_light_texel(param_14).w, 0.0f);\n            int param_15 = _1436 + 4;\n            float4 _1589 = fa_light_texel(param_15);\n            int param_16 = _1436 + 5;\n            float4 _1594 = fa_light_texel(param_16);\n            int param_17 = _1436 + 6;\n            float4 _1599 = fa_light_texel(param_17);\n            float _1600 = _1599.w;\n            int param_18 = _1436 + 2;\n            float3 _1607 = normalize(fa_light_texel(param_18).xyz);\n            bool _1609 = _1600 > 1.5f;\n            bool _1617;\n            if (!_1609)\n            {\n                _1617 = dot(_1607, to_light) < 0.0f;\n            }\n            else\n            {\n                _1617 = _1609;\n            }\n            front = _1617;\n            float3 r = 0.0f.xxx;\n            bool _1623 = _1024_fa_stereo_px.x > 0.0f;\n            bool _1634;\n            if (_1623)\n            {\n                _1634 = gl_FragCoord.x >= _1024_fa_stereo_px.x;\n            }\n            else\n            {\n                _1634 = _1623;\n            }\n            float4 _1635;\n            if (_1634)\n            {\n                _1635 = _1024_fa_camera_pos_r;\n            }\n            else\n            {\n                _1635 = _1024_fa_camera_pos;\n            }\n            float3 _1648 = _1635.xyz - world_pos;\n            bool _1652 = dot(n, n) > 0.5f;\n            bool _1660;\n            if (_1652)\n            {\n                _1660 = dot(_1648, _1648) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1660 = _1652;\n            }\n            if (_1660)\n            {\n                r = reflect(-normalize(_1648), normalize(n));\n            }\n            float3 param_19 = _1561;\n            float3 param_20 = _1607;\n            float3 param_21 = _1589.xyz;\n            float3 param_22 = _1594.xyz;\n            float param_23 = _1589.w;\n            float param_24 = _1594.w;\n            float param_25 = _1600;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1696 = length(to_light);\n        dist = _1696;\n        l = to_light / max(_1696, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1710 = reach / max(_1444.w, 0.001000000047497451305389404296875f);\n        float _1716 = clamp(1.0f - (_1710 * _1710), 0.0f, 1.0f);\n        float _1718;\n        if (front)\n        {\n            _1718 = _1716 * _1716;\n        }\n        else\n        {\n            _1718 = 0.0f;\n        }\n        atten = _1718;\n        bool _1729 = _1452 < 2.5f;\n        if ((_1452 > 1.5f) && _1729)\n        {\n            int param_28 = _1436 + 2;\n            float4 _1737 = fa_light_texel(param_28);\n            float _1747 = _1737.w;\n            int param_29 = _1436 + 3;\n            float4 _1752 = fa_light_texel(param_29);\n            float _1753 = _1752.x;\n            float cos_inner = _1753;\n            if (_1753 > 1.5f)\n            {\n                cos_inner = lerp(_1747, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1747, cos_inner, dot(-l, normalize(_1737.xyz)));\n        }\n        if (_1440 && (_1452 < 1.5f))\n        {\n            int param_30 = _1436 + 6;\n            float4 _1777 = fa_light_texel(param_30);\n            if (_1777.z > 0.5f)\n            {\n                float3 _1785 = -to_light;\n                int param_31 = _1436 + 4;\n                int param_32 = _1436 + 5;\n                float3 _1799 = fa_light_texel(param_31).xyz;\n                float3 _1803 = fa_light_texel(param_32).xyz;\n                float3 _1812 = float3(dot(_1785, _1799), dot(_1785, _1803), dot(_1785, cross(_1799, _1803)));\n                float3 param_33 = _1812;\n                int _1816 = fa_cube_face(param_33);\n                int param_34 = _1816;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _1843 = float2(dot(_1812, cross(param_35, param_36)), dot(_1812, param_36)) / max(dot(_1812, param_35), 9.9999997473787516355514526367188e-05f).xx;\n                int _1847 = _1816 / 3;\n                float2 param_37 = _1777.xy + (float2(float(_1816 - (_1847 * 3)), float(_1847)) * 256.0f);\n                float2 param_38 = float2(0.5f + (0.5f * _1843.x), 0.5f - (0.5f * _1843.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1436 + 7;\n            float4 _1877 = fa_light_texel(param_39);\n            if (_1877.z > 0.5f)\n            {\n                int param_40 = _1436 + 2;\n                int param_41 = _1436 + 4;\n                int param_42 = _1436 + 5;\n                float2 param_43 = _1877.xy;\n                float3 param_44 = -l;\n                float3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                float3 param_46 = fa_light_texel(param_41).xyz;\n                float3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1440 && _1729)\n            {\n                int param_48 = _1436 + 6;\n                float4 _1924 = fa_light_texel(param_48);\n                int param_49 = _1436 + 7;\n                float4 _1929 = fa_light_texel(param_49);\n                bool _1932 = _1924.z > 0.5f;\n                bool _1939;\n                if (!_1932)\n                {\n                    _1939 = _1929.z > 0.5f;\n                }\n                else\n                {\n                    _1939 = _1932;\n                }\n                if (_1939)\n                {\n                    int param_50 = _1436 + 2;\n                    float4 _1946 = fa_light_texel(param_50);\n                    float3 _1950 = normalize(_1946.xyz);\n                    int param_51 = _1436 + 4;\n                    float4 _1955 = fa_light_texel(param_51);\n                    int param_52 = _1436 + 5;\n                    float4 _1960 = fa_light_texel(param_52);\n                    if (_1932)\n                    {\n                        float3 _1968 = -to_light;\n                        float _1975 = _1946.w;\n                        float _1991 = 0.5f / max(dot(_1968, _1950) * (sqrt(max(1.0f - (_1975 * _1975), 0.0f)) / max(_1975, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_53 = _1924.xy;\n                        float2 param_54 = float2(0.5f + (dot(_1968, _1955.xyz) * _1991), 0.5f - (dot(_1968, _1960.xyz) * _1991));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1929.z > 0.5f)\n                    {\n                        float2 param_55 = _1929.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _1950;\n                        float3 param_58 = _1955.xyz;\n                        float3 param_59 = _1960.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12524 = _1449.xyz * atten;\n    if (_1440)\n    {\n        _12524 *= fa_light_tint;\n    }\n    int _2059;\n    if (_1464)\n    {\n        _2059 = 0;\n    }\n    else\n    {\n        _2059 = ((_1452 > 1.5f) && (_1452 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12535 = { l, _12524, atten, 1.0f, dist, _2059 };\n    return _12535;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5451 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5458 = fa_screen_tex.Load(int3(_5451, 0));\n    bool _5461 = _5458.w > 0.5f;\n    bool _5471;\n    if (_5461)\n    {\n        _5471 = abs(d - _5458.x) <= tol;\n    }\n    else\n    {\n        _5471 = _5461;\n    }\n    if (_5471)\n    {\n        best = min(best, mod(floor(_5458.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5451;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3648 = int(face.y + 0.5f);\n    int _3659 = 32 >> _3648;\n    int _3662 = 32 >> ((want < _3648) ? _3648 : want);\n    int n = _3662;\n    float2 _3674 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3686 = int2(clamp(floor(_3674 * float(_3662)), 0.0f.xx, float(_3662 - 1).xx));\n    int2 page = _3686;\n    int _3704 = (((((_3659 * _3659) - (_3662 * _3662)) * 4) / 3) + (_3686.y * _3662)) + _3686.x;\n    int param = int(face.x + 0.5f) + (_3704 >> 2);\n    float4 _3714 = fa_light_texel(param);\n    int _3717 = _3704 & 3;\n    float _3721;\n    if (_3717 == 0)\n    {\n        _3721 = _3714.x;\n    }\n    else\n    {\n        float _3729;\n        if (_3717 == 1)\n        {\n            _3729 = _3714.y;\n        }\n        else\n        {\n            float _3737;\n            if (_3717 == 2)\n            {\n                _3737 = _3714.z;\n            }\n            else\n            {\n                _3737 = _3714.w;\n            }\n            _3729 = _3737;\n        }\n        _3721 = _3729;\n    }\n    if (_3721 < 0.5f)\n    {\n        return -1;\n    }\n    int _3756 = int(_3721 + 0.5f);\n    int _3760 = (_3756 >> 14) & 15;\n    int _3762 = 32 >> _3760;\n    n = _3762;\n    float _3765 = float(_3762);\n    page = int2(clamp(floor(_3674 * _3765), 0.0f.xx, float(_3762 - 1).xx));\n    int _3777 = (_3756 & 16383) - 1;\n    int _3782 = int(_2814_fa_vsm_az.w + 0.5f);\n    float _3793 = ((2.0f * face.z) * q.z) / (_3765 * 128.0f);\n    float _3798;\n    if (biases.y > 0.0f)\n    {\n        _3798 = biases.y;\n    }\n    else\n    {\n        _3798 = 1.5f * _3793;\n    }\n    float3 _3812 = q + (dq * _3798);\n    float _3820 = _3812.z;\n    int _3840 = _3777 / _3782;\n    float2 _3850 = float2(float(_3777 - (_3840 * _3782)), float(_3840)) * 136.0f;\n    uv = ((_3850 + 4.0f.xx) + clamp(((((_3812.xy / ((2.0f * face.z) * max(_3820, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2814_fa_vsm_atlas.xy;\n    rect = float4((_3850 + 0.5f.xx) / _2814_fa_vsm_atlas.xy, (_3850 + 135.5f.xx) / _2814_fa_vsm_atlas.xy);\n    float _3880;\n    if (biases.x > 0.0f)\n    {\n        _3880 = biases.x;\n    }\n    else\n    {\n        _3880 = 1.5f * _3793;\n    }\n    z = float4(_3820 - (_3880 * (1.0f + (0.5f * biases.z))), _3793, (_3793 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3756 >> 18);\n    return _3760;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2861 = fa_shadow_depth(param, param_1);\n    float _2865;\n    if (conv.x < 0.5f)\n    {\n        _2865 = _2861;\n    }\n    else\n    {\n        _2865 = (conv.y * conv.z) / (conv.z - (_2861 * (conv.z - conv.y)));\n    }\n    return _2865;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2763;\n    if (gl_FragCoord.x >= _1024_fa_stereo_px.x)\n    {\n        _2763 = _1024_fa_stereo_px.x;\n    }\n    else\n    {\n        _2763 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2763, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2911 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2917 = float2(cos(_2911), sin(_2911));\n    float2 dir = _2917;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2926;\n        if (k < 0.0f)\n        {\n            _2926 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2926 = k;\n        }\n        float _2949 = clamp((_2926 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2967 = sqrt((float(i) + 0.5f) * 0.0625f) * _2949;\n            float2 param_3 = uv + (dir * (_2814_fa_shadow_bias.zw * _2967));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2981 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2981 < (zr - (_2967 * plane)))\n            {\n                sum += _2981;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _3009 = sum / cnt;\n        float _3019;\n        if (k < 0.0f)\n        {\n            _3019 = (-k) / max(_3009, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _3019 = k;\n        }\n        fa_shadow_want = ((max(zr - _3009, 0.0f) * unit) * _3019) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2917;\n    }\n    float lit = 0.0f;\n    int _3053 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3053; i_1++)\n    {\n        float _3072 = sqrt((float(i_1) + 0.5f) / float(_3053)) * radius;\n        float2 param_7 = uv + (dir * (_2814_fa_shadow_bias.zw * _3072));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3072 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3053);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3914 = _1024_fa_pbr.z < 0.5f;\n    bool _3921;\n    if (!_3914)\n    {\n        _3921 = _2814_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3921 = _3914;\n    }\n    if (_3921)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2814_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3934 = fa_light_texel(param);\n    float _3935 = _3934.x;\n    if (_3935 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3944 = int(_3935 + 0.5f);\n    int param_1 = _3944;\n    float4 _3948 = fa_light_texel(param_1);\n    int param_2 = _3944 + 1;\n    float4 _3953 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3956 = _3948.y;\n    if (_3956 > 0.0f)\n    {\n        float _3973 = 1.0f - smoothstep(0.75f * _3956, _3956, length(world - _2814_fa_shadow_eye.xyz));\n        fade = _3973;\n        if (_3973 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3981 = _3948.x;\n    bool _3982 = _3981 > 2.5f;\n    int face = 0;\n    bool _3986 = _3981 > 3.5f;\n    bool _3998;\n    if (!_3986)\n    {\n        bool _3991 = !_3982;\n        bool _3997;\n        if (_3991)\n        {\n            _3997 = _3981 > 1.5f;\n        }\n        else\n        {\n            _3997 = _3991;\n        }\n        _3998 = _3997;\n    }\n    else\n    {\n        _3998 = _3986;\n    }\n    if (_3998)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4012 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _4018 = sqrt(1.0f - (_4012 * _4012));\n    int _4023 = int(_3948.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3982)\n    {\n        int param_4 = _3944 + 2;\n        float4 _4042 = fa_light_texel(param_4);\n        int param_5 = (_3944 + 3) + face;\n        float4 _4049 = fa_light_texel(param_5);\n        if (_4049.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _4060 = world - lpos;\n        float3 axis;\n        if (_3986)\n        {\n            int param_6 = face;\n            float3 param_7 = _4060;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4018;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3944 + 4;\n            float3 _4090 = fa_light_texel(param_12).xyz;\n            int param_13 = _3944 + 5;\n            float3 _4096 = fa_light_texel(param_13).xyz;\n            int param_14 = _3944 + 6;\n            float3 _4102 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_4060, _4090), dot(_4060, _4096), dot(_4060, _4102));\n            float3 _4122 = float3(dot(n, _4090), dot(n, _4096), dot(n, _4102));\n            axis = _4122;\n            dq = _4122 * _4018;\n        }\n        planes = _4042.xy;\n        bool _4132 = q.z < _4042.x;\n        bool _4141;\n        if (!_4132)\n        {\n            _4141 = q.z > planes.y;\n        }\n        else\n        {\n            _4141 = _4132;\n        }\n        bool _4154;\n        if (!_4141)\n        {\n            _4154 = abs(q.x) > (_4042.w * q.z);\n        }\n        else\n        {\n            _4154 = _4141;\n        }\n        bool _4167;\n        if (!_4154)\n        {\n            _4167 = abs(q.y) > (_4042.w * q.z);\n        }\n        else\n        {\n            _4167 = _4154;\n        }\n        if (_4167)\n        {\n            return 1.0f;\n        }\n        float _4174 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3953.xy, min(sqrt(1.0f - (_4174 * _4174)) / max(abs(dot(n, _4060)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_4049.xy, _4042.w, 0.0f);\n        int _4247 = clamp(int(floor(log2(max(max((_2814_fa_vsm_sel.x * dot(world - _2814_fa_shadow_eye.xyz, _2814_fa_shadow_fwd.xyz)) + _2814_fa_vsm_sel.y, 0.0f) / max(_4042.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3953.z)), int(_4049.z + 0.5f), 5);\n        own = _4247;\n        bool _4252 = (_4023 == 2) && (_4247 < 5);\n        wide = _4252;\n        tries = _4252 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4261 = (_3944 + 2) + (face * 6);\n        int param_15 = _4261;\n        int param_16 = _4261 + 1;\n        int param_17 = _4261 + 3;\n        float4 _4275 = fa_light_texel(param_17);\n        int param_18 = _4261 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4261 + 5;\n        float4 _4284 = fa_light_texel(param_19);\n        float _4296 = _4284.x * max(dot(_4275, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4313 = clamp(dot(n, _4275.xyz), -1.0f, 1.0f);\n        float _4332 = min(sqrt(1.0f - (_4313 * _4313)) / max(abs(dot(n, world - lpos)) / max(dot(_4275, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4335 = _3953.y;\n        float _4337;\n        if (_4335 > 0.0f)\n        {\n            _4337 = _4335;\n        }\n        else\n        {\n            _4337 = 1.5f * _4296;\n        }\n        float4 _4357 = float4(world + (n * (_4337 * _4018)), 1.0f);\n        float _4361 = dot(_4275, _4357);\n        if (_4361 < _4284.y)\n        {\n            return 1.0f;\n        }\n        float2 _4378 = float2(dot(fa_light_texel(param_15), _4357), dot(fa_light_texel(param_16), _4357)) / _4361.xx;\n        uv = _4378;\n        bool _4383 = _4378.x < rect.x;\n        bool _4392;\n        if (!_4383)\n        {\n            _4392 = uv.x > rect.z;\n        }\n        else\n        {\n            _4392 = _4383;\n        }\n        bool _4401;\n        if (!_4392)\n        {\n            _4401 = uv.y < rect.y;\n        }\n        else\n        {\n            _4401 = _4392;\n        }\n        bool _4410;\n        if (!_4401)\n        {\n            _4410 = uv.y > rect.w;\n        }\n        else\n        {\n            _4410 = _4401;\n        }\n        if (_4410)\n        {\n            return 1.0f;\n        }\n        float _4416 = _3953.x;\n        float _4418;\n        if (_4416 > 0.0f)\n        {\n            _4418 = _4416;\n        }\n        else\n        {\n            _4418 = 1.5f * _4296;\n        }\n        z = float4(_4361 - (_4418 * (1.0f + (0.5f * _4332))), _4296, (_4296 * min(_4332, 3.0f)) * 0.5f, 0.0f);\n        planes = _4284.yz;\n    }\n    float s = -1.0f;\n    int _4458;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4490;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3982)\n        {\n            if (wide)\n            {\n                _4458 = min((own + 2), 5);\n            }\n            else\n            {\n                _4458 = own;\n            }\n            int param_20 = _4458;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4479 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4479;\n            if (_4479 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4490 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4490 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _4023;\n        float param_37 = _3948.w;\n        float param_38 = _4490;\n        float _4533 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4533 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4533;\n        if (_3982)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4553;\n    if (s < 0.0f)\n    {\n        _4553 = 1.0f;\n    }\n    else\n    {\n        _4553 = lerp(1.0f, s, fade);\n    }\n    return _4553;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5491 = _1024_fa_ct_b.w > 0.5f;\n    bool _5497;\n    if (_5491)\n    {\n        _5497 = _1024_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5497 = _5491;\n    }\n    bool _5503;\n    if (_5497)\n    {\n        _5503 = _2814_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5503 = _5497;\n    }\n    if (_5503)\n    {\n        int param = (int(_2814_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5515 = fa_light_texel(param);\n        float _5516 = _5515.z;\n        if (_5516 > 0.5f)\n        {\n            traced = true;\n            float _5529 = dot(_1024_fa_ct_fwd.xyz, world) + _1024_fa_ct_fwd.w;\n            float _5534 = fa_rt_slope;\n            float _5535 = ((0.00200000009499490261077880859375f * _5529) + 0.00999999977648258209228515625f) + _5534;\n            float4 _5541 = float4(world, 1.0f);\n            float _5546 = dot(_1024_fa_ct_vpw, _5541);\n            if (_5546 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5563 = float2(dot(_1024_fa_ct_vpx, _5541), dot(_1024_fa_ct_vpy, _5541)) / _5546.xx;\n                float _5568 = (_5563.x * 0.5f) + 0.5f;\n                float _5572;\n                if (_1024_fa_ct_a.y > 0.5f)\n                {\n                    _5572 = (_5563.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5572 = 0.5f - (_5563.y * 0.5f);\n                }\n                bool _5588 = _5568 >= 0.0f;\n                bool _5594;\n                if (_5588)\n                {\n                    _5594 = _5568 < 1.0f;\n                }\n                else\n                {\n                    _5594 = _5588;\n                }\n                bool _5600;\n                if (_5594)\n                {\n                    _5600 = _5572 >= 0.0f;\n                }\n                else\n                {\n                    _5600 = _5594;\n                }\n                bool _5606;\n                if (_5600)\n                {\n                    _5606 = _5572 < 1.0f;\n                }\n                else\n                {\n                    _5606 = _5600;\n                }\n                if (_5606)\n                {\n                    int2 _5613 = int2(_1024_fa_ct_a.zw);\n                    int2 _5624 = clamp(int2(float2(_5568, _5572) * _1024_fa_ct_a.zw), int2(0, 0), _5613 - int2(1, 1));\n                    bool _5627 = _5516 < 1.5f;\n                    float _5628;\n                    if (_5627)\n                    {\n                        _5628 = 1.0f;\n                    }\n                    else\n                    {\n                        _5628 = (_5516 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5642 = fa_screen_tex.Load(int3(_5624, 0));\n                    bool _5645 = _5642.w > 0.5f;\n                    bool _5655;\n                    if (_5645)\n                    {\n                        _5655 = abs(_5529 - _5642.x) <= _5535;\n                    }\n                    else\n                    {\n                        _5655 = _5645;\n                    }\n                    if (_5655)\n                    {\n                        best = mod(floor(_5642.z / _5628), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5624;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5624 + int2(-1, -1);\n                        int2 param_2 = _5613;\n                        float param_3 = _5529;\n                        float param_4 = _5535;\n                        float param_5 = _5628;\n                        float param_6 = best;\n                        float _5680 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5680;\n                        int2 param_7 = _5624 + int2(0, -1);\n                        int2 param_8 = _5613;\n                        float param_9 = _5529;\n                        float param_10 = _5535;\n                        float param_11 = _5628;\n                        float param_12 = _5680;\n                        float _5695 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5695;\n                        int2 param_13 = _5624 + int2(1, -1);\n                        int2 param_14 = _5613;\n                        float param_15 = _5529;\n                        float param_16 = _5535;\n                        float param_17 = _5628;\n                        float param_18 = _5695;\n                        float _5710 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5710;\n                        int2 param_19 = _5624 + int2(-1, 0);\n                        int2 param_20 = _5613;\n                        float param_21 = _5529;\n                        float param_22 = _5535;\n                        float param_23 = _5628;\n                        float param_24 = _5710;\n                        float _5725 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5725;\n                        int2 param_25 = _5624 + int2(1, 0);\n                        int2 param_26 = _5613;\n                        float param_27 = _5529;\n                        float param_28 = _5535;\n                        float param_29 = _5628;\n                        float param_30 = _5725;\n                        float _5740 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5740;\n                        int2 param_31 = _5624 + int2(-1, 1);\n                        int2 param_32 = _5613;\n                        float param_33 = _5529;\n                        float param_34 = _5535;\n                        float param_35 = _5628;\n                        float param_36 = _5740;\n                        float _5755 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5755;\n                        int2 param_37 = _5624 + int2(0, 1);\n                        int2 param_38 = _5613;\n                        float param_39 = _5529;\n                        float param_40 = _5535;\n                        float param_41 = _5628;\n                        float param_42 = _5755;\n                        float _5770 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5770;\n                        int2 param_43 = _5624 + int2(1, 1);\n                        int2 param_44 = _5613;\n                        float param_45 = _5529;\n                        float param_46 = _5535;\n                        float param_47 = _5628;\n                        float param_48 = _5770;\n                        float _5785 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5785;\n                    }\n                    if ((_1024_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5804 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5613.x, 0), 0));\n                        float _5808;\n                        if (_5627)\n                        {\n                            _5808 = _5804.y;\n                        }\n                        else\n                        {\n                            float _5816;\n                            if (_5516 < 2.5f)\n                            {\n                                _5816 = _5804.z;\n                            }\n                            else\n                            {\n                                _5816 = _5804.w;\n                            }\n                            _5808 = _5816;\n                        }\n                        if (_5808 < 16777214.0f)\n                        {\n                            float param_49 = _5808;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5835 = !traced;\n    bool _5842;\n    if (!_5835)\n    {\n        _5842 = _1024_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5842 = _5835;\n    }\n    if (_5842)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5855 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5855;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2802;\n    if (i == 0)\n    {\n        _2802 = _2814_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2820;\n        if (i == 1)\n        {\n            _2820 = _2814_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2828;\n            if (i == 2)\n            {\n                _2828 = _2814_fa_shadow_split.z;\n            }\n            else\n            {\n                _2828 = _2814_fa_shadow_split.w;\n            }\n            _2820 = _2828;\n        }\n        _2802 = _2820;\n    }\n    return _2802;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _3118 = max(_2814_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _3123 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3129 = sqrt(1.0f - (_3123 * _3123));\n    float _3137 = min(_3129 / max(_3123, 0.20000000298023223876953125f), 4.0f);\n    float _3142;\n    if (_2814_fa_shadow_bias.y > 0.0f)\n    {\n        _3142 = _2814_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3142 = 1.5f * _2814_fa_shadow_info[ci].x;\n    }\n    float4 _3167 = mul(float4(world + (n * (_3142 * _3129)), 1.0f), _2814_fa_shadow_mat[ci]);\n    rect = _2814_fa_shadow_rect[ci];\n    uv = _3167.xy;\n    z = 0.0f.xxxx;\n    float _3175 = _3167.x;\n    bool _3178 = _3175 < rect.x;\n    bool _3187;\n    if (!_3178)\n    {\n        _3187 = _3175 > rect.z;\n    }\n    else\n    {\n        _3187 = _3178;\n    }\n    bool _3196;\n    if (!_3187)\n    {\n        _3196 = _3167.y < rect.y;\n    }\n    else\n    {\n        _3196 = _3187;\n    }\n    bool _3205;\n    if (!_3196)\n    {\n        _3205 = _3167.y > rect.w;\n    }\n    else\n    {\n        _3205 = _3196;\n    }\n    bool _3212;\n    if (!_3205)\n    {\n        _3212 = _3167.z > 1.0f;\n    }\n    else\n    {\n        _3212 = _3205;\n    }\n    if (_3212)\n    {\n        return false;\n    }\n    float _3221;\n    if (_2814_fa_shadow_bias.x > 0.0f)\n    {\n        _3221 = _2814_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3221 = 1.5f * _2814_fa_shadow_info[ci].x;\n    }\n    z = float4(_3167.z - ((_3221 * (1.0f + (0.5f * _3137))) / _3118), _2814_fa_shadow_info[ci].x, _3118, ((_2814_fa_shadow_info[ci].x * min(_3137, 3.0f)) * 0.5f) / _3118);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2814_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3271 = fa_vsm_texel(param);\n    int _3274 = entry & 3;\n    float _3277;\n    if (_3274 == 0)\n    {\n        _3277 = _3271.x;\n    }\n    else\n    {\n        float _3285;\n        if (_3274 == 1)\n        {\n            _3285 = _3271.y;\n        }\n        else\n        {\n            float _3293;\n            if (_3274 == 2)\n            {\n                _3293 = _3271.z;\n            }\n            else\n            {\n                _3293 = _3271.w;\n            }\n            _3285 = _3293;\n        }\n        _3277 = _3285;\n    }\n    return _3277;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3320 = 0.125f * exp2(float(level));\n    float _3326 = exp2(float(got - level));\n    float _3349 = _3320 * _3326;\n    return float4(_2814_fa_vsm_win[got].xy + (floor((page + floor(((_2814_fa_vsm_win[level].xy - _2814_fa_vsm_win[got].xy) / _3320.xx) + 0.5f.xx)) / _3326.xx) * _3349), _3349, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3368 = 0.125f * exp2(float(level));\n    float2 _3377 = floor((at - _2814_fa_vsm_win[level].xy) / _3368.xx);\n    float _3379 = _3377.x;\n    bool _3380 = _3379 < 0.0f;\n    bool _3387;\n    if (!_3380)\n    {\n        _3387 = _3377.y < 0.0f;\n    }\n    else\n    {\n        _3387 = _3380;\n    }\n    bool _3394;\n    if (!_3387)\n    {\n        _3394 = _3379 >= 64.0f;\n    }\n    else\n    {\n        _3394 = _3387;\n    }\n    bool _3401;\n    if (!_3394)\n    {\n        _3401 = _3377.y >= 64.0f;\n    }\n    else\n    {\n        _3401 = _3394;\n    }\n    if (_3401)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3417 = (int2(_2814_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3377)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3417.y * 64) + _3417.x;\n    float _3429 = fa_vsm_entry(param, param_1);\n    if (_3429 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3441 = (int(_3429 + 0.5f) >> 14) & 15;\n    if (_3441 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3441;\n        float2 param_4 = _3377;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3429);\n    }\n    return float4(_2814_fa_vsm_win[level].xy + (_3377 * _3368), _3368, _3429);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3478 = int(found.w + 0.5f);\n    int _3486 = (_3478 & 16383) - 1;\n    int _3492 = int(_2814_fa_vsm_az.w + 0.5f);\n    float _3496 = found.z * 0.0078125f;\n    float _3501;\n    if (_2814_fa_shadow_bias.y > 0.0f)\n    {\n        _3501 = _2814_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3501 = found.z * 0.01171875f;\n    }\n    float _3514 = _3501 * b.z;\n    int _3540 = _3486 / _3492;\n    float2 _3551 = float2(float(_3486 - (_3540 * _3492)), float(_3540)) * 136.0f;\n    uv = ((_3551 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3514)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2814_fa_vsm_atlas.xy;\n    rect = float4((_3551 + 0.5f.xx) / _2814_fa_vsm_atlas.xy, (_3551 + 135.5f.xx) / _2814_fa_vsm_atlas.xy);\n    float _3585 = max(_2814_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3590;\n    if (_2814_fa_shadow_bias.x > 0.0f)\n    {\n        _3590 = _2814_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3590 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3514)) - _2814_fa_vsm_ax.w) * _2814_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3590 * (1.0f + (0.5f * b.w))) / _3585), _3496, _3585, ((_3496 * min(b.w, 3.0f)) * 0.5f) / _3585);\n    fa_vsm_fresh = float(_3478 >> 18);\n    return (_3478 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_1024_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4573 = int(_2814_fa_shadow_cfg.x + 0.5f);\n    if (_4573 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4582 = _2814_fa_shadow_lcfg.y > 0.5f;\n    float _4592 = dot(world - _2814_fa_shadow_eye.xyz, _2814_fa_shadow_fwd.xyz);\n    float _4595;\n    if (_4582)\n    {\n        _4595 = _2814_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4573 - 1;\n        _4595 = fa_shadow_split_at(param);\n    }\n    if (_4592 > _4595)\n    {\n        return 1.0f;\n    }\n    int _4617 = int(_2814_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4582)\n    {\n        int _4634 = int(_2814_fa_vsm_sel.w + 0.5f);\n        float _4649 = log2(max(((_2814_fa_vsm_sel.x * _4592) + _2814_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2814_fa_vsm_sel.z;\n        int _4654 = clamp(int(floor(_4649)), 0, _4634);\n        own = _4654;\n        if (((_2814_fa_shadow_cfg.y > 0.0f) && (_4649 > 0.0f)) && (_4654 < _4634))\n        {\n            t = clamp((frac(_4649) - (1.0f - _2814_fa_shadow_cfg.y)) / _2814_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4679 = (_4617 == 2) && (own < _4634);\n        wide = _4679;\n        int _4681;\n        if (_4679)\n        {\n            _4681 = min((own + 2), _4634);\n        }\n        else\n        {\n            _4681 = own;\n        }\n        m = _4681;\n        end = _4634 + 1;\n        tries = _4634 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4697 = _4573 > 1;\n        bool _4704;\n        if (_4697)\n        {\n            _4704 = _4592 > _2814_fa_shadow_split.x;\n        }\n        else\n        {\n            _4704 = _4697;\n        }\n        if (_4704)\n        {\n            m = 1;\n        }\n        bool _4708 = _4573 > 2;\n        bool _4715;\n        if (_4708)\n        {\n            _4715 = _4592 > _2814_fa_shadow_split.y;\n        }\n        else\n        {\n            _4715 = _4708;\n        }\n        if (_4715)\n        {\n            m = 2;\n        }\n        bool _4719 = _4573 > 3;\n        bool _4726;\n        if (_4719)\n        {\n            _4726 = _4592 > _2814_fa_shadow_split.z;\n        }\n        else\n        {\n            _4726 = _4719;\n        }\n        if (_4726)\n        {\n            m = 3;\n        }\n        int _4730 = min(_4573, 4);\n        end = _4730;\n        tries = _4730;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4582)\n    {\n        pa = float4(dot(world, _2814_fa_vsm_ax.xyz), dot(world, _2814_fa_vsm_ay.xyz), dot(n, _2814_fa_vsm_ax.xyz), dot(n, _2814_fa_vsm_ay.xyz));\n        float _4766 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4772 = sqrt(1.0f - (_4766 * _4766));\n        pb = float4(dot(world, _2814_fa_vsm_az.xyz), dot(n, _2814_fa_vsm_az.xyz), _4772, min(_4772 / max(_4766, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4865;\n    int _4936;\n    float _4964;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4582)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4819 = fa_vsm_page_at(param_1, param_2);\n            float _4821 = _4819.w;\n            bool _4822 = _4821 >= 0.0f;\n            has = _4822;\n            none = (_4821 > (-1.5f)) && (!_4822);\n            if (_4822)\n            {\n                float4 param_3 = _4819;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4842 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4842;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4858 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4858;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4865 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4865 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4617;\n            float param_25 = _2814_fa_shadow_cfg.w;\n            float param_26 = _4865;\n            float _4907 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4907;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4936 = end;\n            }\n            else\n            {\n                _4936 = m + 1;\n            }\n            m = _4936;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4582)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2814_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4964 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4964 = _2814_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4983 = _2814_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4964, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4592 - (fa_shadow_split_at(param_29) - _4983)) / _4983, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4582)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4582)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _5032 = max(_2814_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2814_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4592 - (_2814_fa_shadow_split.x - _5032)) / _5032, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _5053;\n        if ((found + 1) < _4573)\n        {\n            _5053 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _5053 = 1.0f;\n        }\n        s = lerp(s, _5053, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5243 = _1024_fa_ct_b.y > 0.5f;\n    bool _5249;\n    if (_5243)\n    {\n        _5249 = _1024_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5249 = _5243;\n    }\n    if (_5249)\n    {\n        float _5263 = dot(_1024_fa_ct_fwd.xyz, fa_world_pos) + _1024_fa_ct_fwd.w;\n        float4 _5271 = float4(fa_world_pos, 1.0f);\n        float _5277 = dot(_1024_fa_ct_vpw, _5271);\n        if (_5277 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5296 = float2(dot(_1024_fa_ct_vpx, _5271), dot(_1024_fa_ct_vpy, _5271)) / _5277.xx;\n            float _5301 = (_5296.x * 0.5f) + 0.5f;\n            float _5305;\n            if (_1024_fa_ct_a.y > 0.5f)\n            {\n                _5305 = (_5296.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5305 = 0.5f - (_5296.y * 0.5f);\n            }\n            bool _5321 = _5301 >= 0.0f;\n            bool _5327;\n            if (_5321)\n            {\n                _5327 = _5301 < 1.0f;\n            }\n            else\n            {\n                _5327 = _5321;\n            }\n            bool _5333;\n            if (_5327)\n            {\n                _5333 = _5305 >= 0.0f;\n            }\n            else\n            {\n                _5333 = _5327;\n            }\n            bool _5339;\n            if (_5333)\n            {\n                _5339 = _5305 < 1.0f;\n            }\n            else\n            {\n                _5339 = _5333;\n            }\n            if (_5339)\n            {\n                int2 _5355 = clamp(int2(float2(_5301, _5305) * _1024_fa_ct_a.zw), int2(0, 0), int2(_1024_fa_ct_a.zw) - int2(1, 1));\n                float4 _5362 = fa_screen_tex.Load(int3(_5355, 0));\n                bool _5365 = _5362.w > 0.5f;\n                bool _5381;\n                if (_5365)\n                {\n                    _5381 = abs(_5263 - _5362.x) <= (((0.00200000009499490261077880859375f * _5263) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5381 = _5365;\n                }\n                if (_5381)\n                {\n                    rt_hit = true;\n                    rt_vis = _5362.y;\n                    if (_1024_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5401 = fa_screen_tex.Load(int3(_5355 + int2(int(_1024_fa_ct_a.z), 0), 0));\n                        float _5402 = _5401.x;\n                        if (_5402 < 16777214.0f)\n                        {\n                            float param = _5402;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5415 = _1024_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5415)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5428 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5428;\n    }\n    if (rt_hit)\n    {\n        float _5433;\n        if (_5415)\n        {\n            _5433 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5433 = rt_vis;\n        }\n        return _5433;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6217 = _1024_fa_ct_a.x < 0.5f;\n    bool _6224;\n    if (!_6217)\n    {\n        _6224 = _2814_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6224 = _6217;\n    }\n    if (_6224)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2814_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6237 = fa_light_texel(param);\n    float _6238 = _6237.y;\n    float len = _6238;\n    if (_6238 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6248 = _1024_fa_stereo_px.x > 0.0f;\n    bool _6256;\n    if (_6248)\n    {\n        _6256 = gl_FragCoord.x >= _1024_fa_stereo_px.x;\n    }\n    else\n    {\n        _6256 = _6248;\n    }\n    float4 _6257;\n    if (_6256)\n    {\n        _6257 = _1024_fa_camera_pos_r;\n    }\n    else\n    {\n        _6257 = _1024_fa_camera_pos;\n    }\n    float _6268 = length(world - _6257.xyz);\n    float _6277 = 1.0f - smoothstep(0.5f * _1024_fa_ct_b.x, _1024_fa_ct_b.x, _6268);\n    if (_6277 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6283 = len;\n    float _6286 = min(_6283, 0.89999997615814208984375f * dist);\n    len = _6286;\n    float _6292 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6268);\n    float _6297 = _6292 + (0.5f * _6286);\n    float3 _6303 = world + (gn * _6292);\n    float _6305 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6366;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6320 = (float(k) + _6305) * 0.083333335816860198974609375f;\n        float3 _6328 = _6303 + (l * (_6320 * len));\n        float4 _6334 = float4(_6328, 1.0f);\n        float _6339 = dot(_1024_fa_ct_vpw, _6334);\n        if (_6339 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6357 = float2(dot(_1024_fa_ct_vpx, _6334), dot(_1024_fa_ct_vpy, _6334)) / _6339.xx;\n        float _6361 = _6357.x * 0.5f;\n        float _6362 = _6361 + 0.5f;\n        if (_1024_fa_ct_a.y > 0.5f)\n        {\n            _6366 = (_6357.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6366 = 0.5f - (_6357.y * 0.5f);\n        }\n        bool _6382 = _6362 < 0.0f;\n        bool _6389;\n        if (!_6382)\n        {\n            _6389 = _6362 >= 1.0f;\n        }\n        else\n        {\n            _6389 = _6382;\n        }\n        bool _6396;\n        if (!_6389)\n        {\n            _6396 = _6366 < 0.0f;\n        }\n        else\n        {\n            _6396 = _6389;\n        }\n        bool _6403;\n        if (!_6396)\n        {\n            _6403 = _6366 >= 1.0f;\n        }\n        else\n        {\n            _6403 = _6396;\n        }\n        if (_6403)\n        {\n            break;\n        }\n        float4 _6427 = fa_screen_tex.Load(int3(clamp(int2(float2(_6362, _6366) * _1024_fa_ct_a.zw), int2(0, 0), int2(_1024_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6427.w < 0.5f)\n        {\n            continue;\n        }\n        float _6445 = (dot(_1024_fa_ct_fwd.xyz, _6328) + _1024_fa_ct_fwd.w) - _6427.x;\n        if ((_6445 > _6292) && (_6445 < _6297))\n        {\n            occ = max(occ, (1.0f - (_6320 * _6320)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6362, 0.5f - _6361), min(_6366, 1.0f - _6366))));\n        }\n    }\n    return 1.0f - (occ * _6277);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6615 = fa_baked_keep(param);\n    if (_6615 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12548 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12548;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6641 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12550 = _6641.color;\n    float _12551 = _6641.attenuation;\n    float _12552 = _6641.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6645 = shadow_always || fa_light_is_area;\n    bool _6652;\n    if (!_6645)\n    {\n        _6652 = _2814_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6652 = _6645;\n    }\n    bool _6661;\n    if (!_6652)\n    {\n        _6661 = dot(seen, _6641.direction) > 0.0f;\n    }\n    else\n    {\n        _6661 = _6652;\n    }\n    bool _6670;\n    if (!_6661)\n    {\n        _6670 = dot(coat, _6641.direction) > 0.0f;\n    }\n    else\n    {\n        _6670 = _6661;\n    }\n    bool _6677;\n    if (_6670)\n    {\n        _6677 = _6641.type == 0;\n    }\n    else\n    {\n        _6677 = _6670;\n    }\n    if (_6677 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6641.direction;\n        float _6688 = fa_shadow_factor(param_5, param_6);\n        _12552 = _6688;\n        _12550 = (_12550 * _6688) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6705;\n        if (_6670)\n        {\n            _6705 = _6641.type != 0;\n        }\n        else\n        {\n            _6705 = _6670;\n        }\n        bool _6711;\n        if (_6705)\n        {\n            _6711 = _12551 > 0.0f;\n        }\n        else\n        {\n            _6711 = _6705;\n        }\n        if (_6711)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6641.direction;\n            float _6730 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12552 = _6730;\n            _12550 = (_12550 * _6730) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6749;\n    if (_6670)\n    {\n        _6749 = _1024_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6749 = _6670;\n    }\n    bool _6755;\n    if (_6749)\n    {\n        _6755 = _12551 > 0.0f;\n    }\n    else\n    {\n        _6755 = _6749;\n    }\n    if (_6755)\n    {\n        float _6762;\n        if (_6641.type == 0)\n        {\n            _6762 = 1000000000.0f;\n        }\n        else\n        {\n            _6762 = _6641._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6641.direction;\n        float param_18 = _6762;\n        float _6780 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12552 *= _6780;\n        _12550 *= _6780;\n    }\n    float _6793 = _12551;\n    float _6794 = _6793 * _6615;\n    _12551 = _6794;\n    float3 _6798 = _12550;\n    float3 _6799 = _6798 * _6615;\n    _12550 = _6799;\n    LightSample _12567 = { _6641.direction, _6799, _6794, _12552, _6641._distance, _6641.type };\n    return _12567;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2814_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2814_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _5097 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5100;\n            if (_5097 == 0)\n            {\n                _5100 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _5108;\n                if (_5097 == 1)\n                {\n                    _5108 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _5116;\n                    if (_5097 == 2)\n                    {\n                        _5116 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _5124;\n                        if (_5097 == 3)\n                        {\n                            _5124 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _5134 = (_5097 == 4).xxx;\n                            _5124 = float3(_5134.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _5134.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _5134.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _5116 = _5124;\n                    }\n                    _5108 = _5116;\n                }\n                _5100 = _5108;\n            }\n            paint = lerp(_5100, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5156 = int(_2814_fa_shadow_cfg.x + 0.5f);\n    float _5166 = dot(world - _2814_fa_shadow_eye.xyz, _2814_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5169 = _5156 > 0;\n    bool _5178;\n    if (_5169)\n    {\n        int param = _5156 - 1;\n        _5178 = _5166 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5178 = _5169;\n    }\n    if (_5178)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5182 = _5156 > 1;\n        bool _5189;\n        if (_5182)\n        {\n            _5189 = _5166 > _2814_fa_shadow_split.x;\n        }\n        else\n        {\n            _5189 = _5182;\n        }\n        if (_5189)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5193 = _5156 > 2;\n        bool _5200;\n        if (_5193)\n        {\n            _5200 = _5166 > _2814_fa_shadow_split.y;\n        }\n        else\n        {\n            _5200 = _5193;\n        }\n        if (_5200)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5204 = _5156 > 3;\n        bool _5211;\n        if (_5204)\n        {\n            _5211 = _5166 > _2814_fa_shadow_split.z;\n        }\n        else\n        {\n            _5211 = _5204;\n        }\n        if (_5211)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_1024_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10696 = int(fa_pv_info.x + 0.5f);\n    float3 _10700;\n    if (_10696 == 0)\n    {\n        _10700 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10707;\n        if (_10696 == 1)\n        {\n            _10707 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10717 = (_10696 == 2).xxx;\n            _10707 = float3(_10717.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10717.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10717.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10700 = _10707;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10700 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _547 = int(g0.w);\n    float2 _561 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _564 = int2(_561);\n    int2 _575 = min((_564 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _580 = _561 - float2(_564);\n    int2 _606 = int2((k - ((k / _547) * _547)) * int(g0.x), ((k / _547) * int(g0.y)) + int(g1.w));\n    float4 _637 = _580.x.xxxx;\n    return lerp(lerp(fa_screen_tex.Load(int3(_606 + _564, 0)), fa_screen_tex.Load(int3(_606 + int2(_575.x, _564.y), 0)), _637), lerp(fa_screen_tex.Load(int3(_606 + int2(_564.x, _575.y), 0)), fa_screen_tex.Load(int3(_606 + _575, 0)), _637), _580.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _683 = clamp(r, 0.0f, g1.y);\n    float _688;\n    if (_683 < g1.x)\n    {\n        _688 = _683 / g1.x;\n    }\n    else\n    {\n        _688 = 1.0f + (((g0.z - 1.0f) * log(_683 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _713 = g0.z - 1.0f;\n    int _715 = int(clamp(floor(_688), 0.0f, _713));\n    float _719;\n    if (_715 == 0)\n    {\n        _719 = 0.0f;\n    }\n    else\n    {\n        _719 = g1.x * exp((g1.z * float(_715 - 1)) / _713);\n    }\n    float _757 = clamp((_683 - _719) / max((g1.x * exp((g1.z * float(_715)) / _713)) - _719, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_715 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _715 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _715;\n    float2 param_7 = s;\n    float4 _783 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _786 = _783.w;\n    float _790 = max(_786 - lo.w, 0.0f);\n    float _794;\n    if (_790 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _798 = -_790;\n        _794 = (1.0f - exp(_798 * _757)) / (1.0f - exp(_798));\n    }\n    else\n    {\n        _794 = _757;\n    }\n    return float4(lerp(lo.xyz, _783.xyz, _794.xxx), exp(-lerp(lo.w, _786, _757)));\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7260 = int2(frag) & int2(3, 3);\n    int _7263 = _7260.x;\n    int _7266 = _7260.y;\n    int _7267 = _7266 & 1;\n    int _7280 = _7266 >> 1;\n    return (float((4 * ((2 * ((_7263 & 1) ^ _7267)) + _7267)) + ((2 * ((_7263 >> 1) ^ _7280)) + _7280)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7303 = _1024_fa_retro.z > 0.5f;\n    if (_7303)\n    {\n        float3 param = c;\n        float3 _7308 = fa_linear_to_srgb(param);\n        c = _7308;\n    }\n    float _7313 = exp2(_1024_fa_retro.x) - 1.0f;\n    float _7318;\n    if (_1024_fa_retro.y > 0.5f)\n    {\n        float _7328;\n        if (gl_FragCoord.x >= _1024_fa_stereo_px.x)\n        {\n            _7328 = _1024_fa_stereo_px.x;\n        }\n        else\n        {\n            _7328 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7328, 0.0f);\n        _7318 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7318 = 0.5f;\n    }\n    c = floor((c * _7313) + _7318.xxx) / _7313.xxx;\n    if (_7303)\n    {\n        float3 param_2 = c;\n        float3 _7358 = fa_srgb_to_linear(param_2);\n        c = _7358;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12235 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12235 = -_12235;\n    }\n    float2 param = fa_uv;\n    float2 _11604 = fa_retro_uv(param);\n    bool _11611 = _1024_fa_stereo_px.x > 0.0f;\n    bool _11619;\n    if (_11611)\n    {\n        _11619 = gl_FragCoord.x >= _1024_fa_stereo_px.x;\n    }\n    else\n    {\n        _11619 = _11611;\n    }\n    float4 _11620;\n    if (_11619)\n    {\n        _11620 = _1024_fa_camera_pos_r;\n    }\n    else\n    {\n        _11620 = _1024_fa_camera_pos;\n    }\n    float3 _11632 = normalize(_11620.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12248 = { fa_world_pos, _12235, fa_world_tangent, _11604, fa_vertex_color, _11632, gl_FrontFacing };\n    SurfaceInput param_2 = _12248;\n    Surface _11640 = fa_standard_surface(param_2);\n    float3 _12266 = _11640.albedo;\n    float _12267 = _11640.alpha;\n    float3 _12268 = _11640.normal;\n    float _12269 = _11640.metallic;\n    float _12270 = _11640.roughness;\n    float _12271 = _11640.occlusion;\n    float3 _12272 = _11640.emission;\n    float _12273 = _11640.clearcoat;\n    float _12274 = _11640.clearcoat_roughness;\n    float3 _12275 = _11640.sheen_color;\n    float _12276 = _11640.sheen_roughness;\n    float _12277 = _11640.anisotropy;\n    float _12278 = _11640.anisotropy_rotation;\n    float _12279 = _11640.specular;\n    float _12280 = _11640.ior;\n    float3 _12281 = _11640.specular_color;\n    float _12282 = _11640.transmission;\n    float _12283 = _11640.thickness;\n    float3 _12284 = _11640.attenuation_color;\n    float _12285 = _11640.attenuation_distance;\n    float _12286 = _11640.hair;\n    float _12287 = _11640.hair_shift;\n    float _12288 = _11640.hair_secondary_shift;\n    float3 _12289 = _11640.hair_secondary_color;\n    float _12290 = _11640.hair_wrap;\n    float2 _12291 = _11640.hair_flow;\n    SurfaceInput _12256 = { fa_world_pos, _12235, fa_world_tangent, _11604, fa_vertex_color, _11632, gl_FrontFacing };\n    SurfaceInput param_3 = _12256;\n    Surface param_4 = _11640;\n    surface(param_3, param_4);\n    _12266 = param_4.albedo;\n    _12267 = param_4.alpha;\n    _12268 = param_4.normal;\n    _12269 = param_4.metallic;\n    _12270 = param_4.roughness;\n    _12271 = param_4.occlusion;\n    _12272 = param_4.emission;\n    _12273 = param_4.clearcoat;\n    _12274 = param_4.clearcoat_roughness;\n    _12275 = param_4.sheen_color;\n    _12276 = param_4.sheen_roughness;\n    _12277 = param_4.anisotropy;\n    _12278 = param_4.anisotropy_rotation;\n    _12279 = param_4.specular;\n    _12280 = param_4.ior;\n    _12281 = param_4.specular_color;\n    _12282 = param_4.transmission;\n    _12283 = param_4.thickness;\n    _12284 = param_4.attenuation_color;\n    _12285 = param_4.attenuation_distance;\n    _12286 = param_4.hair;\n    _12287 = param_4.hair_shift;\n    _12288 = param_4.hair_secondary_shift;\n    _12289 = param_4.hair_secondary_color;\n    _12290 = param_4.hair_wrap;\n    _12291 = param_4.hair_flow;\n    if (_1024_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _12397 = { _12266, _12267, _12268, _12269, _12270, _12271, _12272, _12273, _12274, _12275, _12276, _12277, _12278, _12279, _12280, _12281, _12282, _12283, _12284, _12285, _12286, _12287, _12288, _12289, _12290, _12291 };\n        Surface param_6 = _12397;\n        fa_ground_blend(param_5, param_6);\n        _12266 = param_6.albedo;\n        _12267 = param_6.alpha;\n        _12268 = param_6.normal;\n        _12269 = param_6.metallic;\n        _12270 = param_6.roughness;\n        _12271 = param_6.occlusion;\n        _12272 = param_6.emission;\n        _12273 = param_6.clearcoat;\n        _12274 = param_6.clearcoat_roughness;\n        _12275 = param_6.sheen_color;\n        _12276 = param_6.sheen_roughness;\n        _12277 = param_6.anisotropy;\n        _12278 = param_6.anisotropy_rotation;\n        _12279 = param_6.specular;\n        _12280 = param_6.ior;\n        _12281 = param_6.specular_color;\n        _12282 = param_6.transmission;\n        _12283 = param_6.thickness;\n        _12284 = param_6.attenuation_color;\n        _12285 = param_6.attenuation_distance;\n        _12286 = param_6.hair;\n        _12287 = param_6.hair_shift;\n        _12288 = param_6.hair_secondary_shift;\n        _12289 = param_6.hair_secondary_color;\n        _12290 = param_6.hair_wrap;\n        _12291 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _12235;\n    float3 param_9 = _12266;\n    float3 param_10 = _12268;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12266 = param_9;\n    _12268 = param_10;\n    if (_1024_fa_emissive.w < 0.5f)\n    {\n        Surface _12450 = { _12266, _12267, _12268, _12269, _12270, _12271, _12272, _12273, _12274, _12275, _12276, _12277, _12278, _12279, _12280, _12281, _12282, _12283, _12284, _12285, _12286, _12287, _12288, _12289, _12290, _12291 };\n        Surface param_11 = _12450;\n        float3 param_12 = _12235;\n        fa_apply_weather(param_11, param_12);\n        _12266 = param_11.albedo;\n        _12267 = param_11.alpha;\n        _12268 = param_11.normal;\n        _12269 = param_11.metallic;\n        _12270 = param_11.roughness;\n        _12271 = param_11.occlusion;\n        _12272 = param_11.emission;\n        _12273 = param_11.clearcoat;\n        _12274 = param_11.clearcoat_roughness;\n        _12275 = param_11.sheen_color;\n        _12276 = param_11.sheen_roughness;\n        _12277 = param_11.anisotropy;\n        _12278 = param_11.anisotropy_rotation;\n        _12279 = param_11.specular;\n        _12280 = param_11.ior;\n        _12281 = param_11.specular_color;\n        _12282 = param_11.transmission;\n        _12283 = param_11.thickness;\n        _12284 = param_11.attenuation_color;\n        _12285 = param_11.attenuation_distance;\n        _12286 = param_11.hair;\n        _12287 = param_11.hair_shift;\n        _12288 = param_11.hair_secondary_shift;\n        _12289 = param_11.hair_secondary_color;\n        _12290 = param_11.hair_wrap;\n        _12291 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_1024_fa_emissive.w > 0.5f)\n    {\n        result = _12266;\n    }\n    else\n    {\n        float3 _11703 = _12268;\n        float3 _11704 = normalize(_11703);\n        bool _11710 = _1024_fa_pv.y > 0.5f;\n        bool _11716;\n        if (_11710)\n        {\n            _11716 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11716 = _11710;\n        }\n        if (_11716)\n        {\n            float3 param_13 = _11704;\n            float3 param_14 = _11632;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12268 = _11704;\n        float3 param_15 = _11704;\n        float3 lit = (fa_indirect_diffuse(param_15) * _12266) * _12271;\n        int _11739 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11739; ln++)\n        {\n            int param_16 = ln;\n            int _11752 = fa_cl_light(param_16);\n            int param_17 = _11752;\n            if (fa_baked_keep(param_17) <= 0.0f)\n            {\n                continue;\n            }\n            int param_18 = _11752;\n            float3 param_19 = fa_world_pos;\n            float3 param_20 = _12235;\n            float3 param_21 = _12235;\n            float3 param_22 = _12235;\n            bool param_23 = true;\n            LightSample _11773 = fa_light_shadowed(param_18, param_19, param_20, param_21, param_22, param_23);\n            SurfaceInput _12264 = { fa_world_pos, _12235, fa_world_tangent, _11604, fa_vertex_color, _11632, gl_FrontFacing };\n            SurfaceInput param_24 = _12264;\n            Surface _12503 = { _12266, _12267, _12268, _12269, _12270, _12271, _12272, _12273, _12274, _12275, _12276, _12277, _12278, _12279, _12280, _12281, _12282, _12283, _12284, _12285, _12286, _12287, _12288, _12289, _12290, _12291 };\n            Surface param_25 = _12503;\n            LightSample param_26 = _11773;\n            lit += light(param_24, param_25, param_26);\n        }\n        result = lit;\n    }\n    float3 _11788 = result;\n    float3 _11789 = _11788 + _12272;\n    result = _11789;\n    float3 param_27 = _11789;\n    float3 param_28 = fa_world_pos;\n    float3 _11795 = fa_shadow_debug(param_27, param_28);\n    result = _11795;\n    float3 param_29 = _11795;\n    result = fa_pv_debug(param_29);\n    bool _11801 = _1024_fa_fog.w > 0.0f;\n    bool _11808;\n    if (!_11801)\n    {\n        _11808 = _1024_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11808 = _11801;\n    }\n    if (_11808)\n    {\n        bool _11824;\n        if (_11611)\n        {\n            _11824 = gl_FragCoord.x >= _1024_fa_stereo_px.x;\n        }\n        else\n        {\n            _11824 = _11611;\n        }\n        float4 _11825;\n        if (_11824)\n        {\n            _11825 = _1024_fa_camera_pos_r;\n        }\n        else\n        {\n            _11825 = _1024_fa_camera_pos;\n        }\n        float3 _11835 = fa_world_pos - _11825.xyz;\n        float _11841 = dot(_11835, _1024_fa_fog_c.xyz);\n        bool _11845 = _1024_fa_fog_c.w > 0.5f;\n        float _11846;\n        if (_11845)\n        {\n            _11846 = _11841;\n        }\n        else\n        {\n            _11846 = length(_11835);\n        }\n        float _11858 = _11846 - _1024_fa_fog_b.x;\n        if (_11858 > 0.0f)\n        {\n            float _11867 = _1024_fa_fog.w * _11858;\n            float tau = _11867 * _11867;\n            if (_1024_fa_fog_b.y > 0.0f)\n            {\n                float _11883;\n                if (_11845)\n                {\n                    _11883 = fa_world_pos.y - (_1024_fa_fog_c.y * _11841);\n                }\n                else\n                {\n                    bool _11903;\n                    if (_11611)\n                    {\n                        _11903 = gl_FragCoord.x >= _1024_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11903 = _11611;\n                    }\n                    float4 _11904;\n                    if (_11903)\n                    {\n                        _11904 = _1024_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11904 = _1024_fa_camera_pos;\n                    }\n                    _11883 = _11904.y;\n                }\n                float _11923 = lerp(_11883, fa_world_pos.y, clamp(_1024_fa_fog_b.x / _11846, 0.0f, 1.0f));\n                float _11927 = fa_world_pos.y - _11923;\n                float _11932 = _11923 - _1024_fa_fog_b.z;\n                float _11937 = fa_world_pos.y - _1024_fa_fog_b.z;\n                bool _11940 = _11932 <= 0.0f;\n                bool _11941 = !_11940;\n                bool _11947;\n                if (_11941)\n                {\n                    _11947 = _1024_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11947 = _11940;\n                }\n                float _11948;\n                if (_11947)\n                {\n                    _11948 = _1024_fa_fog_b.y;\n                }\n                else\n                {\n                    _11948 = _1024_fa_fog_b.y * exp(-min(_1024_fa_fog_b.w * _11932, 80.0f));\n                }\n                bool _11975;\n                if (_11941)\n                {\n                    _11975 = _1024_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11975 = _11940;\n                }\n                float _11976;\n                if (_11975)\n                {\n                    _11976 = _1024_fa_fog_b.y * _11932;\n                }\n                else\n                {\n                    _11976 = (_1024_fa_fog_b.y * (1.0f - exp(-min(_1024_fa_fog_b.w * _11932, 80.0f)))) / _1024_fa_fog_b.w;\n                }\n                bool _12001 = _11937 <= 0.0f;\n                bool _12008;\n                if (!_12001)\n                {\n                    _12008 = _1024_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12008 = _12001;\n                }\n                float _12009;\n                if (_12008)\n                {\n                    _12009 = _1024_fa_fog_b.y * _11937;\n                }\n                else\n                {\n                    _12009 = (_1024_fa_fog_b.y * (1.0f - exp(-min(_1024_fa_fog_b.w * _11937, 80.0f)))) / _1024_fa_fog_b.w;\n                }\n                float _12036;\n                if (abs(_11927) < 0.001000000047497451305389404296875f)\n                {\n                    _12036 = _11948;\n                }\n                else\n                {\n                    _12036 = (_12009 - _11976) / _11927;\n                }\n                tau += (_11858 * max(_12036, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_1024_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11846 - _1024_fa_retro_b.x) / max(_1024_fa_retro_b.y - _1024_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _1024_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_1024_fa_fg0.x > 0.0f)\n    {\n        bool _12130;\n        if (_11611)\n        {\n            _12130 = gl_FragCoord.x >= _1024_fa_stereo_px.x;\n        }\n        else\n        {\n            _12130 = _11611;\n        }\n        float4 _12131;\n        if (_12130)\n        {\n            _12131 = _1024_fa_camera_pos_r;\n        }\n        else\n        {\n            _12131 = _1024_fa_camera_pos;\n        }\n        float4 param_30 = _1024_fa_fg0;\n        float4 param_31 = _1024_fa_fg1;\n        float2 param_32 = (gl_FragCoord.xy - _1024_fa_fg_rect.xy) * _1024_fa_fg_rect.zw;\n        float param_33 = length(fa_world_pos - _12131.xyz);\n        float4 _12151 = fa_fog_read(param_30, param_31, param_32, param_33);\n        result = (((result - fa_fog_behind) * _12151.w) + (_12151.xyz * clamp(1.0f - fa_fog_behind_k, 0.0f, 1.0f))) + fa_fog_behind;\n    }\n    if (_1024_fa_retro.x > 0.0f)\n    {\n        float3 param_34 = result;\n        float3 _12174 = fa_retro_depth(param_34);\n        result = _12174;\n    }\n    fa_frag_color = float4(result, _12267);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_1024",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2814",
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
            "inst_name": "_1024",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2814",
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
            "inst_name": "_1024",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2814",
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
            "inst_name": "_1024",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2814",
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
