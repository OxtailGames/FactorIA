{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
  "slang": "hlsl5",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6572[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _898_fa_camera_pos : packoffset(c0);\n    float4 _898_fa_ambient : packoffset(c1);\n    float4 _898_fa_base_color : packoffset(c2);\n    float4 _898_fa_emissive : packoffset(c3);\n    float4 _898_fa_model_emissive : packoffset(c4);\n    float4 _898_fa_pbr : packoffset(c5);\n    float4 _898_fa_maps : packoffset(c6);\n    float4 _898_fa_fog : packoffset(c7);\n    float4 _898_fa_fog_b : packoffset(c8);\n    float4 _898_fa_fog_c : packoffset(c9);\n    float4 _898_fa_counts : packoffset(c10);\n    float4 _898_fa_env_sky : packoffset(c11);\n    float4 _898_fa_env_horizon : packoffset(c12);\n    float4 _898_fa_time : packoffset(c13);\n    float4 _898_fa_cl_vpx : packoffset(c14);\n    float4 _898_fa_cl_vpy : packoffset(c15);\n    float4 _898_fa_cl_vpw : packoffset(c16);\n    float4 _898_fa_cl_fwd : packoffset(c17);\n    float4 _898_fa_cl_grid : packoffset(c18);\n    float4 _898_fa_cl_info : packoffset(c19);\n    float4 _898_fa_layers_a : packoffset(c20);\n    float4 _898_fa_layers_b : packoffset(c21);\n    float4 _898_fa_layers_c : packoffset(c22);\n    float4 _898_fa_layers_d : packoffset(c23);\n    float4 _898_fa_ct_a : packoffset(c24);\n    float4 _898_fa_ct_b : packoffset(c25);\n    float4 _898_fa_ct_vpx : packoffset(c26);\n    float4 _898_fa_ct_vpy : packoffset(c27);\n    float4 _898_fa_ct_vpw : packoffset(c28);\n    float4 _898_fa_ct_fwd : packoffset(c29);\n    float4 _898_fa_tr_a : packoffset(c30);\n    float4 _898_fa_tr_b : packoffset(c31);\n    float4 _898_fa_probe_sh[9] : packoffset(c32);\n    float4 _898_fa_atlas : packoffset(c41);\n    float4 _898_fa_rpa_tile : packoffset(c42);\n    float4 _898_fa_rpa_pos : packoffset(c43);\n    float4 _898_fa_rpa_bx : packoffset(c44);\n    float4 _898_fa_rpa_by : packoffset(c45);\n    float4 _898_fa_rpa_bz : packoffset(c46);\n    float4 _898_fa_rpb_tile : packoffset(c47);\n    float4 _898_fa_rpb_pos : packoffset(c48);\n    float4 _898_fa_rpb_bx : packoffset(c49);\n    float4 _898_fa_rpb_by : packoffset(c50);\n    float4 _898_fa_rpb_bz : packoffset(c51);\n    float4 _898_fa_gi : packoffset(c52);\n    float4 _898_fa_gi_px : packoffset(c53);\n    float4 _898_fa_retro : packoffset(c54);\n    float4 _898_fa_retro_b : packoffset(c55);\n    float4 _898_fa_layers_e : packoffset(c56);\n    float4 _898_fa_layers_f : packoffset(c57);\n    float4 _898_fa_leaf_a : packoffset(c58);\n    float4 _898_fa_leaf_b : packoffset(c59);\n    float4 _898_fa_weather : packoffset(c60);\n    float4 _898_fa_weather2 : packoffset(c61);\n    float4 _898_fa_weather3 : packoffset(c62);\n    float4 _898_fa_weather4 : packoffset(c63);\n    float4 _898_fa_camera_pos_r : packoffset(c64);\n    float4 _898_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2595_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2595_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2595_fa_shadow_info[4] : packoffset(c20);\n    float4 _2595_fa_shadow_split : packoffset(c24);\n    float4 _2595_fa_shadow_cfg : packoffset(c25);\n    float4 _2595_fa_shadow_bias : packoffset(c26);\n    float4 _2595_fa_shadow_eye : packoffset(c27);\n    float4 _2595_fa_shadow_fwd : packoffset(c28);\n    float4 _2595_fa_shadow_lcfg : packoffset(c29);\n    float4 _2595_fa_vsm_win[12] : packoffset(c30);\n    float4 _2595_fa_vsm_ax : packoffset(c42);\n    float4 _2595_fa_vsm_ay : packoffset(c43);\n    float4 _2595_fa_vsm_az : packoffset(c44);\n    float4 _2595_fa_vsm_sel : packoffset(c45);\n    float4 _2595_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _9748_glow : packoffset(c0);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9811;\n    if (_898_fa_retro_b.z > 0.5f)\n    {\n        _9811 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9811 = uv;\n    }\n    return _9811;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1857 = _898_fa_cl_info.x < 0.0f;\n    bool _1864;\n    if (!_1857)\n    {\n        _1864 = _898_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1864 = _1857;\n    }\n    bool _1872;\n    if (!_1864)\n    {\n        _1872 = _898_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1872 = _1864;\n    }\n    bool _1879;\n    if (!_1872)\n    {\n        _1879 = _898_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1879 = _1872;\n    }\n    bool _1886;\n    if (!_1879)\n    {\n        _1886 = _898_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1886 = _1879;\n    }\n    if (_1886)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1896 = float4(world_pos, 1.0f);\n    float _1902 = dot(_898_fa_cl_vpw, _1896);\n    if (!(_1902 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1924 = float2(dot(_898_fa_cl_vpx, _1896), dot(_898_fa_cl_vpy, _1896)) / _1902.xx;\n    int _1928 = int(_898_fa_cl_grid.x);\n    int _1932 = int(_898_fa_cl_grid.y);\n    int param = (int(_898_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_898_fa_cl_fwd.xyz, world_pos) + _898_fa_cl_fwd.w, _898_fa_cl_grid.w) / _898_fa_cl_grid.w) * _898_fa_cl_grid.z)), 0, int(_898_fa_cl_info.y) - 1) * _1932) + clamp(int(floor(((_1924.y * 0.5f) + 0.5f) * _898_fa_cl_grid.y)), 0, _1932 - 1)) * _1928)) + clamp(int(floor(((_1924.x * 0.5f) + 0.5f) * _898_fa_cl_grid.x)), 0, _1928 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2008 = fa_cluster_texel(param);\n    return int2(int(_2008.x), int(_2008.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8517 = dot(_898_fa_ct_fwd.xyz, world_pos) + _898_fa_ct_fwd.w;\n    float _8520 = fwidth(_8517);\n    bool _8523 = _898_fa_ct_b.y > 0.5f;\n    bool _8530;\n    if (!_8523)\n    {\n        _8530 = _898_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8530 = _8523;\n    }\n    if (_8530)\n    {\n        fa_rt_slope = min(1.5f * _8520, 0.100000001490116119384765625f * _8517);\n    }\n    fa_cl_ndir = int(_898_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8545 = fa_cluster_lookup(param);\n    fa_cl_slot = _8545.x;\n    fa_cl_local = _8545.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9795 = fa_linear_to_srgb(param);\n        c = _9795;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9803 = fa_srgb_to_linear(param_1);\n            c = _9803;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _706;\n    if (i.front_facing)\n    {\n        _706 = i.world_normal;\n    }\n    else\n    {\n        _706 = -i.world_normal;\n    }\n    float3 _730 = normalize(i.world_tangent.xyz - (_706 * dot(_706, i.world_tangent.xyz)));\n    float3 _757 = normalize(((_730 * m.x) + ((cross(_706, _730) * i.world_tangent.w) * m.y)) + (_706 * m.z));\n    float3 _760;\n    if (i.front_facing)\n    {\n        _760 = _757;\n    }\n    else\n    {\n        _760 = -_757;\n    }\n    return _760;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _898_fa_env_horizon.w);\n    float param = _898_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9957 = fa_tex_fix(param_2, param_3);\n    float4 _14794 = base_t;\n    _14794.x = _9957.x;\n    _14794.y = _9957.y;\n    _14794.z = _9957.z;\n    base_t = _14794;\n    float4 _9971 = (_14794 * _898_fa_base_color) * i.vertex_color;\n    float3 _14467 = i.world_normal;\n    float2 _14490 = 0.0f.xx;\n    if (_898_fa_maps.z > 0.5f)\n    {\n        float param_4 = _898_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _898_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10006 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10006 * 2.0f) - 1.0f.xxx;\n        bool _10013 = _898_fa_layers_f.w > 0.5f;\n        bool _10020;\n        if (_10013)\n        {\n            _10020 = _898_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10020 = _10013;\n        }\n        if (_10020)\n        {\n            _14490 = m.xy;\n        }\n        else\n        {\n            float3 _10029 = m;\n            float2 _10031 = _10029.xy * _898_fa_maps.x;\n            float3 _14802 = _10029;\n            _14802.x = _10031.x;\n            _14802.y = _10031.y;\n            m = _14802;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14802;\n            _14467 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _898_fa_env_horizon.w);\n    float param_10 = _898_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10061 = fa_tex_fix(param_12, param_13);\n    float4 _14805 = mrt;\n    _14805.x = _10061.x;\n    _14805.y = _10061.y;\n    _14805.z = _10061.z;\n    mrt = _14805;\n    float4 _10091 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _898_fa_env_horizon.w);\n    float param_14 = _898_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10091.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10102 = fa_tex_fix(param_16, param_17);\n    float param_18 = _898_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _898_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10134 = fa_tex_fix(param_20, param_21);\n    float _14472 = _898_fa_layers_a.x;\n    float _14473 = _898_fa_layers_a.y;\n    float _14476 = _898_fa_layers_a.z;\n    float _14475 = _898_fa_layers_b.w;\n    float _14478 = _898_fa_layers_c.x;\n    if (_898_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_898_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14472 *= _10102.y;\n            _14473 *= _10102.z;\n            _14475 *= _10091.w;\n        }\n        if (_898_fa_layers_c.z > 1.5f)\n        {\n            _14476 *= mrt.x;\n            _14478 *= mrt.w;\n        }\n    }\n    Surface _14517 = { _9971.xyz, _9971.w, _14467, clamp(_898_fa_pbr.x * _10061.z, 0.0f, 1.0f), clamp(_898_fa_pbr.y * _10061.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_898_fa_maps.y * (_10102.x - 1.0f)), _898_fa_emissive.xyz + (_898_fa_model_emissive.xyz * _10134), _14472, _14473, _898_fa_layers_b.xyz, _14475, _14476, _898_fa_layers_a.w, _14478, _898_fa_layers_c.y, _898_fa_layers_d.xyz, _898_fa_tr_a.x, _898_fa_tr_a.y, _898_fa_tr_b.xyz, _898_fa_tr_a.z, _898_fa_layers_e.x, _898_fa_layers_e.y, _898_fa_layers_e.z, _898_fa_layers_f.xyz, _898_fa_layers_e.w, _14490 };\n    return _14517;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_9748_glow.xyz * _9748_glow.w);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2088 = rect.zw - rect.xy;\n    float2 _2092 = _2088 * atlas;\n    float2 _2096 = ddx * _2092;\n    float2 _2100 = ddy * _2092;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2088), clamp(0.5f * log2(max(max(dot(_2096, _2096), dot(_2100, _2100)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2133 = _898_fa_counts.y < 0.5f;\n    bool _2140;\n    if (!_2133)\n    {\n        _2140 = _898_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2140 = _2133;\n    }\n    if (_2140)\n    {\n        return;\n    }\n    float3 _2146 = ddx(world_pos);\n    float3 _2149 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2153 = fa_cluster_texel(param);\n    int _2157 = int(_2153.w);\n    if (_2157 < 1)\n    {\n        return;\n    }\n    int _2167 = int(_898_fa_counts.y + 0.5f);\n    int param_1 = _2167;\n    float4 _2171 = fa_light_texel(param_1);\n    float2 _2174 = _2171.yz;\n    int _2178 = int(_2171.w);\n    int param_2 = _2167 + 1;\n    float4 _2183 = fa_light_texel(param_2);\n    float _2184 = _2183.x;\n    int _2190 = int(_898_fa_counts.w + 0.5f) - 1;\n    int _2194 = int(_2153.z);\n    float3 _2459;\n    for (int k = 0; k < _2157; k++)\n    {\n        int _2207 = _2194 + k;\n        int param_3 = _2178 + (_2207 >> 2);\n        int _2224 = (_2167 + 2) + (int(fa_light_texel(param_3)[_2207 & 3]) * 7);\n        int param_4 = _2224 + 6;\n        float4 _2229 = fa_light_texel(param_4);\n        if (((int(_2229.w + 0.5f) >> _2190) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2224;\n        float4 _2244 = fa_light_texel(param_5);\n        int param_6 = _2224 + 1;\n        float4 _2249 = fa_light_texel(param_6);\n        int param_7 = _2224 + 2;\n        float4 _2254 = fa_light_texel(param_7);\n        float3 _2257 = _2244.xyz;\n        float _2262 = dot(_2257, world_pos) + _2244.w;\n        float3 _2264 = _2249.xyz;\n        float _2269 = dot(_2264, world_pos) + _2249.w;\n        float3 _2271 = _2254.xyz;\n        float _2276 = dot(_2271, world_pos) + _2254.w;\n        bool _2281 = abs(_2262) > 0.5f;\n        bool _2289;\n        if (!_2281)\n        {\n            _2289 = abs(_2269) > 0.5f;\n        }\n        else\n        {\n            _2289 = _2281;\n        }\n        bool _2297;\n        if (!_2289)\n        {\n            _2297 = abs(_2276) > 0.5f;\n        }\n        else\n        {\n            _2297 = _2289;\n        }\n        if (_2297)\n        {\n            continue;\n        }\n        float _2312 = clamp(dot(geo_normal, normalize(_2271)) * _2229.z, 0.0f, 1.0f);\n        if (_2312 <= 0.0f)\n        {\n            continue;\n        }\n        float _2332 = (clamp((0.5f - abs(_2276)) * 10.0f, 0.0f, 1.0f) * _2312) * _2229.x;\n        float2 _2340 = float2(_2262 + 0.5f, 0.5f - _2269);\n        float2 _2350 = float2(dot(_2257, _2146), dot(_2264, _2146));\n        float2 _2360 = float2(dot(_2257, _2149), dot(_2264, _2149));\n        int param_8 = _2224 + 5;\n        float4 _2365 = fa_light_texel(param_8);\n        int param_9 = _2224 + 3;\n        float4 _2370 = fa_light_texel(param_9);\n        int param_10 = _2224 + 4;\n        float4 _2375 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2365.xyz;\n        bool _2385 = _2370.z > _2370.x;\n        if (_2385)\n        {\n            float4 param_11 = _2370;\n            float2 param_12 = _2340;\n            float2 param_13 = _2174;\n            float2 param_14 = _2350;\n            float2 param_15 = _2360;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2184 > 0.5f) && (_2184 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2411 = fa_dc_to_linear(param_16);\n                float4 _14568 = tx;\n                _14568.x = _2411.x;\n                _14568.y = _2411.y;\n                _14568.z = _2411.z;\n                tx = _14568;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2332 * tex_a) * _2365.w, 0.0f, 1.0f).xxx);\n        if (_2375.z > _2375.x)\n        {\n            float4 param_17 = _2375;\n            float2 param_18 = _2340;\n            float2 param_19 = _2174;\n            float2 param_20 = _2350;\n            float2 param_21 = _2360;\n            float4 _2455 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2184 > 1.5f)\n            {\n                float3 param_22 = _2455.xyz;\n                float3 _2465 = fa_dc_to_srgb(param_22);\n                _2459 = _2465;\n            }\n            else\n            {\n                _2459 = _2455.xyz;\n            }\n            float3 _2474 = (_2459 * 2.0f) - 1.0f.xxx;\n            float2 _2479 = _2474.xy * _2229.y;\n            float3 _2501 = (normalize(_2257) * _2479.x) + (normalize(_2264) * _2479.y);\n            float3 _2504 = normalize(normal);\n            normal = normalize(lerp(_2504, normalize((_2504 * max(_2474.z, 0.0500000007450580596923828125f)) + (_2501 - (_2504 * dot(_2504, _2501)))), clamp(_2332 * (_2385 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10463 = ix < org.x;\n    bool _10472;\n    if (!_10463)\n    {\n        _10472 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10472 = _10463;\n    }\n    bool _10480;\n    if (!_10472)\n    {\n        _10480 = iz < org.y;\n    }\n    else\n    {\n        _10480 = _10472;\n    }\n    bool _10489;\n    if (!_10480)\n    {\n        _10489 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10489 = _10480;\n    }\n    if (_10489)\n    {\n        return 0.0f;\n    }\n    int _10499 = ((ix & 31) * 32) + (iz & 31);\n    int _10504 = base + (_10499 >> 2);\n    float4 _10515 = fa_light_tex.Load(int3(int2(_10504 & 1023, _10504 >> 10), 0));\n    int _10518 = _10499 & 3;\n    float _10522;\n    if (_10518 == 0)\n    {\n        _10522 = _10515.x;\n    }\n    else\n    {\n        float _10530;\n        if (_10518 == 1)\n        {\n            _10530 = _10515.y;\n        }\n        else\n        {\n            float _10538;\n            if (_10518 == 2)\n            {\n                _10538 = _10515.z;\n            }\n            else\n            {\n                _10538 = _10515.w;\n            }\n            _10530 = _10538;\n        }\n        _10522 = _10530;\n    }\n    return float(y < (_10522 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_898_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10568 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10573 = _10568.xz - 0.5f.xx;\n    float2 _10576 = floor(_10573);\n    float2 _10580 = _10573 - _10576;\n    int _10584 = int(_10576.x);\n    int _10588 = int(_10576.y);\n    int _10592 = int(_898_fa_weather3.x);\n    int2 _10600 = int2(int(_898_fa_weather3.y), int(_898_fa_weather3.z));\n    int param = _10584;\n    int param_1 = _10588;\n    float _10608 = _10568.y;\n    float param_2 = _10608;\n    int param_3 = _10592;\n    int2 param_4 = _10600;\n    int _10616 = _10584 + 1;\n    int param_5 = _10616;\n    int param_6 = _10588;\n    float param_7 = _10608;\n    int param_8 = _10592;\n    int2 param_9 = _10600;\n    int _10630 = _10588 + 1;\n    int param_10 = _10584;\n    int param_11 = _10630;\n    float param_12 = _10608;\n    int param_13 = _10592;\n    int2 param_14 = _10600;\n    int param_15 = _10616;\n    int param_16 = _10630;\n    float param_17 = _10608;\n    int param_18 = _10592;\n    int2 param_19 = _10600;\n    float _10660 = _10580.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10660), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10660), _10580.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _898_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10250 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10260 = _10250 + dot(_10250, _10250.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10260.x + _10260.y) * _10260.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10274 = floor(p);\n    float2 _10277 = frac(p);\n    float2 _10285 = (_10277 * _10277) * (3.0f.xx - (_10277 * 2.0f));\n    float2 _10290 = mod(_10274, period.xx);\n    float2 _10297 = mod(_10274 + 1.0f.xx, period.xx);\n    float2 param = _10290;\n    float2 param_1 = float2(_10297.x, _10290.y);\n    float _10309 = _10285.x;\n    float2 param_2 = float2(_10290.x, _10297.y);\n    float2 param_3 = _10297;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10309), lerp(fa_hash21(param_2), fa_hash21(param_3), _10309), _10285.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10352 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10352 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10360 = xz * 3.0f;\n    float2 _10366 = mod(floor(_10360), 3840.0f.xx);\n    float2 param = _10366 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10384 = frac(_10360) - 0.5f.xx;\n    float2 param_1 = _10366 + 3.0f.xx;\n    float2 param_2 = _10366 + 29.0f.xx;\n    float2 _10402 = _10384 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10366 + 17.0f.xx;\n    float _10414 = frac((_898_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10417 = length(_10402);\n    float _10422 = _10417 - (_10414 * 0.3499999940395355224609375f);\n    return (_10402 / max(_10417, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10422 * 70.0f) * (((1.0f - _10414) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10422)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10384.x), abs(_10384.y))))) * _10352);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10676 = clamp(_898_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10676;\n    float _10680 = clamp(_898_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10680;\n    float _10684 = clamp(_898_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10684;\n    if (((_10676 <= 0.0f) && (_10680 <= 0.0f)) && (_10684 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10702 = 1.0f - fa_shelter(param);\n    float _10704 = wet;\n    float _10705 = _10704 * _10702;\n    wet = _10705;\n    float _10707 = snow;\n    float _10708 = _10707 * _10702;\n    snow = _10708;\n    float _10710 = pud;\n    float _10711 = _10710 * _10702;\n    pud = _10711;\n    if (((_10705 <= 0.0f) && (_10708 <= 0.0f)) && (_10711 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10726 = s.normal;\n    float _10730 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10726).y);\n    float _10733 = s.metallic;\n    float _10735 = 1.0f - clamp(_10733, 0.0f, 1.0f);\n    float _10739 = 1.0f - _10730;\n    float _10740 = wet * _10739;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10740) * _10735));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10740);\n    float _10763 = (0.300000011920928955078125f * _10740) * _10735;\n    if (_10763 > s.clearcoat)\n    {\n        s.clearcoat = _10763;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10776;\n    if (pud > 0.0f)\n    {\n        _10776 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10776 = 0.0f;\n    }\n    if (_10776 > 0.0f)\n    {\n        float2 _10794 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10794 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10794 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10827 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10776) * _10739;\n        if (_10827 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10827.xxx);\n            float _10842 = clamp(_898_fa_weather2.x, 0.0f, 1.0f);\n            if (_10842 > 0.0f)\n            {\n                float2 param_5 = _10794;\n                float param_6 = _10842;\n                float param_7 = fa_footprint;\n                float2 _10854 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10854.x, 0.0f, _10854.y) * _10827);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10827));\n            s.metallic *= (1.0f - _10827);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10827);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10827);\n            s.clearcoat = max(s.clearcoat, _10827);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_898_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10730 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10739;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10730);\n    s.clearcoat *= _10739;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _11556 = float(3 << rootLevel);\n    float span = _11556;\n    float3 _11562 = floor(rel / _11556.xxx);\n    bool _11565 = any(bool3(_11562.x < 0.0f.xxx.x, _11562.y < 0.0f.xxx.y, _11562.z < 0.0f.xxx.z));\n    bool _11573;\n    if (!_11565)\n    {\n        _11573 = any(bool3(_11562.x >= dims.x, _11562.y >= dims.y, _11562.z >= dims.z));\n    }\n    else\n    {\n        _11573 = _11565;\n    }\n    if (_11573)\n    {\n        return 0;\n    }\n    int _11593 = int((_11562.x + (dims.x * (_11562.y + (dims.y * _11562.z)))) + 0.5f);\n    int param = base + (_11593 / 4);\n    int code = int(fa_light_texel(param)[_11593 & 3]);\n    float3 org = _11562 * span;\n    int _11611 = rootLevel + 2;\n    for (int k = 0; (k < _11611) && (code > 0); k++)\n    {\n        float _11624 = span;\n        float _11625 = _11624 * 0.5f;\n        span = _11625;\n        float3 _11627 = org;\n        float3 _11632 = step(_11627 + _11625.xxx, rel);\n        org = _11627 + (_11632 * _11625);\n        int _11650 = int(((_11632.x + (2.0f * _11632.y)) + (4.0f * _11632.z)) + 0.5f);\n        int param_1 = (base + code) + (_11650 / 4);\n        code = int(fa_light_texel(param_1)[_11650 & 3]);\n    }\n    int _11667;\n    if (code < 0)\n    {\n        _11667 = -code;\n    }\n    else\n    {\n        _11667 = 0;\n    }\n    return _11667;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5716_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5716_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5677 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5680 = _5677.x;\n    float _5682 = _5677.z;\n    float2 e = float2(_5680, _5682);\n    if (_5677.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5682)) * ((_5680 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5680)) * ((_5682 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _11682 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11690 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11698 = fa_light_texel(param_2);\n    float _11702 = max(_11682.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11710 = (fa_world_pos - _11682.xyz) / _11702.xxx;\n    int _11717 = region + int(_11698.x + 0.5f);\n    int param_3 = _11717;\n    float3 param_4 = _11710;\n    float3 param_5 = _11690.xyz;\n    int param_6 = int(_11690.w + 0.5f);\n    int _11731 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11731 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _11745 = _11710 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _11749 = _11717 + _11731;\n    int param_7 = _11749;\n    float4 _11751 = fa_light_texel(param_7);\n    bool _11755 = _11751.x < 0.0f;\n    int _11758;\n    if (_11755)\n    {\n        _11758 = min(int(_11751.y + 0.5f), 8);\n    }\n    else\n    {\n        _11758 = 1;\n    }\n    float _11772 = 0.3257350027561187744140625f * n.y;\n    float _11776 = 0.3257350027561187744140625f * n.z;\n    float _11780 = 0.3257350027561187744140625f * n.x;\n    float _11787 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11794 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11803 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11810 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11823 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _11833 = 8 + int(_11698.w);\n    int _11845;\n    float _12001;\n    float _12014;\n    float _12028;\n    for (int i = 0; i < _11758; i++)\n    {\n        if (_11755)\n        {\n            int param_8 = (_11749 + 1) + (i / 4);\n            _11845 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11845 = _11731;\n        }\n        float4 brick = _11751;\n        if (_11755)\n        {\n            int param_9 = _11717 + _11845;\n            brick = fa_light_texel(param_9);\n        }\n        int _11878 = int(brick.x + 0.5f);\n        int _11881 = _11878 & 15;\n        float _11885 = float(1 << _11881);\n        bool _11888 = !_11755;\n        bool _11894;\n        if (_11888)\n        {\n            _11894 = (_11878 & 16) != 0;\n        }\n        else\n        {\n            _11894 = _11888;\n        }\n        bool _11898 = (_11878 & 32) != 0;\n        float3 spot = _11710;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_11755)\n        {\n            float3 _11907 = spot;\n            float3 _11916 = clamp(_11907, brick.yzw, brick.yzw + (3.0f * _11885).xxx);\n            float _11923 = 1.0f - (length(_11907 - _11916) / _11885);\n            within = _11923;\n            spot = _11916;\n            if (!(_11923 > 0.0f))\n            {\n                continue;\n            }\n            float _11933 = 1.0f - within;\n            pull = within / max(_11933 * _11933, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _11702 * _11885;\n            info.x = float(_11881);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _11960 = (spot - brick.yzw) / _11885.xxx;\n        float3 _11963 = floor(_11960);\n        float3 _11964 = clamp(_11963, 0.0f.xxx, 2.0f.xxx);\n        float3 _11969 = clamp(_11960 - _11964, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _11833; k++)\n        {\n            float _11987 = float(k & 1);\n            float _11991 = float((k >> 1) & 1);\n            float _11995 = float((k >> 2) & 1);\n            if (_11987 > 0.5f)\n            {\n                _12001 = _11969.x;\n            }\n            else\n            {\n                _12001 = 1.0f - _11969.x;\n            }\n            if (_11991 > 0.5f)\n            {\n                _12014 = _11969.y;\n            }\n            else\n            {\n                _12014 = 1.0f - _11969.y;\n            }\n            if (_11995 > 0.5f)\n            {\n                _12028 = _11969.z;\n            }\n            else\n            {\n                _12028 = 1.0f - _11969.z;\n            }\n            float w = (_12001 * _12014) * _12028;\n            float3 _12042 = _11964 + float3(_11987, _11991, _11995);\n            int _12055 = int(((_12042.x + (4.0f * _12042.y)) + (16.0f * _12042.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11717 + _11845) + 1) + (_12055 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12075 = int(blocks[_12055 & 3]);\n            if (_12075 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12075 < 0))\n            {\n                continue;\n            }\n            float2 _12102 = float2(float(_12075 % 102) * 10.0f, 1024.0f + (float(_12075 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_11898)\n            {\n                float2 param_11 = _12102 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _12125 = ((_11745 - (brick.yzw + (_12042 * _11885))) * _11702) - moved;\n            float _12128 = length(_12125);\n            if (_12128 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12137 = _12125 / _12128.xxx;\n                float _12144 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12137, n)) * 0.5f);\n                w *= (_12144 * _12144);\n                if (!_11894)\n                {\n                    float3 param_12 = _12137;\n                    float2 param_13 = (_12102 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _12165 = fa_gi_fetch(param_13);\n                    float _12172 = min(_12128 / _11698.y, 1.0f);\n                    float _12175 = _12165.x;\n                    if (_12172 > _12175)\n                    {\n                        float _12188 = max(_12165.y - (_12175 * _12175), 0.0f);\n                        float _12193 = _12172 - _12175;\n                        float _12202 = _12188 / max(_12188 + (_12193 * _12193), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_12202 * _12202) * _12202);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12102 + float2(0.5f, 10.5f);\n            float4 _12222 = fa_gi_fetch(param_14);\n            float2 param_15 = _12102 + float2(1.5f, 10.5f);\n            float4 _12227 = fa_gi_fetch(param_15);\n            float2 param_16 = _12102 + float2(2.5f, 10.5f);\n            float4 _12232 = fa_gi_fetch(param_16);\n            float2 param_17 = _12102 + float2(3.5f, 10.5f);\n            float4 _12237 = fa_gi_fetch(param_17);\n            float2 param_18 = _12102 + float2(4.5f, 10.5f);\n            float4 _12242 = fa_gi_fetch(param_18);\n            float2 param_19 = _12102 + float2(5.5f, 10.5f);\n            float4 _12247 = fa_gi_fetch(param_19);\n            float2 param_20 = _12102 + float2(6.5f, 10.5f);\n            here += ((((((((((_12222.xyz * 0.2820948064327239990234375f) + (float3(_12222.w, _12227.xy) * _11772)) + (float3(_12227.zw, _12232.x) * _11776)) + (_12232.yzw * _11780)) + (_12237.xyz * _11787)) + (float3(_12237.w, _12242.xy) * _11794)) + (float3(_12242.zw, _12247.x) * _11803)) + (_12247.yzw * _11810)) + (fa_gi_fetch(param_20).xyz * _11823)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12338 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12338 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12338 / total));\n        weights += _12338;\n        if (_11888 || (_12338 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11963, 1.0f.xxx), 2.0f);\n        }\n        if (_11755 && (_12338 > strongest))\n        {\n            strongest = _12338;\n            spacing = _11702 * _11885;\n            info.x = float(_11881);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _11698.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _12412 = !moving;\n    bool _12419;\n    if (_12412)\n    {\n        _12419 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12419 = _12412;\n    }\n    if (_12419)\n    {\n        return;\n    }\n    float4 _12424 = slot;\n    float _12426 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12424;\n    spacing = _12426;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _12435 = left * layer.w;\n    bool _12438 = !(left > 0.001000000047497451305389404296875f);\n    bool _12445;\n    if (!_12438)\n    {\n        _12445 = !(_12435 > 0.0f);\n    }\n    else\n    {\n        _12445 = _12438;\n    }\n    if (_12445)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12435);\n    left -= _12435;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12463 = int(_898_fa_gi_px.y + 0.5f);\n    int _12468 = int(_898_fa_gi_px.z + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _12468) && (i < 8); i++)\n    {\n        int param = _12463;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12510 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _12510;\n        if (!(_12510.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12468 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6497 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6505 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6508 = int(_6497);\n    int _6511 = int(_6505);\n    float _6521 = _6505 - float(_6511);\n    int _6576 = (_6508 * 9) + _6511;\n    int _6596 = ((_6508 + 1) * 9) + _6511;\n    return lerp(lerp(_6572[_6576], _6572[_6576 + 1], _6521), lerp(_6572[_6596], _6572[_6596 + 1], _6521), _6497 - float(_6508));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14376 = false;\n    float _14377 = 1.0f;\n    float _14378 = 1.0f;\n    float _14379 = 1.0f;\n    float _14380 = 0.0f;\n    float _14381 = 0.0f;\n    float _14382 = 0.0f;\n    float _14383 = 0.0f;\n    float _14385 = 1.0f;\n    bool _14386 = false;\n    float3 _14387 = 0.0f.xxx;\n    float _14388 = 1.0f;\n    float _14389 = 1.0f;\n    float _14390 = 1.0f;\n    float _14391 = 0.0f;\n    float _14392 = 0.0f;\n    float3 _14393 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14394 = float3(0.0f, 0.0f, 1.0f);\n    float _14395 = 1.0f;\n    float _14396 = 1.0f;\n    bool _14397 = false;\n    float _14398 = 0.0f;\n    float3 _14399 = float3(1.0f, 0.0f, 0.0f);\n    float _14400 = 0.0f;\n    float _14401 = 0.0f;\n    float3 _14402 = 1.0f.xxx;\n    float _14403 = 0.0f;\n    float _6655 = clamp(s.specular, 0.0f, 1.0f);\n    float _6659 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6664 = (_6655 != 1.0f) || (_6659 != 1.5f);\n    bool _6672;\n    if (!_6664)\n    {\n        _6672 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6672 = _6664;\n    }\n    if (_6672)\n    {\n        float _6680 = (_6659 - 1.0f) / (_6659 + 1.0f);\n        f0 = lerp(min((_6680 * _6680).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6655, s.albedo, metallic.xxx);\n        _14377 = lerp(_6655, 1.0f, metallic);\n        _14376 = true;\n    }\n    float _6707 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6707 > 0.0f)\n    {\n        float _6715 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14380 = _6707;\n        _14381 = _6715;\n        float _6722 = _6715 * _6715;\n        _14382 = _6722;\n        _14383 = _6722 * _6722;\n        float _6734 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14385 = _6734;\n        _14378 = 1.0f - (_6707 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6734, 0.0f, 1.0f), 5.0f))));\n        _14376 = true;\n    }\n    float3 _6753 = max(s.sheen_color, 0.0f.xxx);\n    float _6762 = max(_6753.x, max(_6753.y, _6753.z));\n    if (_6762 > 0.0f)\n    {\n        float _6770 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14386 = true;\n        _14387 = _6753;\n        _14388 = _6770;\n        _14389 = _6770 * _6770;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6770;\n        float _6787 = fa_sheen_albedo(param, param_1);\n        _14391 = _6787;\n        _14390 = 1.0f - min(_6762 * _6787, 1.0f);\n        _14376 = true;\n    }\n    _14379 = _14378 * _14390;\n    float _6806 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6806 != 0.0f)\n    {\n        float3 _6821 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6821;\n        if (dot(_6821, _6821) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6833 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6833.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6833.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6833.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6837 = t;\n        float3 _6838 = normalize(_6837);\n        t = _6838;\n        float3 _6863 = normalize((_6838 * cos(s.anisotropy_rotation)) + ((cross(n, _6838) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14393 = _6863;\n        _14394 = cross(n, _6863);\n        float _6873 = roughness * roughness;\n        float _6879 = lerp(_6873, 1.0f, _6806 * _6806);\n        bool _6881 = _6806 > 0.0f;\n        _14395 = _6881 ? _6879 : _6873;\n        _14396 = _6881 ? _6873 : _6879;\n        _14392 = _6806;\n        _14376 = true;\n    }\n    float _6898 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6898 > 0.0f)\n    {\n        float3 _6913 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6913;\n        if (dot(_6913, _6913) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6924 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6924.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6924.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6924.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6928 = t_1;\n        float3 _6929 = normalize(_6928);\n        t_1 = _6929;\n        float3 _6938 = cross(n, _6929) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14399 = normalize((t_1 * s.hair_flow.x) + (_6938 * s.hair_flow.y));\n        }\n        else\n        {\n            _14399 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6938 * sin(s.anisotropy_rotation)));\n        }\n        _14397 = true;\n        _14398 = _6898;\n        _14400 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14401 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14402 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14403 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6898;\n        _14376 = true;\n    }\n    FaLayers _14432 = { _14376, _14377, _14378, _14379, _14380, _14381, _14382, _14383, i.world_normal, _14385, _14386, _14387, _14388, _14389, _14390, _14391, _14392, _14393, _14394, _14395, _14396, _14397, _14398, _14399, _14400, _14401, _14402, _14403 };\n    return _14432;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_898_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5657 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5657;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_898_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6309 = (1.0f - _898_fa_rpa_tile.w) - _898_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6314 = _898_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6309 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6314)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _898_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6309;\n            }\n        }\n        else\n        {\n            amb = _898_fa_ambient.xyz * _6309;\n        }\n    }\n    bool _6364 = _898_fa_rpa_tile.w > 0.0f;\n    if (_6364)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _898_fa_rpa_tile.xy;\n            float param_4 = _898_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _898_fa_rpa_tile.w);\n        }\n    }\n    bool _6395 = _898_fa_rpb_tile.w > 0.0f;\n    if (_6395)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _898_fa_rpb_tile.xy;\n            float param_7 = _898_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _898_fa_rpb_tile.w);\n        }\n    }\n    if ((_6314 || _6364) || _6395)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10942 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10947 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10952 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10957 = fa_light_texel(param_3);\n    bool _10960 = _10957.z < 0.5f;\n    bool _10968;\n    if (!_10960)\n    {\n        _10968 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10968 = _10960;\n    }\n    if (_10968)\n    {\n        return 0.0f.xxx;\n    }\n    float _10975 = max(_10942.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10978 = _10947.xyz;\n    float3 _10982 = _10942.xyz;\n    float3 _10986 = (fa_world_pos - _10982) / _10975.xxx;\n    float3 _10995 = min(_10986 + 0.5f.xxx, (_10978 - 0.5f.xxx) - _10986);\n    float _11004 = min(_10995.x, min(_10995.y, _10995.z));\n    if (!(_11004 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11019 = _10978 - 1.0f.xxx;\n    float3 _11020 = clamp(_10986, 0.0f.xxx, _11019);\n    float3 _11028 = min(floor(_11020), max(_10978 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11032 = _11020 - _11028;\n    float3 _11043 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10975));\n    int _11048 = int(_10952.y + 0.5f);\n    float _11053 = 0.3257350027561187744140625f * n.y;\n    float _11057 = 0.3257350027561187744140625f * n.z;\n    float _11061 = 0.3257350027561187744140625f * n.x;\n    float _11068 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11075 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11084 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11091 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11104 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11111 = 8 + int(_10957.w);\n    float _11138;\n    float _11151;\n    float _11165;\n    for (int k = 0; k < _11111; k++)\n    {\n        float _11124 = float(k & 1);\n        float _11128 = float((k >> 1) & 1);\n        float _11132 = float((k >> 2) & 1);\n        if (_11124 > 0.5f)\n        {\n            _11138 = _11032.x;\n        }\n        else\n        {\n            _11138 = 1.0f - _11032.x;\n        }\n        if (_11128 > 0.5f)\n        {\n            _11151 = _11032.y;\n        }\n        else\n        {\n            _11151 = 1.0f - _11032.y;\n        }\n        if (_11132 > 0.5f)\n        {\n            _11165 = _11032.z;\n        }\n        else\n        {\n            _11165 = 1.0f - _11032.z;\n        }\n        float _11175 = (_11138 * _11151) * _11165;\n        if (!(_11175 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11188 = min(_11028 + float3(_11124, _11128, _11132), _11019);\n        int _11208 = int(((_10952.x + _11188.x) + (_10947.x * (_11188.y + (_10947.y * _11188.z)))) + 0.5f);\n        float2 _11222 = float2(float(_11208 % _11048) * 10.0f, 1024.0f + (float(_11208 / _11048) * 11.0f));\n        float2 param_4 = _11222 + float2(9.5f, 10.5f);\n        float4 _11230 = fa_gi_fetch(param_4);\n        bool _11233 = _11230.y < 0.5f;\n        bool _11242;\n        if (!_11233)\n        {\n            _11242 = _11230.x > _10957.y;\n        }\n        else\n        {\n            _11242 = _11233;\n        }\n        if (_11242)\n        {\n            continue;\n        }\n        float3 _11254 = _11043 - (_10982 + (_11188 * _10975));\n        float _11257 = length(_11254);\n        float3 _11263 = _11254 / max(_11257, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11273 = max(9.9999997473787516355514526367188e-05f, (dot(-_11263, n) + 1.0f) * 0.5f);\n        float w = _11175 * (_11273 * _11273);\n        float3 param_5 = _11263;\n        float2 param_6 = (_11222 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11292 = fa_gi_fetch(param_6);\n        float _11299 = _11257 / max(_10952.z, 9.9999997473787516355514526367188e-05f);\n        float _11302 = _11292.x;\n        if (_11299 > _11302)\n        {\n            float _11315 = max(_11292.y - (_11302 * _11302), 0.0f);\n            float _11320 = _11299 - _11302;\n            float _11329 = _11315 / max(_11315 + (_11320 * _11320), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11329 * _11329) * _11329);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11222 + float2(0.5f, 10.5f);\n        float2 param_8 = _11222 + float2(1.5f, 10.5f);\n        float2 param_9 = _11222 + float2(2.5f, 10.5f);\n        float2 param_10 = _11222 + float2(3.5f, 10.5f);\n        float2 param_11 = _11222 + float2(4.5f, 10.5f);\n        float2 param_12 = _11222 + float2(5.5f, 10.5f);\n        float2 param_13 = _11222 + float2(6.5f, 10.5f);\n        float2 param_14 = _11222 + float2(7.5f, 10.5f);\n        float2 param_15 = _11222 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11053)) + (fa_gi_fetch(param_9).xyz * _11057)) + (fa_gi_fetch(param_10).xyz * _11061)) + (fa_gi_fetch(param_11).xyz * _11068)) + (fa_gi_fetch(param_12).xyz * _11075)) + (fa_gi_fetch(param_13).xyz * _11084)) + (fa_gi_fetch(param_14).xyz * _11091)) + (fa_gi_fetch(param_15).xyz * _11104)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11004 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11453;\n    if (_898_fa_gi.z > 0.5f)\n    {\n        _11453 = _10957.x;\n    }\n    else\n    {\n        _11453 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10952.w * _11453);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11473 = _898_fa_stereo_px.x > 0.0f;\n    bool _11481;\n    if (_11473)\n    {\n        _11481 = gl_FragCoord.x >= _898_fa_stereo_px.x;\n    }\n    else\n    {\n        _11481 = _11473;\n    }\n    float4 _11482;\n    if (_11481)\n    {\n        _11482 = _898_fa_camera_pos_r;\n    }\n    else\n    {\n        _11482 = _898_fa_camera_pos;\n    }\n    float3 _11494 = normalize(_11482.xyz - fa_world_pos);\n    int _11499 = int(_898_fa_gi.x + 0.5f);\n    int _11504 = int(_898_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11504) && (k < 8); k++)\n    {\n        int param = _11499 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11494;\n        float3 _11529 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11534 = param_3 * left;\n        acc += (_11529 * _11534);\n        left -= _11534;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _12847 = 1.0f - fa_pv_cover;\n    float left = _12847;\n    if ((_898_fa_gi.y > 0.5f) && (_12847 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12862 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12862;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_898_fa_gi_px.x > 0.5f)\n    {\n        float4 _12903 = float4(fa_world_pos, 1.0f);\n        float2 _12922 = float2(dot(_898_fa_ct_vpx, _12903), dot(_898_fa_ct_vpy, _12903)) / max(dot(_898_fa_ct_vpw, _12903), 9.9999997473787516355514526367188e-05f).xx;\n        float _12931;\n        if (_898_fa_ct_a.y > 0.5f)\n        {\n            _12931 = (_12922.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12931 = 0.5f - (_12922.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_12922.x * 0.5f) + 0.5f, _12931) * _898_fa_ct_a.zw), int2(0, 0), int2(_898_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_898_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _898_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_898_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_898_fa_cl_info.x) + int(_898_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_898_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8485;\n    if (fa_lm.z > 0.5f)\n    {\n        _8485 = 0.0f;\n    }\n    else\n    {\n        _8485 = (1.0f - clamp(_898_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8498 = _8485 < 1.0f;\n    bool _8504;\n    if (_8498)\n    {\n        int param = li;\n        _8504 = fa_light_baked(param);\n    }\n    else\n    {\n        _8504 = _8498;\n    }\n    return _8504 ? _8485 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8759 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8765;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8765 = normalize(_8759);\n    }\n    else\n    {\n        _8765 = normalize(_8759 - world_pos);\n    }\n    float3 _8780;\n    if (dot(gn, _8765) < 0.0f)\n    {\n        _8780 = -gn;\n    }\n    else\n    {\n        _8780 = gn;\n    }\n    return _8780;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _966_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _966_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1085 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1098 = (c - (ru * hx)) - p;\n        float3 _1104 = ru * (2.0f * hx);\n        float _1110 = max(dot(_1104, _1104), 9.9999999392252902907785028219223e-09f);\n        float _1114 = dot(_1098, _1104);\n        float t = clamp((-_1114) / _1110, 0.0f, 1.0f);\n        if (_1085)\n        {\n            float _1129 = dot(r, _1104);\n            float _1135 = _1110 - (_1129 * _1129);\n            if (abs(_1135) > (9.9999997473787516355514526367188e-06f * _1110))\n            {\n                t = clamp(((dot(r, _1098) * _1129) - _1114) / _1135, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1098) + (_1104 * t);\n    }\n    float3 q = p;\n    float _1167 = dot(r, axis);\n    bool _1175;\n    if (_1085)\n    {\n        _1175 = abs(_1167) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1175 = _1085;\n    }\n    if (_1175)\n    {\n        float _1185 = dot(c - p, axis) / _1167;\n        if (_1185 > 0.0f)\n        {\n            q = p + (r * _1185);\n        }\n    }\n    float3 _1198 = q - c;\n    float2 xy = float2(dot(_1198, ru), dot(_1198, uu));\n    if (shape > 0.5f)\n    {\n        float _1213 = length(xy);\n        if (_1213 > hx)\n        {\n            xy *= (hx / _1213);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _772 = abs(d);\n    float _774 = _772.x;\n    float _776 = _772.y;\n    bool _777 = _774 >= _776;\n    bool _785;\n    if (_777)\n    {\n        _785 = _774 >= _772.z;\n    }\n    else\n    {\n        _785 = _777;\n    }\n    int _786;\n    if (_785)\n    {\n        _786 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _800;\n        if (_776 >= _772.z)\n        {\n            _800 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _800 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _786 = _800;\n    }\n    return _786;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1005 = dot(d, right);\n    float _1009 = dot(d, up);\n    float _1020;\n    if (((_1005 * _1005) + (_1009 * _1009)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1020 = atan2(_1009, _1005) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1020 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1020 - floor(_1020)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1251 = fa_light_base(param);\n    bool _1255 = _898_fa_ambient.w > 4.5f;\n    int param_1 = _1251;\n    float4 _1259 = fa_light_texel(param_1);\n    int param_2 = _1251 + 1;\n    float4 _1264 = fa_light_texel(param_2);\n    float _1267 = _1264.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1278 = _1255 && (_1267 > 2.5f);\n    fa_light_is_area = _1278;\n    bool _1280 = _1267 < 0.5f;\n    float3 l;\n    if (_1280)\n    {\n        l = normalize(_1259.xyz);\n        if (_1255)\n        {\n            int param_3 = _1251 + 6;\n            float4 _1294 = fa_light_texel(param_3);\n            if (_1294.z > 0.5f)\n            {\n                int param_4 = _1251 + 4;\n                float4 _1304 = fa_light_texel(param_4);\n                int param_5 = _1251 + 5;\n                float4 _1309 = fa_light_texel(param_5);\n                float2 param_6 = _1294.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1304.xyz) * _1304.w, (-dot(world_pos, _1309.xyz)) * _1309.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1339 = _1259.xyz;\n        float3 _1341 = _1339 - world_pos;\n        float3 to_light = _1341;\n        float _1344 = length(_1341);\n        float reach = _1344;\n        bool front = true;\n        if (_1278)\n        {\n            int param_8 = _1251 + 7;\n            reach = max(_1344 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1251 + 4;\n            float4 _1368 = fa_light_texel(param_9);\n            int param_10 = _1251 + 5;\n            float4 _1373 = fa_light_texel(param_10);\n            int param_11 = _1251 + 6;\n            float4 _1378 = fa_light_texel(param_11);\n            float _1379 = _1378.w;\n            int param_12 = _1251 + 2;\n            float3 _1386 = normalize(fa_light_texel(param_12).xyz);\n            bool _1388 = _1379 > 1.5f;\n            bool _1396;\n            if (!_1388)\n            {\n                _1396 = dot(_1386, to_light) < 0.0f;\n            }\n            else\n            {\n                _1396 = _1388;\n            }\n            front = _1396;\n            float3 r = 0.0f.xxx;\n            bool _1402 = _898_fa_stereo_px.x > 0.0f;\n            bool _1413;\n            if (_1402)\n            {\n                _1413 = gl_FragCoord.x >= _898_fa_stereo_px.x;\n            }\n            else\n            {\n                _1413 = _1402;\n            }\n            float4 _1414;\n            if (_1413)\n            {\n                _1414 = _898_fa_camera_pos_r;\n            }\n            else\n            {\n                _1414 = _898_fa_camera_pos;\n            }\n            float3 _1427 = _1414.xyz - world_pos;\n            bool _1431 = dot(n, n) > 0.5f;\n            bool _1439;\n            if (_1431)\n            {\n                _1439 = dot(_1427, _1427) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1439 = _1431;\n            }\n            if (_1439)\n            {\n                r = reflect(-normalize(_1427), normalize(n));\n            }\n            float3 param_13 = _1339;\n            float3 param_14 = _1386;\n            float3 param_15 = _1368.xyz;\n            float3 param_16 = _1373.xyz;\n            float param_17 = _1368.w;\n            float param_18 = _1373.w;\n            float param_19 = _1379;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1475 = length(to_light);\n        dist = _1475;\n        l = to_light / max(_1475, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1489 = reach / max(_1259.w, 0.001000000047497451305389404296875f);\n        float _1495 = clamp(1.0f - (_1489 * _1489), 0.0f, 1.0f);\n        float _1497;\n        if (front)\n        {\n            _1497 = _1495 * _1495;\n        }\n        else\n        {\n            _1497 = 0.0f;\n        }\n        atten = _1497;\n        bool _1508 = _1267 < 2.5f;\n        if ((_1267 > 1.5f) && _1508)\n        {\n            int param_22 = _1251 + 2;\n            float4 _1516 = fa_light_texel(param_22);\n            float _1526 = _1516.w;\n            int param_23 = _1251 + 3;\n            float4 _1531 = fa_light_texel(param_23);\n            float _1532 = _1531.x;\n            float cos_inner = _1532;\n            if (_1532 > 1.5f)\n            {\n                cos_inner = lerp(_1526, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1526, cos_inner, dot(-l, normalize(_1516.xyz)));\n        }\n        if (_1255 && (_1267 < 1.5f))\n        {\n            int param_24 = _1251 + 6;\n            float4 _1556 = fa_light_texel(param_24);\n            if (_1556.z > 0.5f)\n            {\n                float3 _1564 = -to_light;\n                int param_25 = _1251 + 4;\n                int param_26 = _1251 + 5;\n                float3 _1578 = fa_light_texel(param_25).xyz;\n                float3 _1582 = fa_light_texel(param_26).xyz;\n                float3 _1591 = float3(dot(_1564, _1578), dot(_1564, _1582), dot(_1564, cross(_1578, _1582)));\n                float3 param_27 = _1591;\n                int _1595 = fa_cube_face(param_27);\n                int param_28 = _1595;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1622 = float2(dot(_1591, cross(param_29, param_30)), dot(_1591, param_30)) / max(dot(_1591, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1626 = _1595 / 3;\n                float2 param_31 = _1556.xy + (float2(float(_1595 - (_1626 * 3)), float(_1626)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1622.x), 0.5f - (0.5f * _1622.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1251 + 7;\n            float4 _1656 = fa_light_texel(param_33);\n            if (_1656.z > 0.5f)\n            {\n                int param_34 = _1251 + 2;\n                int param_35 = _1251 + 4;\n                int param_36 = _1251 + 5;\n                float2 param_37 = _1656.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1255 && _1508)\n            {\n                int param_42 = _1251 + 6;\n                float4 _1703 = fa_light_texel(param_42);\n                int param_43 = _1251 + 7;\n                float4 _1708 = fa_light_texel(param_43);\n                bool _1711 = _1703.z > 0.5f;\n                bool _1718;\n                if (!_1711)\n                {\n                    _1718 = _1708.z > 0.5f;\n                }\n                else\n                {\n                    _1718 = _1711;\n                }\n                if (_1718)\n                {\n                    int param_44 = _1251 + 2;\n                    float4 _1725 = fa_light_texel(param_44);\n                    float3 _1729 = normalize(_1725.xyz);\n                    int param_45 = _1251 + 4;\n                    float4 _1734 = fa_light_texel(param_45);\n                    int param_46 = _1251 + 5;\n                    float4 _1739 = fa_light_texel(param_46);\n                    if (_1711)\n                    {\n                        float3 _1747 = -to_light;\n                        float _1754 = _1725.w;\n                        float _1770 = 0.5f / max(dot(_1747, _1729) * (sqrt(max(1.0f - (_1754 * _1754), 0.0f)) / max(_1754, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1703.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1747, _1734.xyz) * _1770), 0.5f - (dot(_1747, _1739.xyz) * _1770));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1708.z > 0.5f)\n                    {\n                        float2 param_49 = _1708.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1729;\n                        float3 param_52 = _1734.xyz;\n                        float3 param_53 = _1739.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14364 = _1264.xyz * atten;\n    if (_1255)\n    {\n        _14364 *= fa_light_tint;\n    }\n    int _1839;\n    if (_1280)\n    {\n        _1839 = 0;\n    }\n    else\n    {\n        _1839 = ((_1267 > 1.5f) && (_1267 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14375 = { l, _14364, atten, 1.0f, dist, _1839 };\n    return _14375;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2583;\n    if (i == 0)\n    {\n        _2583 = _2595_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2601;\n        if (i == 1)\n        {\n            _2601 = _2595_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2609;\n            if (i == 2)\n            {\n                _2609 = _2595_fa_shadow_split.z;\n            }\n            else\n            {\n                _2609 = _2595_fa_shadow_split.w;\n            }\n            _2601 = _2609;\n        }\n        _2583 = _2601;\n    }\n    return _2583;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2595_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3052 = fa_vsm_texel(param);\n    int _3055 = entry & 3;\n    float _3058;\n    if (_3055 == 0)\n    {\n        _3058 = _3052.x;\n    }\n    else\n    {\n        float _3066;\n        if (_3055 == 1)\n        {\n            _3066 = _3052.y;\n        }\n        else\n        {\n            float _3074;\n            if (_3055 == 2)\n            {\n                _3074 = _3052.z;\n            }\n            else\n            {\n                _3074 = _3052.w;\n            }\n            _3066 = _3074;\n        }\n        _3058 = _3066;\n    }\n    return _3058;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3101 = 0.125f * exp2(float(level));\n    float _3107 = exp2(float(got - level));\n    float _3130 = _3101 * _3107;\n    return float4(_2595_fa_vsm_win[got].xy + (floor((page + floor(((_2595_fa_vsm_win[level].xy - _2595_fa_vsm_win[got].xy) / _3101.xx) + 0.5f.xx)) / _3107.xx) * _3130), _3130, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3149 = 0.125f * exp2(float(level));\n    float2 _3158 = floor((at - _2595_fa_vsm_win[level].xy) / _3149.xx);\n    float _3160 = _3158.x;\n    bool _3161 = _3160 < 0.0f;\n    bool _3168;\n    if (!_3161)\n    {\n        _3168 = _3158.y < 0.0f;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    bool _3175;\n    if (!_3168)\n    {\n        _3175 = _3160 >= 64.0f;\n    }\n    else\n    {\n        _3175 = _3168;\n    }\n    bool _3182;\n    if (!_3175)\n    {\n        _3182 = _3158.y >= 64.0f;\n    }\n    else\n    {\n        _3182 = _3175;\n    }\n    if (_3182)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3198 = (int2(_2595_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3158)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3198.y * 64) + _3198.x;\n    float _3210 = fa_vsm_entry(param, param_1);\n    if (_3210 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3222 = (int(_3210 + 0.5f) >> 14) & 15;\n    if (_3222 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3222;\n        float2 param_4 = _3158;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3210);\n    }\n    return float4(_2595_fa_vsm_win[level].xy + (_3158 * _3149), _3149, _3210);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3259 = int(found.w + 0.5f);\n    int _3267 = (_3259 & 16383) - 1;\n    int _3273 = int(_2595_fa_vsm_az.w + 0.5f);\n    float _3277 = found.z * 0.0078125f;\n    float _3282;\n    if (_2595_fa_shadow_bias.y > 0.0f)\n    {\n        _3282 = _2595_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3282 = found.z * 0.01171875f;\n    }\n    float _3295 = _3282 * b.z;\n    int _3321 = _3267 / _3273;\n    float2 _3332 = float2(float(_3267 - (_3321 * _3273)), float(_3321)) * 136.0f;\n    uv = ((_3332 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3295)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2595_fa_vsm_atlas.xy;\n    rect = float4((_3332 + 0.5f.xx) / _2595_fa_vsm_atlas.xy, (_3332 + 135.5f.xx) / _2595_fa_vsm_atlas.xy);\n    float _3366 = max(_2595_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3371;\n    if (_2595_fa_shadow_bias.x > 0.0f)\n    {\n        _3371 = _2595_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3371 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3295)) - _2595_fa_vsm_ax.w) * _2595_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3371 * (1.0f + (0.5f * b.w))) / _3366), _3277, _3366, ((_3277 * min(b.w, 3.0f)) * 0.5f) / _3366);\n    fa_vsm_fresh = float(_3259 >> 18);\n    return (_3259 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2899 = max(_2595_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2904 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2910 = sqrt(1.0f - (_2904 * _2904));\n    float _2918 = min(_2910 / max(_2904, 0.20000000298023223876953125f), 4.0f);\n    float _2923;\n    if (_2595_fa_shadow_bias.y > 0.0f)\n    {\n        _2923 = _2595_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2923 = 1.5f * _2595_fa_shadow_info[ci].x;\n    }\n    float4 _2948 = mul(float4(world + (n * (_2923 * _2910)), 1.0f), _2595_fa_shadow_mat[ci]);\n    rect = _2595_fa_shadow_rect[ci];\n    uv = _2948.xy;\n    z = 0.0f.xxxx;\n    float _2956 = _2948.x;\n    bool _2959 = _2956 < rect.x;\n    bool _2968;\n    if (!_2959)\n    {\n        _2968 = _2956 > rect.z;\n    }\n    else\n    {\n        _2968 = _2959;\n    }\n    bool _2977;\n    if (!_2968)\n    {\n        _2977 = _2948.y < rect.y;\n    }\n    else\n    {\n        _2977 = _2968;\n    }\n    bool _2986;\n    if (!_2977)\n    {\n        _2986 = _2948.y > rect.w;\n    }\n    else\n    {\n        _2986 = _2977;\n    }\n    bool _2993;\n    if (!_2986)\n    {\n        _2993 = _2948.z > 1.0f;\n    }\n    else\n    {\n        _2993 = _2986;\n    }\n    if (_2993)\n    {\n        return false;\n    }\n    float _3002;\n    if (_2595_fa_shadow_bias.x > 0.0f)\n    {\n        _3002 = _2595_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3002 = 1.5f * _2595_fa_shadow_info[ci].x;\n    }\n    z = float4(_2948.z - ((_3002 * (1.0f + (0.5f * _2918))) / _2899), _2595_fa_shadow_info[ci].x, _2899, ((_2595_fa_shadow_info[ci].x * min(_2918, 3.0f)) * 0.5f) / _2899);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2642 = fa_shadow_depth(param, param_1);\n    float _2646;\n    if (conv.x < 0.5f)\n    {\n        _2646 = _2642;\n    }\n    else\n    {\n        _2646 = (conv.y * conv.z) / (conv.z - (_2642 * (conv.z - conv.y)));\n    }\n    return _2646;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2544;\n    if (gl_FragCoord.x >= _898_fa_stereo_px.x)\n    {\n        _2544 = _898_fa_stereo_px.x;\n    }\n    else\n    {\n        _2544 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2544, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2692 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2698 = float2(cos(_2692), sin(_2692));\n    float2 dir = _2698;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2707;\n        if (k < 0.0f)\n        {\n            _2707 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2707 = k;\n        }\n        float _2730 = clamp((_2707 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2748 = sqrt((float(i) + 0.5f) * 0.0625f) * _2730;\n            float2 param_3 = uv + (dir * (_2595_fa_shadow_bias.zw * _2748));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2762 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2762 < (zr - (_2748 * plane)))\n            {\n                sum += _2762;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2790 = sum / cnt;\n        float _2800;\n        if (k < 0.0f)\n        {\n            _2800 = (-k) / max(_2790, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2800 = k;\n        }\n        fa_shadow_want = ((max(zr - _2790, 0.0f) * unit) * _2800) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2698;\n    }\n    float lit = 0.0f;\n    int _2834 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2834; i_1++)\n    {\n        float _2853 = sqrt((float(i_1) + 0.5f) / float(_2834)) * radius;\n        float2 param_7 = uv + (dir * (_2595_fa_shadow_bias.zw * _2853));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2853 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2834);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_898_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4355 = int(_2595_fa_shadow_cfg.x + 0.5f);\n    if (_4355 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4364 = _2595_fa_shadow_lcfg.y > 0.5f;\n    float _4374 = dot(world - _2595_fa_shadow_eye.xyz, _2595_fa_shadow_fwd.xyz);\n    float _4377;\n    if (_4364)\n    {\n        _4377 = _2595_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4355 - 1;\n        _4377 = fa_shadow_split_at(param);\n    }\n    if (_4374 > _4377)\n    {\n        return 1.0f;\n    }\n    int _4399 = int(_2595_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4364)\n    {\n        int _4416 = int(_2595_fa_vsm_sel.w + 0.5f);\n        float _4431 = log2(max(((_2595_fa_vsm_sel.x * _4374) + _2595_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2595_fa_vsm_sel.z;\n        int _4436 = clamp(int(floor(_4431)), 0, _4416);\n        own = _4436;\n        if (((_2595_fa_shadow_cfg.y > 0.0f) && (_4431 > 0.0f)) && (_4436 < _4416))\n        {\n            t = clamp((frac(_4431) - (1.0f - _2595_fa_shadow_cfg.y)) / _2595_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4461 = (_4399 == 2) && (own < _4416);\n        wide = _4461;\n        int _4463;\n        if (_4461)\n        {\n            _4463 = min((own + 2), _4416);\n        }\n        else\n        {\n            _4463 = own;\n        }\n        m = _4463;\n        end = _4416 + 1;\n        tries = _4416 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4479 = _4355 > 1;\n        bool _4486;\n        if (_4479)\n        {\n            _4486 = _4374 > _2595_fa_shadow_split.x;\n        }\n        else\n        {\n            _4486 = _4479;\n        }\n        if (_4486)\n        {\n            m = 1;\n        }\n        bool _4490 = _4355 > 2;\n        bool _4497;\n        if (_4490)\n        {\n            _4497 = _4374 > _2595_fa_shadow_split.y;\n        }\n        else\n        {\n            _4497 = _4490;\n        }\n        if (_4497)\n        {\n            m = 2;\n        }\n        bool _4501 = _4355 > 3;\n        bool _4508;\n        if (_4501)\n        {\n            _4508 = _4374 > _2595_fa_shadow_split.z;\n        }\n        else\n        {\n            _4508 = _4501;\n        }\n        if (_4508)\n        {\n            m = 3;\n        }\n        int _4512 = min(_4355, 4);\n        end = _4512;\n        tries = _4512;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4364)\n    {\n        pa = float4(dot(world, _2595_fa_vsm_ax.xyz), dot(world, _2595_fa_vsm_ay.xyz), dot(n, _2595_fa_vsm_ax.xyz), dot(n, _2595_fa_vsm_ay.xyz));\n        float _4548 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4554 = sqrt(1.0f - (_4548 * _4548));\n        pb = float4(dot(world, _2595_fa_vsm_az.xyz), dot(n, _2595_fa_vsm_az.xyz), _4554, min(_4554 / max(_4548, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4647;\n    int _4718;\n    float _4746;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4364)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4601 = fa_vsm_page_at(param_1, param_2);\n            float _4603 = _4601.w;\n            bool _4604 = _4603 >= 0.0f;\n            has = _4604;\n            none = (_4603 > (-1.5f)) && (!_4604);\n            if (_4604)\n            {\n                float4 param_3 = _4601;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4624 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4624;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4640 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4640;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4647 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4647 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4399;\n            float param_25 = _2595_fa_shadow_cfg.w;\n            float param_26 = _4647;\n            float _4689 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4689;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4718 = end;\n            }\n            else\n            {\n                _4718 = m + 1;\n            }\n            m = _4718;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4364)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2595_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4746 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4746 = _2595_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4765 = _2595_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4746, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4374 - (fa_shadow_split_at(param_29) - _4765)) / _4765, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4364)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4364)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4814 = max(_2595_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2595_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4374 - (_2595_fa_shadow_split.x - _4814)) / _4814, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4835;\n        if ((found + 1) < _4355)\n        {\n            _4835 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4835 = 1.0f;\n        }\n        s = lerp(s, _4835, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _5007 = _898_fa_ct_b.y > 0.5f;\n    bool _5013;\n    if (_5007)\n    {\n        _5013 = _898_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5013 = _5007;\n    }\n    if (_5013)\n    {\n        float _5027 = dot(_898_fa_ct_fwd.xyz, fa_world_pos) + _898_fa_ct_fwd.w;\n        float4 _5035 = float4(fa_world_pos, 1.0f);\n        float _5041 = dot(_898_fa_ct_vpw, _5035);\n        if (_5041 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5060 = float2(dot(_898_fa_ct_vpx, _5035), dot(_898_fa_ct_vpy, _5035)) / _5041.xx;\n            float _5065 = (_5060.x * 0.5f) + 0.5f;\n            float _5069;\n            if (_898_fa_ct_a.y > 0.5f)\n            {\n                _5069 = (_5060.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5069 = 0.5f - (_5060.y * 0.5f);\n            }\n            bool _5085 = _5065 >= 0.0f;\n            bool _5091;\n            if (_5085)\n            {\n                _5091 = _5065 < 1.0f;\n            }\n            else\n            {\n                _5091 = _5085;\n            }\n            bool _5097;\n            if (_5091)\n            {\n                _5097 = _5069 >= 0.0f;\n            }\n            else\n            {\n                _5097 = _5091;\n            }\n            bool _5103;\n            if (_5097)\n            {\n                _5103 = _5069 < 1.0f;\n            }\n            else\n            {\n                _5103 = _5097;\n            }\n            if (_5103)\n            {\n                float4 _5128 = fa_screen_tex.Load(int3(clamp(int2(float2(_5065, _5069) * _898_fa_ct_a.zw), int2(0, 0), int2(_898_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5131 = _5128.w > 0.5f;\n                bool _5147;\n                if (_5131)\n                {\n                    _5147 = abs(_5027 - _5128.x) <= (((0.00200000009499490261077880859375f * _5027) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5147 = _5131;\n                }\n                if (_5147)\n                {\n                    rt_hit = true;\n                    rt_vis = _5128.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5154 = !rt_hit;\n    bool _5161;\n    if (!_5154)\n    {\n        _5161 = _898_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5161 = _5154;\n    }\n    if (_5161)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5170 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5170;\n    }\n    if (rt_hit)\n    {\n        float _5177;\n        if (_898_fa_ct_b.z > 0.5f)\n        {\n            _5177 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5177 = rt_vis;\n        }\n        return _5177;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5200 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5203 = _5200.w > 0.5f;\n    bool _5213;\n    if (_5203)\n    {\n        _5213 = abs(d - _5200.x) <= tol;\n    }\n    else\n    {\n        _5213 = _5203;\n    }\n    if (_5213)\n    {\n        best = min(best, mod(floor(_5200.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3430 = int(face.y + 0.5f);\n    int _3441 = 32 >> _3430;\n    int _3444 = 32 >> ((want < _3430) ? _3430 : want);\n    int n = _3444;\n    float2 _3456 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3468 = int2(clamp(floor(_3456 * float(_3444)), 0.0f.xx, float(_3444 - 1).xx));\n    int2 page = _3468;\n    int _3486 = (((((_3441 * _3441) - (_3444 * _3444)) * 4) / 3) + (_3468.y * _3444)) + _3468.x;\n    int param = int(face.x + 0.5f) + (_3486 >> 2);\n    float4 _3496 = fa_light_texel(param);\n    int _3499 = _3486 & 3;\n    float _3503;\n    if (_3499 == 0)\n    {\n        _3503 = _3496.x;\n    }\n    else\n    {\n        float _3511;\n        if (_3499 == 1)\n        {\n            _3511 = _3496.y;\n        }\n        else\n        {\n            float _3519;\n            if (_3499 == 2)\n            {\n                _3519 = _3496.z;\n            }\n            else\n            {\n                _3519 = _3496.w;\n            }\n            _3511 = _3519;\n        }\n        _3503 = _3511;\n    }\n    if (_3503 < 0.5f)\n    {\n        return -1;\n    }\n    int _3538 = int(_3503 + 0.5f);\n    int _3542 = (_3538 >> 14) & 15;\n    int _3544 = 32 >> _3542;\n    n = _3544;\n    float _3547 = float(_3544);\n    page = int2(clamp(floor(_3456 * _3547), 0.0f.xx, float(_3544 - 1).xx));\n    int _3559 = (_3538 & 16383) - 1;\n    int _3564 = int(_2595_fa_vsm_az.w + 0.5f);\n    float _3575 = ((2.0f * face.z) * q.z) / (_3547 * 128.0f);\n    float _3580;\n    if (biases.y > 0.0f)\n    {\n        _3580 = biases.y;\n    }\n    else\n    {\n        _3580 = 1.5f * _3575;\n    }\n    float3 _3594 = q + (dq * _3580);\n    float _3602 = _3594.z;\n    int _3622 = _3559 / _3564;\n    float2 _3632 = float2(float(_3559 - (_3622 * _3564)), float(_3622)) * 136.0f;\n    uv = ((_3632 + 4.0f.xx) + clamp(((((_3594.xy / ((2.0f * face.z) * max(_3602, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2595_fa_vsm_atlas.xy;\n    rect = float4((_3632 + 0.5f.xx) / _2595_fa_vsm_atlas.xy, (_3632 + 135.5f.xx) / _2595_fa_vsm_atlas.xy);\n    float _3662;\n    if (biases.x > 0.0f)\n    {\n        _3662 = biases.x;\n    }\n    else\n    {\n        _3662 = 1.5f * _3575;\n    }\n    z = float4(_3602 - (_3662 * (1.0f + (0.5f * biases.z))), _3575, (_3575 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3538 >> 18);\n    return _3542;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3696 = _898_fa_pbr.z < 0.5f;\n    bool _3703;\n    if (!_3696)\n    {\n        _3703 = _2595_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3703 = _3696;\n    }\n    if (_3703)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2595_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3716 = fa_light_texel(param);\n    float _3717 = _3716.x;\n    if (_3717 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3726 = int(_3717 + 0.5f);\n    int param_1 = _3726;\n    float4 _3730 = fa_light_texel(param_1);\n    int param_2 = _3726 + 1;\n    float4 _3735 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3738 = _3730.y;\n    if (_3738 > 0.0f)\n    {\n        float _3755 = 1.0f - smoothstep(0.75f * _3738, _3738, length(world - _2595_fa_shadow_eye.xyz));\n        fade = _3755;\n        if (_3755 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3763 = _3730.x;\n    bool _3764 = _3763 > 2.5f;\n    int face = 0;\n    bool _3768 = _3763 > 3.5f;\n    bool _3780;\n    if (!_3768)\n    {\n        bool _3773 = !_3764;\n        bool _3779;\n        if (_3773)\n        {\n            _3779 = _3763 > 1.5f;\n        }\n        else\n        {\n            _3779 = _3773;\n        }\n        _3780 = _3779;\n    }\n    else\n    {\n        _3780 = _3768;\n    }\n    if (_3780)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3794 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3800 = sqrt(1.0f - (_3794 * _3794));\n    int _3805 = int(_3730.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3764)\n    {\n        int param_4 = _3726 + 2;\n        float4 _3824 = fa_light_texel(param_4);\n        int param_5 = (_3726 + 3) + face;\n        float4 _3831 = fa_light_texel(param_5);\n        if (_3831.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3842 = world - lpos;\n        float3 axis;\n        if (_3768)\n        {\n            int param_6 = face;\n            float3 param_7 = _3842;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3800;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3726 + 4;\n            float3 _3872 = fa_light_texel(param_12).xyz;\n            int param_13 = _3726 + 5;\n            float3 _3878 = fa_light_texel(param_13).xyz;\n            int param_14 = _3726 + 6;\n            float3 _3884 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3842, _3872), dot(_3842, _3878), dot(_3842, _3884));\n            float3 _3904 = float3(dot(n, _3872), dot(n, _3878), dot(n, _3884));\n            axis = _3904;\n            dq = _3904 * _3800;\n        }\n        planes = _3824.xy;\n        bool _3914 = q.z < _3824.x;\n        bool _3923;\n        if (!_3914)\n        {\n            _3923 = q.z > planes.y;\n        }\n        else\n        {\n            _3923 = _3914;\n        }\n        bool _3936;\n        if (!_3923)\n        {\n            _3936 = abs(q.x) > (_3824.w * q.z);\n        }\n        else\n        {\n            _3936 = _3923;\n        }\n        bool _3949;\n        if (!_3936)\n        {\n            _3949 = abs(q.y) > (_3824.w * q.z);\n        }\n        else\n        {\n            _3949 = _3936;\n        }\n        if (_3949)\n        {\n            return 1.0f;\n        }\n        float _3956 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3735.xy, min(sqrt(1.0f - (_3956 * _3956)) / max(abs(dot(n, _3842)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3831.xy, _3824.w, 0.0f);\n        int _4029 = clamp(int(floor(log2(max(max((_2595_fa_vsm_sel.x * dot(world - _2595_fa_shadow_eye.xyz, _2595_fa_shadow_fwd.xyz)) + _2595_fa_vsm_sel.y, 0.0f) / max(_3824.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3735.z)), int(_3831.z + 0.5f), 5);\n        own = _4029;\n        bool _4034 = (_3805 == 2) && (_4029 < 5);\n        wide = _4034;\n        tries = _4034 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4043 = (_3726 + 2) + (face * 6);\n        int param_15 = _4043;\n        int param_16 = _4043 + 1;\n        int param_17 = _4043 + 3;\n        float4 _4057 = fa_light_texel(param_17);\n        int param_18 = _4043 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4043 + 5;\n        float4 _4066 = fa_light_texel(param_19);\n        float _4078 = _4066.x * max(dot(_4057, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4095 = clamp(dot(n, _4057.xyz), -1.0f, 1.0f);\n        float _4114 = min(sqrt(1.0f - (_4095 * _4095)) / max(abs(dot(n, world - lpos)) / max(dot(_4057, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4117 = _3735.y;\n        float _4119;\n        if (_4117 > 0.0f)\n        {\n            _4119 = _4117;\n        }\n        else\n        {\n            _4119 = 1.5f * _4078;\n        }\n        float4 _4139 = float4(world + (n * (_4119 * _3800)), 1.0f);\n        float _4143 = dot(_4057, _4139);\n        if (_4143 < _4066.y)\n        {\n            return 1.0f;\n        }\n        float2 _4160 = float2(dot(fa_light_texel(param_15), _4139), dot(fa_light_texel(param_16), _4139)) / _4143.xx;\n        uv = _4160;\n        bool _4165 = _4160.x < rect.x;\n        bool _4174;\n        if (!_4165)\n        {\n            _4174 = uv.x > rect.z;\n        }\n        else\n        {\n            _4174 = _4165;\n        }\n        bool _4183;\n        if (!_4174)\n        {\n            _4183 = uv.y < rect.y;\n        }\n        else\n        {\n            _4183 = _4174;\n        }\n        bool _4192;\n        if (!_4183)\n        {\n            _4192 = uv.y > rect.w;\n        }\n        else\n        {\n            _4192 = _4183;\n        }\n        if (_4192)\n        {\n            return 1.0f;\n        }\n        float _4198 = _3735.x;\n        float _4200;\n        if (_4198 > 0.0f)\n        {\n            _4200 = _4198;\n        }\n        else\n        {\n            _4200 = 1.5f * _4078;\n        }\n        z = float4(_4143 - (_4200 * (1.0f + (0.5f * _4114))), _4078, (_4078 * min(_4114, 3.0f)) * 0.5f, 0.0f);\n        planes = _4066.yz;\n    }\n    float s = -1.0f;\n    int _4240;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4272;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3764)\n        {\n            if (wide)\n            {\n                _4240 = min((own + 2), 5);\n            }\n            else\n            {\n                _4240 = own;\n            }\n            int param_20 = _4240;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4261 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4261;\n            if (_4261 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4272 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4272 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3805;\n        float param_37 = _3730.w;\n        float param_38 = _4272;\n        float _4315 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4315 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4315;\n        if (_3764)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4335;\n    if (s < 0.0f)\n    {\n        _4335 = 1.0f;\n    }\n    else\n    {\n        _4335 = lerp(1.0f, s, fade);\n    }\n    return _4335;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5233 = _898_fa_ct_b.w > 0.5f;\n    bool _5239;\n    if (_5233)\n    {\n        _5239 = _898_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5239 = _5233;\n    }\n    bool _5245;\n    if (_5239)\n    {\n        _5245 = _2595_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5245 = _5239;\n    }\n    if (_5245)\n    {\n        int param = (int(_2595_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5257 = fa_light_texel(param);\n        float _5258 = _5257.z;\n        if (_5258 > 0.5f)\n        {\n            traced = true;\n            float _5271 = dot(_898_fa_ct_fwd.xyz, world) + _898_fa_ct_fwd.w;\n            float _5277 = ((0.00200000009499490261077880859375f * _5271) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5283 = float4(world, 1.0f);\n            float _5288 = dot(_898_fa_ct_vpw, _5283);\n            if (_5288 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5305 = float2(dot(_898_fa_ct_vpx, _5283), dot(_898_fa_ct_vpy, _5283)) / _5288.xx;\n                float _5310 = (_5305.x * 0.5f) + 0.5f;\n                float _5314;\n                if (_898_fa_ct_a.y > 0.5f)\n                {\n                    _5314 = (_5305.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5314 = 0.5f - (_5305.y * 0.5f);\n                }\n                bool _5330 = _5310 >= 0.0f;\n                bool _5336;\n                if (_5330)\n                {\n                    _5336 = _5310 < 1.0f;\n                }\n                else\n                {\n                    _5336 = _5330;\n                }\n                bool _5342;\n                if (_5336)\n                {\n                    _5342 = _5314 >= 0.0f;\n                }\n                else\n                {\n                    _5342 = _5336;\n                }\n                bool _5348;\n                if (_5342)\n                {\n                    _5348 = _5314 < 1.0f;\n                }\n                else\n                {\n                    _5348 = _5342;\n                }\n                if (_5348)\n                {\n                    int2 _5355 = int2(_898_fa_ct_a.zw);\n                    int2 _5366 = clamp(int2(float2(_5310, _5314) * _898_fa_ct_a.zw), int2(0, 0), _5355 - int2(1, 1));\n                    float _5370;\n                    if (_5258 < 1.5f)\n                    {\n                        _5370 = 1.0f;\n                    }\n                    else\n                    {\n                        _5370 = (_5258 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5385 = fa_screen_tex.Load(int3(_5366, 0));\n                    bool _5388 = _5385.w > 0.5f;\n                    bool _5398;\n                    if (_5388)\n                    {\n                        _5398 = abs(_5271 - _5385.x) <= _5277;\n                    }\n                    else\n                    {\n                        _5398 = _5388;\n                    }\n                    if (_5398)\n                    {\n                        best = mod(floor(_5385.z / _5370), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5366 + int2(-1, -1);\n                        int2 param_2 = _5355;\n                        float param_3 = _5271;\n                        float param_4 = _5277;\n                        float param_5 = _5370;\n                        float param_6 = best;\n                        float _5423 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5423;\n                        int2 param_7 = _5366 + int2(0, -1);\n                        int2 param_8 = _5355;\n                        float param_9 = _5271;\n                        float param_10 = _5277;\n                        float param_11 = _5370;\n                        float param_12 = _5423;\n                        float _5438 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5438;\n                        int2 param_13 = _5366 + int2(1, -1);\n                        int2 param_14 = _5355;\n                        float param_15 = _5271;\n                        float param_16 = _5277;\n                        float param_17 = _5370;\n                        float param_18 = _5438;\n                        float _5453 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5453;\n                        int2 param_19 = _5366 + int2(-1, 0);\n                        int2 param_20 = _5355;\n                        float param_21 = _5271;\n                        float param_22 = _5277;\n                        float param_23 = _5370;\n                        float param_24 = _5453;\n                        float _5468 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5468;\n                        int2 param_25 = _5366 + int2(1, 0);\n                        int2 param_26 = _5355;\n                        float param_27 = _5271;\n                        float param_28 = _5277;\n                        float param_29 = _5370;\n                        float param_30 = _5468;\n                        float _5483 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5483;\n                        int2 param_31 = _5366 + int2(-1, 1);\n                        int2 param_32 = _5355;\n                        float param_33 = _5271;\n                        float param_34 = _5277;\n                        float param_35 = _5370;\n                        float param_36 = _5483;\n                        float _5498 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5498;\n                        int2 param_37 = _5366 + int2(0, 1);\n                        int2 param_38 = _5355;\n                        float param_39 = _5271;\n                        float param_40 = _5277;\n                        float param_41 = _5370;\n                        float param_42 = _5498;\n                        float _5513 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5513;\n                        int2 param_43 = _5366 + int2(1, 1);\n                        int2 param_44 = _5355;\n                        float param_45 = _5271;\n                        float param_46 = _5277;\n                        float param_47 = _5370;\n                        float param_48 = _5513;\n                        float _5528 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5528;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5531 = !traced;\n    bool _5538;\n    if (!_5531)\n    {\n        _5538 = _898_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5538 = _5531;\n    }\n    if (_5538)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5551 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5551;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7683 = _898_fa_ct_a.x < 0.5f;\n    bool _7690;\n    if (!_7683)\n    {\n        _7690 = _2595_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7690 = _7683;\n    }\n    if (_7690)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2595_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7703 = fa_light_texel(param);\n    float _7704 = _7703.y;\n    float len = _7704;\n    if (_7704 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7714 = _898_fa_stereo_px.x > 0.0f;\n    bool _7722;\n    if (_7714)\n    {\n        _7722 = gl_FragCoord.x >= _898_fa_stereo_px.x;\n    }\n    else\n    {\n        _7722 = _7714;\n    }\n    float4 _7723;\n    if (_7722)\n    {\n        _7723 = _898_fa_camera_pos_r;\n    }\n    else\n    {\n        _7723 = _898_fa_camera_pos;\n    }\n    float _7734 = length(world - _7723.xyz);\n    float _7743 = 1.0f - smoothstep(0.5f * _898_fa_ct_b.x, _898_fa_ct_b.x, _7734);\n    if (_7743 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7749 = len;\n    float _7752 = min(_7749, 0.89999997615814208984375f * dist);\n    len = _7752;\n    float _7757 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7734);\n    float _7762 = _7757 + (0.5f * _7752);\n    float3 _7768 = world + (gn * _7757);\n    float _7770 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7831;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7785 = (float(k) + _7770) * 0.083333335816860198974609375f;\n        float3 _7793 = _7768 + (l * (_7785 * len));\n        float4 _7799 = float4(_7793, 1.0f);\n        float _7804 = dot(_898_fa_ct_vpw, _7799);\n        if (_7804 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7822 = float2(dot(_898_fa_ct_vpx, _7799), dot(_898_fa_ct_vpy, _7799)) / _7804.xx;\n        float _7826 = _7822.x * 0.5f;\n        float _7827 = _7826 + 0.5f;\n        if (_898_fa_ct_a.y > 0.5f)\n        {\n            _7831 = (_7822.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7831 = 0.5f - (_7822.y * 0.5f);\n        }\n        bool _7847 = _7827 < 0.0f;\n        bool _7854;\n        if (!_7847)\n        {\n            _7854 = _7827 >= 1.0f;\n        }\n        else\n        {\n            _7854 = _7847;\n        }\n        bool _7861;\n        if (!_7854)\n        {\n            _7861 = _7831 < 0.0f;\n        }\n        else\n        {\n            _7861 = _7854;\n        }\n        bool _7868;\n        if (!_7861)\n        {\n            _7868 = _7831 >= 1.0f;\n        }\n        else\n        {\n            _7868 = _7861;\n        }\n        if (_7868)\n        {\n            break;\n        }\n        float4 _7892 = fa_screen_tex.Load(int3(clamp(int2(float2(_7827, _7831) * _898_fa_ct_a.zw), int2(0, 0), int2(_898_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7892.w < 0.5f)\n        {\n            continue;\n        }\n        float _7910 = (dot(_898_fa_ct_fwd.xyz, _7793) + _898_fa_ct_fwd.w) - _7892.x;\n        if ((_7910 > _7757) && (_7910 < _7762))\n        {\n            occ = max(occ, (1.0f - (_7785 * _7785)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7827, 0.5f - _7826), min(_7831, 1.0f - _7831))));\n        }\n    }\n    return 1.0f - (occ * _7743);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8571 = fa_baked_keep(param);\n    if (_8571 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14445 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14445;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8597 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14447 = _8597.color;\n    float _14448 = _8597.attenuation;\n    float _14449 = _8597.shadow;\n    bool _8601 = shadow_always || fa_light_is_area;\n    bool _8608;\n    if (!_8601)\n    {\n        _8608 = _2595_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8608 = _8601;\n    }\n    bool _8617;\n    if (!_8608)\n    {\n        _8617 = dot(seen, _8597.direction) > 0.0f;\n    }\n    else\n    {\n        _8617 = _8608;\n    }\n    bool _8626;\n    if (!_8617)\n    {\n        _8626 = dot(coat, _8597.direction) > 0.0f;\n    }\n    else\n    {\n        _8626 = _8617;\n    }\n    bool _8633;\n    if (_8626)\n    {\n        _8633 = _8597.type == 0;\n    }\n    else\n    {\n        _8633 = _8626;\n    }\n    if (_8633 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8597.direction;\n        float _8644 = fa_shadow_factor(param_5, param_6);\n        _14449 = _8644;\n        _14447 *= _8644;\n    }\n    else\n    {\n        bool _8659;\n        if (_8626)\n        {\n            _8659 = _8597.type != 0;\n        }\n        else\n        {\n            _8659 = _8626;\n        }\n        bool _8665;\n        if (_8659)\n        {\n            _8665 = _14448 > 0.0f;\n        }\n        else\n        {\n            _8665 = _8659;\n        }\n        if (_8665)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8597.direction;\n            float _8684 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14449 = _8684;\n            _14447 *= _8684;\n        }\n    }\n    bool _8698;\n    if (_8626)\n    {\n        _8698 = _898_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8698 = _8626;\n    }\n    bool _8704;\n    if (_8698)\n    {\n        _8704 = _14448 > 0.0f;\n    }\n    else\n    {\n        _8704 = _8698;\n    }\n    if (_8704)\n    {\n        float _8711;\n        if (_8597.type == 0)\n        {\n            _8711 = 1000000000.0f;\n        }\n        else\n        {\n            _8711 = _8597._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8597.direction;\n        float param_18 = _8711;\n        float _8729 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14449 *= _8729;\n        _14447 *= _8729;\n    }\n    float _8742 = _14448;\n    float _8743 = _8742 * _8571;\n    _14448 = _8743;\n    float3 _8747 = _14447;\n    float3 _8748 = _8747 * _8571;\n    _14447 = _8748;\n    LightSample _14464 = { _8597.direction, _8748, _8743, _14449, _8597._distance, _8597.type };\n    return _14464;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8819 = v - (n * dot(v, n));\n    float3 t = _8819;\n    float _8823 = dot(_8819, _8819);\n    float l2 = _8823;\n    if (_8823 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8833;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8833 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8833 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8833;\n        l2 = dot(_8833, _8833);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9220;\n    if ((j == 0) || (j == 7))\n    {\n        _9220 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9230;\n        if ((j == 3) || (j == 4))\n        {\n            _9230 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9230 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9220 = _9230;\n    }\n    float _9251;\n    if ((j == 1) || (j == 2))\n    {\n        _9251 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9260;\n        if ((j == 5) || (j == 6))\n        {\n            _9260 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9260 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9251 = _9260;\n    }\n    return (pc + (ex * _9220)) + (ey * _9251);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8868 = dot(a, a);\n    float _8872 = dot(b, b);\n    if ((_8868 < 1.0000000195414813782625560981111e-24f) || (_8872 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8886 = a * rsqrt(_8868);\n    float3 _8891 = b * rsqrt(_8872);\n    float _8895 = dot(_8886, _8891);\n    float _8898 = abs(_8895);\n    float g = (((((((((((0.0416471660137176513671875f * _8898) - 0.1924748718738555908203125f) * _8898) + 0.4179156124591827392578125f) * _8898) - 0.616057217121124267578125f) * _8898) + 0.777722418308258056640625f) * _8898) - 0.999542415142059326171875f) * _8898) + 1.570791721343994140625f;\n    if (_8895 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8895 * _8895), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8886, _8891) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8955 = a.z > 0.0f;\n    bool _8959 = b.z > 0.0f;\n    if (_8955 && _8959)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8955 != _8959)\n        {\n            float3 _8994 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8994.z = 0.0f;\n            if (_8955)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8994;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8994;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8994;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8994;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9043 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9069 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9095 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9121 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9043;\n    float3 param_1 = _9069;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9069;\n    float3 param_7 = _9095;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9095;\n    float3 param_13 = _9121;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9121;\n    float3 param_19 = _9043;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9289 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9307;\n    for (int k = 0; k < (2 * _9289); k++)\n    {\n        bool _9304 = k >= _9289;\n        if (_9304)\n        {\n            _9307 = k - _9289;\n        }\n        else\n        {\n            _9307 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9289 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9353 = 2 * _9307;\n            int param_4 = _9353 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9353 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9353 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9390 = _9304.xxxx;\n        float4 param_16 = float4(_9390.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9390.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9390.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9390.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9401 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9304)\n        {\n            float2 _14771 = sum;\n            _14771.y = _14771.y + _9401;\n            sum = _14771;\n        }\n        else\n        {\n            float2 _14774 = sum;\n            _14774.x = _14774.x + _9401;\n            sum = _14774;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9425 = fa_light_base(param);\n    int param_1 = _9425;\n    int param_2 = _9425 + 1;\n    int param_3 = _9425 + 2;\n    int param_4 = _9425 + 4;\n    float4 _9447 = fa_light_texel(param_4);\n    int param_5 = _9425 + 5;\n    float4 _9452 = fa_light_texel(param_5);\n    int param_6 = _9425 + 6;\n    float4 _9457 = fa_light_texel(param_6);\n    float _9458 = _9457.w;\n    float3 _9463 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9465 = _9458 < 1.5f;\n    bool _9472;\n    if (_9465)\n    {\n        _9472 = dot(normalize(fa_light_texel(param_3).xyz), _9463) >= 0.0f;\n    }\n    else\n    {\n        _9472 = _9465;\n    }\n    if (_9472)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9481 = (_9458 > 0.5f) && _9465;\n    float _9485 = _9481 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9488 = _9447.xyz;\n    float _9490 = _9447.w;\n    float3 _9496 = _9452.xyz;\n    float _9498 = _9452.w;\n    float3 up = _9496 * (_9498 * _9485);\n    float _9504;\n    if (_9481)\n    {\n        _9504 = (3.1415927410125732421875f * _9490) * _9490;\n    }\n    else\n    {\n        _9504 = (4.0f * _9490) * _9498;\n    }\n    if (_9458 > 1.5f)\n    {\n        float3 _9530 = cross(_9488, -_9463);\n        float3 perp = _9530;\n        float _9534 = dot(_9530, _9530);\n        float3 _9537;\n        if (_9534 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9537 = perp * rsqrt(_9534);\n        }\n        else\n        {\n            _9537 = _9496;\n        }\n        perp = _9537;\n        up = _9537 * _9498;\n    }\n    float _9558 = max(_9504, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9568 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9568;\n    float3 param_10 = n;\n    float3 param_11 = _9463;\n    float3 param_12 = _9568;\n    float3 param_13 = n;\n    float3 param_14 = _9488 * (_9490 * _9485);\n    float3 param_15 = _9568;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9599 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9599;\n    float2 param_21 = _9599 + float2(64.0f, 0.0f);\n    float4 _9609 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9458;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9621 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9621.x) + (((f0 * _9609.x) + ((f90.xxx - f0) * _9609.y)) * _9621.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9463, _9463)) + _9558) / _9558) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7294 = 1.0f / alpha;\n    return ((2.0f + _7294) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7294)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7329 = max(dot(L.nc, l), 0.0f);\n    float _7335 = max(dot(L.nc, h), 0.0f);\n    float _7344 = ((_7335 * _7335) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7344) * _7344)) * (0.5f / max(lerp((2.0f * _7329) * L.coat_ndv, _7329 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7329)) * _7329;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9658;\n    if (L.sheen_on)\n    {\n        _9658 = L.sheen_scale;\n    }\n    else\n    {\n        _9658 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9658);\n    float3 _9671 = normalize(l + v);\n    int param = li;\n    float3 _9682 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9691 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9671), 0.0f);\n        float param_3 = _9691;\n        float param_4 = ndv;\n        result += ((L.sheen * _9682) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9691)) * _9691) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9671;\n        float param_8 = max(dot(v, _9671), 0.0f);\n        result += (_9682 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7197 = tdh / at;\n    float _7201 = bdh / ab;\n    float _7213 = ((_7197 * _7197) + (_7201 * _7201)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7213) * _7213);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7397 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7401 = max(_7397 * 0.25f, 1.0f);\n    float _7423 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7427 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7423) * pow(sqrt(max(1.0f - (_7423 * _7423), 0.0f)), _7397)) * (_7397 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7427) * pow(sqrt(max(1.0f - (_7427 * _7427), 0.0f)), _7401)) * (_7401 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7474 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7487 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7553 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7553) * _7553);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7487 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7474);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7487;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7487 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7474, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7474));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6461 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6464 = _6461.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6464 * _6464, exp2((-9.27999973297119140625f) * ndv)) * _6464) + _6461.y)) + _6461.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5896 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5903 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5910 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5916 = dot(bx.xyz, d);\n    float _5920 = dot(by.xyz, d);\n    float _5924 = dot(bz.xyz, d);\n    float _5930;\n    if (_5916 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5930 = (1.0f - _5896) / _5916;\n    }\n    else\n    {\n        float _5944;\n        if (_5916 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5944 = ((-1.0f) - _5896) / _5916;\n        }\n        else\n        {\n            _5944 = 1000000015047466219876688855040.0f;\n        }\n        _5930 = _5944;\n    }\n    float tx = _5930;\n    float _5961;\n    if (_5920 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5961 = (1.0f - _5903) / _5920;\n    }\n    else\n    {\n        float _5974;\n        if (_5920 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5974 = ((-1.0f) - _5903) / _5920;\n        }\n        else\n        {\n            _5974 = 1000000015047466219876688855040.0f;\n        }\n        _5961 = _5974;\n    }\n    float ty = _5961;\n    float _5990;\n    if (_5924 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5990 = (1.0f - _5910) / _5924;\n    }\n    else\n    {\n        float _6003;\n        if (_5924 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6003 = ((-1.0f) - _5910) / _5924;\n        }\n        else\n        {\n            _6003 = 1000000015047466219876688855040.0f;\n        }\n        _5990 = _6003;\n    }\n    float _6015 = tx;\n    float _6018 = (_6015 > 0.0f) ? _6015 : 1000000015047466219876688855040.0f;\n    tx = _6018;\n    float _6019 = ty;\n    float _6022 = (_6019 > 0.0f) ? _6019 : 1000000015047466219876688855040.0f;\n    ty = _6022;\n    float _6032 = min(_6018, min(_6022, (_5990 > 0.0f) ? _5990 : 1000000015047466219876688855040.0f));\n    if (_6032 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6048 = (fa_world_pos + (d * _6032)) - posw.xyz;\n    float3 _6053;\n    if (dot(_6048, _6048) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6053 = normalize(_6048);\n    }\n    else\n    {\n        _6053 = d;\n    }\n    return _6053;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5729;\n    if (lv == 0)\n    {\n        _5729 = 0.0f;\n    }\n    else\n    {\n        _5729 = res + 2.0f;\n    }\n    float _5739;\n    if (lv == 0)\n    {\n        _5739 = 0.0f;\n    }\n    else\n    {\n        _5739 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5729, _5739)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5785;\n    if (res > 64.5f)\n    {\n        _5785 = 5.0f;\n    }\n    else\n    {\n        _5785 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5800 = clamp(rough, 0.0f, 1.0f) * (_5785 - 1.0f);\n    int _5807 = int(min(floor(_5800), _5785 - 2.0f));\n    float _5812 = _5800 - float(_5807);\n    float3 param = d;\n    float2 _5816 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5807;\n    float2 param_4 = _5816;\n    float3 _5826 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5812 < 0.00200000009499490261077880859375f)\n    {\n        return _5826;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5807 + 1;\n    float2 param_8 = _5816;\n    return lerp(_5826, fa_probe_level(param_5, param_6, param_7, param_8), _5812.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6079 = (1.0f - _898_fa_rpa_tile.w) - _898_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6083 = _6079 > 0.0005000000237487256526947021484375f;\n    bool _6089;\n    if (_6083)\n    {\n        _6089 = _898_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6089 = _6083;\n    }\n    if (_6089)\n    {\n        float _6095 = rough * rough;\n        float _6124 = 0.60000002384185791015625f * _6095;\n        outc = lerp(lerp(_898_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_898_fa_env_horizon.xyz, _898_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6095)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6124, 0.0500000007450580596923828125f + _6124, d.y).xxx), ((_898_fa_env_sky.xyz + _898_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6095 * 0.60000002384185791015625f).xxx) * _6079;\n    }\n    float4 _6188;\n    float4 _6209;\n    float4 _6223;\n    float4 _6237;\n    float4 _6251;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _898_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6079;\n        bool _6178;\n        if (_6083)\n        {\n            _6178 = _898_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6178 = _6083;\n        }\n        bool run = _6178;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6188 = _898_fa_rpa_tile;\n            }\n            else\n            {\n                _6188 = _898_fa_rpb_tile;\n            }\n            origin = _6188.xy;\n            res = _6188.z;\n            wgt = _6188.w;\n            run = _6188.w > 0.0f;\n            if (t == 1)\n            {\n                _6209 = _898_fa_rpa_pos;\n            }\n            else\n            {\n                _6209 = _898_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6223 = _898_fa_rpa_bx;\n            }\n            else\n            {\n                _6223 = _898_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6237 = _898_fa_rpa_by;\n            }\n            else\n            {\n                _6237 = _898_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6251 = _898_fa_rpa_bz;\n            }\n            else\n            {\n                _6251 = _898_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6209;\n                float4 param_2 = _6223;\n                float4 param_3 = _6237;\n                float4 param_4 = _6251;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7017 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7017, _7017) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7017), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7045;\n            if (L.aniso >= 0.0f)\n            {\n                _7045 = L.b;\n            }\n            else\n            {\n                _7045 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7045, v), _7045), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7076 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7076.x) + (L.f90.xxx * _7076.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7146 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7146.x) + _7146.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _12744 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_12744 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _12744);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_898_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_898_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8013 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8017 = fa_xm_origin(param_1);\n    float2 _8023 = (uv * _8013) - 0.5f.xx;\n    float2 _8026 = frac(_8023);\n    float2 _8029 = floor(_8023);\n    float2 param_2 = _8013;\n    float2 param_3 = _8017;\n    float2 param_4 = _8029;\n    float2 param_5 = _8013;\n    float2 param_6 = _8017;\n    float2 param_7 = _8029 + float2(1.0f, 0.0f);\n    float2 param_8 = _8013;\n    float2 param_9 = _8017;\n    float2 param_10 = _8029 + float2(0.0f, 1.0f);\n    float2 param_11 = _8013;\n    float2 param_12 = _8017;\n    float2 param_13 = _8029 + 1.0f.xx;\n    float3 _8071 = _8026.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8071), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8071), _8026.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8090 = max(_898_fa_tr_b.w - 1.0f, 0.0f);\n    float _8094 = clamp(lod, 0.0f, _8090);\n    int _8098 = int(floor(_8094));\n    int param = _8098;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8108 = float(_8098);\n    float _8109 = _8094 - _8108;\n    bool _8111 = _8109 > 0.001000000047497451305389404296875f;\n    bool _8118;\n    if (_8111)\n    {\n        _8118 = _8108 < _8090;\n    }\n    else\n    {\n        _8118 = _8111;\n    }\n    if (_8118)\n    {\n        int param_2 = _8098 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8109.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8144 = fa_env_brdf(param, param_1);\n    float3 _8168 = ((1.0f.xxx - clamp((f0 * _8144.x) + (f90.xxx * _8144.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8168;\n    float _8174 = max(s.thickness, 0.0f);\n    bool _8179 = _8174 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8179)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8174);\n    }\n    bool _8204 = _898_fa_tr_a.w > 1.5f;\n    bool _8210;\n    if (_8204)\n    {\n        _8210 = _898_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8210 = _8204;\n    }\n    bool _8217;\n    if (!_8210)\n    {\n        _8217 = _898_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8217 = _8210;\n    }\n    if (_8217)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8232 = float4(fa_world_pos, 1.0f);\n    float _8237 = dot(_898_fa_ct_vpw, _8232);\n    float2 uv0 = 0.5f.xx;\n    if (_8237 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8255 = float2(dot(_898_fa_ct_vpx, _8232), dot(_898_fa_ct_vpy, _8232)) / _8237.xx;\n        float _8263;\n        if (_898_fa_ct_a.y > 0.5f)\n        {\n            _8263 = (_8255.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8263 = 0.5f - (_8255.y * 0.5f);\n        }\n        uv0 = float2((_8255.x * 0.5f) + 0.5f, _8263);\n    }\n    if (_898_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8284 = fa_xm_size(param_2);\n        float2 _8292 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8284);\n        if (fa_screen_tex.Load(int3(int2(_8292), 0)).w > 0.5f)\n        {\n            int _8312 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8335 = abs(dx) > _8312;\n                    bool _8343;\n                    if (!_8335)\n                    {\n                        _8343 = abs(dy) > _8312;\n                    }\n                    else\n                    {\n                        _8343 = _8335;\n                    }\n                    if (_8343)\n                    {\n                        continue;\n                    }\n                    float4 _8364 = fa_screen_tex.Load(int3(int2(clamp(_8292 + float2(float(dx), float(dy)), 0.0f.xx, _8284 - 1.0f.xx)), 0));\n                    if (_8364.w > 0.5f)\n                    {\n                        acc += _8364.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8168 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8179)\n    {\n        float4 _8412 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8174), 1.0f);\n        float _8417 = dot(_898_fa_ct_vpw, _8412);\n        uv = 0.5f.xx;\n        if (_8417 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8434 = float2(dot(_898_fa_ct_vpx, _8412), dot(_898_fa_ct_vpy, _8412)) / _8417.xx;\n            float _8442;\n            if (_898_fa_ct_a.y > 0.5f)\n            {\n                _8442 = (_8434.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8442 = 0.5f - (_8434.y * 0.5f);\n            }\n            uv = float2((_8434.x * 0.5f) + 0.5f, _8442);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_898_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2595_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2595_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4879 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4882;\n            if (_4879 == 0)\n            {\n                _4882 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4890;\n                if (_4879 == 1)\n                {\n                    _4890 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4898;\n                    if (_4879 == 2)\n                    {\n                        _4898 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4906;\n                        if (_4879 == 3)\n                        {\n                            _4906 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4916 = (_4879 == 4).xxx;\n                            _4906 = float3(_4916.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4916.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4916.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4898 = _4906;\n                    }\n                    _4890 = _4898;\n                }\n                _4882 = _4890;\n            }\n            paint = lerp(_4882, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4938 = int(_2595_fa_shadow_cfg.x + 0.5f);\n    float _4948 = dot(world - _2595_fa_shadow_eye.xyz, _2595_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4951 = _4938 > 0;\n    bool _4960;\n    if (_4951)\n    {\n        int param = _4938 - 1;\n        _4960 = _4948 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4960 = _4951;\n    }\n    if (_4960)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4964 = _4938 > 1;\n        bool _4971;\n        if (_4964)\n        {\n            _4971 = _4948 > _2595_fa_shadow_split.x;\n        }\n        else\n        {\n            _4971 = _4964;\n        }\n        if (_4971)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4975 = _4938 > 2;\n        bool _4982;\n        if (_4975)\n        {\n            _4982 = _4948 > _2595_fa_shadow_split.y;\n        }\n        else\n        {\n            _4982 = _4975;\n        }\n        if (_4982)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4986 = _4938 > 3;\n        bool _4993;\n        if (_4986)\n        {\n            _4993 = _4948 > _2595_fa_shadow_split.z;\n        }\n        else\n        {\n            _4993 = _4986;\n        }\n        if (_4993)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_898_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _12796 = int(fa_pv_info.x + 0.5f);\n    float3 _12800;\n    if (_12796 == 0)\n    {\n        _12800 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _12807;\n        if (_12796 == 1)\n        {\n            _12807 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _12817 = (_12796 == 2).xxx;\n            _12807 = float3(_12817.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _12817.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _12817.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _12800 = _12807;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _12800 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9827 = int2(frag) & int2(3, 3);\n    int _9830 = _9827.x;\n    int _9833 = _9827.y;\n    int _9834 = _9833 & 1;\n    int _9847 = _9833 >> 1;\n    return (float((4 * ((2 * ((_9830 & 1) ^ _9834)) + _9834)) + ((2 * ((_9830 >> 1) ^ _9847)) + _9847)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9870 = _898_fa_retro.z > 0.5f;\n    if (_9870)\n    {\n        float3 param = c;\n        float3 _9875 = fa_linear_to_srgb(param);\n        c = _9875;\n    }\n    float _9880 = exp2(_898_fa_retro.x) - 1.0f;\n    float _9885;\n    if (_898_fa_retro.y > 0.5f)\n    {\n        float _9895;\n        if (gl_FragCoord.x >= _898_fa_stereo_px.x)\n        {\n            _9895 = _898_fa_stereo_px.x;\n        }\n        else\n        {\n            _9895 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9895, 0.0f);\n        _9885 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9885 = 0.5f;\n    }\n    c = floor((c * _9880) + _9885.xxx) / _9880.xxx;\n    if (_9870)\n    {\n        float3 param_2 = c;\n        float3 _9925 = fa_srgb_to_linear(param_2);\n        c = _9925;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13968 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13968 = -_13968;\n    }\n    float2 param = fa_uv;\n    float2 _13049 = fa_retro_uv(param);\n    bool _13056 = _898_fa_stereo_px.x > 0.0f;\n    bool _13064;\n    if (_13056)\n    {\n        _13064 = gl_FragCoord.x >= _898_fa_stereo_px.x;\n    }\n    else\n    {\n        _13064 = _13056;\n    }\n    float4 _13065;\n    if (_13064)\n    {\n        _13065 = _898_fa_camera_pos_r;\n    }\n    else\n    {\n        _13065 = _898_fa_camera_pos;\n    }\n    float3 _13077 = normalize(_13065.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13981 = { fa_world_pos, _13968, fa_world_tangent, _13049, fa_vertex_color, _13077, gl_FrontFacing };\n    SurfaceInput param_2 = _13981;\n    Surface _13085 = fa_standard_surface(param_2);\n    float3 _13999 = _13085.albedo;\n    float _14000 = _13085.alpha;\n    float3 _14001 = _13085.normal;\n    float _14002 = _13085.metallic;\n    float _14003 = _13085.roughness;\n    float _14004 = _13085.occlusion;\n    float3 _14005 = _13085.emission;\n    float _14006 = _13085.clearcoat;\n    float _14007 = _13085.clearcoat_roughness;\n    float3 _14008 = _13085.sheen_color;\n    float _14009 = _13085.sheen_roughness;\n    float _14010 = _13085.anisotropy;\n    float _14011 = _13085.anisotropy_rotation;\n    float _14012 = _13085.specular;\n    float _14013 = _13085.ior;\n    float3 _14014 = _13085.specular_color;\n    float _14015 = _13085.transmission;\n    float _14016 = _13085.thickness;\n    float3 _14017 = _13085.attenuation_color;\n    float _14018 = _13085.attenuation_distance;\n    float _14019 = _13085.hair;\n    float _14020 = _13085.hair_shift;\n    float _14021 = _13085.hair_secondary_shift;\n    float3 _14022 = _13085.hair_secondary_color;\n    float _14023 = _13085.hair_wrap;\n    float2 _14024 = _13085.hair_flow;\n    SurfaceInput _13989 = { fa_world_pos, _13968, fa_world_tangent, _13049, fa_vertex_color, _13077, gl_FrontFacing };\n    SurfaceInput param_3 = _13989;\n    Surface param_4 = _13085;\n    surface(param_3, param_4);\n    _13999 = param_4.albedo;\n    _14000 = param_4.alpha;\n    _14001 = param_4.normal;\n    _14002 = param_4.metallic;\n    _14003 = param_4.roughness;\n    _14004 = param_4.occlusion;\n    _14005 = param_4.emission;\n    _14006 = param_4.clearcoat;\n    _14007 = param_4.clearcoat_roughness;\n    _14008 = param_4.sheen_color;\n    _14009 = param_4.sheen_roughness;\n    _14010 = param_4.anisotropy;\n    _14011 = param_4.anisotropy_rotation;\n    _14012 = param_4.specular;\n    _14013 = param_4.ior;\n    _14014 = param_4.specular_color;\n    _14015 = param_4.transmission;\n    _14016 = param_4.thickness;\n    _14017 = param_4.attenuation_color;\n    _14018 = param_4.attenuation_distance;\n    _14019 = param_4.hair;\n    _14020 = param_4.hair_shift;\n    _14021 = param_4.hair_secondary_shift;\n    _14022 = param_4.hair_secondary_color;\n    _14023 = param_4.hair_wrap;\n    _14024 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13968;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13999 = param_7;\n    _14001 = param_8;\n    if (_898_fa_emissive.w < 0.5f)\n    {\n        Surface _14130 = { _13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022, _14023, _14024 };\n        Surface param_9 = _14130;\n        float3 param_10 = _13968;\n        fa_apply_weather(param_9, param_10);\n        _13999 = param_9.albedo;\n        _14000 = param_9.alpha;\n        _14001 = param_9.normal;\n        _14002 = param_9.metallic;\n        _14003 = param_9.roughness;\n        _14004 = param_9.occlusion;\n        _14005 = param_9.emission;\n        _14006 = param_9.clearcoat;\n        _14007 = param_9.clearcoat_roughness;\n        _14008 = param_9.sheen_color;\n        _14009 = param_9.sheen_roughness;\n        _14010 = param_9.anisotropy;\n        _14011 = param_9.anisotropy_rotation;\n        _14012 = param_9.specular;\n        _14013 = param_9.ior;\n        _14014 = param_9.specular_color;\n        _14015 = param_9.transmission;\n        _14016 = param_9.thickness;\n        _14017 = param_9.attenuation_color;\n        _14018 = param_9.attenuation_distance;\n        _14019 = param_9.hair;\n        _14020 = param_9.hair_shift;\n        _14021 = param_9.hair_secondary_shift;\n        _14022 = param_9.hair_secondary_color;\n        _14023 = param_9.hair_wrap;\n        _14024 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_898_fa_emissive.w > 0.5f)\n    {\n        result = _13999;\n    }\n    else\n    {\n        float3 _13137 = normalize(_14001);\n        bool _13143 = _898_fa_gi_px.z > 0.5f;\n        bool _13149;\n        if (_13143)\n        {\n            _13149 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _13149 = _13143;\n        }\n        if (_13149)\n        {\n            float3 param_11 = _13137;\n            float3 param_12 = _13077;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _13160 = clamp(_14002, 0.0f, 1.0f);\n        float _13164 = clamp(_14003, 0.0500000007450580596923828125f, 1.0f);\n        float _13168 = _13164 * _13164;\n        float _13172 = _13168 * _13168;\n        float _13177 = max(dot(_13137, _13077), 9.9999997473787516355514526367188e-05f);\n        float _13183 = 1.0f - _13160;\n        float _13184 = clamp(_14015, 0.0f, 1.0f) * _13183;\n        float3 _13193 = (_13999 * _13183) * (1.0f - _13184);\n        float3 _13200 = lerp(0.039999999105930328369140625f.xxx, _13999, _13160.xxx);\n        float3 f0 = _13200;\n        SurfaceInput _13997 = { fa_world_pos, _13968, fa_world_tangent, _13049, fa_vertex_color, _13077, gl_FrontFacing };\n        SurfaceInput param_13 = _13997;\n        Surface _14183 = { _13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022, _14023, _14024 };\n        Surface param_14 = _14183;\n        float3 param_15 = _13137;\n        float3 param_16 = _13077;\n        float param_17 = _13160;\n        float param_18 = _13164;\n        float3 param_19 = _13200;\n        FaLayers _13216 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _13137;\n        float3 lit = (fa_indirect_diffuse(param_20) * _13193) * _14004;\n        if (_13216.on)\n        {\n            lit *= _13216.base_scale;\n        }\n        int _13238 = fa_cl_ndir + fa_cl_local;\n        float3 _13291;\n        float _13362;\n        for (int ln = 0; ln < _13238; ln++)\n        {\n            int param_21 = ln;\n            int _13251 = fa_cl_light(param_21);\n            int param_22 = _13251;\n            if (fa_baked_keep(param_22) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _13968;\n            bool _13264 = _898_fa_leaf_a.x > 0.0f;\n            bool _13271;\n            if (_13264)\n            {\n                int param_23 = _13251;\n                _13271 = fa_light_type(param_23) < 2.5f;\n            }\n            else\n            {\n                _13271 = _13264;\n            }\n            if (_13271)\n            {\n                int param_24 = _13251;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _13968;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _13290;\n            if (_13216.on)\n            {\n                _13290 = _13216.coat > 0.0f;\n            }\n            else\n            {\n                _13290 = _13216.on;\n            }\n            if (_13290)\n            {\n                _13291 = _13216.nc;\n            }\n            else\n            {\n                _13291 = _13137;\n            }\n            bool _13311;\n            if (!_13264)\n            {\n                _13311 = _13216.on && _13216.hair_on;\n            }\n            else\n            {\n                _13311 = _13264;\n            }\n            int param_27 = _13251;\n            float3 param_28 = fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _13137;\n            float3 param_31 = _13291;\n            bool param_32 = _13311;\n            LightSample _13326 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _13333 = dot(_13137, _13326.direction);\n            float _13334 = max(_13333, 0.0f);\n            float _13340 = _13326.attenuation * _13326.shadow;\n            float3 _13345 = normalize(_13326.direction + _13077);\n            float _13350 = max(dot(_13137, _13345), 0.0f);\n            float _13355 = max(dot(_13077, _13345), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_13216.on)\n                {\n                    _13362 = _13216.f90;\n                }\n                else\n                {\n                    _13362 = 1.0f;\n                }\n                int param_33 = _13251;\n                float3 param_34 = fa_world_pos;\n                float3 param_35 = _13137;\n                float3 param_36 = _13077;\n                float3 param_37 = _13193;\n                float3 param_38 = f0;\n                float param_39 = _13362;\n                float param_40 = _13164;\n                float param_41 = _13177;\n                float param_42 = _13340;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_13216.on)\n                {\n                    FaLayers param_43 = _13216;\n                    float3 param_44 = area;\n                    int param_45 = _13251;\n                    float3 param_46 = _13137;\n                    float3 param_47 = _13077;\n                    float3 param_48 = _13326.direction;\n                    float param_49 = _13177;\n                    float param_50 = _13340;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_13216.on)\n                {\n                    FaLayers param_51 = _13216;\n                    float3 param_52 = _13193;\n                    float3 param_53 = f0;\n                    float3 param_54 = _13137;\n                    float3 param_55 = _13077;\n                    float3 param_56 = _13326.direction;\n                    float3 param_57 = _13345;\n                    float param_58 = _13334;\n                    float param_59 = _13177;\n                    float param_60 = _13350;\n                    float param_61 = _13355;\n                    float param_62 = _13168;\n                    float param_63 = _13172;\n                    int param_64 = _13251;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _13340));\n                }\n                else\n                {\n                    float _13464 = ((_13350 * _13350) * (_13172 - 1.0f)) + 1.0f;\n                    int param_65 = _13251;\n                    lit += (((_13193 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13355, 5.0f))) * (((_13172 / ((3.1415927410125732421875f * _13464) * _13464)) * (0.5f / max(lerp((2.0f * _13334) * _13177, _13334 + _13177, _13168), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13334))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_13334 * _13340));\n                }\n            }\n            if (_13264 && (!fa_light_is_area))\n            {\n                float _13532 = clamp(-_13333, 0.0f, 1.0f);\n                if (_13532 > 0.0f)\n                {\n                    int param_66 = _13251;\n                    lit += (((_13193 * _898_fa_leaf_b.xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_13340 * _13532) * pow(clamp(dot(_13077, -_13326.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _898_fa_leaf_a.y)) * _898_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_67 = _13216;\n        float3 param_68 = _13137;\n        float3 param_69 = _13077;\n        float3 param_70 = f0;\n        float param_71 = _13164;\n        float param_72 = _14004;\n        float3 param_73 = _13137;\n        float param_74 = _13164;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72) * fa_pv_reflect(param_73, param_74));\n        if (_13184 > 0.0f)\n        {\n            float _13599;\n            if (_13216.on)\n            {\n                _13599 = _13216.f90;\n            }\n            else\n            {\n                _13599 = 1.0f;\n            }\n            float _13607;\n            if (_13216.on)\n            {\n                _13607 = _13216.base_scale;\n            }\n            else\n            {\n                _13607 = 1.0f;\n            }\n            Surface _14210 = { _13999, _14000, _14001, _14002, _14003, _14004, _14005, _14006, _14007, _14008, _14009, _14010, _14011, _14012, _14013, _14014, _14015, _14016, _14017, _14018, _14019, _14020, _14021, _14022, _14023, _14024 };\n            Surface param_75 = _14210;\n            float3 param_76 = _13137;\n            float3 param_77 = _13077;\n            float param_78 = _13164;\n            float3 param_79 = f0;\n            float param_80 = _13599;\n            float param_81 = _13607;\n            float param_82 = _13184;\n            float param_83 = fa_tr_blend;\n            float3 _13631 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _13631;\n        }\n        result = lit;\n    }\n    float3 _13638 = result;\n    float3 _13639 = _13638 + _14005;\n    result = _13639;\n    float3 param_84 = _13639;\n    float3 param_85 = fa_world_pos;\n    float3 _13645 = fa_shadow_debug(param_84, param_85);\n    result = _13645;\n    float3 param_86 = _13645;\n    result = fa_pv_debug(param_86);\n    bool _13651 = _898_fa_fog.w > 0.0f;\n    bool _13658;\n    if (!_13651)\n    {\n        _13658 = _898_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13658 = _13651;\n    }\n    if (_13658)\n    {\n        bool _13674;\n        if (_13056)\n        {\n            _13674 = gl_FragCoord.x >= _898_fa_stereo_px.x;\n        }\n        else\n        {\n            _13674 = _13056;\n        }\n        float4 _13675;\n        if (_13674)\n        {\n            _13675 = _898_fa_camera_pos_r;\n        }\n        else\n        {\n            _13675 = _898_fa_camera_pos;\n        }\n        float3 _13685 = fa_world_pos - _13675.xyz;\n        float _13691 = dot(_13685, _898_fa_fog_c.xyz);\n        bool _13695 = _898_fa_fog_c.w > 0.5f;\n        float _13696;\n        if (_13695)\n        {\n            _13696 = _13691;\n        }\n        else\n        {\n            _13696 = length(_13685);\n        }\n        float _13708 = _13696 - _898_fa_fog_b.x;\n        if (_13708 > 0.0f)\n        {\n            float _13717 = _898_fa_fog.w * _13708;\n            float tau = _13717 * _13717;\n            if (_898_fa_fog_b.y > 0.0f)\n            {\n                float _13733;\n                if (_13695)\n                {\n                    _13733 = fa_world_pos.y - (_898_fa_fog_c.y * _13691);\n                }\n                else\n                {\n                    bool _13753;\n                    if (_13056)\n                    {\n                        _13753 = gl_FragCoord.x >= _898_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13753 = _13056;\n                    }\n                    float4 _13754;\n                    if (_13753)\n                    {\n                        _13754 = _898_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13754 = _898_fa_camera_pos;\n                    }\n                    _13733 = _13754.y;\n                }\n                float _13773 = lerp(_13733, fa_world_pos.y, clamp(_898_fa_fog_b.x / _13696, 0.0f, 1.0f));\n                float _13777 = fa_world_pos.y - _13773;\n                float _13782 = _13773 - _898_fa_fog_b.z;\n                float _13787 = fa_world_pos.y - _898_fa_fog_b.z;\n                bool _13790 = _13782 <= 0.0f;\n                bool _13791 = !_13790;\n                bool _13797;\n                if (_13791)\n                {\n                    _13797 = _898_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13797 = _13790;\n                }\n                float _13798;\n                if (_13797)\n                {\n                    _13798 = _898_fa_fog_b.y;\n                }\n                else\n                {\n                    _13798 = _898_fa_fog_b.y * exp(-min(_898_fa_fog_b.w * _13782, 80.0f));\n                }\n                bool _13825;\n                if (_13791)\n                {\n                    _13825 = _898_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13825 = _13790;\n                }\n                float _13826;\n                if (_13825)\n                {\n                    _13826 = _898_fa_fog_b.y * _13782;\n                }\n                else\n                {\n                    _13826 = (_898_fa_fog_b.y * (1.0f - exp(-min(_898_fa_fog_b.w * _13782, 80.0f)))) / _898_fa_fog_b.w;\n                }\n                bool _13851 = _13787 <= 0.0f;\n                bool _13858;\n                if (!_13851)\n                {\n                    _13858 = _898_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13858 = _13851;\n                }\n                float _13859;\n                if (_13858)\n                {\n                    _13859 = _898_fa_fog_b.y * _13787;\n                }\n                else\n                {\n                    _13859 = (_898_fa_fog_b.y * (1.0f - exp(-min(_898_fa_fog_b.w * _13787, 80.0f)))) / _898_fa_fog_b.w;\n                }\n                float _13886;\n                if (abs(_13777) < 0.001000000047497451305389404296875f)\n                {\n                    _13886 = _13798;\n                }\n                else\n                {\n                    _13886 = (_13859 - _13826) / _13777;\n                }\n                tau += (_13708 * max(_13886, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_898_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13696 - _898_fa_retro_b.x) / max(_898_fa_retro_b.y - _898_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _898_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13939 = 1.0f - fa_tr_blend;\n        result /= _13939.xxx;\n        _14000 *= _13939;\n    }\n    if (_898_fa_retro.x > 0.0f)\n    {\n        float3 param_87 = result;\n        float3 _13956 = fa_retro_depth(param_87);\n        result = _13956;\n    }\n    fa_frag_color = float4(result, _14000);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_898",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2595",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9748",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _786 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _786;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _793 = _602.world_pos;\n    fa_world_pos = _793;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_793, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _806 = clip;\n        inside = _806.w + (_649 * _806.x);\n        _806.x = (0.5f * _806.x) + ((0.5f * _649) * _806.w);\n        clip = _806;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_898",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2595",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9748",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_898",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2595",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9748",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1055 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1055;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1062 = _861.world_pos;\n    fa_world_pos = _1062;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1062, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1087 = clip;\n        inside = _1087.w + (_908 * _1087.x);\n        _1087.x = (0.5f * _1087.x) + ((0.5f * _908) * _1087.w);\n        clip = _1087;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_898",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2595",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9748",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _140_glow : packoffset(c0);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _219_fa_camera_pos : packoffset(c0);\n    float4 _219_fa_ambient : packoffset(c1);\n    float4 _219_fa_base_color : packoffset(c2);\n    float4 _219_fa_emissive : packoffset(c3);\n    float4 _219_fa_model_emissive : packoffset(c4);\n    float4 _219_fa_pbr : packoffset(c5);\n    float4 _219_fa_maps : packoffset(c6);\n    float4 _219_fa_fog : packoffset(c7);\n    float4 _219_fa_fog_b : packoffset(c8);\n    float4 _219_fa_fog_c : packoffset(c9);\n    float4 _219_fa_counts : packoffset(c10);\n    float4 _219_fa_env_sky : packoffset(c11);\n    float4 _219_fa_env_horizon : packoffset(c12);\n    float4 _219_fa_time : packoffset(c13);\n    float4 _219_fa_cl_vpx : packoffset(c14);\n    float4 _219_fa_cl_vpy : packoffset(c15);\n    float4 _219_fa_cl_vpw : packoffset(c16);\n    float4 _219_fa_cl_fwd : packoffset(c17);\n    float4 _219_fa_cl_grid : packoffset(c18);\n    float4 _219_fa_cl_info : packoffset(c19);\n    float4 _219_fa_layers_a : packoffset(c20);\n    float4 _219_fa_layers_b : packoffset(c21);\n    float4 _219_fa_layers_c : packoffset(c22);\n    float4 _219_fa_layers_d : packoffset(c23);\n    float4 _219_fa_ct_a : packoffset(c24);\n    float4 _219_fa_ct_b : packoffset(c25);\n    float4 _219_fa_ct_vpx : packoffset(c26);\n    float4 _219_fa_ct_vpy : packoffset(c27);\n    float4 _219_fa_ct_vpw : packoffset(c28);\n    float4 _219_fa_ct_fwd : packoffset(c29);\n    float4 _219_fa_tr_a : packoffset(c30);\n    float4 _219_fa_tr_b : packoffset(c31);\n    float4 _219_fa_probe_sh[9] : packoffset(c32);\n    float4 _219_fa_atlas : packoffset(c41);\n    float4 _219_fa_rpa_tile : packoffset(c42);\n    float4 _219_fa_rpa_pos : packoffset(c43);\n    float4 _219_fa_rpa_bx : packoffset(c44);\n    float4 _219_fa_rpa_by : packoffset(c45);\n    float4 _219_fa_rpa_bz : packoffset(c46);\n    float4 _219_fa_rpb_tile : packoffset(c47);\n    float4 _219_fa_rpb_pos : packoffset(c48);\n    float4 _219_fa_rpb_bx : packoffset(c49);\n    float4 _219_fa_rpb_by : packoffset(c50);\n    float4 _219_fa_rpb_bz : packoffset(c51);\n    float4 _219_fa_gi : packoffset(c52);\n    float4 _219_fa_gi_px : packoffset(c53);\n    float4 _219_fa_retro : packoffset(c54);\n    float4 _219_fa_retro_b : packoffset(c55);\n    float4 _219_fa_layers_e : packoffset(c56);\n    float4 _219_fa_layers_f : packoffset(c57);\n    float4 _219_fa_leaf_a : packoffset(c58);\n    float4 _219_fa_leaf_b : packoffset(c59);\n    float4 _219_fa_weather : packoffset(c60);\n    float4 _219_fa_weather2 : packoffset(c61);\n    float4 _219_fa_weather3 : packoffset(c62);\n    float4 _219_fa_weather4 : packoffset(c63);\n    float4 _219_fa_camera_pos_r : packoffset(c64);\n    float4 _219_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _224;\n    if (_219_fa_retro_b.z > 0.5f)\n    {\n        _224 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _224 = uv;\n    }\n    return _224;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _202 = fa_linear_to_srgb(param);\n        c = _202;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _211 = fa_srgb_to_linear(param_1);\n            c = _211;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _219_fa_env_horizon.w);\n    float param = _219_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _277 = fa_tex_fix(param_2, param_3);\n    float4 _987 = base_t;\n    _987.x = _277.x;\n    _987.y = _277.y;\n    _987.z = _277.z;\n    base_t = _987;\n    float4 _292 = (_987 * _219_fa_base_color) * i.vertex_color;\n    float3 _930 = i.world_normal;\n    float2 _953 = 0.0f.xx;\n    if (_219_fa_maps.z > 0.5f)\n    {\n        float param_4 = _219_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _219_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _330 = fa_tex_fix(param_6, param_7);\n        float3 m = (_330 * 2.0f) - 1.0f.xxx;\n        bool _338 = _219_fa_layers_f.w > 0.5f;\n        bool _345;\n        if (_338)\n        {\n            _345 = _219_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _345 = _338;\n        }\n        if (_345)\n        {\n            _953 = m.xy;\n        }\n        else\n        {\n            float3 _354 = m;\n            float2 _356 = _354.xy * _219_fa_maps.x;\n            float3 _995 = _354;\n            _995.x = _356.x;\n            _995.y = _356.y;\n            m = _995;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _995;\n            _930 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _219_fa_env_horizon.w);\n    float param_10 = _219_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _387 = fa_tex_fix(param_12, param_13);\n    float4 _998 = mrt;\n    _998.x = _387.x;\n    _998.y = _387.y;\n    _998.z = _387.z;\n    mrt = _998;\n    float4 _419 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _219_fa_env_horizon.w);\n    float param_14 = _219_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _419.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _431 = fa_tex_fix(param_16, param_17);\n    float param_18 = _219_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _219_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _463 = fa_tex_fix(param_20, param_21);\n    float _935 = _219_fa_layers_a.x;\n    float _936 = _219_fa_layers_a.y;\n    float _939 = _219_fa_layers_a.z;\n    float _938 = _219_fa_layers_b.w;\n    float _941 = _219_fa_layers_c.x;\n    if (_219_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_219_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _935 *= _431.y;\n            _936 *= _431.z;\n            _938 *= _419.w;\n        }\n        if (_219_fa_layers_c.z > 1.5f)\n        {\n            _939 *= mrt.x;\n            _941 *= mrt.w;\n        }\n    }\n    Surface _980 = { _292.xyz, _292.w, _930, clamp(_219_fa_pbr.x * _387.z, 0.0f, 1.0f), clamp(_219_fa_pbr.y * _387.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_219_fa_maps.y * (_431.x - 1.0f)), _219_fa_emissive.xyz + (_219_fa_model_emissive.xyz * _463), _935, _936, _219_fa_layers_b.xyz, _938, _939, _219_fa_layers_a.w, _941, _219_fa_layers_c.y, _219_fa_layers_d.xyz, _219_fa_tr_a.x, _219_fa_tr_a.y, _219_fa_tr_b.xyz, _219_fa_tr_a.z, _219_fa_layers_e.x, _219_fa_layers_e.y, _219_fa_layers_e.z, _219_fa_layers_f.xyz, _219_fa_layers_e.w, _953 };\n    return _980;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_140_glow.xyz * _140_glow.w);\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _801 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _801 = -_801;\n    }\n    float2 param = fa_uv;\n    float2 _633 = fa_retro_uv(param);\n    bool _641 = _219_fa_stereo_px.x > 0.0f;\n    bool _649;\n    if (_641)\n    {\n        _649 = gl_FragCoord.x >= _219_fa_stereo_px.x;\n    }\n    else\n    {\n        _649 = _641;\n    }\n    float4 _650;\n    if (_649)\n    {\n        _650 = _219_fa_camera_pos_r;\n    }\n    else\n    {\n        _650 = _219_fa_camera_pos;\n    }\n    float3 _663 = normalize(_650.xyz - fa_world_pos);\n    SurfaceInput _814 = { fa_world_pos, _801, fa_world_tangent, _633, fa_vertex_color, _663, gl_FrontFacing };\n    SurfaceInput param_1 = _814;\n    SurfaceInput _822 = { fa_world_pos, _801, fa_world_tangent, _633, fa_vertex_color, _663, gl_FrontFacing };\n    SurfaceInput param_2 = _822;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _678 = normalize(param_3.normal);\n    float3 _693 = normalize(float3(dot(fa_pre_r0, _678), dot(fa_pre_r1, _678), dot(fa_pre_r2, _678)));\n    float _705 = _693.z;\n    float2 e = _693.xy / ((abs(_693.x) + abs(_693.y)) + abs(_705)).xx;\n    if (_705 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _748 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _755;\n    if (_748)\n    {\n        _755 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _755 = _748;\n    }\n    if (_755)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_140",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_219",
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
          }
        ],
        "samplers": [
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1109 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1109;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1116 = _843.world_pos;\n    float4 _853 = float4(_1116, 1.0f);\n    fa_world_pos = _1116;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1116 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_140",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_219",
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
            "inst_name": "_140",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_219",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1608 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1608;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1615 = _1321.world_pos;\n    float4 _1331 = float4(_1615, 1.0f);\n    fa_world_pos = _1615;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1615 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_140",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_219",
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
          }
        ]
      },
      "fsFrom": "prepass"
    }
  }
}
