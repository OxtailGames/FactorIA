{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6558[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _884_fa_camera_pos : packoffset(c0);\n    float4 _884_fa_ambient : packoffset(c1);\n    float4 _884_fa_base_color : packoffset(c2);\n    float4 _884_fa_emissive : packoffset(c3);\n    float4 _884_fa_model_emissive : packoffset(c4);\n    float4 _884_fa_pbr : packoffset(c5);\n    float4 _884_fa_maps : packoffset(c6);\n    float4 _884_fa_fog : packoffset(c7);\n    float4 _884_fa_fog_b : packoffset(c8);\n    float4 _884_fa_fog_c : packoffset(c9);\n    float4 _884_fa_counts : packoffset(c10);\n    float4 _884_fa_env_sky : packoffset(c11);\n    float4 _884_fa_env_horizon : packoffset(c12);\n    float4 _884_fa_time : packoffset(c13);\n    float4 _884_fa_cl_vpx : packoffset(c14);\n    float4 _884_fa_cl_vpy : packoffset(c15);\n    float4 _884_fa_cl_vpw : packoffset(c16);\n    float4 _884_fa_cl_fwd : packoffset(c17);\n    float4 _884_fa_cl_grid : packoffset(c18);\n    float4 _884_fa_cl_info : packoffset(c19);\n    float4 _884_fa_layers_a : packoffset(c20);\n    float4 _884_fa_layers_b : packoffset(c21);\n    float4 _884_fa_layers_c : packoffset(c22);\n    float4 _884_fa_layers_d : packoffset(c23);\n    float4 _884_fa_ct_a : packoffset(c24);\n    float4 _884_fa_ct_b : packoffset(c25);\n    float4 _884_fa_ct_vpx : packoffset(c26);\n    float4 _884_fa_ct_vpy : packoffset(c27);\n    float4 _884_fa_ct_vpw : packoffset(c28);\n    float4 _884_fa_ct_fwd : packoffset(c29);\n    float4 _884_fa_tr_a : packoffset(c30);\n    float4 _884_fa_tr_b : packoffset(c31);\n    float4 _884_fa_probe_sh[9] : packoffset(c32);\n    float4 _884_fa_atlas : packoffset(c41);\n    float4 _884_fa_rpa_tile : packoffset(c42);\n    float4 _884_fa_rpa_pos : packoffset(c43);\n    float4 _884_fa_rpa_bx : packoffset(c44);\n    float4 _884_fa_rpa_by : packoffset(c45);\n    float4 _884_fa_rpa_bz : packoffset(c46);\n    float4 _884_fa_rpb_tile : packoffset(c47);\n    float4 _884_fa_rpb_pos : packoffset(c48);\n    float4 _884_fa_rpb_bx : packoffset(c49);\n    float4 _884_fa_rpb_by : packoffset(c50);\n    float4 _884_fa_rpb_bz : packoffset(c51);\n    float4 _884_fa_gi : packoffset(c52);\n    float4 _884_fa_gi_px : packoffset(c53);\n    float4 _884_fa_retro : packoffset(c54);\n    float4 _884_fa_retro_b : packoffset(c55);\n    float4 _884_fa_layers_e : packoffset(c56);\n    float4 _884_fa_layers_f : packoffset(c57);\n    float4 _884_fa_leaf_a : packoffset(c58);\n    float4 _884_fa_leaf_b : packoffset(c59);\n    float4 _884_fa_weather : packoffset(c60);\n    float4 _884_fa_weather2 : packoffset(c61);\n    float4 _884_fa_weather3 : packoffset(c62);\n    float4 _884_fa_weather4 : packoffset(c63);\n    float4 _884_fa_camera_pos_r : packoffset(c64);\n    float4 _884_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2581_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2581_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2581_fa_shadow_info[4] : packoffset(c20);\n    float4 _2581_fa_shadow_split : packoffset(c24);\n    float4 _2581_fa_shadow_cfg : packoffset(c25);\n    float4 _2581_fa_shadow_bias : packoffset(c26);\n    float4 _2581_fa_shadow_eye : packoffset(c27);\n    float4 _2581_fa_shadow_fwd : packoffset(c28);\n    float4 _2581_fa_shadow_lcfg : packoffset(c29);\n    float4 _2581_fa_vsm_win[12] : packoffset(c30);\n    float4 _2581_fa_vsm_ax : packoffset(c42);\n    float4 _2581_fa_vsm_ay : packoffset(c43);\n    float4 _2581_fa_vsm_az : packoffset(c44);\n    float4 _2581_fa_vsm_sel : packoffset(c45);\n    float4 _2581_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9791;\n    if (_884_fa_retro_b.z > 0.5f)\n    {\n        _9791 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9791 = uv;\n    }\n    return _9791;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1843 = _884_fa_cl_info.x < 0.0f;\n    bool _1850;\n    if (!_1843)\n    {\n        _1850 = _884_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1850 = _1843;\n    }\n    bool _1858;\n    if (!_1850)\n    {\n        _1858 = _884_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1858 = _1850;\n    }\n    bool _1865;\n    if (!_1858)\n    {\n        _1865 = _884_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1865 = _1858;\n    }\n    bool _1872;\n    if (!_1865)\n    {\n        _1872 = _884_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1872 = _1865;\n    }\n    if (_1872)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1882 = float4(world_pos, 1.0f);\n    float _1888 = dot(_884_fa_cl_vpw, _1882);\n    if (!(_1888 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1910 = float2(dot(_884_fa_cl_vpx, _1882), dot(_884_fa_cl_vpy, _1882)) / _1888.xx;\n    int _1914 = int(_884_fa_cl_grid.x);\n    int _1918 = int(_884_fa_cl_grid.y);\n    int param = (int(_884_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_884_fa_cl_fwd.xyz, world_pos) + _884_fa_cl_fwd.w, _884_fa_cl_grid.w) / _884_fa_cl_grid.w) * _884_fa_cl_grid.z)), 0, int(_884_fa_cl_info.y) - 1) * _1918) + clamp(int(floor(((_1910.y * 0.5f) + 0.5f) * _884_fa_cl_grid.y)), 0, _1918 - 1)) * _1914)) + clamp(int(floor(((_1910.x * 0.5f) + 0.5f) * _884_fa_cl_grid.x)), 0, _1914 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1994 = fa_cluster_texel(param);\n    return int2(int(_1994.x), int(_1994.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8503 = dot(_884_fa_ct_fwd.xyz, world_pos) + _884_fa_ct_fwd.w;\n    float _8506 = fwidth(_8503);\n    bool _8509 = _884_fa_ct_b.y > 0.5f;\n    bool _8516;\n    if (!_8509)\n    {\n        _8516 = _884_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8516 = _8509;\n    }\n    if (_8516)\n    {\n        fa_rt_slope = min(1.5f * _8506, 0.100000001490116119384765625f * _8503);\n    }\n    fa_cl_ndir = int(_884_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8531 = fa_cluster_lookup(param);\n    fa_cl_slot = _8531.x;\n    fa_cl_local = _8531.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9775 = fa_linear_to_srgb(param);\n        c = _9775;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9783 = fa_srgb_to_linear(param_1);\n            c = _9783;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _692;\n    if (i.front_facing)\n    {\n        _692 = i.world_normal;\n    }\n    else\n    {\n        _692 = -i.world_normal;\n    }\n    float3 _716 = normalize(i.world_tangent.xyz - (_692 * dot(_692, i.world_tangent.xyz)));\n    float3 _743 = normalize(((_716 * m.x) + ((cross(_692, _716) * i.world_tangent.w) * m.y)) + (_692 * m.z));\n    float3 _746;\n    if (i.front_facing)\n    {\n        _746 = _743;\n    }\n    else\n    {\n        _746 = -_743;\n    }\n    return _746;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w);\n    float param = _884_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9937 = fa_tex_fix(param_2, param_3);\n    float4 _14533 = base_t;\n    _14533.x = _9937.x;\n    _14533.y = _9937.y;\n    _14533.z = _9937.z;\n    base_t = _14533;\n    float4 _9951 = (_14533 * _884_fa_base_color) * i.vertex_color;\n    float3 _14206 = i.world_normal;\n    float2 _14229 = 0.0f.xx;\n    if (_884_fa_maps.z > 0.5f)\n    {\n        float param_4 = _884_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9986 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9986 * 2.0f) - 1.0f.xxx;\n        bool _9993 = _884_fa_layers_f.w > 0.5f;\n        bool _10000;\n        if (_9993)\n        {\n            _10000 = _884_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10000 = _9993;\n        }\n        if (_10000)\n        {\n            _14229 = m.xy;\n        }\n        else\n        {\n            float3 _10009 = m;\n            float2 _10011 = _10009.xy * _884_fa_maps.x;\n            float3 _14541 = _10009;\n            _14541.x = _10011.x;\n            _14541.y = _10011.y;\n            m = _14541;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14541;\n            _14206 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w);\n    float param_10 = _884_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10041 = fa_tex_fix(param_12, param_13);\n    float4 _14544 = mrt;\n    _14544.x = _10041.x;\n    _14544.y = _10041.y;\n    _14544.z = _10041.z;\n    mrt = _14544;\n    float4 _10071 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w);\n    float param_14 = _884_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10071.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10082 = fa_tex_fix(param_16, param_17);\n    float param_18 = _884_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10114 = fa_tex_fix(param_20, param_21);\n    float _14211 = _884_fa_layers_a.x;\n    float _14212 = _884_fa_layers_a.y;\n    float _14215 = _884_fa_layers_a.z;\n    float _14214 = _884_fa_layers_b.w;\n    float _14217 = _884_fa_layers_c.x;\n    if (_884_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_884_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14211 *= _10082.y;\n            _14212 *= _10082.z;\n            _14214 *= _10071.w;\n        }\n        if (_884_fa_layers_c.z > 1.5f)\n        {\n            _14215 *= mrt.x;\n            _14217 *= mrt.w;\n        }\n    }\n    Surface _14256 = { _9951.xyz, _9951.w, _14206, clamp(_884_fa_pbr.x * _10041.z, 0.0f, 1.0f), clamp(_884_fa_pbr.y * _10041.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_884_fa_maps.y * (_10082.x - 1.0f)), _884_fa_emissive.xyz + (_884_fa_model_emissive.xyz * _10114), _14211, _14212, _884_fa_layers_b.xyz, _14214, _14215, _884_fa_layers_a.w, _14217, _884_fa_layers_c.y, _884_fa_layers_d.xyz, _884_fa_tr_a.x, _884_fa_tr_a.y, _884_fa_tr_b.xyz, _884_fa_tr_a.z, _884_fa_layers_e.x, _884_fa_layers_e.y, _884_fa_layers_e.z, _884_fa_layers_f.xyz, _884_fa_layers_e.w, _14229 };\n    return _14256;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo = (_884_fa_env_horizon.w * (-0.25f)).xxx;\n    s.alpha = 1.0f;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2074 = rect.zw - rect.xy;\n    float2 _2078 = _2074 * atlas;\n    float2 _2082 = ddx * _2078;\n    float2 _2086 = ddy * _2078;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2074), clamp(0.5f * log2(max(max(dot(_2082, _2082), dot(_2086, _2086)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2119 = _884_fa_counts.y < 0.5f;\n    bool _2126;\n    if (!_2119)\n    {\n        _2126 = _884_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2126 = _2119;\n    }\n    if (_2126)\n    {\n        return;\n    }\n    float3 _2132 = ddx(world_pos);\n    float3 _2135 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2139 = fa_cluster_texel(param);\n    int _2143 = int(_2139.w);\n    if (_2143 < 1)\n    {\n        return;\n    }\n    int _2153 = int(_884_fa_counts.y + 0.5f);\n    int param_1 = _2153;\n    float4 _2157 = fa_light_texel(param_1);\n    float2 _2160 = _2157.yz;\n    int _2164 = int(_2157.w);\n    int param_2 = _2153 + 1;\n    float4 _2169 = fa_light_texel(param_2);\n    float _2170 = _2169.x;\n    int _2176 = int(_884_fa_counts.w + 0.5f) - 1;\n    int _2180 = int(_2139.z);\n    float3 _2445;\n    for (int k = 0; k < _2143; k++)\n    {\n        int _2193 = _2180 + k;\n        int param_3 = _2164 + (_2193 >> 2);\n        int _2210 = (_2153 + 2) + (int(fa_light_texel(param_3)[_2193 & 3]) * 7);\n        int param_4 = _2210 + 6;\n        float4 _2215 = fa_light_texel(param_4);\n        if (((int(_2215.w + 0.5f) >> _2176) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2210;\n        float4 _2230 = fa_light_texel(param_5);\n        int param_6 = _2210 + 1;\n        float4 _2235 = fa_light_texel(param_6);\n        int param_7 = _2210 + 2;\n        float4 _2240 = fa_light_texel(param_7);\n        float3 _2243 = _2230.xyz;\n        float _2248 = dot(_2243, world_pos) + _2230.w;\n        float3 _2250 = _2235.xyz;\n        float _2255 = dot(_2250, world_pos) + _2235.w;\n        float3 _2257 = _2240.xyz;\n        float _2262 = dot(_2257, world_pos) + _2240.w;\n        bool _2267 = abs(_2248) > 0.5f;\n        bool _2275;\n        if (!_2267)\n        {\n            _2275 = abs(_2255) > 0.5f;\n        }\n        else\n        {\n            _2275 = _2267;\n        }\n        bool _2283;\n        if (!_2275)\n        {\n            _2283 = abs(_2262) > 0.5f;\n        }\n        else\n        {\n            _2283 = _2275;\n        }\n        if (_2283)\n        {\n            continue;\n        }\n        float _2298 = clamp(dot(geo_normal, normalize(_2257)) * _2215.z, 0.0f, 1.0f);\n        if (_2298 <= 0.0f)\n        {\n            continue;\n        }\n        float _2318 = (clamp((0.5f - abs(_2262)) * 10.0f, 0.0f, 1.0f) * _2298) * _2215.x;\n        float2 _2326 = float2(_2248 + 0.5f, 0.5f - _2255);\n        float2 _2336 = float2(dot(_2243, _2132), dot(_2250, _2132));\n        float2 _2346 = float2(dot(_2243, _2135), dot(_2250, _2135));\n        int param_8 = _2210 + 5;\n        float4 _2351 = fa_light_texel(param_8);\n        int param_9 = _2210 + 3;\n        float4 _2356 = fa_light_texel(param_9);\n        int param_10 = _2210 + 4;\n        float4 _2361 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2351.xyz;\n        bool _2371 = _2356.z > _2356.x;\n        if (_2371)\n        {\n            float4 param_11 = _2356;\n            float2 param_12 = _2326;\n            float2 param_13 = _2160;\n            float2 param_14 = _2336;\n            float2 param_15 = _2346;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2170 > 0.5f) && (_2170 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2397 = fa_dc_to_linear(param_16);\n                float4 _14307 = tx;\n                _14307.x = _2397.x;\n                _14307.y = _2397.y;\n                _14307.z = _2397.z;\n                tx = _14307;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2318 * tex_a) * _2351.w, 0.0f, 1.0f).xxx);\n        if (_2361.z > _2361.x)\n        {\n            float4 param_17 = _2361;\n            float2 param_18 = _2326;\n            float2 param_19 = _2160;\n            float2 param_20 = _2336;\n            float2 param_21 = _2346;\n            float4 _2441 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2170 > 1.5f)\n            {\n                float3 param_22 = _2441.xyz;\n                float3 _2451 = fa_dc_to_srgb(param_22);\n                _2445 = _2451;\n            }\n            else\n            {\n                _2445 = _2441.xyz;\n            }\n            float3 _2460 = (_2445 * 2.0f) - 1.0f.xxx;\n            float2 _2465 = _2460.xy * _2215.y;\n            float3 _2487 = (normalize(_2243) * _2465.x) + (normalize(_2250) * _2465.y);\n            float3 _2490 = normalize(normal);\n            normal = normalize(lerp(_2490, normalize((_2490 * max(_2460.z, 0.0500000007450580596923828125f)) + (_2487 - (_2490 * dot(_2490, _2487)))), clamp(_2318 * (_2371 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10443 = ix < org.x;\n    bool _10452;\n    if (!_10443)\n    {\n        _10452 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10452 = _10443;\n    }\n    bool _10460;\n    if (!_10452)\n    {\n        _10460 = iz < org.y;\n    }\n    else\n    {\n        _10460 = _10452;\n    }\n    bool _10469;\n    if (!_10460)\n    {\n        _10469 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10469 = _10460;\n    }\n    if (_10469)\n    {\n        return 0.0f;\n    }\n    int _10479 = ((ix & 31) * 32) + (iz & 31);\n    int _10484 = base + (_10479 >> 2);\n    float4 _10495 = fa_light_tex.Load(int3(int2(_10484 & 1023, _10484 >> 10), 0));\n    int _10498 = _10479 & 3;\n    float _10502;\n    if (_10498 == 0)\n    {\n        _10502 = _10495.x;\n    }\n    else\n    {\n        float _10510;\n        if (_10498 == 1)\n        {\n            _10510 = _10495.y;\n        }\n        else\n        {\n            float _10518;\n            if (_10498 == 2)\n            {\n                _10518 = _10495.z;\n            }\n            else\n            {\n                _10518 = _10495.w;\n            }\n            _10510 = _10518;\n        }\n        _10502 = _10510;\n    }\n    return float(y < (_10502 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_884_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10548 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10553 = _10548.xz - 0.5f.xx;\n    float2 _10556 = floor(_10553);\n    float2 _10560 = _10553 - _10556;\n    int _10564 = int(_10556.x);\n    int _10568 = int(_10556.y);\n    int _10572 = int(_884_fa_weather3.x);\n    int2 _10580 = int2(int(_884_fa_weather3.y), int(_884_fa_weather3.z));\n    int param = _10564;\n    int param_1 = _10568;\n    float _10588 = _10548.y;\n    float param_2 = _10588;\n    int param_3 = _10572;\n    int2 param_4 = _10580;\n    int _10596 = _10564 + 1;\n    int param_5 = _10596;\n    int param_6 = _10568;\n    float param_7 = _10588;\n    int param_8 = _10572;\n    int2 param_9 = _10580;\n    int _10610 = _10568 + 1;\n    int param_10 = _10564;\n    int param_11 = _10610;\n    float param_12 = _10588;\n    int param_13 = _10572;\n    int2 param_14 = _10580;\n    int param_15 = _10596;\n    int param_16 = _10610;\n    float param_17 = _10588;\n    int param_18 = _10572;\n    int2 param_19 = _10580;\n    float _10640 = _10560.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10640), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10640), _10560.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _884_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10230 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10240 = _10230 + dot(_10230, _10230.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10240.x + _10240.y) * _10240.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10254 = floor(p);\n    float2 _10257 = frac(p);\n    float2 _10265 = (_10257 * _10257) * (3.0f.xx - (_10257 * 2.0f));\n    float2 _10270 = mod(_10254, period.xx);\n    float2 _10277 = mod(_10254 + 1.0f.xx, period.xx);\n    float2 param = _10270;\n    float2 param_1 = float2(_10277.x, _10270.y);\n    float _10289 = _10265.x;\n    float2 param_2 = float2(_10270.x, _10277.y);\n    float2 param_3 = _10277;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10289), lerp(fa_hash21(param_2), fa_hash21(param_3), _10289), _10265.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10332 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10332 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10340 = xz * 3.0f;\n    float2 _10346 = mod(floor(_10340), 3840.0f.xx);\n    float2 param = _10346 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10364 = frac(_10340) - 0.5f.xx;\n    float2 param_1 = _10346 + 3.0f.xx;\n    float2 param_2 = _10346 + 29.0f.xx;\n    float2 _10382 = _10364 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10346 + 17.0f.xx;\n    float _10394 = frac((_884_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10397 = length(_10382);\n    float _10402 = _10397 - (_10394 * 0.3499999940395355224609375f);\n    return (_10382 / max(_10397, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10402 * 70.0f) * (((1.0f - _10394) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10402)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10364.x), abs(_10364.y))))) * _10332);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10656 = clamp(_884_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10656;\n    float _10660 = clamp(_884_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10660;\n    float _10664 = clamp(_884_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10664;\n    if (((_10656 <= 0.0f) && (_10660 <= 0.0f)) && (_10664 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10682 = 1.0f - fa_shelter(param);\n    float _10684 = wet;\n    float _10685 = _10684 * _10682;\n    wet = _10685;\n    float _10687 = snow;\n    float _10688 = _10687 * _10682;\n    snow = _10688;\n    float _10690 = pud;\n    float _10691 = _10690 * _10682;\n    pud = _10691;\n    if (((_10685 <= 0.0f) && (_10688 <= 0.0f)) && (_10691 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10706 = s.normal;\n    float _10710 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10706).y);\n    float _10713 = s.metallic;\n    float _10715 = 1.0f - clamp(_10713, 0.0f, 1.0f);\n    float _10719 = 1.0f - _10710;\n    float _10720 = wet * _10719;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10720) * _10715));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10720);\n    float _10743 = (0.300000011920928955078125f * _10720) * _10715;\n    if (_10743 > s.clearcoat)\n    {\n        s.clearcoat = _10743;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10756;\n    if (pud > 0.0f)\n    {\n        _10756 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10756 = 0.0f;\n    }\n    if (_10756 > 0.0f)\n    {\n        float2 _10774 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10774 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10774 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10807 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10756) * _10719;\n        if (_10807 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10807.xxx);\n            float _10822 = clamp(_884_fa_weather2.x, 0.0f, 1.0f);\n            if (_10822 > 0.0f)\n            {\n                float2 param_5 = _10774;\n                float param_6 = _10822;\n                float param_7 = fa_footprint;\n                float2 _10834 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10834.x, 0.0f, _10834.y) * _10807);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10807));\n            s.metallic *= (1.0f - _10807);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10807);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10807);\n            s.clearcoat = max(s.clearcoat, _10807);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_884_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10710 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10719;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10710);\n    s.clearcoat *= _10719;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _11536 = float(3 << rootLevel);\n    float span = _11536;\n    float3 _11542 = floor(rel / _11536.xxx);\n    bool _11545 = any(bool3(_11542.x < 0.0f.xxx.x, _11542.y < 0.0f.xxx.y, _11542.z < 0.0f.xxx.z));\n    bool _11553;\n    if (!_11545)\n    {\n        _11553 = any(bool3(_11542.x >= dims.x, _11542.y >= dims.y, _11542.z >= dims.z));\n    }\n    else\n    {\n        _11553 = _11545;\n    }\n    if (_11553)\n    {\n        return 0;\n    }\n    int _11573 = int((_11542.x + (dims.x * (_11542.y + (dims.y * _11542.z)))) + 0.5f);\n    int param = base + (_11573 / 4);\n    int code = int(fa_light_texel(param)[_11573 & 3]);\n    float3 org = _11542 * span;\n    int _11591 = rootLevel + 2;\n    for (int k = 0; (k < _11591) && (code > 0); k++)\n    {\n        float _11604 = span;\n        float _11605 = _11604 * 0.5f;\n        span = _11605;\n        float3 _11607 = org;\n        float3 _11612 = step(_11607 + _11605.xxx, rel);\n        org = _11607 + (_11612 * _11605);\n        int _11630 = int(((_11612.x + (2.0f * _11612.y)) + (4.0f * _11612.z)) + 0.5f);\n        int param_1 = (base + code) + (_11630 / 4);\n        code = int(fa_light_texel(param_1)[_11630 & 3]);\n    }\n    int _11647;\n    if (code < 0)\n    {\n        _11647 = -code;\n    }\n    else\n    {\n        _11647 = 0;\n    }\n    return _11647;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5702_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5702_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5663 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5666 = _5663.x;\n    float _5668 = _5663.z;\n    float2 e = float2(_5666, _5668);\n    if (_5663.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5668)) * ((_5666 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5666)) * ((_5668 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _11662 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11670 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11678 = fa_light_texel(param_2);\n    float _11682 = max(_11662.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11690 = (fa_world_pos - _11662.xyz) / _11682.xxx;\n    int _11697 = region + int(_11678.x + 0.5f);\n    int param_3 = _11697;\n    float3 param_4 = _11690;\n    float3 param_5 = _11670.xyz;\n    int param_6 = int(_11670.w + 0.5f);\n    int _11711 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11711 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _11725 = _11690 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _11729 = _11697 + _11711;\n    int param_7 = _11729;\n    float4 _11731 = fa_light_texel(param_7);\n    bool _11735 = _11731.x < 0.0f;\n    int _11738;\n    if (_11735)\n    {\n        _11738 = min(int(_11731.y + 0.5f), 8);\n    }\n    else\n    {\n        _11738 = 1;\n    }\n    float _11752 = 0.3257350027561187744140625f * n.y;\n    float _11756 = 0.3257350027561187744140625f * n.z;\n    float _11760 = 0.3257350027561187744140625f * n.x;\n    float _11767 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11774 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11783 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11790 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11803 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _11813 = 8 + int(_11678.w);\n    int _11825;\n    float _11959;\n    float _11972;\n    float _11986;\n    for (int i = 0; i < _11738; i++)\n    {\n        if (_11735)\n        {\n            int param_8 = (_11729 + 1) + (i / 4);\n            _11825 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11825 = _11711;\n        }\n        int _11847 = _11697 + _11825;\n        int param_9 = _11847;\n        float4 _11849 = fa_light_texel(param_9);\n        int _11854 = int(_11849.x + 0.5f);\n        float _11858 = float(1 << _11854);\n        float3 spot = _11690;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_11735)\n        {\n            float3 _11867 = spot;\n            float3 _11869 = _11849.yzw;\n            float3 _11876 = clamp(_11867, _11869, _11869 + (3.0f * _11858).xxx);\n            float _11883 = 1.0f - (length(_11867 - _11876) / _11858);\n            within = _11883;\n            spot = _11876;\n            if (!(_11883 > 0.0f))\n            {\n                continue;\n            }\n            float _11893 = 1.0f - within;\n            pull = within / max(_11893 * _11893, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _11682 * _11858;\n            info.x = float(_11854);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _11916 = _11849.yzw;\n        float3 _11920 = (spot - _11916) / _11858.xxx;\n        float3 _11923 = floor(_11920);\n        float3 _11924 = clamp(_11923, 0.0f.xxx, 2.0f.xxx);\n        float3 _11929 = clamp(_11920 - _11924, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        for (int k = 0; k < _11813; k++)\n        {\n            float _11945 = float(k & 1);\n            float _11949 = float((k >> 1) & 1);\n            float _11953 = float((k >> 2) & 1);\n            if (_11945 > 0.5f)\n            {\n                _11959 = _11929.x;\n            }\n            else\n            {\n                _11959 = 1.0f - _11929.x;\n            }\n            if (_11949 > 0.5f)\n            {\n                _11972 = _11929.y;\n            }\n            else\n            {\n                _11972 = 1.0f - _11929.y;\n            }\n            if (_11953 > 0.5f)\n            {\n                _11986 = _11929.z;\n            }\n            else\n            {\n                _11986 = 1.0f - _11929.z;\n            }\n            float w = (_11959 * _11972) * _11986;\n            float3 _12000 = _11924 + float3(_11945, _11949, _11953);\n            int _12013 = int(((_12000.x + (4.0f * _12000.y)) + (16.0f * _12000.z)) + 0.5f);\n            int param_10 = (_11847 + 1) + (_12013 / 4);\n            int _12027 = int(fa_light_texel(param_10)[_12013 & 3]);\n            if (_12027 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12027 < 0))\n            {\n                continue;\n            }\n            float2 _12054 = float2(float(_12027 % 102) * 10.0f, 1024.0f + (float(_12027 / 102) * 11.0f));\n            float2 param_11 = _12054 + float2(9.5f, 10.5f);\n            float3 _12073 = ((_11725 - (_11916 + (_12000 * _11858))) * _11682) - fa_gi_fetch(param_11).xyz;\n            float _12076 = length(_12073);\n            if (_12076 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12085 = _12073 / _12076.xxx;\n                float _12092 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12085, n)) * 0.5f);\n                w *= (_12092 * _12092);\n                float3 param_12 = _12085;\n                float2 param_13 = (_12054 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                float4 _12109 = fa_gi_fetch(param_13);\n                float _12116 = min(_12076 / _11678.y, 1.0f);\n                float _12119 = _12109.x;\n                if (_12116 > _12119)\n                {\n                    float _12132 = max(_12109.y - (_12119 * _12119), 0.0f);\n                    float _12137 = _12116 - _12119;\n                    float _12146 = _12132 / max(_12132 + (_12137 * _12137), 9.9999999600419720025001879548654e-13f);\n                    w *= ((_12146 * _12146) * _12146);\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12054 + float2(0.5f, 10.5f);\n            float2 param_15 = _12054 + float2(1.5f, 10.5f);\n            float2 param_16 = _12054 + float2(2.5f, 10.5f);\n            float2 param_17 = _12054 + float2(3.5f, 10.5f);\n            float2 param_18 = _12054 + float2(4.5f, 10.5f);\n            float2 param_19 = _12054 + float2(5.5f, 10.5f);\n            float2 param_20 = _12054 + float2(6.5f, 10.5f);\n            float2 param_21 = _12054 + float2(7.5f, 10.5f);\n            float2 param_22 = _12054 + float2(8.5f, 10.5f);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_15).xyz * _11752)) + (fa_gi_fetch(param_16).xyz * _11756)) + (fa_gi_fetch(param_17).xyz * _11760)) + (fa_gi_fetch(param_18).xyz * _11767)) + (fa_gi_fetch(param_19).xyz * _11774)) + (fa_gi_fetch(param_20).xyz * _11783)) + (fa_gi_fetch(param_21).xyz * _11790)) + (fa_gi_fetch(param_22).xyz * _11803)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12254 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12254 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12254 / total));\n        weights += _12254;\n        if ((!_11735) || (_12254 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11923, 1.0f.xxx), 2.0f);\n        }\n        if (_11735 && (_12254 > strongest))\n        {\n            strongest = _12254;\n            spacing = _11682 * _11858;\n            info.x = float(_11854);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _11678.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12332 = int(_884_fa_gi_px.y + 0.5f);\n    int _12337 = int(_884_fa_gi_px.z + 0.5f);\n    int used = 0;\n    float param_4;\n    float3 param_5;\n    float spacings[8];\n    float4 found[8];\n    for (int i = 0; (i < _12337) && (i < 8); i++)\n    {\n        int param = _12332;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12364 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_12364.w > 0.0f))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _12404 = j - 1;\n            found[j] = found[_12404];\n            spacings[j] = spacings[_12404];\n            at = _12404;\n        }\n        found[at] = _12364;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    for (int k = 0; k < used; k++)\n    {\n        float _12449 = left * found[k].w;\n        bool _12452 = !(left > 0.001000000047497451305389404296875f);\n        bool _12459;\n        if (!_12452)\n        {\n            _12459 = !(_12449 > 0.0f);\n        }\n        else\n        {\n            _12459 = _12452;\n        }\n        if (_12459)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _12449);\n        left -= _12449;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0f - left;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6483 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6491 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6494 = int(_6483);\n    int _6497 = int(_6491);\n    float _6507 = _6491 - float(_6497);\n    int _6562 = (_6494 * 9) + _6497;\n    int _6582 = ((_6494 + 1) * 9) + _6497;\n    return lerp(lerp(_6558[_6562], _6558[_6562 + 1], _6507), lerp(_6558[_6582], _6558[_6582 + 1], _6507), _6483 - float(_6494));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14115 = false;\n    float _14116 = 1.0f;\n    float _14117 = 1.0f;\n    float _14118 = 1.0f;\n    float _14119 = 0.0f;\n    float _14120 = 0.0f;\n    float _14121 = 0.0f;\n    float _14122 = 0.0f;\n    float _14124 = 1.0f;\n    bool _14125 = false;\n    float3 _14126 = 0.0f.xxx;\n    float _14127 = 1.0f;\n    float _14128 = 1.0f;\n    float _14129 = 1.0f;\n    float _14130 = 0.0f;\n    float _14131 = 0.0f;\n    float3 _14132 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14133 = float3(0.0f, 0.0f, 1.0f);\n    float _14134 = 1.0f;\n    float _14135 = 1.0f;\n    bool _14136 = false;\n    float _14137 = 0.0f;\n    float3 _14138 = float3(1.0f, 0.0f, 0.0f);\n    float _14139 = 0.0f;\n    float _14140 = 0.0f;\n    float3 _14141 = 1.0f.xxx;\n    float _14142 = 0.0f;\n    float _6641 = clamp(s.specular, 0.0f, 1.0f);\n    float _6645 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6650 = (_6641 != 1.0f) || (_6645 != 1.5f);\n    bool _6658;\n    if (!_6650)\n    {\n        _6658 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6658 = _6650;\n    }\n    if (_6658)\n    {\n        float _6666 = (_6645 - 1.0f) / (_6645 + 1.0f);\n        f0 = lerp(min((_6666 * _6666).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6641, s.albedo, metallic.xxx);\n        _14116 = lerp(_6641, 1.0f, metallic);\n        _14115 = true;\n    }\n    float _6693 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6693 > 0.0f)\n    {\n        float _6701 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14119 = _6693;\n        _14120 = _6701;\n        float _6708 = _6701 * _6701;\n        _14121 = _6708;\n        _14122 = _6708 * _6708;\n        float _6720 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14124 = _6720;\n        _14117 = 1.0f - (_6693 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6720, 0.0f, 1.0f), 5.0f))));\n        _14115 = true;\n    }\n    float3 _6739 = max(s.sheen_color, 0.0f.xxx);\n    float _6748 = max(_6739.x, max(_6739.y, _6739.z));\n    if (_6748 > 0.0f)\n    {\n        float _6756 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14125 = true;\n        _14126 = _6739;\n        _14127 = _6756;\n        _14128 = _6756 * _6756;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6756;\n        float _6773 = fa_sheen_albedo(param, param_1);\n        _14130 = _6773;\n        _14129 = 1.0f - min(_6748 * _6773, 1.0f);\n        _14115 = true;\n    }\n    _14118 = _14117 * _14129;\n    float _6792 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6792 != 0.0f)\n    {\n        float3 _6807 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6807;\n        if (dot(_6807, _6807) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6819 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6819.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6819.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6819.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6823 = t;\n        float3 _6824 = normalize(_6823);\n        t = _6824;\n        float3 _6849 = normalize((_6824 * cos(s.anisotropy_rotation)) + ((cross(n, _6824) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14132 = _6849;\n        _14133 = cross(n, _6849);\n        float _6859 = roughness * roughness;\n        float _6865 = lerp(_6859, 1.0f, _6792 * _6792);\n        bool _6867 = _6792 > 0.0f;\n        _14134 = _6867 ? _6865 : _6859;\n        _14135 = _6867 ? _6859 : _6865;\n        _14131 = _6792;\n        _14115 = true;\n    }\n    float _6884 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6884 > 0.0f)\n    {\n        float3 _6899 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6899;\n        if (dot(_6899, _6899) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6910 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6910.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6910.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6910.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6914 = t_1;\n        float3 _6915 = normalize(_6914);\n        t_1 = _6915;\n        float3 _6924 = cross(n, _6915) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14138 = normalize((t_1 * s.hair_flow.x) + (_6924 * s.hair_flow.y));\n        }\n        else\n        {\n            _14138 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6924 * sin(s.anisotropy_rotation)));\n        }\n        _14136 = true;\n        _14137 = _6884;\n        _14139 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14140 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14141 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14142 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6884;\n        _14115 = true;\n    }\n    FaLayers _14171 = { _14115, _14116, _14117, _14118, _14119, _14120, _14121, _14122, i.world_normal, _14124, _14125, _14126, _14127, _14128, _14129, _14130, _14131, _14132, _14133, _14134, _14135, _14136, _14137, _14138, _14139, _14140, _14141, _14142 };\n    return _14171;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_884_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5643 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5643;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_884_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6295 = (1.0f - _884_fa_rpa_tile.w) - _884_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6300 = _884_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6295 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6300)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _884_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6295;\n            }\n        }\n        else\n        {\n            amb = _884_fa_ambient.xyz * _6295;\n        }\n    }\n    bool _6350 = _884_fa_rpa_tile.w > 0.0f;\n    if (_6350)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _884_fa_rpa_tile.xy;\n            float param_4 = _884_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _884_fa_rpa_tile.w);\n        }\n    }\n    bool _6381 = _884_fa_rpb_tile.w > 0.0f;\n    if (_6381)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _884_fa_rpb_tile.xy;\n            float param_7 = _884_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _884_fa_rpb_tile.w);\n        }\n    }\n    if ((_6300 || _6350) || _6381)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10922 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10927 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10932 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10937 = fa_light_texel(param_3);\n    bool _10940 = _10937.z < 0.5f;\n    bool _10948;\n    if (!_10940)\n    {\n        _10948 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10948 = _10940;\n    }\n    if (_10948)\n    {\n        return 0.0f.xxx;\n    }\n    float _10955 = max(_10922.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10958 = _10927.xyz;\n    float3 _10962 = _10922.xyz;\n    float3 _10966 = (fa_world_pos - _10962) / _10955.xxx;\n    float3 _10975 = min(_10966 + 0.5f.xxx, (_10958 - 0.5f.xxx) - _10966);\n    float _10984 = min(_10975.x, min(_10975.y, _10975.z));\n    if (!(_10984 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10999 = _10958 - 1.0f.xxx;\n    float3 _11000 = clamp(_10966, 0.0f.xxx, _10999);\n    float3 _11008 = min(floor(_11000), max(_10958 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11012 = _11000 - _11008;\n    float3 _11023 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10955));\n    int _11028 = int(_10932.y + 0.5f);\n    float _11033 = 0.3257350027561187744140625f * n.y;\n    float _11037 = 0.3257350027561187744140625f * n.z;\n    float _11041 = 0.3257350027561187744140625f * n.x;\n    float _11048 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11055 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11064 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11071 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11084 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11091 = 8 + int(_10937.w);\n    float _11118;\n    float _11131;\n    float _11145;\n    for (int k = 0; k < _11091; k++)\n    {\n        float _11104 = float(k & 1);\n        float _11108 = float((k >> 1) & 1);\n        float _11112 = float((k >> 2) & 1);\n        if (_11104 > 0.5f)\n        {\n            _11118 = _11012.x;\n        }\n        else\n        {\n            _11118 = 1.0f - _11012.x;\n        }\n        if (_11108 > 0.5f)\n        {\n            _11131 = _11012.y;\n        }\n        else\n        {\n            _11131 = 1.0f - _11012.y;\n        }\n        if (_11112 > 0.5f)\n        {\n            _11145 = _11012.z;\n        }\n        else\n        {\n            _11145 = 1.0f - _11012.z;\n        }\n        float _11155 = (_11118 * _11131) * _11145;\n        if (!(_11155 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11168 = min(_11008 + float3(_11104, _11108, _11112), _10999);\n        int _11188 = int(((_10932.x + _11168.x) + (_10927.x * (_11168.y + (_10927.y * _11168.z)))) + 0.5f);\n        float2 _11202 = float2(float(_11188 % _11028) * 10.0f, 1024.0f + (float(_11188 / _11028) * 11.0f));\n        float2 param_4 = _11202 + float2(9.5f, 10.5f);\n        float4 _11210 = fa_gi_fetch(param_4);\n        bool _11213 = _11210.y < 0.5f;\n        bool _11222;\n        if (!_11213)\n        {\n            _11222 = _11210.x > _10937.y;\n        }\n        else\n        {\n            _11222 = _11213;\n        }\n        if (_11222)\n        {\n            continue;\n        }\n        float3 _11234 = _11023 - (_10962 + (_11168 * _10955));\n        float _11237 = length(_11234);\n        float3 _11243 = _11234 / max(_11237, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11253 = max(9.9999997473787516355514526367188e-05f, (dot(-_11243, n) + 1.0f) * 0.5f);\n        float w = _11155 * (_11253 * _11253);\n        float3 param_5 = _11243;\n        float2 param_6 = (_11202 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11272 = fa_gi_fetch(param_6);\n        float _11279 = _11237 / max(_10932.z, 9.9999997473787516355514526367188e-05f);\n        float _11282 = _11272.x;\n        if (_11279 > _11282)\n        {\n            float _11295 = max(_11272.y - (_11282 * _11282), 0.0f);\n            float _11300 = _11279 - _11282;\n            float _11309 = _11295 / max(_11295 + (_11300 * _11300), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11309 * _11309) * _11309);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11202 + float2(0.5f, 10.5f);\n        float2 param_8 = _11202 + float2(1.5f, 10.5f);\n        float2 param_9 = _11202 + float2(2.5f, 10.5f);\n        float2 param_10 = _11202 + float2(3.5f, 10.5f);\n        float2 param_11 = _11202 + float2(4.5f, 10.5f);\n        float2 param_12 = _11202 + float2(5.5f, 10.5f);\n        float2 param_13 = _11202 + float2(6.5f, 10.5f);\n        float2 param_14 = _11202 + float2(7.5f, 10.5f);\n        float2 param_15 = _11202 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11033)) + (fa_gi_fetch(param_9).xyz * _11037)) + (fa_gi_fetch(param_10).xyz * _11041)) + (fa_gi_fetch(param_11).xyz * _11048)) + (fa_gi_fetch(param_12).xyz * _11055)) + (fa_gi_fetch(param_13).xyz * _11064)) + (fa_gi_fetch(param_14).xyz * _11071)) + (fa_gi_fetch(param_15).xyz * _11084)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10984 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11433;\n    if (_884_fa_gi.z > 0.5f)\n    {\n        _11433 = _10937.x;\n    }\n    else\n    {\n        _11433 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10932.w * _11433);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11453 = _884_fa_stereo_px.x > 0.0f;\n    bool _11461;\n    if (_11453)\n    {\n        _11461 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _11461 = _11453;\n    }\n    float4 _11462;\n    if (_11461)\n    {\n        _11462 = _884_fa_camera_pos_r;\n    }\n    else\n    {\n        _11462 = _884_fa_camera_pos;\n    }\n    float3 _11474 = normalize(_11462.xyz - fa_world_pos);\n    int _11479 = int(_884_fa_gi.x + 0.5f);\n    int _11484 = int(_884_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11484) && (k < 8); k++)\n    {\n        int param = _11479 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11474;\n        float3 _11509 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11514 = param_3 * left;\n        acc += (_11509 * _11514);\n        left -= _11514;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _12586 = 1.0f - fa_pv_cover;\n    float left = _12586;\n    if ((_884_fa_gi.y > 0.5f) && (_12586 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12601 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12601;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_884_fa_gi_px.x > 0.5f)\n    {\n        float4 _12642 = float4(fa_world_pos, 1.0f);\n        float2 _12661 = float2(dot(_884_fa_ct_vpx, _12642), dot(_884_fa_ct_vpy, _12642)) / max(dot(_884_fa_ct_vpw, _12642), 9.9999997473787516355514526367188e-05f).xx;\n        float _12670;\n        if (_884_fa_ct_a.y > 0.5f)\n        {\n            _12670 = (_12661.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12670 = 0.5f - (_12661.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_12661.x * 0.5f) + 0.5f, _12670) * _884_fa_ct_a.zw), int2(0, 0), int2(_884_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_884_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _884_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_884_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_884_fa_cl_info.x) + int(_884_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_884_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8471;\n    if (fa_lm.z > 0.5f)\n    {\n        _8471 = 0.0f;\n    }\n    else\n    {\n        _8471 = (1.0f - clamp(_884_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8484 = _8471 < 1.0f;\n    bool _8490;\n    if (_8484)\n    {\n        int param = li;\n        _8490 = fa_light_baked(param);\n    }\n    else\n    {\n        _8490 = _8484;\n    }\n    return _8490 ? _8471 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8745 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8751;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8751 = normalize(_8745);\n    }\n    else\n    {\n        _8751 = normalize(_8745 - world_pos);\n    }\n    float3 _8766;\n    if (dot(gn, _8751) < 0.0f)\n    {\n        _8766 = -gn;\n    }\n    else\n    {\n        _8766 = gn;\n    }\n    return _8766;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _952_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _952_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1071 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1084 = (c - (ru * hx)) - p;\n        float3 _1090 = ru * (2.0f * hx);\n        float _1096 = max(dot(_1090, _1090), 9.9999999392252902907785028219223e-09f);\n        float _1100 = dot(_1084, _1090);\n        float t = clamp((-_1100) / _1096, 0.0f, 1.0f);\n        if (_1071)\n        {\n            float _1115 = dot(r, _1090);\n            float _1121 = _1096 - (_1115 * _1115);\n            if (abs(_1121) > (9.9999997473787516355514526367188e-06f * _1096))\n            {\n                t = clamp(((dot(r, _1084) * _1115) - _1100) / _1121, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1084) + (_1090 * t);\n    }\n    float3 q = p;\n    float _1153 = dot(r, axis);\n    bool _1161;\n    if (_1071)\n    {\n        _1161 = abs(_1153) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1161 = _1071;\n    }\n    if (_1161)\n    {\n        float _1171 = dot(c - p, axis) / _1153;\n        if (_1171 > 0.0f)\n        {\n            q = p + (r * _1171);\n        }\n    }\n    float3 _1184 = q - c;\n    float2 xy = float2(dot(_1184, ru), dot(_1184, uu));\n    if (shape > 0.5f)\n    {\n        float _1199 = length(xy);\n        if (_1199 > hx)\n        {\n            xy *= (hx / _1199);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _758 = abs(d);\n    float _760 = _758.x;\n    float _762 = _758.y;\n    bool _763 = _760 >= _762;\n    bool _771;\n    if (_763)\n    {\n        _771 = _760 >= _758.z;\n    }\n    else\n    {\n        _771 = _763;\n    }\n    int _772;\n    if (_771)\n    {\n        _772 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _786;\n        if (_762 >= _758.z)\n        {\n            _786 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _786 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _772 = _786;\n    }\n    return _772;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _991 = dot(d, right);\n    float _995 = dot(d, up);\n    float _1006;\n    if (((_991 * _991) + (_995 * _995)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1006 = atan2(_995, _991) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1006 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1006 - floor(_1006)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1237 = fa_light_base(param);\n    bool _1241 = _884_fa_ambient.w > 4.5f;\n    int param_1 = _1237;\n    float4 _1245 = fa_light_texel(param_1);\n    int param_2 = _1237 + 1;\n    float4 _1250 = fa_light_texel(param_2);\n    float _1253 = _1250.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1264 = _1241 && (_1253 > 2.5f);\n    fa_light_is_area = _1264;\n    bool _1266 = _1253 < 0.5f;\n    float3 l;\n    if (_1266)\n    {\n        l = normalize(_1245.xyz);\n        if (_1241)\n        {\n            int param_3 = _1237 + 6;\n            float4 _1280 = fa_light_texel(param_3);\n            if (_1280.z > 0.5f)\n            {\n                int param_4 = _1237 + 4;\n                float4 _1290 = fa_light_texel(param_4);\n                int param_5 = _1237 + 5;\n                float4 _1295 = fa_light_texel(param_5);\n                float2 param_6 = _1280.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1290.xyz) * _1290.w, (-dot(world_pos, _1295.xyz)) * _1295.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1325 = _1245.xyz;\n        float3 _1327 = _1325 - world_pos;\n        float3 to_light = _1327;\n        float _1330 = length(_1327);\n        float reach = _1330;\n        bool front = true;\n        if (_1264)\n        {\n            int param_8 = _1237 + 7;\n            reach = max(_1330 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1237 + 4;\n            float4 _1354 = fa_light_texel(param_9);\n            int param_10 = _1237 + 5;\n            float4 _1359 = fa_light_texel(param_10);\n            int param_11 = _1237 + 6;\n            float4 _1364 = fa_light_texel(param_11);\n            float _1365 = _1364.w;\n            int param_12 = _1237 + 2;\n            float3 _1372 = normalize(fa_light_texel(param_12).xyz);\n            bool _1374 = _1365 > 1.5f;\n            bool _1382;\n            if (!_1374)\n            {\n                _1382 = dot(_1372, to_light) < 0.0f;\n            }\n            else\n            {\n                _1382 = _1374;\n            }\n            front = _1382;\n            float3 r = 0.0f.xxx;\n            bool _1388 = _884_fa_stereo_px.x > 0.0f;\n            bool _1399;\n            if (_1388)\n            {\n                _1399 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n            }\n            else\n            {\n                _1399 = _1388;\n            }\n            float4 _1400;\n            if (_1399)\n            {\n                _1400 = _884_fa_camera_pos_r;\n            }\n            else\n            {\n                _1400 = _884_fa_camera_pos;\n            }\n            float3 _1413 = _1400.xyz - world_pos;\n            bool _1417 = dot(n, n) > 0.5f;\n            bool _1425;\n            if (_1417)\n            {\n                _1425 = dot(_1413, _1413) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1425 = _1417;\n            }\n            if (_1425)\n            {\n                r = reflect(-normalize(_1413), normalize(n));\n            }\n            float3 param_13 = _1325;\n            float3 param_14 = _1372;\n            float3 param_15 = _1354.xyz;\n            float3 param_16 = _1359.xyz;\n            float param_17 = _1354.w;\n            float param_18 = _1359.w;\n            float param_19 = _1365;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1461 = length(to_light);\n        dist = _1461;\n        l = to_light / max(_1461, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1475 = reach / max(_1245.w, 0.001000000047497451305389404296875f);\n        float _1481 = clamp(1.0f - (_1475 * _1475), 0.0f, 1.0f);\n        float _1483;\n        if (front)\n        {\n            _1483 = _1481 * _1481;\n        }\n        else\n        {\n            _1483 = 0.0f;\n        }\n        atten = _1483;\n        bool _1494 = _1253 < 2.5f;\n        if ((_1253 > 1.5f) && _1494)\n        {\n            int param_22 = _1237 + 2;\n            float4 _1502 = fa_light_texel(param_22);\n            float _1512 = _1502.w;\n            int param_23 = _1237 + 3;\n            float4 _1517 = fa_light_texel(param_23);\n            float _1518 = _1517.x;\n            float cos_inner = _1518;\n            if (_1518 > 1.5f)\n            {\n                cos_inner = lerp(_1512, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1512, cos_inner, dot(-l, normalize(_1502.xyz)));\n        }\n        if (_1241 && (_1253 < 1.5f))\n        {\n            int param_24 = _1237 + 6;\n            float4 _1542 = fa_light_texel(param_24);\n            if (_1542.z > 0.5f)\n            {\n                float3 _1550 = -to_light;\n                int param_25 = _1237 + 4;\n                int param_26 = _1237 + 5;\n                float3 _1564 = fa_light_texel(param_25).xyz;\n                float3 _1568 = fa_light_texel(param_26).xyz;\n                float3 _1577 = float3(dot(_1550, _1564), dot(_1550, _1568), dot(_1550, cross(_1564, _1568)));\n                float3 param_27 = _1577;\n                int _1581 = fa_cube_face(param_27);\n                int param_28 = _1581;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1608 = float2(dot(_1577, cross(param_29, param_30)), dot(_1577, param_30)) / max(dot(_1577, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1612 = _1581 / 3;\n                float2 param_31 = _1542.xy + (float2(float(_1581 - (_1612 * 3)), float(_1612)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1608.x), 0.5f - (0.5f * _1608.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1237 + 7;\n            float4 _1642 = fa_light_texel(param_33);\n            if (_1642.z > 0.5f)\n            {\n                int param_34 = _1237 + 2;\n                int param_35 = _1237 + 4;\n                int param_36 = _1237 + 5;\n                float2 param_37 = _1642.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1241 && _1494)\n            {\n                int param_42 = _1237 + 6;\n                float4 _1689 = fa_light_texel(param_42);\n                int param_43 = _1237 + 7;\n                float4 _1694 = fa_light_texel(param_43);\n                bool _1697 = _1689.z > 0.5f;\n                bool _1704;\n                if (!_1697)\n                {\n                    _1704 = _1694.z > 0.5f;\n                }\n                else\n                {\n                    _1704 = _1697;\n                }\n                if (_1704)\n                {\n                    int param_44 = _1237 + 2;\n                    float4 _1711 = fa_light_texel(param_44);\n                    float3 _1715 = normalize(_1711.xyz);\n                    int param_45 = _1237 + 4;\n                    float4 _1720 = fa_light_texel(param_45);\n                    int param_46 = _1237 + 5;\n                    float4 _1725 = fa_light_texel(param_46);\n                    if (_1697)\n                    {\n                        float3 _1733 = -to_light;\n                        float _1740 = _1711.w;\n                        float _1756 = 0.5f / max(dot(_1733, _1715) * (sqrt(max(1.0f - (_1740 * _1740), 0.0f)) / max(_1740, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1689.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1733, _1720.xyz) * _1756), 0.5f - (dot(_1733, _1725.xyz) * _1756));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1694.z > 0.5f)\n                    {\n                        float2 param_49 = _1694.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1715;\n                        float3 param_52 = _1720.xyz;\n                        float3 param_53 = _1725.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14103 = _1250.xyz * atten;\n    if (_1241)\n    {\n        _14103 *= fa_light_tint;\n    }\n    int _1825;\n    if (_1266)\n    {\n        _1825 = 0;\n    }\n    else\n    {\n        _1825 = ((_1253 > 1.5f) && (_1253 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14114 = { l, _14103, atten, 1.0f, dist, _1825 };\n    return _14114;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2569;\n    if (i == 0)\n    {\n        _2569 = _2581_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2587;\n        if (i == 1)\n        {\n            _2587 = _2581_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2595;\n            if (i == 2)\n            {\n                _2595 = _2581_fa_shadow_split.z;\n            }\n            else\n            {\n                _2595 = _2581_fa_shadow_split.w;\n            }\n            _2587 = _2595;\n        }\n        _2569 = _2587;\n    }\n    return _2569;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2581_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3038 = fa_vsm_texel(param);\n    int _3041 = entry & 3;\n    float _3044;\n    if (_3041 == 0)\n    {\n        _3044 = _3038.x;\n    }\n    else\n    {\n        float _3052;\n        if (_3041 == 1)\n        {\n            _3052 = _3038.y;\n        }\n        else\n        {\n            float _3060;\n            if (_3041 == 2)\n            {\n                _3060 = _3038.z;\n            }\n            else\n            {\n                _3060 = _3038.w;\n            }\n            _3052 = _3060;\n        }\n        _3044 = _3052;\n    }\n    return _3044;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3087 = 0.125f * exp2(float(level));\n    float _3093 = exp2(float(got - level));\n    float _3116 = _3087 * _3093;\n    return float4(_2581_fa_vsm_win[got].xy + (floor((page + floor(((_2581_fa_vsm_win[level].xy - _2581_fa_vsm_win[got].xy) / _3087.xx) + 0.5f.xx)) / _3093.xx) * _3116), _3116, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3135 = 0.125f * exp2(float(level));\n    float2 _3144 = floor((at - _2581_fa_vsm_win[level].xy) / _3135.xx);\n    float _3146 = _3144.x;\n    bool _3147 = _3146 < 0.0f;\n    bool _3154;\n    if (!_3147)\n    {\n        _3154 = _3144.y < 0.0f;\n    }\n    else\n    {\n        _3154 = _3147;\n    }\n    bool _3161;\n    if (!_3154)\n    {\n        _3161 = _3146 >= 64.0f;\n    }\n    else\n    {\n        _3161 = _3154;\n    }\n    bool _3168;\n    if (!_3161)\n    {\n        _3168 = _3144.y >= 64.0f;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    if (_3168)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3184 = (int2(_2581_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3144)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3184.y * 64) + _3184.x;\n    float _3196 = fa_vsm_entry(param, param_1);\n    if (_3196 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3208 = (int(_3196 + 0.5f) >> 14) & 15;\n    if (_3208 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3208;\n        float2 param_4 = _3144;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3196);\n    }\n    return float4(_2581_fa_vsm_win[level].xy + (_3144 * _3135), _3135, _3196);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3245 = int(found.w + 0.5f);\n    int _3253 = (_3245 & 16383) - 1;\n    int _3259 = int(_2581_fa_vsm_az.w + 0.5f);\n    float _3263 = found.z * 0.0078125f;\n    float _3268;\n    if (_2581_fa_shadow_bias.y > 0.0f)\n    {\n        _3268 = _2581_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3268 = found.z * 0.01171875f;\n    }\n    float _3281 = _3268 * b.z;\n    int _3307 = _3253 / _3259;\n    float2 _3318 = float2(float(_3253 - (_3307 * _3259)), float(_3307)) * 136.0f;\n    uv = ((_3318 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3281)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2581_fa_vsm_atlas.xy;\n    rect = float4((_3318 + 0.5f.xx) / _2581_fa_vsm_atlas.xy, (_3318 + 135.5f.xx) / _2581_fa_vsm_atlas.xy);\n    float _3352 = max(_2581_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3357;\n    if (_2581_fa_shadow_bias.x > 0.0f)\n    {\n        _3357 = _2581_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3357 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3281)) - _2581_fa_vsm_ax.w) * _2581_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3357 * (1.0f + (0.5f * b.w))) / _3352), _3263, _3352, ((_3263 * min(b.w, 3.0f)) * 0.5f) / _3352);\n    fa_vsm_fresh = float(_3245 >> 18);\n    return (_3245 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2885 = max(_2581_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2890 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2896 = sqrt(1.0f - (_2890 * _2890));\n    float _2904 = min(_2896 / max(_2890, 0.20000000298023223876953125f), 4.0f);\n    float _2909;\n    if (_2581_fa_shadow_bias.y > 0.0f)\n    {\n        _2909 = _2581_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2909 = 1.5f * _2581_fa_shadow_info[ci].x;\n    }\n    float4 _2934 = mul(float4(world + (n * (_2909 * _2896)), 1.0f), _2581_fa_shadow_mat[ci]);\n    rect = _2581_fa_shadow_rect[ci];\n    uv = _2934.xy;\n    z = 0.0f.xxxx;\n    float _2942 = _2934.x;\n    bool _2945 = _2942 < rect.x;\n    bool _2954;\n    if (!_2945)\n    {\n        _2954 = _2942 > rect.z;\n    }\n    else\n    {\n        _2954 = _2945;\n    }\n    bool _2963;\n    if (!_2954)\n    {\n        _2963 = _2934.y < rect.y;\n    }\n    else\n    {\n        _2963 = _2954;\n    }\n    bool _2972;\n    if (!_2963)\n    {\n        _2972 = _2934.y > rect.w;\n    }\n    else\n    {\n        _2972 = _2963;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2934.z > 1.0f;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        return false;\n    }\n    float _2988;\n    if (_2581_fa_shadow_bias.x > 0.0f)\n    {\n        _2988 = _2581_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2988 = 1.5f * _2581_fa_shadow_info[ci].x;\n    }\n    z = float4(_2934.z - ((_2988 * (1.0f + (0.5f * _2904))) / _2885), _2581_fa_shadow_info[ci].x, _2885, ((_2581_fa_shadow_info[ci].x * min(_2904, 3.0f)) * 0.5f) / _2885);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2628 = fa_shadow_depth(param, param_1);\n    float _2632;\n    if (conv.x < 0.5f)\n    {\n        _2632 = _2628;\n    }\n    else\n    {\n        _2632 = (conv.y * conv.z) / (conv.z - (_2628 * (conv.z - conv.y)));\n    }\n    return _2632;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2530;\n    if (gl_FragCoord.x >= _884_fa_stereo_px.x)\n    {\n        _2530 = _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _2530 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2530, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2678 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2684 = float2(cos(_2678), sin(_2678));\n    float2 dir = _2684;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2693;\n        if (k < 0.0f)\n        {\n            _2693 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2693 = k;\n        }\n        float _2716 = clamp((_2693 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2734 = sqrt((float(i) + 0.5f) * 0.0625f) * _2716;\n            float2 param_3 = uv + (dir * (_2581_fa_shadow_bias.zw * _2734));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2748 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2748 < (zr - (_2734 * plane)))\n            {\n                sum += _2748;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2776 = sum / cnt;\n        float _2786;\n        if (k < 0.0f)\n        {\n            _2786 = (-k) / max(_2776, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2786 = k;\n        }\n        fa_shadow_want = ((max(zr - _2776, 0.0f) * unit) * _2786) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2684;\n    }\n    float lit = 0.0f;\n    int _2820 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2820; i_1++)\n    {\n        float _2839 = sqrt((float(i_1) + 0.5f) / float(_2820)) * radius;\n        float2 param_7 = uv + (dir * (_2581_fa_shadow_bias.zw * _2839));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2839 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2820);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_884_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4341 = int(_2581_fa_shadow_cfg.x + 0.5f);\n    if (_4341 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4350 = _2581_fa_shadow_lcfg.y > 0.5f;\n    float _4360 = dot(world - _2581_fa_shadow_eye.xyz, _2581_fa_shadow_fwd.xyz);\n    float _4363;\n    if (_4350)\n    {\n        _4363 = _2581_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4341 - 1;\n        _4363 = fa_shadow_split_at(param);\n    }\n    if (_4360 > _4363)\n    {\n        return 1.0f;\n    }\n    int _4385 = int(_2581_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4350)\n    {\n        int _4402 = int(_2581_fa_vsm_sel.w + 0.5f);\n        float _4417 = log2(max(((_2581_fa_vsm_sel.x * _4360) + _2581_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2581_fa_vsm_sel.z;\n        int _4422 = clamp(int(floor(_4417)), 0, _4402);\n        own = _4422;\n        if (((_2581_fa_shadow_cfg.y > 0.0f) && (_4417 > 0.0f)) && (_4422 < _4402))\n        {\n            t = clamp((frac(_4417) - (1.0f - _2581_fa_shadow_cfg.y)) / _2581_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4447 = (_4385 == 2) && (own < _4402);\n        wide = _4447;\n        int _4449;\n        if (_4447)\n        {\n            _4449 = min((own + 2), _4402);\n        }\n        else\n        {\n            _4449 = own;\n        }\n        m = _4449;\n        end = _4402 + 1;\n        tries = _4402 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4465 = _4341 > 1;\n        bool _4472;\n        if (_4465)\n        {\n            _4472 = _4360 > _2581_fa_shadow_split.x;\n        }\n        else\n        {\n            _4472 = _4465;\n        }\n        if (_4472)\n        {\n            m = 1;\n        }\n        bool _4476 = _4341 > 2;\n        bool _4483;\n        if (_4476)\n        {\n            _4483 = _4360 > _2581_fa_shadow_split.y;\n        }\n        else\n        {\n            _4483 = _4476;\n        }\n        if (_4483)\n        {\n            m = 2;\n        }\n        bool _4487 = _4341 > 3;\n        bool _4494;\n        if (_4487)\n        {\n            _4494 = _4360 > _2581_fa_shadow_split.z;\n        }\n        else\n        {\n            _4494 = _4487;\n        }\n        if (_4494)\n        {\n            m = 3;\n        }\n        int _4498 = min(_4341, 4);\n        end = _4498;\n        tries = _4498;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4350)\n    {\n        pa = float4(dot(world, _2581_fa_vsm_ax.xyz), dot(world, _2581_fa_vsm_ay.xyz), dot(n, _2581_fa_vsm_ax.xyz), dot(n, _2581_fa_vsm_ay.xyz));\n        float _4534 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4540 = sqrt(1.0f - (_4534 * _4534));\n        pb = float4(dot(world, _2581_fa_vsm_az.xyz), dot(n, _2581_fa_vsm_az.xyz), _4540, min(_4540 / max(_4534, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4633;\n    int _4704;\n    float _4732;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4350)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4587 = fa_vsm_page_at(param_1, param_2);\n            float _4589 = _4587.w;\n            bool _4590 = _4589 >= 0.0f;\n            has = _4590;\n            none = (_4589 > (-1.5f)) && (!_4590);\n            if (_4590)\n            {\n                float4 param_3 = _4587;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4610 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4610;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4626 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4626;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4633 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4633 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4385;\n            float param_25 = _2581_fa_shadow_cfg.w;\n            float param_26 = _4633;\n            float _4675 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4675;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4704 = end;\n            }\n            else\n            {\n                _4704 = m + 1;\n            }\n            m = _4704;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4350)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2581_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4732 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4732 = _2581_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4751 = _2581_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4732, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4360 - (fa_shadow_split_at(param_29) - _4751)) / _4751, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4350)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4350)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4800 = max(_2581_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2581_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4360 - (_2581_fa_shadow_split.x - _4800)) / _4800, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4821;\n        if ((found + 1) < _4341)\n        {\n            _4821 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4821 = 1.0f;\n        }\n        s = lerp(s, _4821, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4993 = _884_fa_ct_b.y > 0.5f;\n    bool _4999;\n    if (_4993)\n    {\n        _4999 = _884_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4999 = _4993;\n    }\n    if (_4999)\n    {\n        float _5013 = dot(_884_fa_ct_fwd.xyz, fa_world_pos) + _884_fa_ct_fwd.w;\n        float4 _5021 = float4(fa_world_pos, 1.0f);\n        float _5027 = dot(_884_fa_ct_vpw, _5021);\n        if (_5027 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5046 = float2(dot(_884_fa_ct_vpx, _5021), dot(_884_fa_ct_vpy, _5021)) / _5027.xx;\n            float _5051 = (_5046.x * 0.5f) + 0.5f;\n            float _5055;\n            if (_884_fa_ct_a.y > 0.5f)\n            {\n                _5055 = (_5046.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5055 = 0.5f - (_5046.y * 0.5f);\n            }\n            bool _5071 = _5051 >= 0.0f;\n            bool _5077;\n            if (_5071)\n            {\n                _5077 = _5051 < 1.0f;\n            }\n            else\n            {\n                _5077 = _5071;\n            }\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5055 >= 0.0f;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            bool _5089;\n            if (_5083)\n            {\n                _5089 = _5055 < 1.0f;\n            }\n            else\n            {\n                _5089 = _5083;\n            }\n            if (_5089)\n            {\n                float4 _5114 = fa_screen_tex.Load(int3(clamp(int2(float2(_5051, _5055) * _884_fa_ct_a.zw), int2(0, 0), int2(_884_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5117 = _5114.w > 0.5f;\n                bool _5133;\n                if (_5117)\n                {\n                    _5133 = abs(_5013 - _5114.x) <= (((0.00200000009499490261077880859375f * _5013) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5133 = _5117;\n                }\n                if (_5133)\n                {\n                    rt_hit = true;\n                    rt_vis = _5114.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5140 = !rt_hit;\n    bool _5147;\n    if (!_5140)\n    {\n        _5147 = _884_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5147 = _5140;\n    }\n    if (_5147)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5156 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5156;\n    }\n    if (rt_hit)\n    {\n        float _5163;\n        if (_884_fa_ct_b.z > 0.5f)\n        {\n            _5163 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5163 = rt_vis;\n        }\n        return _5163;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5186 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5189 = _5186.w > 0.5f;\n    bool _5199;\n    if (_5189)\n    {\n        _5199 = abs(d - _5186.x) <= tol;\n    }\n    else\n    {\n        _5199 = _5189;\n    }\n    if (_5199)\n    {\n        best = min(best, mod(floor(_5186.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3416 = int(face.y + 0.5f);\n    int _3427 = 32 >> _3416;\n    int _3430 = 32 >> ((want < _3416) ? _3416 : want);\n    int n = _3430;\n    float2 _3442 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3454 = int2(clamp(floor(_3442 * float(_3430)), 0.0f.xx, float(_3430 - 1).xx));\n    int2 page = _3454;\n    int _3472 = (((((_3427 * _3427) - (_3430 * _3430)) * 4) / 3) + (_3454.y * _3430)) + _3454.x;\n    int param = int(face.x + 0.5f) + (_3472 >> 2);\n    float4 _3482 = fa_light_texel(param);\n    int _3485 = _3472 & 3;\n    float _3489;\n    if (_3485 == 0)\n    {\n        _3489 = _3482.x;\n    }\n    else\n    {\n        float _3497;\n        if (_3485 == 1)\n        {\n            _3497 = _3482.y;\n        }\n        else\n        {\n            float _3505;\n            if (_3485 == 2)\n            {\n                _3505 = _3482.z;\n            }\n            else\n            {\n                _3505 = _3482.w;\n            }\n            _3497 = _3505;\n        }\n        _3489 = _3497;\n    }\n    if (_3489 < 0.5f)\n    {\n        return -1;\n    }\n    int _3524 = int(_3489 + 0.5f);\n    int _3528 = (_3524 >> 14) & 15;\n    int _3530 = 32 >> _3528;\n    n = _3530;\n    float _3533 = float(_3530);\n    page = int2(clamp(floor(_3442 * _3533), 0.0f.xx, float(_3530 - 1).xx));\n    int _3545 = (_3524 & 16383) - 1;\n    int _3550 = int(_2581_fa_vsm_az.w + 0.5f);\n    float _3561 = ((2.0f * face.z) * q.z) / (_3533 * 128.0f);\n    float _3566;\n    if (biases.y > 0.0f)\n    {\n        _3566 = biases.y;\n    }\n    else\n    {\n        _3566 = 1.5f * _3561;\n    }\n    float3 _3580 = q + (dq * _3566);\n    float _3588 = _3580.z;\n    int _3608 = _3545 / _3550;\n    float2 _3618 = float2(float(_3545 - (_3608 * _3550)), float(_3608)) * 136.0f;\n    uv = ((_3618 + 4.0f.xx) + clamp(((((_3580.xy / ((2.0f * face.z) * max(_3588, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2581_fa_vsm_atlas.xy;\n    rect = float4((_3618 + 0.5f.xx) / _2581_fa_vsm_atlas.xy, (_3618 + 135.5f.xx) / _2581_fa_vsm_atlas.xy);\n    float _3648;\n    if (biases.x > 0.0f)\n    {\n        _3648 = biases.x;\n    }\n    else\n    {\n        _3648 = 1.5f * _3561;\n    }\n    z = float4(_3588 - (_3648 * (1.0f + (0.5f * biases.z))), _3561, (_3561 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3524 >> 18);\n    return _3528;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3682 = _884_fa_pbr.z < 0.5f;\n    bool _3689;\n    if (!_3682)\n    {\n        _3689 = _2581_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3689 = _3682;\n    }\n    if (_3689)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2581_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3702 = fa_light_texel(param);\n    float _3703 = _3702.x;\n    if (_3703 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3712 = int(_3703 + 0.5f);\n    int param_1 = _3712;\n    float4 _3716 = fa_light_texel(param_1);\n    int param_2 = _3712 + 1;\n    float4 _3721 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3724 = _3716.y;\n    if (_3724 > 0.0f)\n    {\n        float _3741 = 1.0f - smoothstep(0.75f * _3724, _3724, length(world - _2581_fa_shadow_eye.xyz));\n        fade = _3741;\n        if (_3741 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3749 = _3716.x;\n    bool _3750 = _3749 > 2.5f;\n    int face = 0;\n    bool _3754 = _3749 > 3.5f;\n    bool _3766;\n    if (!_3754)\n    {\n        bool _3759 = !_3750;\n        bool _3765;\n        if (_3759)\n        {\n            _3765 = _3749 > 1.5f;\n        }\n        else\n        {\n            _3765 = _3759;\n        }\n        _3766 = _3765;\n    }\n    else\n    {\n        _3766 = _3754;\n    }\n    if (_3766)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3780 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3786 = sqrt(1.0f - (_3780 * _3780));\n    int _3791 = int(_3716.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3750)\n    {\n        int param_4 = _3712 + 2;\n        float4 _3810 = fa_light_texel(param_4);\n        int param_5 = (_3712 + 3) + face;\n        float4 _3817 = fa_light_texel(param_5);\n        if (_3817.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3828 = world - lpos;\n        float3 axis;\n        if (_3754)\n        {\n            int param_6 = face;\n            float3 param_7 = _3828;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3786;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3712 + 4;\n            float3 _3858 = fa_light_texel(param_12).xyz;\n            int param_13 = _3712 + 5;\n            float3 _3864 = fa_light_texel(param_13).xyz;\n            int param_14 = _3712 + 6;\n            float3 _3870 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3828, _3858), dot(_3828, _3864), dot(_3828, _3870));\n            float3 _3890 = float3(dot(n, _3858), dot(n, _3864), dot(n, _3870));\n            axis = _3890;\n            dq = _3890 * _3786;\n        }\n        planes = _3810.xy;\n        bool _3900 = q.z < _3810.x;\n        bool _3909;\n        if (!_3900)\n        {\n            _3909 = q.z > planes.y;\n        }\n        else\n        {\n            _3909 = _3900;\n        }\n        bool _3922;\n        if (!_3909)\n        {\n            _3922 = abs(q.x) > (_3810.w * q.z);\n        }\n        else\n        {\n            _3922 = _3909;\n        }\n        bool _3935;\n        if (!_3922)\n        {\n            _3935 = abs(q.y) > (_3810.w * q.z);\n        }\n        else\n        {\n            _3935 = _3922;\n        }\n        if (_3935)\n        {\n            return 1.0f;\n        }\n        float _3942 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3721.xy, min(sqrt(1.0f - (_3942 * _3942)) / max(abs(dot(n, _3828)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3817.xy, _3810.w, 0.0f);\n        int _4015 = clamp(int(floor(log2(max(max((_2581_fa_vsm_sel.x * dot(world - _2581_fa_shadow_eye.xyz, _2581_fa_shadow_fwd.xyz)) + _2581_fa_vsm_sel.y, 0.0f) / max(_3810.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3721.z)), int(_3817.z + 0.5f), 5);\n        own = _4015;\n        bool _4020 = (_3791 == 2) && (_4015 < 5);\n        wide = _4020;\n        tries = _4020 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4029 = (_3712 + 2) + (face * 6);\n        int param_15 = _4029;\n        int param_16 = _4029 + 1;\n        int param_17 = _4029 + 3;\n        float4 _4043 = fa_light_texel(param_17);\n        int param_18 = _4029 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4029 + 5;\n        float4 _4052 = fa_light_texel(param_19);\n        float _4064 = _4052.x * max(dot(_4043, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4081 = clamp(dot(n, _4043.xyz), -1.0f, 1.0f);\n        float _4100 = min(sqrt(1.0f - (_4081 * _4081)) / max(abs(dot(n, world - lpos)) / max(dot(_4043, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4103 = _3721.y;\n        float _4105;\n        if (_4103 > 0.0f)\n        {\n            _4105 = _4103;\n        }\n        else\n        {\n            _4105 = 1.5f * _4064;\n        }\n        float4 _4125 = float4(world + (n * (_4105 * _3786)), 1.0f);\n        float _4129 = dot(_4043, _4125);\n        if (_4129 < _4052.y)\n        {\n            return 1.0f;\n        }\n        float2 _4146 = float2(dot(fa_light_texel(param_15), _4125), dot(fa_light_texel(param_16), _4125)) / _4129.xx;\n        uv = _4146;\n        bool _4151 = _4146.x < rect.x;\n        bool _4160;\n        if (!_4151)\n        {\n            _4160 = uv.x > rect.z;\n        }\n        else\n        {\n            _4160 = _4151;\n        }\n        bool _4169;\n        if (!_4160)\n        {\n            _4169 = uv.y < rect.y;\n        }\n        else\n        {\n            _4169 = _4160;\n        }\n        bool _4178;\n        if (!_4169)\n        {\n            _4178 = uv.y > rect.w;\n        }\n        else\n        {\n            _4178 = _4169;\n        }\n        if (_4178)\n        {\n            return 1.0f;\n        }\n        float _4184 = _3721.x;\n        float _4186;\n        if (_4184 > 0.0f)\n        {\n            _4186 = _4184;\n        }\n        else\n        {\n            _4186 = 1.5f * _4064;\n        }\n        z = float4(_4129 - (_4186 * (1.0f + (0.5f * _4100))), _4064, (_4064 * min(_4100, 3.0f)) * 0.5f, 0.0f);\n        planes = _4052.yz;\n    }\n    float s = -1.0f;\n    int _4226;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4258;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3750)\n        {\n            if (wide)\n            {\n                _4226 = min((own + 2), 5);\n            }\n            else\n            {\n                _4226 = own;\n            }\n            int param_20 = _4226;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4247 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4247;\n            if (_4247 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4258 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4258 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3791;\n        float param_37 = _3716.w;\n        float param_38 = _4258;\n        float _4301 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4301 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4301;\n        if (_3750)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4321;\n    if (s < 0.0f)\n    {\n        _4321 = 1.0f;\n    }\n    else\n    {\n        _4321 = lerp(1.0f, s, fade);\n    }\n    return _4321;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5219 = _884_fa_ct_b.w > 0.5f;\n    bool _5225;\n    if (_5219)\n    {\n        _5225 = _884_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5225 = _5219;\n    }\n    bool _5231;\n    if (_5225)\n    {\n        _5231 = _2581_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5231 = _5225;\n    }\n    if (_5231)\n    {\n        int param = (int(_2581_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5243 = fa_light_texel(param);\n        float _5244 = _5243.z;\n        if (_5244 > 0.5f)\n        {\n            traced = true;\n            float _5257 = dot(_884_fa_ct_fwd.xyz, world) + _884_fa_ct_fwd.w;\n            float _5263 = ((0.00200000009499490261077880859375f * _5257) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5269 = float4(world, 1.0f);\n            float _5274 = dot(_884_fa_ct_vpw, _5269);\n            if (_5274 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5291 = float2(dot(_884_fa_ct_vpx, _5269), dot(_884_fa_ct_vpy, _5269)) / _5274.xx;\n                float _5296 = (_5291.x * 0.5f) + 0.5f;\n                float _5300;\n                if (_884_fa_ct_a.y > 0.5f)\n                {\n                    _5300 = (_5291.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5300 = 0.5f - (_5291.y * 0.5f);\n                }\n                bool _5316 = _5296 >= 0.0f;\n                bool _5322;\n                if (_5316)\n                {\n                    _5322 = _5296 < 1.0f;\n                }\n                else\n                {\n                    _5322 = _5316;\n                }\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5300 >= 0.0f;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                bool _5334;\n                if (_5328)\n                {\n                    _5334 = _5300 < 1.0f;\n                }\n                else\n                {\n                    _5334 = _5328;\n                }\n                if (_5334)\n                {\n                    int2 _5341 = int2(_884_fa_ct_a.zw);\n                    int2 _5352 = clamp(int2(float2(_5296, _5300) * _884_fa_ct_a.zw), int2(0, 0), _5341 - int2(1, 1));\n                    float _5356;\n                    if (_5244 < 1.5f)\n                    {\n                        _5356 = 1.0f;\n                    }\n                    else\n                    {\n                        _5356 = (_5244 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5371 = fa_screen_tex.Load(int3(_5352, 0));\n                    bool _5374 = _5371.w > 0.5f;\n                    bool _5384;\n                    if (_5374)\n                    {\n                        _5384 = abs(_5257 - _5371.x) <= _5263;\n                    }\n                    else\n                    {\n                        _5384 = _5374;\n                    }\n                    if (_5384)\n                    {\n                        best = mod(floor(_5371.z / _5356), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5352 + int2(-1, -1);\n                        int2 param_2 = _5341;\n                        float param_3 = _5257;\n                        float param_4 = _5263;\n                        float param_5 = _5356;\n                        float param_6 = best;\n                        float _5409 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5409;\n                        int2 param_7 = _5352 + int2(0, -1);\n                        int2 param_8 = _5341;\n                        float param_9 = _5257;\n                        float param_10 = _5263;\n                        float param_11 = _5356;\n                        float param_12 = _5409;\n                        float _5424 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5424;\n                        int2 param_13 = _5352 + int2(1, -1);\n                        int2 param_14 = _5341;\n                        float param_15 = _5257;\n                        float param_16 = _5263;\n                        float param_17 = _5356;\n                        float param_18 = _5424;\n                        float _5439 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5439;\n                        int2 param_19 = _5352 + int2(-1, 0);\n                        int2 param_20 = _5341;\n                        float param_21 = _5257;\n                        float param_22 = _5263;\n                        float param_23 = _5356;\n                        float param_24 = _5439;\n                        float _5454 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5454;\n                        int2 param_25 = _5352 + int2(1, 0);\n                        int2 param_26 = _5341;\n                        float param_27 = _5257;\n                        float param_28 = _5263;\n                        float param_29 = _5356;\n                        float param_30 = _5454;\n                        float _5469 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5469;\n                        int2 param_31 = _5352 + int2(-1, 1);\n                        int2 param_32 = _5341;\n                        float param_33 = _5257;\n                        float param_34 = _5263;\n                        float param_35 = _5356;\n                        float param_36 = _5469;\n                        float _5484 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5484;\n                        int2 param_37 = _5352 + int2(0, 1);\n                        int2 param_38 = _5341;\n                        float param_39 = _5257;\n                        float param_40 = _5263;\n                        float param_41 = _5356;\n                        float param_42 = _5484;\n                        float _5499 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5499;\n                        int2 param_43 = _5352 + int2(1, 1);\n                        int2 param_44 = _5341;\n                        float param_45 = _5257;\n                        float param_46 = _5263;\n                        float param_47 = _5356;\n                        float param_48 = _5499;\n                        float _5514 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5514;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5517 = !traced;\n    bool _5524;\n    if (!_5517)\n    {\n        _5524 = _884_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5524 = _5517;\n    }\n    if (_5524)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5537 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5537;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7669 = _884_fa_ct_a.x < 0.5f;\n    bool _7676;\n    if (!_7669)\n    {\n        _7676 = _2581_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7676 = _7669;\n    }\n    if (_7676)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2581_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7689 = fa_light_texel(param);\n    float _7690 = _7689.y;\n    float len = _7690;\n    if (_7690 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7700 = _884_fa_stereo_px.x > 0.0f;\n    bool _7708;\n    if (_7700)\n    {\n        _7708 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _7708 = _7700;\n    }\n    float4 _7709;\n    if (_7708)\n    {\n        _7709 = _884_fa_camera_pos_r;\n    }\n    else\n    {\n        _7709 = _884_fa_camera_pos;\n    }\n    float _7720 = length(world - _7709.xyz);\n    float _7729 = 1.0f - smoothstep(0.5f * _884_fa_ct_b.x, _884_fa_ct_b.x, _7720);\n    if (_7729 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7735 = len;\n    float _7738 = min(_7735, 0.89999997615814208984375f * dist);\n    len = _7738;\n    float _7743 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7720);\n    float _7748 = _7743 + (0.5f * _7738);\n    float3 _7754 = world + (gn * _7743);\n    float _7756 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7817;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7771 = (float(k) + _7756) * 0.083333335816860198974609375f;\n        float3 _7779 = _7754 + (l * (_7771 * len));\n        float4 _7785 = float4(_7779, 1.0f);\n        float _7790 = dot(_884_fa_ct_vpw, _7785);\n        if (_7790 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7808 = float2(dot(_884_fa_ct_vpx, _7785), dot(_884_fa_ct_vpy, _7785)) / _7790.xx;\n        float _7812 = _7808.x * 0.5f;\n        float _7813 = _7812 + 0.5f;\n        if (_884_fa_ct_a.y > 0.5f)\n        {\n            _7817 = (_7808.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7817 = 0.5f - (_7808.y * 0.5f);\n        }\n        bool _7833 = _7813 < 0.0f;\n        bool _7840;\n        if (!_7833)\n        {\n            _7840 = _7813 >= 1.0f;\n        }\n        else\n        {\n            _7840 = _7833;\n        }\n        bool _7847;\n        if (!_7840)\n        {\n            _7847 = _7817 < 0.0f;\n        }\n        else\n        {\n            _7847 = _7840;\n        }\n        bool _7854;\n        if (!_7847)\n        {\n            _7854 = _7817 >= 1.0f;\n        }\n        else\n        {\n            _7854 = _7847;\n        }\n        if (_7854)\n        {\n            break;\n        }\n        float4 _7878 = fa_screen_tex.Load(int3(clamp(int2(float2(_7813, _7817) * _884_fa_ct_a.zw), int2(0, 0), int2(_884_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7878.w < 0.5f)\n        {\n            continue;\n        }\n        float _7896 = (dot(_884_fa_ct_fwd.xyz, _7779) + _884_fa_ct_fwd.w) - _7878.x;\n        if ((_7896 > _7743) && (_7896 < _7748))\n        {\n            occ = max(occ, (1.0f - (_7771 * _7771)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7813, 0.5f - _7812), min(_7817, 1.0f - _7817))));\n        }\n    }\n    return 1.0f - (occ * _7729);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8557 = fa_baked_keep(param);\n    if (_8557 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14184 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14184;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8583 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14186 = _8583.color;\n    float _14187 = _8583.attenuation;\n    float _14188 = _8583.shadow;\n    bool _8587 = shadow_always || fa_light_is_area;\n    bool _8594;\n    if (!_8587)\n    {\n        _8594 = _2581_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8594 = _8587;\n    }\n    bool _8603;\n    if (!_8594)\n    {\n        _8603 = dot(seen, _8583.direction) > 0.0f;\n    }\n    else\n    {\n        _8603 = _8594;\n    }\n    bool _8612;\n    if (!_8603)\n    {\n        _8612 = dot(coat, _8583.direction) > 0.0f;\n    }\n    else\n    {\n        _8612 = _8603;\n    }\n    bool _8619;\n    if (_8612)\n    {\n        _8619 = _8583.type == 0;\n    }\n    else\n    {\n        _8619 = _8612;\n    }\n    if (_8619 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8583.direction;\n        float _8630 = fa_shadow_factor(param_5, param_6);\n        _14188 = _8630;\n        _14186 *= _8630;\n    }\n    else\n    {\n        bool _8645;\n        if (_8612)\n        {\n            _8645 = _8583.type != 0;\n        }\n        else\n        {\n            _8645 = _8612;\n        }\n        bool _8651;\n        if (_8645)\n        {\n            _8651 = _14187 > 0.0f;\n        }\n        else\n        {\n            _8651 = _8645;\n        }\n        if (_8651)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8583.direction;\n            float _8670 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14188 = _8670;\n            _14186 *= _8670;\n        }\n    }\n    bool _8684;\n    if (_8612)\n    {\n        _8684 = _884_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8684 = _8612;\n    }\n    bool _8690;\n    if (_8684)\n    {\n        _8690 = _14187 > 0.0f;\n    }\n    else\n    {\n        _8690 = _8684;\n    }\n    if (_8690)\n    {\n        float _8697;\n        if (_8583.type == 0)\n        {\n            _8697 = 1000000000.0f;\n        }\n        else\n        {\n            _8697 = _8583._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8583.direction;\n        float param_18 = _8697;\n        float _8715 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14188 *= _8715;\n        _14186 *= _8715;\n    }\n    float _8728 = _14187;\n    float _8729 = _8728 * _8557;\n    _14187 = _8729;\n    float3 _8733 = _14186;\n    float3 _8734 = _8733 * _8557;\n    _14186 = _8734;\n    LightSample _14203 = { _8583.direction, _8734, _8729, _14188, _8583._distance, _8583.type };\n    return _14203;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8805 = v - (n * dot(v, n));\n    float3 t = _8805;\n    float _8809 = dot(_8805, _8805);\n    float l2 = _8809;\n    if (_8809 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8819;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8819 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8819 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8819;\n        l2 = dot(_8819, _8819);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9206;\n    if ((j == 0) || (j == 7))\n    {\n        _9206 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9216;\n        if ((j == 3) || (j == 4))\n        {\n            _9216 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9216 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9206 = _9216;\n    }\n    float _9237;\n    if ((j == 1) || (j == 2))\n    {\n        _9237 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9246;\n        if ((j == 5) || (j == 6))\n        {\n            _9246 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9246 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9237 = _9246;\n    }\n    return (pc + (ex * _9206)) + (ey * _9237);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8854 = dot(a, a);\n    float _8858 = dot(b, b);\n    if ((_8854 < 1.0000000195414813782625560981111e-24f) || (_8858 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8872 = a * rsqrt(_8854);\n    float3 _8877 = b * rsqrt(_8858);\n    float _8881 = dot(_8872, _8877);\n    float _8884 = abs(_8881);\n    float g = (((((((((((0.0416471660137176513671875f * _8884) - 0.1924748718738555908203125f) * _8884) + 0.4179156124591827392578125f) * _8884) - 0.616057217121124267578125f) * _8884) + 0.777722418308258056640625f) * _8884) - 0.999542415142059326171875f) * _8884) + 1.570791721343994140625f;\n    if (_8881 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8881 * _8881), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8872, _8877) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8941 = a.z > 0.0f;\n    bool _8945 = b.z > 0.0f;\n    if (_8941 && _8945)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8941 != _8945)\n        {\n            float3 _8980 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8980.z = 0.0f;\n            if (_8941)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8980;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8980;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8980;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8980;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9029 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9055 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9081 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9107 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9029;\n    float3 param_1 = _9055;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9055;\n    float3 param_7 = _9081;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9081;\n    float3 param_13 = _9107;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9107;\n    float3 param_19 = _9029;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9275 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9293;\n    for (int k = 0; k < (2 * _9275); k++)\n    {\n        bool _9290 = k >= _9275;\n        if (_9290)\n        {\n            _9293 = k - _9275;\n        }\n        else\n        {\n            _9293 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9275 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9339 = 2 * _9293;\n            int param_4 = _9339 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9339 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9339 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9376 = _9290.xxxx;\n        float4 param_16 = float4(_9376.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9376.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9376.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9376.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9387 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9290)\n        {\n            float2 _14510 = sum;\n            _14510.y = _14510.y + _9387;\n            sum = _14510;\n        }\n        else\n        {\n            float2 _14513 = sum;\n            _14513.x = _14513.x + _9387;\n            sum = _14513;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9411 = fa_light_base(param);\n    int param_1 = _9411;\n    int param_2 = _9411 + 1;\n    int param_3 = _9411 + 2;\n    int param_4 = _9411 + 4;\n    float4 _9433 = fa_light_texel(param_4);\n    int param_5 = _9411 + 5;\n    float4 _9438 = fa_light_texel(param_5);\n    int param_6 = _9411 + 6;\n    float4 _9443 = fa_light_texel(param_6);\n    float _9444 = _9443.w;\n    float3 _9449 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9451 = _9444 < 1.5f;\n    bool _9458;\n    if (_9451)\n    {\n        _9458 = dot(normalize(fa_light_texel(param_3).xyz), _9449) >= 0.0f;\n    }\n    else\n    {\n        _9458 = _9451;\n    }\n    if (_9458)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9467 = (_9444 > 0.5f) && _9451;\n    float _9471 = _9467 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9474 = _9433.xyz;\n    float _9476 = _9433.w;\n    float3 _9482 = _9438.xyz;\n    float _9484 = _9438.w;\n    float3 up = _9482 * (_9484 * _9471);\n    float _9490;\n    if (_9467)\n    {\n        _9490 = (3.1415927410125732421875f * _9476) * _9476;\n    }\n    else\n    {\n        _9490 = (4.0f * _9476) * _9484;\n    }\n    if (_9444 > 1.5f)\n    {\n        float3 _9516 = cross(_9474, -_9449);\n        float3 perp = _9516;\n        float _9520 = dot(_9516, _9516);\n        float3 _9523;\n        if (_9520 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9523 = perp * rsqrt(_9520);\n        }\n        else\n        {\n            _9523 = _9482;\n        }\n        perp = _9523;\n        up = _9523 * _9484;\n    }\n    float _9544 = max(_9490, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9554 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9554;\n    float3 param_10 = n;\n    float3 param_11 = _9449;\n    float3 param_12 = _9554;\n    float3 param_13 = n;\n    float3 param_14 = _9474 * (_9476 * _9471);\n    float3 param_15 = _9554;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9585 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9585;\n    float2 param_21 = _9585 + float2(64.0f, 0.0f);\n    float4 _9595 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9444;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9607 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9607.x) + (((f0 * _9595.x) + ((f90.xxx - f0) * _9595.y)) * _9607.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9449, _9449)) + _9544) / _9544) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7280 = 1.0f / alpha;\n    return ((2.0f + _7280) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7280)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7315 = max(dot(L.nc, l), 0.0f);\n    float _7321 = max(dot(L.nc, h), 0.0f);\n    float _7330 = ((_7321 * _7321) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7330) * _7330)) * (0.5f / max(lerp((2.0f * _7315) * L.coat_ndv, _7315 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7315)) * _7315;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9644;\n    if (L.sheen_on)\n    {\n        _9644 = L.sheen_scale;\n    }\n    else\n    {\n        _9644 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9644);\n    float3 _9657 = normalize(l + v);\n    int param = li;\n    float3 _9668 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9677 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9657), 0.0f);\n        float param_3 = _9677;\n        float param_4 = ndv;\n        result += ((L.sheen * _9668) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9677)) * _9677) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9657;\n        float param_8 = max(dot(v, _9657), 0.0f);\n        result += (_9668 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7183 = tdh / at;\n    float _7187 = bdh / ab;\n    float _7199 = ((_7183 * _7183) + (_7187 * _7187)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7199) * _7199);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7383 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7387 = max(_7383 * 0.25f, 1.0f);\n    float _7409 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7413 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7409) * pow(sqrt(max(1.0f - (_7409 * _7409), 0.0f)), _7383)) * (_7383 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7413) * pow(sqrt(max(1.0f - (_7413 * _7413), 0.0f)), _7387)) * (_7387 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7460 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7473 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7539 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7539) * _7539);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7473 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7460);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7473;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7473 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7460, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7460));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6447 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6450 = _6447.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6450 * _6450, exp2((-9.27999973297119140625f) * ndv)) * _6450) + _6447.y)) + _6447.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5882 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5889 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5896 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5902 = dot(bx.xyz, d);\n    float _5906 = dot(by.xyz, d);\n    float _5910 = dot(bz.xyz, d);\n    float _5916;\n    if (_5902 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5916 = (1.0f - _5882) / _5902;\n    }\n    else\n    {\n        float _5930;\n        if (_5902 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5930 = ((-1.0f) - _5882) / _5902;\n        }\n        else\n        {\n            _5930 = 1000000015047466219876688855040.0f;\n        }\n        _5916 = _5930;\n    }\n    float tx = _5916;\n    float _5947;\n    if (_5906 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5947 = (1.0f - _5889) / _5906;\n    }\n    else\n    {\n        float _5960;\n        if (_5906 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5960 = ((-1.0f) - _5889) / _5906;\n        }\n        else\n        {\n            _5960 = 1000000015047466219876688855040.0f;\n        }\n        _5947 = _5960;\n    }\n    float ty = _5947;\n    float _5976;\n    if (_5910 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5976 = (1.0f - _5896) / _5910;\n    }\n    else\n    {\n        float _5989;\n        if (_5910 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5989 = ((-1.0f) - _5896) / _5910;\n        }\n        else\n        {\n            _5989 = 1000000015047466219876688855040.0f;\n        }\n        _5976 = _5989;\n    }\n    float _6001 = tx;\n    float _6004 = (_6001 > 0.0f) ? _6001 : 1000000015047466219876688855040.0f;\n    tx = _6004;\n    float _6005 = ty;\n    float _6008 = (_6005 > 0.0f) ? _6005 : 1000000015047466219876688855040.0f;\n    ty = _6008;\n    float _6018 = min(_6004, min(_6008, (_5976 > 0.0f) ? _5976 : 1000000015047466219876688855040.0f));\n    if (_6018 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6034 = (fa_world_pos + (d * _6018)) - posw.xyz;\n    float3 _6039;\n    if (dot(_6034, _6034) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6039 = normalize(_6034);\n    }\n    else\n    {\n        _6039 = d;\n    }\n    return _6039;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5715;\n    if (lv == 0)\n    {\n        _5715 = 0.0f;\n    }\n    else\n    {\n        _5715 = res + 2.0f;\n    }\n    float _5725;\n    if (lv == 0)\n    {\n        _5725 = 0.0f;\n    }\n    else\n    {\n        _5725 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5715, _5725)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5771;\n    if (res > 64.5f)\n    {\n        _5771 = 5.0f;\n    }\n    else\n    {\n        _5771 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5786 = clamp(rough, 0.0f, 1.0f) * (_5771 - 1.0f);\n    int _5793 = int(min(floor(_5786), _5771 - 2.0f));\n    float _5798 = _5786 - float(_5793);\n    float3 param = d;\n    float2 _5802 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5793;\n    float2 param_4 = _5802;\n    float3 _5812 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5798 < 0.00200000009499490261077880859375f)\n    {\n        return _5812;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5793 + 1;\n    float2 param_8 = _5802;\n    return lerp(_5812, fa_probe_level(param_5, param_6, param_7, param_8), _5798.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6065 = (1.0f - _884_fa_rpa_tile.w) - _884_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6069 = _6065 > 0.0005000000237487256526947021484375f;\n    bool _6075;\n    if (_6069)\n    {\n        _6075 = _884_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6075 = _6069;\n    }\n    if (_6075)\n    {\n        float _6081 = rough * rough;\n        float _6110 = 0.60000002384185791015625f * _6081;\n        outc = lerp(lerp(_884_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_884_fa_env_horizon.xyz, _884_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6081)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6110, 0.0500000007450580596923828125f + _6110, d.y).xxx), ((_884_fa_env_sky.xyz + _884_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6081 * 0.60000002384185791015625f).xxx) * _6065;\n    }\n    float4 _6174;\n    float4 _6195;\n    float4 _6209;\n    float4 _6223;\n    float4 _6237;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _884_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6065;\n        bool _6164;\n        if (_6069)\n        {\n            _6164 = _884_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6164 = _6069;\n        }\n        bool run = _6164;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6174 = _884_fa_rpa_tile;\n            }\n            else\n            {\n                _6174 = _884_fa_rpb_tile;\n            }\n            origin = _6174.xy;\n            res = _6174.z;\n            wgt = _6174.w;\n            run = _6174.w > 0.0f;\n            if (t == 1)\n            {\n                _6195 = _884_fa_rpa_pos;\n            }\n            else\n            {\n                _6195 = _884_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6209 = _884_fa_rpa_bx;\n            }\n            else\n            {\n                _6209 = _884_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6223 = _884_fa_rpa_by;\n            }\n            else\n            {\n                _6223 = _884_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6237 = _884_fa_rpa_bz;\n            }\n            else\n            {\n                _6237 = _884_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6195;\n                float4 param_2 = _6209;\n                float4 param_3 = _6223;\n                float4 param_4 = _6237;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7003 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7003, _7003) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7003), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7031;\n            if (L.aniso >= 0.0f)\n            {\n                _7031 = L.b;\n            }\n            else\n            {\n                _7031 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7031, v), _7031), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7062 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7062.x) + (L.f90.xxx * _7062.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7132 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7132.x) + _7132.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _12483 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_12483 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _12483);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_884_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_884_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7999 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8003 = fa_xm_origin(param_1);\n    float2 _8009 = (uv * _7999) - 0.5f.xx;\n    float2 _8012 = frac(_8009);\n    float2 _8015 = floor(_8009);\n    float2 param_2 = _7999;\n    float2 param_3 = _8003;\n    float2 param_4 = _8015;\n    float2 param_5 = _7999;\n    float2 param_6 = _8003;\n    float2 param_7 = _8015 + float2(1.0f, 0.0f);\n    float2 param_8 = _7999;\n    float2 param_9 = _8003;\n    float2 param_10 = _8015 + float2(0.0f, 1.0f);\n    float2 param_11 = _7999;\n    float2 param_12 = _8003;\n    float2 param_13 = _8015 + 1.0f.xx;\n    float3 _8057 = _8012.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8057), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8057), _8012.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8076 = max(_884_fa_tr_b.w - 1.0f, 0.0f);\n    float _8080 = clamp(lod, 0.0f, _8076);\n    int _8084 = int(floor(_8080));\n    int param = _8084;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8094 = float(_8084);\n    float _8095 = _8080 - _8094;\n    bool _8097 = _8095 > 0.001000000047497451305389404296875f;\n    bool _8104;\n    if (_8097)\n    {\n        _8104 = _8094 < _8076;\n    }\n    else\n    {\n        _8104 = _8097;\n    }\n    if (_8104)\n    {\n        int param_2 = _8084 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8095.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8130 = fa_env_brdf(param, param_1);\n    float3 _8154 = ((1.0f.xxx - clamp((f0 * _8130.x) + (f90.xxx * _8130.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8154;\n    float _8160 = max(s.thickness, 0.0f);\n    bool _8165 = _8160 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8165)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8160);\n    }\n    bool _8190 = _884_fa_tr_a.w > 1.5f;\n    bool _8196;\n    if (_8190)\n    {\n        _8196 = _884_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8196 = _8190;\n    }\n    bool _8203;\n    if (!_8196)\n    {\n        _8203 = _884_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8203 = _8196;\n    }\n    if (_8203)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8218 = float4(fa_world_pos, 1.0f);\n    float _8223 = dot(_884_fa_ct_vpw, _8218);\n    float2 uv0 = 0.5f.xx;\n    if (_8223 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8241 = float2(dot(_884_fa_ct_vpx, _8218), dot(_884_fa_ct_vpy, _8218)) / _8223.xx;\n        float _8249;\n        if (_884_fa_ct_a.y > 0.5f)\n        {\n            _8249 = (_8241.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8249 = 0.5f - (_8241.y * 0.5f);\n        }\n        uv0 = float2((_8241.x * 0.5f) + 0.5f, _8249);\n    }\n    if (_884_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8270 = fa_xm_size(param_2);\n        float2 _8278 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8270);\n        if (fa_screen_tex.Load(int3(int2(_8278), 0)).w > 0.5f)\n        {\n            int _8298 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8321 = abs(dx) > _8298;\n                    bool _8329;\n                    if (!_8321)\n                    {\n                        _8329 = abs(dy) > _8298;\n                    }\n                    else\n                    {\n                        _8329 = _8321;\n                    }\n                    if (_8329)\n                    {\n                        continue;\n                    }\n                    float4 _8350 = fa_screen_tex.Load(int3(int2(clamp(_8278 + float2(float(dx), float(dy)), 0.0f.xx, _8270 - 1.0f.xx)), 0));\n                    if (_8350.w > 0.5f)\n                    {\n                        acc += _8350.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8154 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8165)\n    {\n        float4 _8398 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8160), 1.0f);\n        float _8403 = dot(_884_fa_ct_vpw, _8398);\n        uv = 0.5f.xx;\n        if (_8403 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8420 = float2(dot(_884_fa_ct_vpx, _8398), dot(_884_fa_ct_vpy, _8398)) / _8403.xx;\n            float _8428;\n            if (_884_fa_ct_a.y > 0.5f)\n            {\n                _8428 = (_8420.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8428 = 0.5f - (_8420.y * 0.5f);\n            }\n            uv = float2((_8420.x * 0.5f) + 0.5f, _8428);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_884_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2581_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2581_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4865 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4868;\n            if (_4865 == 0)\n            {\n                _4868 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4876;\n                if (_4865 == 1)\n                {\n                    _4876 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4884;\n                    if (_4865 == 2)\n                    {\n                        _4884 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4892;\n                        if (_4865 == 3)\n                        {\n                            _4892 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4902 = (_4865 == 4).xxx;\n                            _4892 = float3(_4902.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4902.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4902.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4884 = _4892;\n                    }\n                    _4876 = _4884;\n                }\n                _4868 = _4876;\n            }\n            paint = lerp(_4868, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4924 = int(_2581_fa_shadow_cfg.x + 0.5f);\n    float _4934 = dot(world - _2581_fa_shadow_eye.xyz, _2581_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4937 = _4924 > 0;\n    bool _4946;\n    if (_4937)\n    {\n        int param = _4924 - 1;\n        _4946 = _4934 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4946 = _4937;\n    }\n    if (_4946)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4950 = _4924 > 1;\n        bool _4957;\n        if (_4950)\n        {\n            _4957 = _4934 > _2581_fa_shadow_split.x;\n        }\n        else\n        {\n            _4957 = _4950;\n        }\n        if (_4957)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4961 = _4924 > 2;\n        bool _4968;\n        if (_4961)\n        {\n            _4968 = _4934 > _2581_fa_shadow_split.y;\n        }\n        else\n        {\n            _4968 = _4961;\n        }\n        if (_4968)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4972 = _4924 > 3;\n        bool _4979;\n        if (_4972)\n        {\n            _4979 = _4934 > _2581_fa_shadow_split.z;\n        }\n        else\n        {\n            _4979 = _4972;\n        }\n        if (_4979)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_884_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _12535 = int(fa_pv_info.x + 0.5f);\n    float3 _12539;\n    if (_12535 == 0)\n    {\n        _12539 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _12546;\n        if (_12535 == 1)\n        {\n            _12546 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _12556 = (_12535 == 2).xxx;\n            _12546 = float3(_12556.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _12556.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _12556.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _12539 = _12546;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _12539 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9807 = int2(frag) & int2(3, 3);\n    int _9810 = _9807.x;\n    int _9813 = _9807.y;\n    int _9814 = _9813 & 1;\n    int _9827 = _9813 >> 1;\n    return (float((4 * ((2 * ((_9810 & 1) ^ _9814)) + _9814)) + ((2 * ((_9810 >> 1) ^ _9827)) + _9827)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9850 = _884_fa_retro.z > 0.5f;\n    if (_9850)\n    {\n        float3 param = c;\n        float3 _9855 = fa_linear_to_srgb(param);\n        c = _9855;\n    }\n    float _9860 = exp2(_884_fa_retro.x) - 1.0f;\n    float _9865;\n    if (_884_fa_retro.y > 0.5f)\n    {\n        float _9875;\n        if (gl_FragCoord.x >= _884_fa_stereo_px.x)\n        {\n            _9875 = _884_fa_stereo_px.x;\n        }\n        else\n        {\n            _9875 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9875, 0.0f);\n        _9865 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9865 = 0.5f;\n    }\n    c = floor((c * _9860) + _9865.xxx) / _9860.xxx;\n    if (_9850)\n    {\n        float3 param_2 = c;\n        float3 _9905 = fa_srgb_to_linear(param_2);\n        c = _9905;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13707 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13707 = -_13707;\n    }\n    float2 param = fa_uv;\n    float2 _12788 = fa_retro_uv(param);\n    bool _12795 = _884_fa_stereo_px.x > 0.0f;\n    bool _12803;\n    if (_12795)\n    {\n        _12803 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _12803 = _12795;\n    }\n    float4 _12804;\n    if (_12803)\n    {\n        _12804 = _884_fa_camera_pos_r;\n    }\n    else\n    {\n        _12804 = _884_fa_camera_pos;\n    }\n    float3 _12816 = normalize(_12804.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13720 = { fa_world_pos, _13707, fa_world_tangent, _12788, fa_vertex_color, _12816, gl_FrontFacing };\n    SurfaceInput param_2 = _13720;\n    Surface _12824 = fa_standard_surface(param_2);\n    float3 _13738 = _12824.albedo;\n    float _13739 = _12824.alpha;\n    float3 _13740 = _12824.normal;\n    float _13741 = _12824.metallic;\n    float _13742 = _12824.roughness;\n    float _13743 = _12824.occlusion;\n    float3 _13744 = _12824.emission;\n    float _13745 = _12824.clearcoat;\n    float _13746 = _12824.clearcoat_roughness;\n    float3 _13747 = _12824.sheen_color;\n    float _13748 = _12824.sheen_roughness;\n    float _13749 = _12824.anisotropy;\n    float _13750 = _12824.anisotropy_rotation;\n    float _13751 = _12824.specular;\n    float _13752 = _12824.ior;\n    float3 _13753 = _12824.specular_color;\n    float _13754 = _12824.transmission;\n    float _13755 = _12824.thickness;\n    float3 _13756 = _12824.attenuation_color;\n    float _13757 = _12824.attenuation_distance;\n    float _13758 = _12824.hair;\n    float _13759 = _12824.hair_shift;\n    float _13760 = _12824.hair_secondary_shift;\n    float3 _13761 = _12824.hair_secondary_color;\n    float _13762 = _12824.hair_wrap;\n    float2 _13763 = _12824.hair_flow;\n    SurfaceInput _13728 = { fa_world_pos, _13707, fa_world_tangent, _12788, fa_vertex_color, _12816, gl_FrontFacing };\n    SurfaceInput param_3 = _13728;\n    Surface param_4 = _12824;\n    surface(param_3, param_4);\n    _13738 = param_4.albedo;\n    _13739 = param_4.alpha;\n    _13740 = param_4.normal;\n    _13741 = param_4.metallic;\n    _13742 = param_4.roughness;\n    _13743 = param_4.occlusion;\n    _13744 = param_4.emission;\n    _13745 = param_4.clearcoat;\n    _13746 = param_4.clearcoat_roughness;\n    _13747 = param_4.sheen_color;\n    _13748 = param_4.sheen_roughness;\n    _13749 = param_4.anisotropy;\n    _13750 = param_4.anisotropy_rotation;\n    _13751 = param_4.specular;\n    _13752 = param_4.ior;\n    _13753 = param_4.specular_color;\n    _13754 = param_4.transmission;\n    _13755 = param_4.thickness;\n    _13756 = param_4.attenuation_color;\n    _13757 = param_4.attenuation_distance;\n    _13758 = param_4.hair;\n    _13759 = param_4.hair_shift;\n    _13760 = param_4.hair_secondary_shift;\n    _13761 = param_4.hair_secondary_color;\n    _13762 = param_4.hair_wrap;\n    _13763 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13707;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13738 = param_7;\n    _13740 = param_8;\n    if (_884_fa_emissive.w < 0.5f)\n    {\n        Surface _13869 = { _13738, _13739, _13740, _13741, _13742, _13743, _13744, _13745, _13746, _13747, _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759, _13760, _13761, _13762, _13763 };\n        Surface param_9 = _13869;\n        float3 param_10 = _13707;\n        fa_apply_weather(param_9, param_10);\n        _13738 = param_9.albedo;\n        _13739 = param_9.alpha;\n        _13740 = param_9.normal;\n        _13741 = param_9.metallic;\n        _13742 = param_9.roughness;\n        _13743 = param_9.occlusion;\n        _13744 = param_9.emission;\n        _13745 = param_9.clearcoat;\n        _13746 = param_9.clearcoat_roughness;\n        _13747 = param_9.sheen_color;\n        _13748 = param_9.sheen_roughness;\n        _13749 = param_9.anisotropy;\n        _13750 = param_9.anisotropy_rotation;\n        _13751 = param_9.specular;\n        _13752 = param_9.ior;\n        _13753 = param_9.specular_color;\n        _13754 = param_9.transmission;\n        _13755 = param_9.thickness;\n        _13756 = param_9.attenuation_color;\n        _13757 = param_9.attenuation_distance;\n        _13758 = param_9.hair;\n        _13759 = param_9.hair_shift;\n        _13760 = param_9.hair_secondary_shift;\n        _13761 = param_9.hair_secondary_color;\n        _13762 = param_9.hair_wrap;\n        _13763 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_884_fa_emissive.w > 0.5f)\n    {\n        result = _13738;\n    }\n    else\n    {\n        float3 _12876 = normalize(_13740);\n        bool _12882 = _884_fa_gi_px.z > 0.5f;\n        bool _12888;\n        if (_12882)\n        {\n            _12888 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _12888 = _12882;\n        }\n        if (_12888)\n        {\n            float3 param_11 = _12876;\n            float3 param_12 = _12816;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _12899 = clamp(_13741, 0.0f, 1.0f);\n        float _12903 = clamp(_13742, 0.0500000007450580596923828125f, 1.0f);\n        float _12907 = _12903 * _12903;\n        float _12911 = _12907 * _12907;\n        float _12916 = max(dot(_12876, _12816), 9.9999997473787516355514526367188e-05f);\n        float _12922 = 1.0f - _12899;\n        float _12923 = clamp(_13754, 0.0f, 1.0f) * _12922;\n        float3 _12932 = (_13738 * _12922) * (1.0f - _12923);\n        float3 _12939 = lerp(0.039999999105930328369140625f.xxx, _13738, _12899.xxx);\n        float3 f0 = _12939;\n        SurfaceInput _13736 = { fa_world_pos, _13707, fa_world_tangent, _12788, fa_vertex_color, _12816, gl_FrontFacing };\n        SurfaceInput param_13 = _13736;\n        Surface _13922 = { _13738, _13739, _13740, _13741, _13742, _13743, _13744, _13745, _13746, _13747, _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759, _13760, _13761, _13762, _13763 };\n        Surface param_14 = _13922;\n        float3 param_15 = _12876;\n        float3 param_16 = _12816;\n        float param_17 = _12899;\n        float param_18 = _12903;\n        float3 param_19 = _12939;\n        FaLayers _12955 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _12876;\n        float3 lit = (fa_indirect_diffuse(param_20) * _12932) * _13743;\n        if (_12955.on)\n        {\n            lit *= _12955.base_scale;\n        }\n        int _12977 = fa_cl_ndir + fa_cl_local;\n        float3 _13030;\n        float _13101;\n        for (int ln = 0; ln < _12977; ln++)\n        {\n            int param_21 = ln;\n            int _12990 = fa_cl_light(param_21);\n            int param_22 = _12990;\n            if (fa_baked_keep(param_22) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _13707;\n            bool _13003 = _884_fa_leaf_a.x > 0.0f;\n            bool _13010;\n            if (_13003)\n            {\n                int param_23 = _12990;\n                _13010 = fa_light_type(param_23) < 2.5f;\n            }\n            else\n            {\n                _13010 = _13003;\n            }\n            if (_13010)\n            {\n                int param_24 = _12990;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _13707;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _13029;\n            if (_12955.on)\n            {\n                _13029 = _12955.coat > 0.0f;\n            }\n            else\n            {\n                _13029 = _12955.on;\n            }\n            if (_13029)\n            {\n                _13030 = _12955.nc;\n            }\n            else\n            {\n                _13030 = _12876;\n            }\n            bool _13050;\n            if (!_13003)\n            {\n                _13050 = _12955.on && _12955.hair_on;\n            }\n            else\n            {\n                _13050 = _13003;\n            }\n            int param_27 = _12990;\n            float3 param_28 = fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _12876;\n            float3 param_31 = _13030;\n            bool param_32 = _13050;\n            LightSample _13065 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _13072 = dot(_12876, _13065.direction);\n            float _13073 = max(_13072, 0.0f);\n            float _13079 = _13065.attenuation * _13065.shadow;\n            float3 _13084 = normalize(_13065.direction + _12816);\n            float _13089 = max(dot(_12876, _13084), 0.0f);\n            float _13094 = max(dot(_12816, _13084), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_12955.on)\n                {\n                    _13101 = _12955.f90;\n                }\n                else\n                {\n                    _13101 = 1.0f;\n                }\n                int param_33 = _12990;\n                float3 param_34 = fa_world_pos;\n                float3 param_35 = _12876;\n                float3 param_36 = _12816;\n                float3 param_37 = _12932;\n                float3 param_38 = f0;\n                float param_39 = _13101;\n                float param_40 = _12903;\n                float param_41 = _12916;\n                float param_42 = _13079;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_12955.on)\n                {\n                    FaLayers param_43 = _12955;\n                    float3 param_44 = area;\n                    int param_45 = _12990;\n                    float3 param_46 = _12876;\n                    float3 param_47 = _12816;\n                    float3 param_48 = _13065.direction;\n                    float param_49 = _12916;\n                    float param_50 = _13079;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12955.on)\n                {\n                    FaLayers param_51 = _12955;\n                    float3 param_52 = _12932;\n                    float3 param_53 = f0;\n                    float3 param_54 = _12876;\n                    float3 param_55 = _12816;\n                    float3 param_56 = _13065.direction;\n                    float3 param_57 = _13084;\n                    float param_58 = _13073;\n                    float param_59 = _12916;\n                    float param_60 = _13089;\n                    float param_61 = _13094;\n                    float param_62 = _12907;\n                    float param_63 = _12911;\n                    int param_64 = _12990;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _13079));\n                }\n                else\n                {\n                    float _13203 = ((_13089 * _13089) * (_12911 - 1.0f)) + 1.0f;\n                    int param_65 = _12990;\n                    lit += (((_12932 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13094, 5.0f))) * (((_12911 / ((3.1415927410125732421875f * _13203) * _13203)) * (0.5f / max(lerp((2.0f * _13073) * _12916, _13073 + _12916, _12907), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13073))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_13073 * _13079));\n                }\n            }\n            if (_13003 && (!fa_light_is_area))\n            {\n                float _13271 = clamp(-_13072, 0.0f, 1.0f);\n                if (_13271 > 0.0f)\n                {\n                    int param_66 = _12990;\n                    lit += (((_12932 * _884_fa_leaf_b.xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_13079 * _13271) * pow(clamp(dot(_12816, -_13065.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _884_fa_leaf_a.y)) * _884_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_67 = _12955;\n        float3 param_68 = _12876;\n        float3 param_69 = _12816;\n        float3 param_70 = f0;\n        float param_71 = _12903;\n        float param_72 = _13743;\n        float3 param_73 = _12876;\n        float param_74 = _12903;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72) * fa_pv_reflect(param_73, param_74));\n        if (_12923 > 0.0f)\n        {\n            float _13338;\n            if (_12955.on)\n            {\n                _13338 = _12955.f90;\n            }\n            else\n            {\n                _13338 = 1.0f;\n            }\n            float _13346;\n            if (_12955.on)\n            {\n                _13346 = _12955.base_scale;\n            }\n            else\n            {\n                _13346 = 1.0f;\n            }\n            Surface _13949 = { _13738, _13739, _13740, _13741, _13742, _13743, _13744, _13745, _13746, _13747, _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759, _13760, _13761, _13762, _13763 };\n            Surface param_75 = _13949;\n            float3 param_76 = _12876;\n            float3 param_77 = _12816;\n            float param_78 = _12903;\n            float3 param_79 = f0;\n            float param_80 = _13338;\n            float param_81 = _13346;\n            float param_82 = _12923;\n            float param_83 = fa_tr_blend;\n            float3 _13370 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _13370;\n        }\n        result = lit;\n    }\n    float3 _13377 = result;\n    float3 _13378 = _13377 + _13744;\n    result = _13378;\n    float3 param_84 = _13378;\n    float3 param_85 = fa_world_pos;\n    float3 _13384 = fa_shadow_debug(param_84, param_85);\n    result = _13384;\n    float3 param_86 = _13384;\n    result = fa_pv_debug(param_86);\n    bool _13390 = _884_fa_fog.w > 0.0f;\n    bool _13397;\n    if (!_13390)\n    {\n        _13397 = _884_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13397 = _13390;\n    }\n    if (_13397)\n    {\n        bool _13413;\n        if (_12795)\n        {\n            _13413 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n        }\n        else\n        {\n            _13413 = _12795;\n        }\n        float4 _13414;\n        if (_13413)\n        {\n            _13414 = _884_fa_camera_pos_r;\n        }\n        else\n        {\n            _13414 = _884_fa_camera_pos;\n        }\n        float3 _13424 = fa_world_pos - _13414.xyz;\n        float _13430 = dot(_13424, _884_fa_fog_c.xyz);\n        bool _13434 = _884_fa_fog_c.w > 0.5f;\n        float _13435;\n        if (_13434)\n        {\n            _13435 = _13430;\n        }\n        else\n        {\n            _13435 = length(_13424);\n        }\n        float _13447 = _13435 - _884_fa_fog_b.x;\n        if (_13447 > 0.0f)\n        {\n            float _13456 = _884_fa_fog.w * _13447;\n            float tau = _13456 * _13456;\n            if (_884_fa_fog_b.y > 0.0f)\n            {\n                float _13472;\n                if (_13434)\n                {\n                    _13472 = fa_world_pos.y - (_884_fa_fog_c.y * _13430);\n                }\n                else\n                {\n                    bool _13492;\n                    if (_12795)\n                    {\n                        _13492 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13492 = _12795;\n                    }\n                    float4 _13493;\n                    if (_13492)\n                    {\n                        _13493 = _884_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13493 = _884_fa_camera_pos;\n                    }\n                    _13472 = _13493.y;\n                }\n                float _13512 = lerp(_13472, fa_world_pos.y, clamp(_884_fa_fog_b.x / _13435, 0.0f, 1.0f));\n                float _13516 = fa_world_pos.y - _13512;\n                float _13521 = _13512 - _884_fa_fog_b.z;\n                float _13526 = fa_world_pos.y - _884_fa_fog_b.z;\n                bool _13529 = _13521 <= 0.0f;\n                bool _13530 = !_13529;\n                bool _13536;\n                if (_13530)\n                {\n                    _13536 = _884_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13536 = _13529;\n                }\n                float _13537;\n                if (_13536)\n                {\n                    _13537 = _884_fa_fog_b.y;\n                }\n                else\n                {\n                    _13537 = _884_fa_fog_b.y * exp(-min(_884_fa_fog_b.w * _13521, 80.0f));\n                }\n                bool _13564;\n                if (_13530)\n                {\n                    _13564 = _884_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13564 = _13529;\n                }\n                float _13565;\n                if (_13564)\n                {\n                    _13565 = _884_fa_fog_b.y * _13521;\n                }\n                else\n                {\n                    _13565 = (_884_fa_fog_b.y * (1.0f - exp(-min(_884_fa_fog_b.w * _13521, 80.0f)))) / _884_fa_fog_b.w;\n                }\n                bool _13590 = _13526 <= 0.0f;\n                bool _13597;\n                if (!_13590)\n                {\n                    _13597 = _884_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13597 = _13590;\n                }\n                float _13598;\n                if (_13597)\n                {\n                    _13598 = _884_fa_fog_b.y * _13526;\n                }\n                else\n                {\n                    _13598 = (_884_fa_fog_b.y * (1.0f - exp(-min(_884_fa_fog_b.w * _13526, 80.0f)))) / _884_fa_fog_b.w;\n                }\n                float _13625;\n                if (abs(_13516) < 0.001000000047497451305389404296875f)\n                {\n                    _13625 = _13537;\n                }\n                else\n                {\n                    _13625 = (_13598 - _13565) / _13516;\n                }\n                tau += (_13447 * max(_13625, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_884_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13435 - _884_fa_retro_b.x) / max(_884_fa_retro_b.y - _884_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _884_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13678 = 1.0f - fa_tr_blend;\n        result /= _13678.xxx;\n        _13739 *= _13678;\n    }\n    if (_884_fa_retro.x > 0.0f)\n    {\n        float3 param_87 = result;\n        float3 _13695 = fa_retro_depth(param_87);\n        result = _13695;\n    }\n    fa_frag_color = float4(result, _13739);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_884",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _143_fa_camera_pos : packoffset(c0);\n    float4 _143_fa_ambient : packoffset(c1);\n    float4 _143_fa_base_color : packoffset(c2);\n    float4 _143_fa_emissive : packoffset(c3);\n    float4 _143_fa_model_emissive : packoffset(c4);\n    float4 _143_fa_pbr : packoffset(c5);\n    float4 _143_fa_maps : packoffset(c6);\n    float4 _143_fa_fog : packoffset(c7);\n    float4 _143_fa_fog_b : packoffset(c8);\n    float4 _143_fa_fog_c : packoffset(c9);\n    float4 _143_fa_counts : packoffset(c10);\n    float4 _143_fa_env_sky : packoffset(c11);\n    float4 _143_fa_env_horizon : packoffset(c12);\n    float4 _143_fa_time : packoffset(c13);\n    float4 _143_fa_cl_vpx : packoffset(c14);\n    float4 _143_fa_cl_vpy : packoffset(c15);\n    float4 _143_fa_cl_vpw : packoffset(c16);\n    float4 _143_fa_cl_fwd : packoffset(c17);\n    float4 _143_fa_cl_grid : packoffset(c18);\n    float4 _143_fa_cl_info : packoffset(c19);\n    float4 _143_fa_layers_a : packoffset(c20);\n    float4 _143_fa_layers_b : packoffset(c21);\n    float4 _143_fa_layers_c : packoffset(c22);\n    float4 _143_fa_layers_d : packoffset(c23);\n    float4 _143_fa_ct_a : packoffset(c24);\n    float4 _143_fa_ct_b : packoffset(c25);\n    float4 _143_fa_ct_vpx : packoffset(c26);\n    float4 _143_fa_ct_vpy : packoffset(c27);\n    float4 _143_fa_ct_vpw : packoffset(c28);\n    float4 _143_fa_ct_fwd : packoffset(c29);\n    float4 _143_fa_tr_a : packoffset(c30);\n    float4 _143_fa_tr_b : packoffset(c31);\n    float4 _143_fa_probe_sh[9] : packoffset(c32);\n    float4 _143_fa_atlas : packoffset(c41);\n    float4 _143_fa_rpa_tile : packoffset(c42);\n    float4 _143_fa_rpa_pos : packoffset(c43);\n    float4 _143_fa_rpa_bx : packoffset(c44);\n    float4 _143_fa_rpa_by : packoffset(c45);\n    float4 _143_fa_rpa_bz : packoffset(c46);\n    float4 _143_fa_rpb_tile : packoffset(c47);\n    float4 _143_fa_rpb_pos : packoffset(c48);\n    float4 _143_fa_rpb_bx : packoffset(c49);\n    float4 _143_fa_rpb_by : packoffset(c50);\n    float4 _143_fa_rpb_bz : packoffset(c51);\n    float4 _143_fa_gi : packoffset(c52);\n    float4 _143_fa_gi_px : packoffset(c53);\n    float4 _143_fa_retro : packoffset(c54);\n    float4 _143_fa_retro_b : packoffset(c55);\n    float4 _143_fa_layers_e : packoffset(c56);\n    float4 _143_fa_layers_f : packoffset(c57);\n    float4 _143_fa_leaf_a : packoffset(c58);\n    float4 _143_fa_leaf_b : packoffset(c59);\n    float4 _143_fa_weather : packoffset(c60);\n    float4 _143_fa_weather2 : packoffset(c61);\n    float4 _143_fa_weather3 : packoffset(c62);\n    float4 _143_fa_weather4 : packoffset(c63);\n    float4 _143_fa_camera_pos_r : packoffset(c64);\n    float4 _143_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _220;\n    if (_143_fa_retro_b.z > 0.5f)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _203 = fa_linear_to_srgb(param);\n        c = _203;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _212 = fa_srgb_to_linear(param_1);\n            c = _212;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _143_fa_env_horizon.w);\n    float param = _143_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _271 = fa_tex_fix(param_2, param_3);\n    float4 _982 = base_t;\n    _982.x = _271.x;\n    _982.y = _271.y;\n    _982.z = _271.z;\n    base_t = _982;\n    float4 _287 = (_982 * _143_fa_base_color) * i.vertex_color;\n    float3 _925 = i.world_normal;\n    float2 _948 = 0.0f.xx;\n    if (_143_fa_maps.z > 0.5f)\n    {\n        float param_4 = _143_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _143_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _325 = fa_tex_fix(param_6, param_7);\n        float3 m = (_325 * 2.0f) - 1.0f.xxx;\n        bool _333 = _143_fa_layers_f.w > 0.5f;\n        bool _340;\n        if (_333)\n        {\n            _340 = _143_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _340 = _333;\n        }\n        if (_340)\n        {\n            _948 = m.xy;\n        }\n        else\n        {\n            float3 _349 = m;\n            float2 _351 = _349.xy * _143_fa_maps.x;\n            float3 _990 = _349;\n            _990.x = _351.x;\n            _990.y = _351.y;\n            m = _990;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _990;\n            _925 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _143_fa_env_horizon.w);\n    float param_10 = _143_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _382 = fa_tex_fix(param_12, param_13);\n    float4 _993 = mrt;\n    _993.x = _382.x;\n    _993.y = _382.y;\n    _993.z = _382.z;\n    mrt = _993;\n    float4 _414 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _143_fa_env_horizon.w);\n    float param_14 = _143_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _414.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _426 = fa_tex_fix(param_16, param_17);\n    float param_18 = _143_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _143_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _458 = fa_tex_fix(param_20, param_21);\n    float _930 = _143_fa_layers_a.x;\n    float _931 = _143_fa_layers_a.y;\n    float _934 = _143_fa_layers_a.z;\n    float _933 = _143_fa_layers_b.w;\n    float _936 = _143_fa_layers_c.x;\n    if (_143_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_143_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _930 *= _426.y;\n            _931 *= _426.z;\n            _933 *= _414.w;\n        }\n        if (_143_fa_layers_c.z > 1.5f)\n        {\n            _934 *= mrt.x;\n            _936 *= mrt.w;\n        }\n    }\n    Surface _975 = { _287.xyz, _287.w, _925, clamp(_143_fa_pbr.x * _382.z, 0.0f, 1.0f), clamp(_143_fa_pbr.y * _382.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_143_fa_maps.y * (_426.x - 1.0f)), _143_fa_emissive.xyz + (_143_fa_model_emissive.xyz * _458), _930, _931, _143_fa_layers_b.xyz, _933, _934, _143_fa_layers_a.w, _936, _143_fa_layers_c.y, _143_fa_layers_d.xyz, _143_fa_tr_a.x, _143_fa_tr_a.y, _143_fa_tr_b.xyz, _143_fa_tr_a.z, _143_fa_layers_e.x, _143_fa_layers_e.y, _143_fa_layers_e.z, _143_fa_layers_f.xyz, _143_fa_layers_e.w, _948 };\n    return _975;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo = (_143_fa_env_horizon.w * (-0.25f)).xxx;\n    s.alpha = 1.0f;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _796 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _796 = -_796;\n    }\n    float2 param = fa_uv;\n    float2 _628 = fa_retro_uv(param);\n    bool _636 = _143_fa_stereo_px.x > 0.0f;\n    bool _644;\n    if (_636)\n    {\n        _644 = gl_FragCoord.x >= _143_fa_stereo_px.x;\n    }\n    else\n    {\n        _644 = _636;\n    }\n    float4 _645;\n    if (_644)\n    {\n        _645 = _143_fa_camera_pos_r;\n    }\n    else\n    {\n        _645 = _143_fa_camera_pos;\n    }\n    float3 _658 = normalize(_645.xyz - fa_world_pos);\n    SurfaceInput _809 = { fa_world_pos, _796, fa_world_tangent, _628, fa_vertex_color, _658, gl_FrontFacing };\n    SurfaceInput param_1 = _809;\n    SurfaceInput _817 = { fa_world_pos, _796, fa_world_tangent, _628, fa_vertex_color, _658, gl_FrontFacing };\n    SurfaceInput param_2 = _817;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _673 = normalize(param_3.normal);\n    float3 _688 = normalize(float3(dot(fa_pre_r0, _673), dot(fa_pre_r1, _673), dot(fa_pre_r2, _673)));\n    float _700 = _688.z;\n    float2 e = _688.xy / ((abs(_688.x) + abs(_688.y)) + abs(_700)).xx;\n    if (_700 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _743 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _750;\n    if (_743)\n    {\n        _750 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _750 = _743;\n    }\n    if (_750)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_143",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_143",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_143",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_143",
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
