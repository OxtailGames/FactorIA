{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "17255c20d05f4c6c86153eb367504a5db811b03f6b1f83d61602e4592ec0f44a",
  "slang": "hlsl5",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5691[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _735_fa_camera_pos : packoffset(c0);\n    float4 _735_fa_ambient : packoffset(c1);\n    float4 _735_fa_base_color : packoffset(c2);\n    float4 _735_fa_emissive : packoffset(c3);\n    float4 _735_fa_model_emissive : packoffset(c4);\n    float4 _735_fa_pbr : packoffset(c5);\n    float4 _735_fa_maps : packoffset(c6);\n    float4 _735_fa_fog : packoffset(c7);\n    float4 _735_fa_fog_b : packoffset(c8);\n    float4 _735_fa_fog_c : packoffset(c9);\n    float4 _735_fa_counts : packoffset(c10);\n    float4 _735_fa_env_sky : packoffset(c11);\n    float4 _735_fa_env_horizon : packoffset(c12);\n    float4 _735_fa_time : packoffset(c13);\n    float4 _735_fa_cl_vpx : packoffset(c14);\n    float4 _735_fa_cl_vpy : packoffset(c15);\n    float4 _735_fa_cl_vpw : packoffset(c16);\n    float4 _735_fa_cl_fwd : packoffset(c17);\n    float4 _735_fa_cl_grid : packoffset(c18);\n    float4 _735_fa_cl_info : packoffset(c19);\n    float4 _735_fa_layers_a : packoffset(c20);\n    float4 _735_fa_layers_b : packoffset(c21);\n    float4 _735_fa_layers_c : packoffset(c22);\n    float4 _735_fa_layers_d : packoffset(c23);\n    float4 _735_fa_ct_a : packoffset(c24);\n    float4 _735_fa_ct_b : packoffset(c25);\n    float4 _735_fa_ct_vpx : packoffset(c26);\n    float4 _735_fa_ct_vpy : packoffset(c27);\n    float4 _735_fa_ct_vpw : packoffset(c28);\n    float4 _735_fa_ct_fwd : packoffset(c29);\n    float4 _735_fa_tr_a : packoffset(c30);\n    float4 _735_fa_tr_b : packoffset(c31);\n    float4 _735_fa_probe_sh[9] : packoffset(c32);\n    float4 _735_fa_atlas : packoffset(c41);\n    float4 _735_fa_rpa_tile : packoffset(c42);\n    float4 _735_fa_rpa_pos : packoffset(c43);\n    float4 _735_fa_rpa_bx : packoffset(c44);\n    float4 _735_fa_rpa_by : packoffset(c45);\n    float4 _735_fa_rpa_bz : packoffset(c46);\n    float4 _735_fa_rpb_tile : packoffset(c47);\n    float4 _735_fa_rpb_pos : packoffset(c48);\n    float4 _735_fa_rpb_bx : packoffset(c49);\n    float4 _735_fa_rpb_by : packoffset(c50);\n    float4 _735_fa_rpb_bz : packoffset(c51);\n    float4 _735_fa_gi : packoffset(c52);\n    float4 _735_fa_gi_px : packoffset(c53);\n    float4 _735_fa_retro : packoffset(c54);\n    float4 _735_fa_retro_b : packoffset(c55);\n    float4 _735_fa_layers_e : packoffset(c56);\n    float4 _735_fa_layers_f : packoffset(c57);\n    float4 _735_fa_leaf_a : packoffset(c58);\n    float4 _735_fa_leaf_b : packoffset(c59);\n    float4 _735_fa_weather : packoffset(c60);\n    float4 _735_fa_weather2 : packoffset(c61);\n    float4 _735_fa_weather3 : packoffset(c62);\n    float4 _735_fa_weather4 : packoffset(c63);\n    float4 _735_fa_camera_pos_r : packoffset(c64);\n    float4 _735_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2432_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2432_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2432_fa_shadow_info[4] : packoffset(c20);\n    float4 _2432_fa_shadow_split : packoffset(c24);\n    float4 _2432_fa_shadow_cfg : packoffset(c25);\n    float4 _2432_fa_shadow_bias : packoffset(c26);\n    float4 _2432_fa_shadow_eye : packoffset(c27);\n    float4 _2432_fa_shadow_fwd : packoffset(c28);\n    float4 _2432_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _8825_glow : packoffset(c0);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8888;\n    if (_735_fa_retro_b.z > 0.5f)\n    {\n        _8888 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8888 = uv;\n    }\n    return _8888;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1696 = _735_fa_cl_info.x < 0.0f;\n    bool _1703;\n    if (!_1696)\n    {\n        _1703 = _735_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1703 = _1696;\n    }\n    bool _1711;\n    if (!_1703)\n    {\n        _1711 = _735_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1711 = _1703;\n    }\n    bool _1718;\n    if (!_1711)\n    {\n        _1718 = _735_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1718 = _1711;\n    }\n    bool _1725;\n    if (!_1718)\n    {\n        _1725 = _735_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1725 = _1718;\n    }\n    if (_1725)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1735 = float4(world_pos, 1.0f);\n    float _1741 = dot(_735_fa_cl_vpw, _1735);\n    if (!(_1741 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1763 = float2(dot(_735_fa_cl_vpx, _1735), dot(_735_fa_cl_vpy, _1735)) / _1741.xx;\n    int _1767 = int(_735_fa_cl_grid.x);\n    int _1771 = int(_735_fa_cl_grid.y);\n    int param = (int(_735_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_735_fa_cl_fwd.xyz, world_pos) + _735_fa_cl_fwd.w, _735_fa_cl_grid.w) / _735_fa_cl_grid.w) * _735_fa_cl_grid.z)), 0, int(_735_fa_cl_info.y) - 1) * _1771) + clamp(int(floor(((_1763.y * 0.5f) + 0.5f) * _735_fa_cl_grid.y)), 0, _1771 - 1)) * _1767)) + clamp(int(floor(((_1763.x * 0.5f) + 0.5f) * _735_fa_cl_grid.x)), 0, _1767 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1847 = fa_cluster_texel(param);\n    return int2(int(_1847.x), int(_1847.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7635 = dot(_735_fa_ct_fwd.xyz, world_pos) + _735_fa_ct_fwd.w;\n    float _7638 = fwidth(_7635);\n    bool _7641 = _735_fa_ct_b.y > 0.5f;\n    bool _7648;\n    if (!_7641)\n    {\n        _7648 = _735_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7648 = _7641;\n    }\n    if (_7648)\n    {\n        fa_rt_slope = min(1.5f * _7638, 0.100000001490116119384765625f * _7635);\n    }\n    fa_cl_ndir = int(_735_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7663 = fa_cluster_lookup(param);\n    fa_cl_slot = _7663.x;\n    fa_cl_local = _7663.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8872 = fa_linear_to_srgb(param);\n        c = _8872;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8880 = fa_srgb_to_linear(param_1);\n            c = _8880;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _618;\n    if (i.front_facing)\n    {\n        _618 = i.world_normal;\n    }\n    else\n    {\n        _618 = -i.world_normal;\n    }\n    float3 _642 = normalize(i.world_tangent.xyz - (_618 * dot(_618, i.world_tangent.xyz)));\n    float3 _669 = normalize(((_642 * m.x) + ((cross(_618, _642) * i.world_tangent.w) * m.y)) + (_618 * m.z));\n    float3 _672;\n    if (i.front_facing)\n    {\n        _672 = _669;\n    }\n    else\n    {\n        _672 = -_669;\n    }\n    return _672;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w);\n    float param = _735_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9034 = fa_tex_fix(param_2, param_3);\n    float4 _12467 = base_t;\n    _12467.x = _9034.x;\n    _12467.y = _9034.y;\n    _12467.z = _9034.z;\n    base_t = _12467;\n    float4 _9048 = (_12467 * _735_fa_base_color) * i.vertex_color;\n    float3 _12174 = i.world_normal;\n    float2 _12197 = 0.0f.xx;\n    if (_735_fa_maps.z > 0.5f)\n    {\n        float param_4 = _735_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9083 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9083 * 2.0f) - 1.0f.xxx;\n        bool _9090 = _735_fa_layers_f.w > 0.5f;\n        bool _9097;\n        if (_9090)\n        {\n            _9097 = _735_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _9097 = _9090;\n        }\n        if (_9097)\n        {\n            _12197 = m.xy;\n        }\n        else\n        {\n            float3 _9106 = m;\n            float2 _9108 = _9106.xy * _735_fa_maps.x;\n            float3 _12475 = _9106;\n            _12475.x = _9108.x;\n            _12475.y = _9108.y;\n            m = _12475;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12475;\n            _12174 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w);\n    float param_10 = _735_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _9138 = fa_tex_fix(param_12, param_13);\n    float4 _12478 = mrt;\n    _12478.x = _9138.x;\n    _12478.y = _9138.y;\n    _12478.z = _9138.z;\n    mrt = _12478;\n    float4 _9168 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w);\n    float param_14 = _735_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _9168.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _9179 = fa_tex_fix(param_16, param_17);\n    float param_18 = _735_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _735_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _9211 = fa_tex_fix(param_20, param_21);\n    float _12179 = _735_fa_layers_a.x;\n    float _12180 = _735_fa_layers_a.y;\n    float _12183 = _735_fa_layers_a.z;\n    float _12182 = _735_fa_layers_b.w;\n    float _12185 = _735_fa_layers_c.x;\n    if (_735_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_735_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12179 *= _9179.y;\n            _12180 *= _9179.z;\n            _12182 *= _9168.w;\n        }\n        if (_735_fa_layers_c.z > 1.5f)\n        {\n            _12183 *= mrt.x;\n            _12185 *= mrt.w;\n        }\n    }\n    Surface _12224 = { _9048.xyz, _9048.w, _12174, clamp(_735_fa_pbr.x * _9138.z, 0.0f, 1.0f), clamp(_735_fa_pbr.y * _9138.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_735_fa_maps.y * (_9179.x - 1.0f)), _735_fa_emissive.xyz + (_735_fa_model_emissive.xyz * _9211), _12179, _12180, _735_fa_layers_b.xyz, _12182, _12183, _735_fa_layers_a.w, _12185, _735_fa_layers_c.y, _735_fa_layers_d.xyz, _735_fa_tr_a.x, _735_fa_tr_a.y, _735_fa_tr_b.xyz, _735_fa_tr_a.z, _735_fa_layers_e.x, _735_fa_layers_e.y, _735_fa_layers_e.z, _735_fa_layers_f.xyz, _735_fa_layers_e.w, _12197 };\n    return _12224;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_8825_glow.xyz * _8825_glow.w);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1927 = rect.zw - rect.xy;\n    float2 _1931 = _1927 * atlas;\n    float2 _1935 = ddx * _1931;\n    float2 _1939 = ddy * _1931;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1927), clamp(0.5f * log2(max(max(dot(_1935, _1935), dot(_1939, _1939)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1972 = _735_fa_counts.y < 0.5f;\n    bool _1979;\n    if (!_1972)\n    {\n        _1979 = _735_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1979 = _1972;\n    }\n    if (_1979)\n    {\n        return;\n    }\n    float3 _1985 = ddx(world_pos);\n    float3 _1988 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1992 = fa_cluster_texel(param);\n    int _1996 = int(_1992.w);\n    if (_1996 < 1)\n    {\n        return;\n    }\n    int _2006 = int(_735_fa_counts.y + 0.5f);\n    int param_1 = _2006;\n    float4 _2010 = fa_light_texel(param_1);\n    float2 _2013 = _2010.yz;\n    int _2017 = int(_2010.w);\n    int param_2 = _2006 + 1;\n    float4 _2022 = fa_light_texel(param_2);\n    float _2023 = _2022.x;\n    int _2029 = int(_735_fa_counts.w + 0.5f) - 1;\n    int _2033 = int(_1992.z);\n    float3 _2298;\n    for (int k = 0; k < _1996; k++)\n    {\n        int _2046 = _2033 + k;\n        int param_3 = _2017 + (_2046 >> 2);\n        int _2063 = (_2006 + 2) + (int(fa_light_texel(param_3)[_2046 & 3]) * 7);\n        int param_4 = _2063 + 6;\n        float4 _2068 = fa_light_texel(param_4);\n        if (((int(_2068.w + 0.5f) >> _2029) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2063;\n        float4 _2083 = fa_light_texel(param_5);\n        int param_6 = _2063 + 1;\n        float4 _2088 = fa_light_texel(param_6);\n        int param_7 = _2063 + 2;\n        float4 _2093 = fa_light_texel(param_7);\n        float3 _2096 = _2083.xyz;\n        float _2101 = dot(_2096, world_pos) + _2083.w;\n        float3 _2103 = _2088.xyz;\n        float _2108 = dot(_2103, world_pos) + _2088.w;\n        float3 _2110 = _2093.xyz;\n        float _2115 = dot(_2110, world_pos) + _2093.w;\n        bool _2120 = abs(_2101) > 0.5f;\n        bool _2128;\n        if (!_2120)\n        {\n            _2128 = abs(_2108) > 0.5f;\n        }\n        else\n        {\n            _2128 = _2120;\n        }\n        bool _2136;\n        if (!_2128)\n        {\n            _2136 = abs(_2115) > 0.5f;\n        }\n        else\n        {\n            _2136 = _2128;\n        }\n        if (_2136)\n        {\n            continue;\n        }\n        float _2151 = clamp(dot(geo_normal, normalize(_2110)) * _2068.z, 0.0f, 1.0f);\n        if (_2151 <= 0.0f)\n        {\n            continue;\n        }\n        float _2171 = (clamp((0.5f - abs(_2115)) * 10.0f, 0.0f, 1.0f) * _2151) * _2068.x;\n        float2 _2179 = float2(_2101 + 0.5f, 0.5f - _2108);\n        float2 _2189 = float2(dot(_2096, _1985), dot(_2103, _1985));\n        float2 _2199 = float2(dot(_2096, _1988), dot(_2103, _1988));\n        int param_8 = _2063 + 5;\n        float4 _2204 = fa_light_texel(param_8);\n        int param_9 = _2063 + 3;\n        float4 _2209 = fa_light_texel(param_9);\n        int param_10 = _2063 + 4;\n        float4 _2214 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2204.xyz;\n        bool _2224 = _2209.z > _2209.x;\n        if (_2224)\n        {\n            float4 param_11 = _2209;\n            float2 param_12 = _2179;\n            float2 param_13 = _2013;\n            float2 param_14 = _2189;\n            float2 param_15 = _2199;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2023 > 0.5f) && (_2023 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2250 = fa_dc_to_linear(param_16);\n                float4 _12275 = tx;\n                _12275.x = _2250.x;\n                _12275.y = _2250.y;\n                _12275.z = _2250.z;\n                tx = _12275;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2171 * tex_a) * _2204.w, 0.0f, 1.0f).xxx);\n        if (_2214.z > _2214.x)\n        {\n            float4 param_17 = _2214;\n            float2 param_18 = _2179;\n            float2 param_19 = _2013;\n            float2 param_20 = _2189;\n            float2 param_21 = _2199;\n            float4 _2294 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2023 > 1.5f)\n            {\n                float3 param_22 = _2294.xyz;\n                float3 _2304 = fa_dc_to_srgb(param_22);\n                _2298 = _2304;\n            }\n            else\n            {\n                _2298 = _2294.xyz;\n            }\n            float3 _2313 = (_2298 * 2.0f) - 1.0f.xxx;\n            float2 _2318 = _2313.xy * _2068.y;\n            float3 _2340 = (normalize(_2096) * _2318.x) + (normalize(_2103) * _2318.y);\n            float3 _2343 = normalize(normal);\n            normal = normalize(lerp(_2343, normalize((_2343 * max(_2313.z, 0.0500000007450580596923828125f)) + (_2340 - (_2343 * dot(_2343, _2340)))), clamp(_2171 * (_2224 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9540 = ix < org.x;\n    bool _9549;\n    if (!_9540)\n    {\n        _9549 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9549 = _9540;\n    }\n    bool _9557;\n    if (!_9549)\n    {\n        _9557 = iz < org.y;\n    }\n    else\n    {\n        _9557 = _9549;\n    }\n    bool _9566;\n    if (!_9557)\n    {\n        _9566 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9566 = _9557;\n    }\n    if (_9566)\n    {\n        return 0.0f;\n    }\n    int _9576 = ((ix & 31) * 32) + (iz & 31);\n    int _9581 = base + (_9576 >> 2);\n    float4 _9592 = fa_light_tex.Load(int3(int2(_9581 & 1023, _9581 >> 10), 0));\n    int _9595 = _9576 & 3;\n    float _9599;\n    if (_9595 == 0)\n    {\n        _9599 = _9592.x;\n    }\n    else\n    {\n        float _9607;\n        if (_9595 == 1)\n        {\n            _9607 = _9592.y;\n        }\n        else\n        {\n            float _9615;\n            if (_9595 == 2)\n            {\n                _9615 = _9592.z;\n            }\n            else\n            {\n                _9615 = _9592.w;\n            }\n            _9607 = _9615;\n        }\n        _9599 = _9607;\n    }\n    return float(y < (_9599 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_735_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9645 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9650 = _9645.xz - 0.5f.xx;\n    float2 _9653 = floor(_9650);\n    float2 _9657 = _9650 - _9653;\n    int _9661 = int(_9653.x);\n    int _9665 = int(_9653.y);\n    int _9669 = int(_735_fa_weather3.x);\n    int2 _9677 = int2(int(_735_fa_weather3.y), int(_735_fa_weather3.z));\n    int param = _9661;\n    int param_1 = _9665;\n    float _9685 = _9645.y;\n    float param_2 = _9685;\n    int param_3 = _9669;\n    int2 param_4 = _9677;\n    int _9693 = _9661 + 1;\n    int param_5 = _9693;\n    int param_6 = _9665;\n    float param_7 = _9685;\n    int param_8 = _9669;\n    int2 param_9 = _9677;\n    int _9707 = _9665 + 1;\n    int param_10 = _9661;\n    int param_11 = _9707;\n    float param_12 = _9685;\n    int param_13 = _9669;\n    int2 param_14 = _9677;\n    int param_15 = _9693;\n    int param_16 = _9707;\n    float param_17 = _9685;\n    int param_18 = _9669;\n    int2 param_19 = _9677;\n    float _9737 = _9657.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9737), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9737), _9657.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _735_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9327 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9337 = _9327 + dot(_9327, _9327.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9337.x + _9337.y) * _9337.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9351 = floor(p);\n    float2 _9354 = frac(p);\n    float2 _9362 = (_9354 * _9354) * (3.0f.xx - (_9354 * 2.0f));\n    float2 _9367 = mod(_9351, period.xx);\n    float2 _9374 = mod(_9351 + 1.0f.xx, period.xx);\n    float2 param = _9367;\n    float2 param_1 = float2(_9374.x, _9367.y);\n    float _9386 = _9362.x;\n    float2 param_2 = float2(_9367.x, _9374.y);\n    float2 param_3 = _9374;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9386), lerp(fa_hash21(param_2), fa_hash21(param_3), _9386), _9362.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9429 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9429 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9437 = xz * 3.0f;\n    float2 _9443 = mod(floor(_9437), 3840.0f.xx);\n    float2 param = _9443 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9461 = frac(_9437) - 0.5f.xx;\n    float2 param_1 = _9443 + 3.0f.xx;\n    float2 param_2 = _9443 + 29.0f.xx;\n    float2 _9479 = _9461 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9443 + 17.0f.xx;\n    float _9491 = frac((_735_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9494 = length(_9479);\n    float _9499 = _9494 - (_9491 * 0.3499999940395355224609375f);\n    return (_9479 / max(_9494, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9499 * 70.0f) * (((1.0f - _9491) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9499)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9461.x), abs(_9461.y))))) * _9429);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9753 = clamp(_735_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9753;\n    float _9757 = clamp(_735_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9757;\n    float _9761 = clamp(_735_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9761;\n    if (((_9753 <= 0.0f) && (_9757 <= 0.0f)) && (_9761 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9779 = 1.0f - fa_shelter(param);\n    float _9781 = wet;\n    float _9782 = _9781 * _9779;\n    wet = _9782;\n    float _9784 = snow;\n    float _9785 = _9784 * _9779;\n    snow = _9785;\n    float _9787 = pud;\n    float _9788 = _9787 * _9779;\n    pud = _9788;\n    if (((_9782 <= 0.0f) && (_9785 <= 0.0f)) && (_9788 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9803 = s.normal;\n    float _9807 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9803).y);\n    float _9810 = s.metallic;\n    float _9812 = 1.0f - clamp(_9810, 0.0f, 1.0f);\n    float _9816 = 1.0f - _9807;\n    float _9817 = wet * _9816;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9817) * _9812));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9817);\n    float _9840 = (0.300000011920928955078125f * _9817) * _9812;\n    if (_9840 > s.clearcoat)\n    {\n        s.clearcoat = _9840;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9853;\n    if (pud > 0.0f)\n    {\n        _9853 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9853 = 0.0f;\n    }\n    if (_9853 > 0.0f)\n    {\n        float2 _9871 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9871 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9871 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9904 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9853) * _9816;\n        if (_9904 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9904.xxx);\n            float _9919 = clamp(_735_fa_weather2.x, 0.0f, 1.0f);\n            if (_9919 > 0.0f)\n            {\n                float2 param_5 = _9871;\n                float param_6 = _9919;\n                float param_7 = fa_footprint;\n                float2 _9931 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9931.x, 0.0f, _9931.y) * _9904);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9904));\n            s.metallic *= (1.0f - _9904);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9904);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9904);\n            s.clearcoat = max(s.clearcoat, _9904);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_735_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9807 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9816;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9807);\n    s.clearcoat *= _9816;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5616 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5624 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5627 = int(_5616);\n    int _5630 = int(_5624);\n    float _5640 = _5624 - float(_5630);\n    int _5695 = (_5627 * 9) + _5630;\n    int _5715 = ((_5627 + 1) * 9) + _5630;\n    return lerp(lerp(_5691[_5695], _5691[_5695 + 1], _5640), lerp(_5691[_5715], _5691[_5715 + 1], _5640), _5616 - float(_5627));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _12083 = false;\n    float _12084 = 1.0f;\n    float _12085 = 1.0f;\n    float _12086 = 1.0f;\n    float _12087 = 0.0f;\n    float _12088 = 0.0f;\n    float _12089 = 0.0f;\n    float _12090 = 0.0f;\n    float _12092 = 1.0f;\n    bool _12093 = false;\n    float3 _12094 = 0.0f.xxx;\n    float _12095 = 1.0f;\n    float _12096 = 1.0f;\n    float _12097 = 1.0f;\n    float _12098 = 0.0f;\n    float _12099 = 0.0f;\n    float3 _12100 = float3(1.0f, 0.0f, 0.0f);\n    float3 _12101 = float3(0.0f, 0.0f, 1.0f);\n    float _12102 = 1.0f;\n    float _12103 = 1.0f;\n    bool _12104 = false;\n    float _12105 = 0.0f;\n    float3 _12106 = float3(1.0f, 0.0f, 0.0f);\n    float _12107 = 0.0f;\n    float _12108 = 0.0f;\n    float3 _12109 = 1.0f.xxx;\n    float _12110 = 0.0f;\n    float _5774 = clamp(s.specular, 0.0f, 1.0f);\n    float _5778 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5783 = (_5774 != 1.0f) || (_5778 != 1.5f);\n    bool _5791;\n    if (!_5783)\n    {\n        _5791 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5791 = _5783;\n    }\n    if (_5791)\n    {\n        float _5799 = (_5778 - 1.0f) / (_5778 + 1.0f);\n        f0 = lerp(min((_5799 * _5799).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5774, s.albedo, metallic.xxx);\n        _12084 = lerp(_5774, 1.0f, metallic);\n        _12083 = true;\n    }\n    float _5826 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5826 > 0.0f)\n    {\n        float _5834 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _12087 = _5826;\n        _12088 = _5834;\n        float _5841 = _5834 * _5834;\n        _12089 = _5841;\n        _12090 = _5841 * _5841;\n        float _5853 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _12092 = _5853;\n        _12085 = 1.0f - (_5826 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5853, 0.0f, 1.0f), 5.0f))));\n        _12083 = true;\n    }\n    float3 _5872 = max(s.sheen_color, 0.0f.xxx);\n    float _5881 = max(_5872.x, max(_5872.y, _5872.z));\n    if (_5881 > 0.0f)\n    {\n        float _5889 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _12093 = true;\n        _12094 = _5872;\n        _12095 = _5889;\n        _12096 = _5889 * _5889;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5889;\n        float _5906 = fa_sheen_albedo(param, param_1);\n        _12098 = _5906;\n        _12097 = 1.0f - min(_5881 * _5906, 1.0f);\n        _12083 = true;\n    }\n    _12086 = _12085 * _12097;\n    float _5925 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5925 != 0.0f)\n    {\n        float3 _5940 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5940;\n        if (dot(_5940, _5940) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5952 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5952.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5952.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5952.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5956 = t;\n        float3 _5957 = normalize(_5956);\n        t = _5957;\n        float3 _5982 = normalize((_5957 * cos(s.anisotropy_rotation)) + ((cross(n, _5957) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _12100 = _5982;\n        _12101 = cross(n, _5982);\n        float _5992 = roughness * roughness;\n        float _5998 = lerp(_5992, 1.0f, _5925 * _5925);\n        bool _6000 = _5925 > 0.0f;\n        _12102 = _6000 ? _5998 : _5992;\n        _12103 = _6000 ? _5992 : _5998;\n        _12099 = _5925;\n        _12083 = true;\n    }\n    float _6017 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6017 > 0.0f)\n    {\n        float3 _6032 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6032;\n        if (dot(_6032, _6032) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6043 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6043.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6043.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6043.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6047 = t_1;\n        float3 _6048 = normalize(_6047);\n        t_1 = _6048;\n        float3 _6057 = cross(n, _6048) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _12106 = normalize((t_1 * s.hair_flow.x) + (_6057 * s.hair_flow.y));\n        }\n        else\n        {\n            _12106 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6057 * sin(s.anisotropy_rotation)));\n        }\n        _12104 = true;\n        _12105 = _6017;\n        _12107 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _12108 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _12109 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _12110 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6017;\n        _12083 = true;\n    }\n    FaLayers _12139 = { _12083, _12084, _12085, _12086, _12087, _12088, _12089, _12090, i.world_normal, _12092, _12093, _12094, _12095, _12096, _12097, _12098, _12099, _12100, _12101, _12102, _12103, _12104, _12105, _12106, _12107, _12108, _12109, _12110 };\n    return _12139;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4833_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4833_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_735_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4774 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4774;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_735_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5427 = (1.0f - _735_fa_rpa_tile.w) - _735_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5432 = _735_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5427 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5432)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _735_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5427;\n            }\n        }\n        else\n        {\n            amb = _735_fa_ambient.xyz * _5427;\n        }\n    }\n    bool _5483 = _735_fa_rpa_tile.w > 0.0f;\n    if (_5483)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _735_fa_rpa_tile.xy;\n            float param_4 = _735_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _735_fa_rpa_tile.w);\n        }\n    }\n    bool _5514 = _735_fa_rpb_tile.w > 0.0f;\n    if (_5514)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _735_fa_rpb_tile.xy;\n            float param_7 = _735_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _735_fa_rpb_tile.w);\n        }\n    }\n    if ((_5432 || _5483) || _5514)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4794 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4797 = _4794.x;\n    float _4799 = _4794.z;\n    float2 e = float2(_4797, _4799);\n    if (_4794.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4799)) * ((_4797 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4797)) * ((_4799 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10019 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10024 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10029 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10034 = fa_light_texel(param_3);\n    bool _10037 = _10034.z < 0.5f;\n    bool _10045;\n    if (!_10037)\n    {\n        _10045 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10045 = _10037;\n    }\n    if (_10045)\n    {\n        return 0.0f.xxx;\n    }\n    float _10052 = max(_10019.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10055 = _10024.xyz;\n    float3 _10059 = _10019.xyz;\n    float3 _10063 = (fa_world_pos - _10059) / _10052.xxx;\n    float3 _10072 = min(_10063 + 0.5f.xxx, (_10055 - 0.5f.xxx) - _10063);\n    float _10081 = min(_10072.x, min(_10072.y, _10072.z));\n    if (!(_10081 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10096 = _10055 - 1.0f.xxx;\n    float3 _10097 = clamp(_10063, 0.0f.xxx, _10096);\n    float3 _10105 = min(floor(_10097), max(_10055 - 2.0f.xxx, 0.0f.xxx));\n    float3 _10109 = _10097 - _10105;\n    float3 _10120 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10052));\n    int _10125 = int(_10029.y + 0.5f);\n    float _10130 = 0.3257350027561187744140625f * n.y;\n    float _10134 = 0.3257350027561187744140625f * n.z;\n    float _10138 = 0.3257350027561187744140625f * n.x;\n    float _10145 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _10152 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10161 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10168 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10181 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _10188 = 8 + int(_10034.w);\n    float _10215;\n    float _10228;\n    float _10242;\n    for (int k = 0; k < _10188; k++)\n    {\n        float _10201 = float(k & 1);\n        float _10205 = float((k >> 1) & 1);\n        float _10209 = float((k >> 2) & 1);\n        if (_10201 > 0.5f)\n        {\n            _10215 = _10109.x;\n        }\n        else\n        {\n            _10215 = 1.0f - _10109.x;\n        }\n        if (_10205 > 0.5f)\n        {\n            _10228 = _10109.y;\n        }\n        else\n        {\n            _10228 = 1.0f - _10109.y;\n        }\n        if (_10209 > 0.5f)\n        {\n            _10242 = _10109.z;\n        }\n        else\n        {\n            _10242 = 1.0f - _10109.z;\n        }\n        float _10252 = (_10215 * _10228) * _10242;\n        if (!(_10252 > 0.0f))\n        {\n            continue;\n        }\n        float3 _10265 = min(_10105 + float3(_10201, _10205, _10209), _10096);\n        int _10285 = int(((_10029.x + _10265.x) + (_10024.x * (_10265.y + (_10024.y * _10265.z)))) + 0.5f);\n        float2 _10299 = float2(float(_10285 % _10125) * 10.0f, 1024.0f + (float(_10285 / _10125) * 11.0f));\n        float2 param_4 = _10299 + float2(9.5f, 10.5f);\n        float4 _10307 = fa_gi_fetch(param_4);\n        bool _10310 = _10307.y < 0.5f;\n        bool _10319;\n        if (!_10310)\n        {\n            _10319 = _10307.x > _10034.y;\n        }\n        else\n        {\n            _10319 = _10310;\n        }\n        if (_10319)\n        {\n            continue;\n        }\n        float3 _10331 = _10120 - (_10059 + (_10265 * _10052));\n        float _10334 = length(_10331);\n        float3 _10340 = _10331 / max(_10334, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10350 = max(9.9999997473787516355514526367188e-05f, (dot(-_10340, n) + 1.0f) * 0.5f);\n        float w = _10252 * (_10350 * _10350);\n        float3 param_5 = _10340;\n        float2 param_6 = (_10299 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10369 = fa_gi_fetch(param_6);\n        float _10376 = _10334 / max(_10029.z, 9.9999997473787516355514526367188e-05f);\n        float _10379 = _10369.x;\n        if (_10376 > _10379)\n        {\n            float _10392 = max(_10369.y - (_10379 * _10379), 0.0f);\n            float _10397 = _10376 - _10379;\n            float _10406 = _10392 / max(_10392 + (_10397 * _10397), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10406 * _10406) * _10406);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10299 + float2(0.5f, 10.5f);\n        float2 param_8 = _10299 + float2(1.5f, 10.5f);\n        float2 param_9 = _10299 + float2(2.5f, 10.5f);\n        float2 param_10 = _10299 + float2(3.5f, 10.5f);\n        float2 param_11 = _10299 + float2(4.5f, 10.5f);\n        float2 param_12 = _10299 + float2(5.5f, 10.5f);\n        float2 param_13 = _10299 + float2(6.5f, 10.5f);\n        float2 param_14 = _10299 + float2(7.5f, 10.5f);\n        float2 param_15 = _10299 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _10130)) + (fa_gi_fetch(param_9).xyz * _10134)) + (fa_gi_fetch(param_10).xyz * _10138)) + (fa_gi_fetch(param_11).xyz * _10145)) + (fa_gi_fetch(param_12).xyz * _10152)) + (fa_gi_fetch(param_13).xyz * _10161)) + (fa_gi_fetch(param_14).xyz * _10168)) + (fa_gi_fetch(param_15).xyz * _10181)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10081 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10530;\n    if (_735_fa_gi.z > 0.5f)\n    {\n        _10530 = _10034.x;\n    }\n    else\n    {\n        _10530 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10029.w * _10530);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _10551 = _735_fa_stereo_px.x > 0.0f;\n    bool _10559;\n    if (_10551)\n    {\n        _10559 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n    }\n    else\n    {\n        _10559 = _10551;\n    }\n    float4 _10560;\n    if (_10559)\n    {\n        _10560 = _735_fa_camera_pos_r;\n    }\n    else\n    {\n        _10560 = _735_fa_camera_pos;\n    }\n    float3 _10572 = normalize(_10560.xyz - fa_world_pos);\n    int _10577 = int(_735_fa_gi.x + 0.5f);\n    int _10582 = int(_735_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10582) && (k < 8); k++)\n    {\n        int param = _10577 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10572;\n        float3 _10607 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10612 = param_3 * left;\n        acc += (_10607 * _10612);\n        left -= _10612;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_735_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10641 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10641;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_735_fa_gi_px.x > 0.5f)\n    {\n        float4 _10683 = float4(fa_world_pos, 1.0f);\n        float2 _10702 = float2(dot(_735_fa_ct_vpx, _10683), dot(_735_fa_ct_vpy, _10683)) / max(dot(_735_fa_ct_vpw, _10683), 9.9999997473787516355514526367188e-05f).xx;\n        float _10711;\n        if (_735_fa_ct_a.y > 0.5f)\n        {\n            _10711 = (_10702.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10711 = 0.5f - (_10702.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10702.x * 0.5f) + 0.5f, _10711) * _735_fa_ct_a.zw), int2(0, 0), int2(_735_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_735_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _735_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_735_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_735_fa_cl_info.x) + int(_735_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_735_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7605;\n    if (fa_lm.z > 0.5f)\n    {\n        _7605 = 0.0f;\n    }\n    else\n    {\n        _7605 = 1.0f - clamp(_735_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7616 = _7605 < 1.0f;\n    bool _7622;\n    if (_7616)\n    {\n        int param = li;\n        _7622 = fa_light_baked(param);\n    }\n    else\n    {\n        _7622 = _7616;\n    }\n    return _7622 ? _7605 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7836 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7842;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7842 = normalize(_7836);\n    }\n    else\n    {\n        _7842 = normalize(_7836 - world_pos);\n    }\n    float3 _7857;\n    if (dot(gn, _7842) < 0.0f)\n    {\n        _7857 = -gn;\n    }\n    else\n    {\n        _7857 = gn;\n    }\n    return _7857;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _803_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _803_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _922 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _935 = (c - (ru * hx)) - p;\n        float3 _941 = ru * (2.0f * hx);\n        float _947 = max(dot(_941, _941), 9.9999999392252902907785028219223e-09f);\n        float _951 = dot(_935, _941);\n        float t = clamp((-_951) / _947, 0.0f, 1.0f);\n        if (_922)\n        {\n            float _966 = dot(r, _941);\n            float _972 = _947 - (_966 * _966);\n            if (abs(_972) > (9.9999997473787516355514526367188e-06f * _947))\n            {\n                t = clamp(((dot(r, _935) * _966) - _951) / _972, 0.0f, 1.0f);\n            }\n        }\n        return (p + _935) + (_941 * t);\n    }\n    float3 q = p;\n    float _1004 = dot(r, axis);\n    bool _1012;\n    if (_922)\n    {\n        _1012 = abs(_1004) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1012 = _922;\n    }\n    if (_1012)\n    {\n        float _1022 = dot(c - p, axis) / _1004;\n        if (_1022 > 0.0f)\n        {\n            q = p + (r * _1022);\n        }\n    }\n    float3 _1035 = q - c;\n    float2 xy = float2(dot(_1035, ru), dot(_1035, uu));\n    if (shape > 0.5f)\n    {\n        float _1050 = length(xy);\n        if (_1050 > hx)\n        {\n            xy *= (hx / _1050);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _684 = abs(d);\n    float _686 = _684.x;\n    float _688 = _684.y;\n    bool _689 = _686 >= _688;\n    bool _697;\n    if (_689)\n    {\n        _697 = _686 >= _684.z;\n    }\n    else\n    {\n        _697 = _689;\n    }\n    int _698;\n    if (_697)\n    {\n        _698 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _712;\n        if (_688 >= _684.z)\n        {\n            _712 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _712 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _698 = _712;\n    }\n    return _698;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _842 = dot(d, right);\n    float _846 = dot(d, up);\n    float _857;\n    if (((_842 * _842) + (_846 * _846)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _857 = atan2(_846, _842) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _857 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_857 - floor(_857)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1088 = fa_light_base(param);\n    bool _1092 = _735_fa_ambient.w > 4.5f;\n    int param_1 = _1088;\n    float4 _1096 = fa_light_texel(param_1);\n    int param_2 = _1088 + 1;\n    float4 _1101 = fa_light_texel(param_2);\n    float _1104 = _1101.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1116 = _1092 && (_1104 > 2.5f);\n    fa_light_is_area = _1116;\n    bool _1118 = _1104 < 0.5f;\n    float3 l;\n    if (_1118)\n    {\n        l = normalize(_1096.xyz);\n        if (_1092)\n        {\n            int param_3 = _1088 + 6;\n            float4 _1132 = fa_light_texel(param_3);\n            if (_1132.z > 0.5f)\n            {\n                int param_4 = _1088 + 4;\n                float4 _1142 = fa_light_texel(param_4);\n                int param_5 = _1088 + 5;\n                float4 _1147 = fa_light_texel(param_5);\n                float2 param_6 = _1132.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1142.xyz) * _1142.w, (-dot(world_pos, _1147.xyz)) * _1147.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1177 = _1096.xyz;\n        float3 _1179 = _1177 - world_pos;\n        float3 to_light = _1179;\n        float _1182 = length(_1179);\n        float reach = _1182;\n        bool front = true;\n        if (_1116)\n        {\n            int param_8 = _1088 + 7;\n            reach = max(_1182 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1088 + 4;\n            float4 _1206 = fa_light_texel(param_9);\n            int param_10 = _1088 + 5;\n            float4 _1211 = fa_light_texel(param_10);\n            int param_11 = _1088 + 6;\n            float4 _1216 = fa_light_texel(param_11);\n            float _1217 = _1216.w;\n            int param_12 = _1088 + 2;\n            float3 _1224 = normalize(fa_light_texel(param_12).xyz);\n            bool _1226 = _1217 > 1.5f;\n            bool _1234;\n            if (!_1226)\n            {\n                _1234 = dot(_1224, to_light) < 0.0f;\n            }\n            else\n            {\n                _1234 = _1226;\n            }\n            front = _1234;\n            float3 r = 0.0f.xxx;\n            bool _1241 = _735_fa_stereo_px.x > 0.0f;\n            bool _1252;\n            if (_1241)\n            {\n                _1252 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n            }\n            else\n            {\n                _1252 = _1241;\n            }\n            float4 _1253;\n            if (_1252)\n            {\n                _1253 = _735_fa_camera_pos_r;\n            }\n            else\n            {\n                _1253 = _735_fa_camera_pos;\n            }\n            float3 _1266 = _1253.xyz - world_pos;\n            bool _1270 = dot(n, n) > 0.5f;\n            bool _1278;\n            if (_1270)\n            {\n                _1278 = dot(_1266, _1266) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1278 = _1270;\n            }\n            if (_1278)\n            {\n                r = reflect(-normalize(_1266), normalize(n));\n            }\n            float3 param_13 = _1177;\n            float3 param_14 = _1224;\n            float3 param_15 = _1206.xyz;\n            float3 param_16 = _1211.xyz;\n            float param_17 = _1206.w;\n            float param_18 = _1211.w;\n            float param_19 = _1217;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1314 = length(to_light);\n        dist = _1314;\n        l = to_light / max(_1314, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1328 = reach / max(_1096.w, 0.001000000047497451305389404296875f);\n        float _1334 = clamp(1.0f - (_1328 * _1328), 0.0f, 1.0f);\n        float _1336;\n        if (front)\n        {\n            _1336 = _1334 * _1334;\n        }\n        else\n        {\n            _1336 = 0.0f;\n        }\n        atten = _1336;\n        bool _1347 = _1104 < 2.5f;\n        if ((_1104 > 1.5f) && _1347)\n        {\n            int param_22 = _1088 + 2;\n            float4 _1355 = fa_light_texel(param_22);\n            float _1365 = _1355.w;\n            int param_23 = _1088 + 3;\n            float4 _1370 = fa_light_texel(param_23);\n            float _1371 = _1370.x;\n            float cos_inner = _1371;\n            if (_1371 > 1.5f)\n            {\n                cos_inner = lerp(_1365, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1365, cos_inner, dot(-l, normalize(_1355.xyz)));\n        }\n        if (_1092 && (_1104 < 1.5f))\n        {\n            int param_24 = _1088 + 6;\n            float4 _1395 = fa_light_texel(param_24);\n            if (_1395.z > 0.5f)\n            {\n                float3 _1403 = -to_light;\n                int param_25 = _1088 + 4;\n                int param_26 = _1088 + 5;\n                float3 _1417 = fa_light_texel(param_25).xyz;\n                float3 _1421 = fa_light_texel(param_26).xyz;\n                float3 _1430 = float3(dot(_1403, _1417), dot(_1403, _1421), dot(_1403, cross(_1417, _1421)));\n                float3 param_27 = _1430;\n                int _1434 = fa_cube_face(param_27);\n                int param_28 = _1434;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1461 = float2(dot(_1430, cross(param_29, param_30)), dot(_1430, param_30)) / max(dot(_1430, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1465 = _1434 / 3;\n                float2 param_31 = _1395.xy + (float2(float(_1434 - (_1465 * 3)), float(_1465)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1461.x), 0.5f - (0.5f * _1461.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1088 + 7;\n            float4 _1495 = fa_light_texel(param_33);\n            if (_1495.z > 0.5f)\n            {\n                int param_34 = _1088 + 2;\n                int param_35 = _1088 + 4;\n                int param_36 = _1088 + 5;\n                float2 param_37 = _1495.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1092 && _1347)\n            {\n                int param_42 = _1088 + 6;\n                float4 _1542 = fa_light_texel(param_42);\n                int param_43 = _1088 + 7;\n                float4 _1547 = fa_light_texel(param_43);\n                bool _1550 = _1542.z > 0.5f;\n                bool _1557;\n                if (!_1550)\n                {\n                    _1557 = _1547.z > 0.5f;\n                }\n                else\n                {\n                    _1557 = _1550;\n                }\n                if (_1557)\n                {\n                    int param_44 = _1088 + 2;\n                    float4 _1564 = fa_light_texel(param_44);\n                    float3 _1568 = normalize(_1564.xyz);\n                    int param_45 = _1088 + 4;\n                    float4 _1573 = fa_light_texel(param_45);\n                    int param_46 = _1088 + 5;\n                    float4 _1578 = fa_light_texel(param_46);\n                    if (_1550)\n                    {\n                        float3 _1586 = -to_light;\n                        float _1593 = _1564.w;\n                        float _1609 = 0.5f / max(dot(_1586, _1568) * (sqrt(max(1.0f - (_1593 * _1593), 0.0f)) / max(_1593, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1542.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1586, _1573.xyz) * _1609), 0.5f - (dot(_1586, _1578.xyz) * _1609));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1547.z > 0.5f)\n                    {\n                        float2 param_49 = _1547.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1568;\n                        float3 param_52 = _1573.xyz;\n                        float3 param_53 = _1578.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12071 = _1101.xyz * atten;\n    if (_1092)\n    {\n        _12071 *= fa_light_tint;\n    }\n    int _1678;\n    if (_1118)\n    {\n        _1678 = 0;\n    }\n    else\n    {\n        _1678 = ((_1104 > 1.5f) && (_1104 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12082 = { l, _12071, atten, 1.0f, dist, _1678 };\n    return _12082;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2432_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2479 = fa_shadow_depth(param, param_1);\n    float _2483;\n    if (conv.x < 0.5f)\n    {\n        _2483 = _2479;\n    }\n    else\n    {\n        _2483 = (conv.y * conv.z) / (conv.z - (_2479 * (conv.z - conv.y)));\n    }\n    return _2483;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2383;\n    if (gl_FragCoord.x >= _735_fa_stereo_px.x)\n    {\n        _2383 = _735_fa_stereo_px.x;\n    }\n    else\n    {\n        _2383 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2383, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2529 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2535 = float2(cos(_2529), sin(_2529));\n    float2 dir = _2535;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2544;\n        if (k < 0.0f)\n        {\n            _2544 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2544 = k;\n        }\n        float _2567 = clamp((_2544 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2585 = sqrt((float(i) + 0.5f) * 0.0625f) * _2567;\n            float2 param_3 = uv + (dir * (_2432_fa_shadow_bias.zw * _2585));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2599 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2599 < (zr - (_2585 * plane)))\n            {\n                sum += _2599;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2627 = sum / cnt;\n        float _2637;\n        if (k < 0.0f)\n        {\n            _2637 = (-k) / max(_2627, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2637 = k;\n        }\n        fa_shadow_want = ((max(zr - _2627, 0.0f) * unit) * _2637) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2535;\n    }\n    float lit = 0.0f;\n    int _2665 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2665; i_1++)\n    {\n        float _2684 = sqrt((float(i_1) + 0.5f) / float(_2665)) * radius;\n        float2 param_7 = uv + (dir * (_2432_fa_shadow_bias.zw * _2684));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2684 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2665);\n}\n\nfloat fa_vsm_sample(int level, float3 world, float3 n, float3 l)\n{\n    int param = level;\n    float4 _2901 = fa_vsm_texel(param);\n    int param_1 = 12;\n    float4 _2905 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    float4 _2909 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    float4 _2912 = fa_vsm_texel(param_3);\n    float _2917 = exp2(float(level));\n    float3 _2922 = _2905.xyz;\n    float3 _2926 = _2909.xyz;\n    float2 _2930 = _2901.xy;\n    float2 _2933 = (0.125f * _2917).xx;\n    float2 _2935 = floor((float2(dot(world, _2922), dot(world, _2926)) - _2930) / _2933);\n    float _2937 = _2935.x;\n    bool _2938 = _2937 < 0.0f;\n    bool _2945;\n    if (!_2938)\n    {\n        _2945 = _2935.y < 0.0f;\n    }\n    else\n    {\n        _2945 = _2938;\n    }\n    bool _2952;\n    if (!_2945)\n    {\n        _2952 = _2937 >= 64.0f;\n    }\n    else\n    {\n        _2952 = _2945;\n    }\n    bool _2959;\n    if (!_2952)\n    {\n        _2959 = _2935.y >= 64.0f;\n    }\n    else\n    {\n        _2959 = _2952;\n    }\n    if (_2959)\n    {\n        return -1.0f;\n    }\n    int2 _2973 = (int2(_2901.zw + 0.5f.xx) + int2(_2935)) & int2(63, 63);\n    int _2981 = (_2973.y * 64) + _2973.x;\n    int param_4 = (1024 * (1 + level)) + (_2981 >> 2);\n    float4 _2991 = fa_vsm_texel(param_4);\n    int _2994 = _2981 & 3;\n    float _2998;\n    if (_2994 == 0)\n    {\n        _2998 = _2991.x;\n    }\n    else\n    {\n        float _3006;\n        if (_2994 == 1)\n        {\n            _3006 = _2991.y;\n        }\n        else\n        {\n            float _3014;\n            if (_2994 == 2)\n            {\n                _3014 = _2991.z;\n            }\n            else\n            {\n                _3014 = _2991.w;\n            }\n            _3006 = _3014;\n        }\n        _2998 = _3006;\n    }\n    if (_2998 < 0.5f)\n    {\n        return -1.0f;\n    }\n    float _3034 = float(_2998 > 8191.5f);\n    int _3043 = int((_2998 - (_3034 * 8192.0f)) + 0.5f) - 1;\n    int _3048 = int(_2912.w + 0.5f);\n    int param_5 = 16;\n    float4 _3051 = fa_vsm_texel(param_5);\n    float _3055 = _2917 * 0.0009765625f;\n    float _3060 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3066 = sqrt(1.0f - (_3060 * _3060));\n    float _3072 = min(_3066 / max(_3060, 0.20000000298023223876953125f), 4.0f);\n    float _3077;\n    if (_2432_fa_shadow_bias.y > 0.0f)\n    {\n        _3077 = _2432_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3077 = _2917 * 0.00146484375f;\n    }\n    float3 _3093 = world + (n * (_3077 * _3066));\n    int _3123 = _3043 / _3048;\n    float2 _3139 = (float2(float(_3043 - (_3123 * _3048)), float(_3123)) * 136.0f) + float2(4.0f, 4.0f + _3051.w);\n    float2 _3145 = _3051.xy;\n    float _3170 = max(_3051.z, 0.001000000047497451305389404296875f);\n    float _3175;\n    if (_2432_fa_shadow_bias.x > 0.0f)\n    {\n        _3175 = _2432_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3175 = _2917 * 0.00146484375f;\n    }\n    fa_vsm_fresh = _3034;\n    float2 param_6 = (_3139 + clamp((((float2(dot(_3093, _2922), dot(_3093, _2926)) - _2930) / _2933) - _2935) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _3145;\n    float4 param_7 = float4((_3139 - 3.5f.xx) / _3145, (_3139 + 131.5f.xx) / _3145);\n    float param_8 = clamp((dot(_3093, _2912.xyz) - _2905.w) * _2909.w, 0.0f, 1.0f) - ((_3175 * (1.0f + (0.5f * _3072))) / _3170);\n    float param_9 = _3055;\n    float param_10 = _3170;\n    float param_11 = _3170 * 0.25f;\n    float param_12 = ((_3055 * min(_3072, 3.0f)) * 0.5f) / _3170;\n    float3 param_13 = 0.0f.xxx;\n    int param_14 = int(_2432_fa_shadow_cfg.z + 0.5f);\n    float param_15 = _2432_fa_shadow_cfg.w;\n    float _3237 = fa_shadow_filter(param_6, param_7, param_8, param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n    return _3237;\n}\n\nfloat fa_vsm_sun(float3 world, float3 n, float3 l)\n{\n    float _3249 = dot(world - _2432_fa_shadow_eye.xyz, _2432_fa_shadow_fwd.xyz);\n    if (_3249 > _2432_fa_shadow_split.x)\n    {\n        return 1.0f;\n    }\n    int param = 15;\n    float4 _3261 = fa_vsm_texel(param);\n    int _3266 = int(_3261.w + 0.5f);\n    float _3281 = log2(max(((_3261.x * _3249) + _3261.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _3261.z;\n    int _3287 = clamp(int(floor(_3281)), 0, _3266);\n    bool _3299 = _3287 < _3266;\n    float _3301;\n    if (((_2432_fa_shadow_cfg.y > 0.0f) && (_3281 > 0.0f)) && _3299)\n    {\n        _3301 = clamp((frac(_3281) - (1.0f - _2432_fa_shadow_cfg.y)) / _2432_fa_shadow_cfg.y, 0.0f, 1.0f);\n    }\n    else\n    {\n        _3301 = 0.0f;\n    }\n    bool _3323 = (int(_2432_fa_shadow_cfg.z + 0.5f) == 2) && _3299;\n    bool wide = _3323;\n    int _3326;\n    if (_3323)\n    {\n        _3326 = min((_3287 + 2), _3266);\n    }\n    else\n    {\n        _3326 = _3287;\n    }\n    int level = _3326;\n    fa_shadow_rmax = 3.5f;\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int shown = -1;\n    float shown_fresh = 0.0f;\n    int _3342 = _3266 + 3;\n    for (int i = 0; i < _3342; i++)\n    {\n        if (level > _3266)\n        {\n            break;\n        }\n        int param_1 = level;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3367 = fa_vsm_sample(param_1, param_2, param_3, param_4);\n        if (wide)\n        {\n            wide = false;\n            bool _3377 = (_3367 >= 0.0f) && (_3367 < 1.0f);\n            bool _3388;\n            if (_3377)\n            {\n                _3388 = (fa_shadow_want * exp2(float(level - _3287))) > 3.5f;\n            }\n            else\n            {\n                _3388 = _3377;\n            }\n            if (!_3388)\n            {\n                level = _3287;\n                continue;\n            }\n            s = _3367;\n            shown = level;\n            shown_fresh = fa_vsm_fresh;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = _3367;\n            break;\n        }\n        if (_3367 < 0.0f)\n        {\n            level++;\n            continue;\n        }\n        s = _3367;\n        shown = level;\n        shown_fresh = fa_vsm_fresh;\n        if ((_3301 <= 0.0f) || (level != _3287))\n        {\n            break;\n        }\n        level++;\n    }\n    fa_shadow_rmax = 16.0f;\n    fa_vsm_level = shown;\n    fa_vsm_fresh = shown_fresh;\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (s2 >= 0.0f)\n    {\n        s = lerp(s, s2, _3301);\n    }\n    float _3448 = max(_2432_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2432_fa_shadow_split.x;\n    return lerp(s, 1.0f, clamp((_3249 - (_2432_fa_shadow_split.x - _3448)) / _3448, 0.0f, 1.0f));\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2422;\n    if (i == 0)\n    {\n        _2422 = _2432_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2438;\n        if (i == 1)\n        {\n            _2438 = _2432_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2446;\n            if (i == 2)\n            {\n                _2446 = _2432_fa_shadow_split.z;\n            }\n            else\n            {\n                _2446 = _2432_fa_shadow_split.w;\n            }\n            _2438 = _2446;\n        }\n        _2422 = _2438;\n    }\n    return _2422;\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2730 = max(_2432_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2735 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2741 = sqrt(1.0f - (_2735 * _2735));\n    float _2749 = min(_2741 / max(_2735, 0.20000000298023223876953125f), 4.0f);\n    float _2754;\n    if (_2432_fa_shadow_bias.y > 0.0f)\n    {\n        _2754 = _2432_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2754 = 1.5f * _2432_fa_shadow_info[ci].x;\n    }\n    float4 _2779 = mul(float4(world + (n * (_2754 * _2741)), 1.0f), _2432_fa_shadow_mat[ci]);\n    float _2786 = _2779.x;\n    bool _2789 = _2786 < _2432_fa_shadow_rect[ci].x;\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2786 > _2432_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    bool _2807;\n    if (!_2798)\n    {\n        _2807 = _2779.y < _2432_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2807 = _2798;\n    }\n    bool _2816;\n    if (!_2807)\n    {\n        _2816 = _2779.y > _2432_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2816 = _2807;\n    }\n    bool _2823;\n    if (!_2816)\n    {\n        _2823 = _2779.z > 1.0f;\n    }\n    else\n    {\n        _2823 = _2816;\n    }\n    if (_2823)\n    {\n        return -1.0f;\n    }\n    float _2831;\n    if (_2432_fa_shadow_bias.x > 0.0f)\n    {\n        _2831 = _2432_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2831 = 1.5f * _2432_fa_shadow_info[ci].x;\n    }\n    float2 param = _2779.xy;\n    float4 param_1 = _2432_fa_shadow_rect[ci];\n    float param_2 = _2779.z - ((_2831 * (1.0f + (0.5f * _2749))) / _2730);\n    float param_3 = _2432_fa_shadow_info[ci].x;\n    float param_4 = _2730;\n    float param_5 = _2730 * 0.25f;\n    float param_6 = ((_2432_fa_shadow_info[ci].x * min(_2749, 3.0f)) * 0.5f) / _2730;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2432_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2432_fa_shadow_cfg.w;\n    float _2884 = fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n    return _2884;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_735_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3783 = int(_2432_fa_shadow_cfg.x + 0.5f);\n    if (_3783 < 1)\n    {\n        return 1.0f;\n    }\n    if (_2432_fa_shadow_lcfg.y > 0.5f)\n    {\n        float3 param = world;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _3800 = fa_vsm_sun(param, param_1, param_2);\n        return _3800;\n    }\n    float _3811 = dot(world - _2432_fa_shadow_eye.xyz, _2432_fa_shadow_fwd.xyz);\n    int param_3 = _3783 - 1;\n    if (_3811 > fa_shadow_split_at(param_3))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3823 = _3783 > 1;\n    bool _3830;\n    if (_3823)\n    {\n        _3830 = _3811 > _2432_fa_shadow_split.x;\n    }\n    else\n    {\n        _3830 = _3823;\n    }\n    if (_3830)\n    {\n        ci = 1;\n    }\n    bool _3834 = _3783 > 2;\n    bool _3841;\n    if (_3834)\n    {\n        _3841 = _3811 > _2432_fa_shadow_split.y;\n    }\n    else\n    {\n        _3841 = _3834;\n    }\n    if (_3841)\n    {\n        ci = 2;\n    }\n    bool _3845 = _3783 > 3;\n    bool _3852;\n    if (_3845)\n    {\n        _3852 = _3811 > _2432_fa_shadow_split.z;\n    }\n    else\n    {\n        _3852 = _3845;\n    }\n    if (_3852)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3863 = min(_3783, 4);\n    float _3904;\n    for (int c = ci; c < _3863; c++)\n    {\n        int param_4 = c;\n        float3 param_5 = world;\n        float3 param_6 = n;\n        float3 param_7 = l;\n        float _3883 = fa_shadow_cascade(param_4, param_5, param_6, param_7);\n        if (s >= 0.0f)\n        {\n            s2 = _3883;\n            break;\n        }\n        if (_3883 < 0.0f)\n        {\n            continue;\n        }\n        s = _3883;\n        ci = c;\n        if (_2432_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_8 = ci - 1;\n                _3904 = fa_shadow_split_at(param_8);\n            }\n            else\n            {\n                _3904 = _2432_fa_shadow_fwd.w;\n            }\n            int param_9 = ci;\n            float _3923 = _2432_fa_shadow_cfg.y * max(fa_shadow_split_at(param_9) - _3904, 9.9999997473787516355514526367188e-05f);\n            int param_10 = ci;\n            t = clamp((_3811 - (fa_shadow_split_at(param_10) - _3923)) / _3923, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3955;\n        if ((ci + 1) < _3783)\n        {\n            _3955 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3955 = 1.0f;\n        }\n        s = lerp(s, _3955, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4124 = _735_fa_ct_b.y > 0.5f;\n    bool _4130;\n    if (_4124)\n    {\n        _4130 = _735_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4130 = _4124;\n    }\n    if (_4130)\n    {\n        float _4144 = dot(_735_fa_ct_fwd.xyz, fa_world_pos) + _735_fa_ct_fwd.w;\n        float4 _4152 = float4(fa_world_pos, 1.0f);\n        float _4158 = dot(_735_fa_ct_vpw, _4152);\n        if (_4158 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4177 = float2(dot(_735_fa_ct_vpx, _4152), dot(_735_fa_ct_vpy, _4152)) / _4158.xx;\n            float _4182 = (_4177.x * 0.5f) + 0.5f;\n            float _4186;\n            if (_735_fa_ct_a.y > 0.5f)\n            {\n                _4186 = (_4177.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4186 = 0.5f - (_4177.y * 0.5f);\n            }\n            bool _4202 = _4182 >= 0.0f;\n            bool _4208;\n            if (_4202)\n            {\n                _4208 = _4182 < 1.0f;\n            }\n            else\n            {\n                _4208 = _4202;\n            }\n            bool _4214;\n            if (_4208)\n            {\n                _4214 = _4186 >= 0.0f;\n            }\n            else\n            {\n                _4214 = _4208;\n            }\n            bool _4220;\n            if (_4214)\n            {\n                _4220 = _4186 < 1.0f;\n            }\n            else\n            {\n                _4220 = _4214;\n            }\n            if (_4220)\n            {\n                float4 _4245 = fa_screen_tex.Load(int3(clamp(int2(float2(_4182, _4186) * _735_fa_ct_a.zw), int2(0, 0), int2(_735_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4248 = _4245.w > 0.5f;\n                bool _4264;\n                if (_4248)\n                {\n                    _4264 = abs(_4144 - _4245.x) <= (((0.00200000009499490261077880859375f * _4144) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4264 = _4248;\n                }\n                if (_4264)\n                {\n                    rt_hit = true;\n                    rt_vis = _4245.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4271 = !rt_hit;\n    bool _4278;\n    if (!_4271)\n    {\n        _4278 = _735_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4278 = _4271;\n    }\n    if (_4278)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4287 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4287;\n    }\n    if (rt_hit)\n    {\n        float _4294;\n        if (_735_fa_ct_b.z > 0.5f)\n        {\n            _4294 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4294 = rt_vis;\n        }\n        return _4294;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4317 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4320 = _4317.w > 0.5f;\n    bool _4330;\n    if (_4320)\n    {\n        _4330 = abs(d - _4317.x) <= tol;\n    }\n    else\n    {\n        _4330 = _4320;\n    }\n    if (_4330)\n    {\n        best = min(best, mod(floor(_4317.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3463 = _735_fa_pbr.z < 0.5f;\n    bool _3470;\n    if (!_3463)\n    {\n        _3470 = _2432_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3470 = _3463;\n    }\n    if (_3470)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2432_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3483 = fa_light_texel(param);\n    float _3484 = _3483.x;\n    if (_3484 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3493 = int(_3484 + 0.5f);\n    int param_1 = _3493;\n    float4 _3497 = fa_light_texel(param_1);\n    int param_2 = _3493 + 1;\n    float4 _3502 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3505 = _3497.y;\n    if (_3505 > 0.0f)\n    {\n        float _3522 = 1.0f - smoothstep(0.75f * _3505, _3505, length(world - _2432_fa_shadow_eye.xyz));\n        fade = _3522;\n        if (_3522 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_3497.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3546 = (_3493 + 2) + (face * 6);\n    int param_4 = _3546;\n    int param_5 = _3546 + 1;\n    int param_6 = _3546 + 3;\n    float4 _3560 = fa_light_texel(param_6);\n    int param_7 = _3546 + 4;\n    float4 _3565 = fa_light_texel(param_7);\n    int param_8 = _3546 + 5;\n    float4 _3570 = fa_light_texel(param_8);\n    float _3582 = _3570.x * max(dot(_3560, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3587 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3610 = clamp(dot(n, _3560.xyz), -1.0f, 1.0f);\n    float _3629 = min(sqrt(1.0f - (_3610 * _3610)) / max(abs(dot(n, world - lpos)) / max(dot(_3560, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3632 = _3502.y;\n    float _3634;\n    if (_3632 > 0.0f)\n    {\n        _3634 = _3632;\n    }\n    else\n    {\n        _3634 = 1.5f * _3582;\n    }\n    float4 _3654 = float4(world + (n * (_3634 * sqrt(1.0f - (_3587 * _3587)))), 1.0f);\n    float _3658 = dot(_3560, _3654);\n    float _3661 = _3570.y;\n    if (_3658 < _3661)\n    {\n        return 1.0f;\n    }\n    float2 _3676 = float2(dot(fa_light_texel(param_4), _3654), dot(fa_light_texel(param_5), _3654)) / _3658.xx;\n    float _3678 = _3676.x;\n    bool _3681 = _3678 < _3565.x;\n    bool _3690;\n    if (!_3681)\n    {\n        _3690 = _3678 > _3565.z;\n    }\n    else\n    {\n        _3690 = _3681;\n    }\n    bool _3699;\n    if (!_3690)\n    {\n        _3699 = _3676.y < _3565.y;\n    }\n    else\n    {\n        _3699 = _3690;\n    }\n    bool _3708;\n    if (!_3699)\n    {\n        _3708 = _3676.y > _3565.w;\n    }\n    else\n    {\n        _3708 = _3699;\n    }\n    if (_3708)\n    {\n        return 1.0f;\n    }\n    float _3714 = _3502.x;\n    float _3716;\n    if (_3714 > 0.0f)\n    {\n        _3716 = _3714;\n    }\n    else\n    {\n        _3716 = 1.5f * _3582;\n    }\n    float2 param_9 = _3676;\n    float4 param_10 = _3565;\n    float param_11 = _3658 - (_3716 * (1.0f + (0.5f * _3629)));\n    float param_12 = _3582;\n    float param_13 = 1.0f;\n    float param_14 = _3570.z * 0.25f;\n    float param_15 = (_3582 * min(_3629, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3661, _3570.z);\n    int param_17 = int(_3497.z + 0.5f);\n    float param_18 = _3497.w;\n    float _3767 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return lerp(1.0f, _3767, fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4350 = _735_fa_ct_b.w > 0.5f;\n    bool _4356;\n    if (_4350)\n    {\n        _4356 = _735_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4356 = _4350;\n    }\n    bool _4362;\n    if (_4356)\n    {\n        _4362 = _2432_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4362 = _4356;\n    }\n    if (_4362)\n    {\n        int param = (int(_2432_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4374 = fa_light_texel(param);\n        float _4375 = _4374.z;\n        if (_4375 > 0.5f)\n        {\n            traced = true;\n            float _4388 = dot(_735_fa_ct_fwd.xyz, world) + _735_fa_ct_fwd.w;\n            float _4394 = ((0.00200000009499490261077880859375f * _4388) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _4400 = float4(world, 1.0f);\n            float _4405 = dot(_735_fa_ct_vpw, _4400);\n            if (_4405 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4422 = float2(dot(_735_fa_ct_vpx, _4400), dot(_735_fa_ct_vpy, _4400)) / _4405.xx;\n                float _4427 = (_4422.x * 0.5f) + 0.5f;\n                float _4431;\n                if (_735_fa_ct_a.y > 0.5f)\n                {\n                    _4431 = (_4422.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4431 = 0.5f - (_4422.y * 0.5f);\n                }\n                bool _4447 = _4427 >= 0.0f;\n                bool _4453;\n                if (_4447)\n                {\n                    _4453 = _4427 < 1.0f;\n                }\n                else\n                {\n                    _4453 = _4447;\n                }\n                bool _4459;\n                if (_4453)\n                {\n                    _4459 = _4431 >= 0.0f;\n                }\n                else\n                {\n                    _4459 = _4453;\n                }\n                bool _4465;\n                if (_4459)\n                {\n                    _4465 = _4431 < 1.0f;\n                }\n                else\n                {\n                    _4465 = _4459;\n                }\n                if (_4465)\n                {\n                    int2 _4472 = int2(_735_fa_ct_a.zw);\n                    int2 _4483 = clamp(int2(float2(_4427, _4431) * _735_fa_ct_a.zw), int2(0, 0), _4472 - int2(1, 1));\n                    float _4487;\n                    if (_4375 < 1.5f)\n                    {\n                        _4487 = 1.0f;\n                    }\n                    else\n                    {\n                        _4487 = (_4375 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4502 = fa_screen_tex.Load(int3(_4483, 0));\n                    bool _4505 = _4502.w > 0.5f;\n                    bool _4515;\n                    if (_4505)\n                    {\n                        _4515 = abs(_4388 - _4502.x) <= _4394;\n                    }\n                    else\n                    {\n                        _4515 = _4505;\n                    }\n                    if (_4515)\n                    {\n                        best = mod(floor(_4502.z / _4487), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4483 + int2(-1, -1);\n                        int2 param_2 = _4472;\n                        float param_3 = _4388;\n                        float param_4 = _4394;\n                        float param_5 = _4487;\n                        float param_6 = best;\n                        float _4540 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4540;\n                        int2 param_7 = _4483 + int2(0, -1);\n                        int2 param_8 = _4472;\n                        float param_9 = _4388;\n                        float param_10 = _4394;\n                        float param_11 = _4487;\n                        float param_12 = _4540;\n                        float _4555 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4555;\n                        int2 param_13 = _4483 + int2(1, -1);\n                        int2 param_14 = _4472;\n                        float param_15 = _4388;\n                        float param_16 = _4394;\n                        float param_17 = _4487;\n                        float param_18 = _4555;\n                        float _4570 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4570;\n                        int2 param_19 = _4483 + int2(-1, 0);\n                        int2 param_20 = _4472;\n                        float param_21 = _4388;\n                        float param_22 = _4394;\n                        float param_23 = _4487;\n                        float param_24 = _4570;\n                        float _4585 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4585;\n                        int2 param_25 = _4483 + int2(1, 0);\n                        int2 param_26 = _4472;\n                        float param_27 = _4388;\n                        float param_28 = _4394;\n                        float param_29 = _4487;\n                        float param_30 = _4585;\n                        float _4600 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4600;\n                        int2 param_31 = _4483 + int2(-1, 1);\n                        int2 param_32 = _4472;\n                        float param_33 = _4388;\n                        float param_34 = _4394;\n                        float param_35 = _4487;\n                        float param_36 = _4600;\n                        float _4615 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4615;\n                        int2 param_37 = _4483 + int2(0, 1);\n                        int2 param_38 = _4472;\n                        float param_39 = _4388;\n                        float param_40 = _4394;\n                        float param_41 = _4487;\n                        float param_42 = _4615;\n                        float _4630 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4630;\n                        int2 param_43 = _4483 + int2(1, 1);\n                        int2 param_44 = _4472;\n                        float param_45 = _4388;\n                        float param_46 = _4394;\n                        float param_47 = _4487;\n                        float param_48 = _4630;\n                        float _4645 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4645;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4648 = !traced;\n    bool _4655;\n    if (!_4648)\n    {\n        _4655 = _735_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4655 = _4648;\n    }\n    if (_4655)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _4668 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4668;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6802 = _735_fa_ct_a.x < 0.5f;\n    bool _6809;\n    if (!_6802)\n    {\n        _6809 = _2432_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6809 = _6802;\n    }\n    if (_6809)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2432_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6822 = fa_light_texel(param);\n    float _6823 = _6822.y;\n    float len = _6823;\n    if (_6823 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6833 = _735_fa_stereo_px.x > 0.0f;\n    bool _6841;\n    if (_6833)\n    {\n        _6841 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n    }\n    else\n    {\n        _6841 = _6833;\n    }\n    float4 _6842;\n    if (_6841)\n    {\n        _6842 = _735_fa_camera_pos_r;\n    }\n    else\n    {\n        _6842 = _735_fa_camera_pos;\n    }\n    float _6853 = length(world - _6842.xyz);\n    float _6862 = 1.0f - smoothstep(0.5f * _735_fa_ct_b.x, _735_fa_ct_b.x, _6853);\n    if (_6862 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6868 = len;\n    float _6871 = min(_6868, 0.89999997615814208984375f * dist);\n    len = _6871;\n    float _6876 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6853);\n    float _6881 = _6876 + (0.5f * _6871);\n    float3 _6887 = world + (gn * _6876);\n    float _6889 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6950;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6904 = (float(k) + _6889) * 0.083333335816860198974609375f;\n        float3 _6912 = _6887 + (l * (_6904 * len));\n        float4 _6918 = float4(_6912, 1.0f);\n        float _6923 = dot(_735_fa_ct_vpw, _6918);\n        if (_6923 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6941 = float2(dot(_735_fa_ct_vpx, _6918), dot(_735_fa_ct_vpy, _6918)) / _6923.xx;\n        float _6945 = _6941.x * 0.5f;\n        float _6946 = _6945 + 0.5f;\n        if (_735_fa_ct_a.y > 0.5f)\n        {\n            _6950 = (_6941.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6950 = 0.5f - (_6941.y * 0.5f);\n        }\n        bool _6966 = _6946 < 0.0f;\n        bool _6973;\n        if (!_6966)\n        {\n            _6973 = _6946 >= 1.0f;\n        }\n        else\n        {\n            _6973 = _6966;\n        }\n        bool _6980;\n        if (!_6973)\n        {\n            _6980 = _6950 < 0.0f;\n        }\n        else\n        {\n            _6980 = _6973;\n        }\n        bool _6987;\n        if (!_6980)\n        {\n            _6987 = _6950 >= 1.0f;\n        }\n        else\n        {\n            _6987 = _6980;\n        }\n        if (_6987)\n        {\n            break;\n        }\n        float4 _7011 = fa_screen_tex.Load(int3(clamp(int2(float2(_6946, _6950) * _735_fa_ct_a.zw), int2(0, 0), int2(_735_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7011.w < 0.5f)\n        {\n            continue;\n        }\n        float _7029 = (dot(_735_fa_ct_fwd.xyz, _6912) + _735_fa_ct_fwd.w) - _7011.x;\n        if ((_7029 > _6876) && (_7029 < _6881))\n        {\n            occ = max(occ, (1.0f - (_6904 * _6904)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6946, 0.5f - _6945), min(_6950, 1.0f - _6950))));\n        }\n    }\n    return 1.0f - (occ * _6862);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7689 = fa_baked_keep(param);\n    if (_7689 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12152 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12152;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7715 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12154 = _7715.color;\n    float _12155 = _7715.attenuation;\n    float _12156 = _7715.shadow;\n    bool _7718 = _7715.type == 0;\n    if (_7718 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7715.direction;\n        float _7729 = fa_shadow_factor(param_5, param_6);\n        _12156 = _7729;\n        _12154 *= _7729;\n    }\n    else\n    {\n        bool _7740 = _7715.type != 0;\n        bool _7746;\n        if (_7740)\n        {\n            _7746 = _12155 > 0.0f;\n        }\n        else\n        {\n            _7746 = _7740;\n        }\n        if (_7746)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7715.direction;\n            float _7765 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12156 = _7765;\n            _12154 *= _7765;\n        }\n    }\n    bool _7775 = _735_fa_ct_a.x > 0.5f;\n    bool _7781;\n    if (_7775)\n    {\n        _7781 = _12155 > 0.0f;\n    }\n    else\n    {\n        _7781 = _7775;\n    }\n    if (_7781)\n    {\n        float _7788;\n        if (_7718)\n        {\n            _7788 = 1000000000.0f;\n        }\n        else\n        {\n            _7788 = _7715._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7715.direction;\n        float param_18 = _7788;\n        float _7806 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12156 *= _7806;\n        _12154 *= _7806;\n    }\n    float _7819 = _12155;\n    float _7820 = _7819 * _7689;\n    _12155 = _7820;\n    float3 _7824 = _12154;\n    float3 _7825 = _7824 * _7689;\n    _12154 = _7825;\n    LightSample _12171 = { _7715.direction, _7825, _7820, _12156, _7715._distance, _7715.type };\n    return _12171;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7896 = v - (n * dot(v, n));\n    float3 t = _7896;\n    float _7900 = dot(_7896, _7896);\n    float l2 = _7900;\n    if (_7900 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7910;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7910 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7910 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7910;\n        l2 = dot(_7910, _7910);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _8297;\n    if ((j == 0) || (j == 7))\n    {\n        _8297 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8307;\n        if ((j == 3) || (j == 4))\n        {\n            _8307 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8307 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8297 = _8307;\n    }\n    float _8328;\n    if ((j == 1) || (j == 2))\n    {\n        _8328 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8337;\n        if ((j == 5) || (j == 6))\n        {\n            _8337 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8337 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8328 = _8337;\n    }\n    return (pc + (ex * _8297)) + (ey * _8328);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7945 = dot(a, a);\n    float _7949 = dot(b, b);\n    if ((_7945 < 1.0000000195414813782625560981111e-24f) || (_7949 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7963 = a * rsqrt(_7945);\n    float3 _7968 = b * rsqrt(_7949);\n    float _7972 = dot(_7963, _7968);\n    float _7975 = abs(_7972);\n    float g = (((((((((((0.0416471660137176513671875f * _7975) - 0.1924748718738555908203125f) * _7975) + 0.4179156124591827392578125f) * _7975) - 0.616057217121124267578125f) * _7975) + 0.777722418308258056640625f) * _7975) - 0.999542415142059326171875f) * _7975) + 1.570791721343994140625f;\n    if (_7972 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7972 * _7972), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7963, _7968) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8032 = a.z > 0.0f;\n    bool _8036 = b.z > 0.0f;\n    if (_8032 && _8036)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8032 != _8036)\n        {\n            float3 _8071 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8071.z = 0.0f;\n            if (_8032)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8071;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8071;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8071;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8071;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _8120 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _8146 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _8172 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _8198 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _8120;\n    float3 param_1 = _8146;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _8146;\n    float3 param_7 = _8172;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _8172;\n    float3 param_13 = _8198;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _8198;\n    float3 param_19 = _8120;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _8366 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _8384;\n    for (int k = 0; k < (2 * _8366); k++)\n    {\n        bool _8381 = k >= _8366;\n        if (_8381)\n        {\n            _8384 = k - _8366;\n        }\n        else\n        {\n            _8384 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8366 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8430 = 2 * _8384;\n            int param_4 = _8430 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8430 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8430 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _8467 = _8381.xxxx;\n        float4 param_16 = float4(_8467.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _8467.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _8467.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _8467.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8478 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8381)\n        {\n            float2 _12444 = sum;\n            _12444.y = _12444.y + _8478;\n            sum = _12444;\n        }\n        else\n        {\n            float2 _12447 = sum;\n            _12447.x = _12447.x + _8478;\n            sum = _12447;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8502 = fa_light_base(param);\n    int param_1 = _8502;\n    int param_2 = _8502 + 1;\n    int param_3 = _8502 + 2;\n    int param_4 = _8502 + 4;\n    float4 _8524 = fa_light_texel(param_4);\n    int param_5 = _8502 + 5;\n    float4 _8529 = fa_light_texel(param_5);\n    int param_6 = _8502 + 6;\n    float4 _8534 = fa_light_texel(param_6);\n    float _8535 = _8534.w;\n    float3 _8540 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8542 = _8535 < 1.5f;\n    bool _8549;\n    if (_8542)\n    {\n        _8549 = dot(normalize(fa_light_texel(param_3).xyz), _8540) >= 0.0f;\n    }\n    else\n    {\n        _8549 = _8542;\n    }\n    if (_8549)\n    {\n        return 0.0f.xxx;\n    }\n    bool _8558 = (_8535 > 0.5f) && _8542;\n    float _8562 = _8558 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8565 = _8524.xyz;\n    float _8567 = _8524.w;\n    float3 _8573 = _8529.xyz;\n    float _8575 = _8529.w;\n    float3 up = _8573 * (_8575 * _8562);\n    float _8581;\n    if (_8558)\n    {\n        _8581 = (3.1415927410125732421875f * _8567) * _8567;\n    }\n    else\n    {\n        _8581 = (4.0f * _8567) * _8575;\n    }\n    if (_8535 > 1.5f)\n    {\n        float3 _8607 = cross(_8565, -_8540);\n        float3 perp = _8607;\n        float _8611 = dot(_8607, _8607);\n        float3 _8614;\n        if (_8611 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8614 = perp * rsqrt(_8611);\n        }\n        else\n        {\n            _8614 = _8573;\n        }\n        perp = _8614;\n        up = _8614 * _8575;\n    }\n    float _8635 = max(_8581, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8645 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8645;\n    float3 param_10 = n;\n    float3 param_11 = _8540;\n    float3 param_12 = _8645;\n    float3 param_13 = n;\n    float3 param_14 = _8565 * (_8567 * _8562);\n    float3 param_15 = _8645;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8676 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8676;\n    float2 param_21 = _8676 + float2(64.0f, 0.0f);\n    float4 _8686 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8535;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8698 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8698.x) + (((f0 * _8686.x) + ((f90.xxx - f0) * _8686.y)) * _8698.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_8540, _8540)) + _8635) / _8635) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6413 = 1.0f / alpha;\n    return ((2.0f + _6413) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _6413)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _6448 = max(dot(L.nc, l), 0.0f);\n    float _6454 = max(dot(L.nc, h), 0.0f);\n    float _6463 = ((_6454 * _6454) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _6463) * _6463)) * (0.5f / max(lerp((2.0f * _6448) * L.coat_ndv, _6448 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _6448)) * _6448;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8735;\n    if (L.sheen_on)\n    {\n        _8735 = L.sheen_scale;\n    }\n    else\n    {\n        _8735 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8735);\n    float3 _8748 = normalize(l + v);\n    int param = li;\n    float3 _8759 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8768 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8748), 0.0f);\n        float param_3 = _8768;\n        float param_4 = ndv;\n        result += ((L.sheen * _8759) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8768)) * _8768) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8748;\n        float param_8 = max(dot(v, _8748), 0.0f);\n        result += (_8759 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6316 = tdh / at;\n    float _6320 = bdh / ab;\n    float _6332 = ((_6316 * _6316) + (_6320 * _6320)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _6332) * _6332);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _6516 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _6520 = max(_6516 * 0.25f, 1.0f);\n    float _6542 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6546 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _6542) * pow(sqrt(max(1.0f - (_6542 * _6542), 0.0f)), _6516)) * (_6516 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _6546) * pow(sqrt(max(1.0f - (_6546 * _6546), 0.0f)), _6520)) * (_6520 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6593 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6606 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6672 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6672) * _6672);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6606 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6593);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6606;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6606 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6593, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6593));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5580 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5583 = _5580.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5583 * _5583, exp2((-9.27999973297119140625f) * ndv)) * _5583) + _5580.y)) + _5580.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5013 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5020 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5027 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5033 = dot(bx.xyz, d);\n    float _5037 = dot(by.xyz, d);\n    float _5041 = dot(bz.xyz, d);\n    float _5047;\n    if (_5033 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5047 = (1.0f - _5013) / _5033;\n    }\n    else\n    {\n        float _5061;\n        if (_5033 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5061 = ((-1.0f) - _5013) / _5033;\n        }\n        else\n        {\n            _5061 = 1000000015047466219876688855040.0f;\n        }\n        _5047 = _5061;\n    }\n    float tx = _5047;\n    float _5078;\n    if (_5037 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5078 = (1.0f - _5020) / _5037;\n    }\n    else\n    {\n        float _5091;\n        if (_5037 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5091 = ((-1.0f) - _5020) / _5037;\n        }\n        else\n        {\n            _5091 = 1000000015047466219876688855040.0f;\n        }\n        _5078 = _5091;\n    }\n    float ty = _5078;\n    float _5107;\n    if (_5041 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5107 = (1.0f - _5027) / _5041;\n    }\n    else\n    {\n        float _5120;\n        if (_5041 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5120 = ((-1.0f) - _5027) / _5041;\n        }\n        else\n        {\n            _5120 = 1000000015047466219876688855040.0f;\n        }\n        _5107 = _5120;\n    }\n    float _5132 = tx;\n    float _5135 = (_5132 > 0.0f) ? _5132 : 1000000015047466219876688855040.0f;\n    tx = _5135;\n    float _5136 = ty;\n    float _5139 = (_5136 > 0.0f) ? _5136 : 1000000015047466219876688855040.0f;\n    ty = _5139;\n    float _5149 = min(_5135, min(_5139, (_5107 > 0.0f) ? _5107 : 1000000015047466219876688855040.0f));\n    if (_5149 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5165 = (fa_world_pos + (d * _5149)) - posw.xyz;\n    float3 _5170;\n    if (dot(_5165, _5165) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5170 = normalize(_5165);\n    }\n    else\n    {\n        _5170 = d;\n    }\n    return _5170;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4846;\n    if (lv == 0)\n    {\n        _4846 = 0.0f;\n    }\n    else\n    {\n        _4846 = res + 2.0f;\n    }\n    float _4856;\n    if (lv == 0)\n    {\n        _4856 = 0.0f;\n    }\n    else\n    {\n        _4856 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4846, _4856)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4902;\n    if (res > 64.5f)\n    {\n        _4902 = 5.0f;\n    }\n    else\n    {\n        _4902 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4917 = clamp(rough, 0.0f, 1.0f) * (_4902 - 1.0f);\n    int _4924 = int(min(floor(_4917), _4902 - 2.0f));\n    float _4929 = _4917 - float(_4924);\n    float3 param = d;\n    float2 _4933 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4924;\n    float2 param_4 = _4933;\n    float3 _4943 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4929 < 0.00200000009499490261077880859375f)\n    {\n        return _4943;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4924 + 1;\n    float2 param_8 = _4933;\n    return lerp(_4943, fa_probe_level(param_5, param_6, param_7, param_8), _4929.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5196 = (1.0f - _735_fa_rpa_tile.w) - _735_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5200 = _5196 > 0.0005000000237487256526947021484375f;\n    bool _5207;\n    if (_5200)\n    {\n        _5207 = _735_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5207 = _5200;\n    }\n    if (_5207)\n    {\n        float _5213 = rough * rough;\n        float _5242 = 0.60000002384185791015625f * _5213;\n        outc = lerp(lerp(_735_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_735_fa_env_horizon.xyz, _735_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5213)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5242, 0.0500000007450580596923828125f + _5242, d.y).xxx), ((_735_fa_env_sky.xyz + _735_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5213 * 0.60000002384185791015625f).xxx) * _5196;\n    }\n    float4 _5306;\n    float4 _5327;\n    float4 _5341;\n    float4 _5355;\n    float4 _5369;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _735_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5196;\n        bool _5296;\n        if (_5200)\n        {\n            _5296 = _735_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5296 = _5200;\n        }\n        bool run = _5296;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5306 = _735_fa_rpa_tile;\n            }\n            else\n            {\n                _5306 = _735_fa_rpb_tile;\n            }\n            origin = _5306.xy;\n            res = _5306.z;\n            wgt = _5306.w;\n            run = _5306.w > 0.0f;\n            if (t == 1)\n            {\n                _5327 = _735_fa_rpa_pos;\n            }\n            else\n            {\n                _5327 = _735_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5341 = _735_fa_rpa_bx;\n            }\n            else\n            {\n                _5341 = _735_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5355 = _735_fa_rpa_by;\n            }\n            else\n            {\n                _5355 = _735_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5369 = _735_fa_rpa_bz;\n            }\n            else\n            {\n                _5369 = _735_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5327;\n                float4 param_2 = _5341;\n                float4 param_3 = _5355;\n                float4 param_4 = _5369;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6136 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6136, _6136) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6136), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6164;\n            if (L.aniso >= 0.0f)\n            {\n                _6164 = L.b;\n            }\n            else\n            {\n                _6164 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6164, v), _6164), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6195 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6195.x) + (L.f90.xxx * _6195.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6265 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6265.x) + _6265.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_735_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_735_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7133 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7137 = fa_xm_origin(param_1);\n    float2 _7143 = (uv * _7133) - 0.5f.xx;\n    float2 _7146 = frac(_7143);\n    float2 _7149 = floor(_7143);\n    float2 param_2 = _7133;\n    float2 param_3 = _7137;\n    float2 param_4 = _7149;\n    float2 param_5 = _7133;\n    float2 param_6 = _7137;\n    float2 param_7 = _7149 + float2(1.0f, 0.0f);\n    float2 param_8 = _7133;\n    float2 param_9 = _7137;\n    float2 param_10 = _7149 + float2(0.0f, 1.0f);\n    float2 param_11 = _7133;\n    float2 param_12 = _7137;\n    float2 param_13 = _7149 + 1.0f.xx;\n    float3 _7191 = _7146.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7191), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7191), _7146.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _7210 = max(_735_fa_tr_b.w - 1.0f, 0.0f);\n    float _7214 = clamp(lod, 0.0f, _7210);\n    int _7218 = int(floor(_7214));\n    int param = _7218;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _7228 = float(_7218);\n    float _7229 = _7214 - _7228;\n    bool _7231 = _7229 > 0.001000000047497451305389404296875f;\n    bool _7238;\n    if (_7231)\n    {\n        _7238 = _7228 < _7210;\n    }\n    else\n    {\n        _7238 = _7231;\n    }\n    if (_7238)\n    {\n        int param_2 = _7218 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _7229.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7264 = fa_env_brdf(param, param_1);\n    float3 _7288 = ((1.0f.xxx - clamp((f0 * _7264.x) + (f90.xxx * _7264.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _7288;\n    float _7294 = max(s.thickness, 0.0f);\n    bool _7299 = _7294 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _7299)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _7294);\n    }\n    bool _7324 = _735_fa_tr_a.w > 1.5f;\n    bool _7330;\n    if (_7324)\n    {\n        _7330 = _735_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _7330 = _7324;\n    }\n    bool _7337;\n    if (!_7330)\n    {\n        _7337 = _735_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _7337 = _7330;\n    }\n    if (_7337)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _7352 = float4(fa_world_pos, 1.0f);\n    float _7357 = dot(_735_fa_ct_vpw, _7352);\n    float2 uv0 = 0.5f.xx;\n    if (_7357 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _7375 = float2(dot(_735_fa_ct_vpx, _7352), dot(_735_fa_ct_vpy, _7352)) / _7357.xx;\n        float _7383;\n        if (_735_fa_ct_a.y > 0.5f)\n        {\n            _7383 = (_7375.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7383 = 0.5f - (_7375.y * 0.5f);\n        }\n        uv0 = float2((_7375.x * 0.5f) + 0.5f, _7383);\n    }\n    if (_735_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _7404 = fa_xm_size(param_2);\n        float2 _7412 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _7404);\n        if (fa_screen_tex.Load(int3(int2(_7412), 0)).w > 0.5f)\n        {\n            int _7432 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7455 = abs(dx) > _7432;\n                    bool _7463;\n                    if (!_7455)\n                    {\n                        _7463 = abs(dy) > _7432;\n                    }\n                    else\n                    {\n                        _7463 = _7455;\n                    }\n                    if (_7463)\n                    {\n                        continue;\n                    }\n                    float4 _7484 = fa_screen_tex.Load(int3(int2(clamp(_7412 + float2(float(dx), float(dy)), 0.0f.xx, _7404 - 1.0f.xx)), 0));\n                    if (_7484.w > 0.5f)\n                    {\n                        acc += _7484.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _7288 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_7299)\n    {\n        float4 _7532 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _7294), 1.0f);\n        float _7537 = dot(_735_fa_ct_vpw, _7532);\n        uv = 0.5f.xx;\n        if (_7537 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _7554 = float2(dot(_735_fa_ct_vpx, _7532), dot(_735_fa_ct_vpy, _7532)) / _7537.xx;\n            float _7562;\n            if (_735_fa_ct_a.y > 0.5f)\n            {\n                _7562 = (_7554.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _7562 = 0.5f - (_7554.y * 0.5f);\n            }\n            uv = float2((_7554.x * 0.5f) + 0.5f, _7562);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_735_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2432_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if (_2432_fa_shadow_lcfg.y > 0.5f)\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _3996 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _3999;\n            if (_3996 == 0)\n            {\n                _3999 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4007;\n                if (_3996 == 1)\n                {\n                    _4007 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4015;\n                    if (_3996 == 2)\n                    {\n                        _4015 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4023;\n                        if (_3996 == 3)\n                        {\n                            _4023 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4033 = (_3996 == 4).xxx;\n                            _4023 = float3(_4033.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4033.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4033.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4015 = _4023;\n                    }\n                    _4007 = _4015;\n                }\n                _3999 = _4007;\n            }\n            paint = lerp(_3999, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4055 = int(_2432_fa_shadow_cfg.x + 0.5f);\n    float _4065 = dot(world - _2432_fa_shadow_eye.xyz, _2432_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4068 = _4055 > 0;\n    bool _4077;\n    if (_4068)\n    {\n        int param = _4055 - 1;\n        _4077 = _4065 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4077 = _4068;\n    }\n    if (_4077)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4081 = _4055 > 1;\n        bool _4088;\n        if (_4081)\n        {\n            _4088 = _4065 > _2432_fa_shadow_split.x;\n        }\n        else\n        {\n            _4088 = _4081;\n        }\n        if (_4088)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4092 = _4055 > 2;\n        bool _4099;\n        if (_4092)\n        {\n            _4099 = _4065 > _2432_fa_shadow_split.y;\n        }\n        else\n        {\n            _4099 = _4092;\n        }\n        if (_4099)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4103 = _4055 > 3;\n        bool _4110;\n        if (_4103)\n        {\n            _4110 = _4065 > _2432_fa_shadow_split.z;\n        }\n        else\n        {\n            _4110 = _4103;\n        }\n        if (_4110)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8904 = int2(frag) & int2(3, 3);\n    int _8907 = _8904.x;\n    int _8910 = _8904.y;\n    int _8911 = _8910 & 1;\n    int _8924 = _8910 >> 1;\n    return (float((4 * ((2 * ((_8907 & 1) ^ _8911)) + _8911)) + ((2 * ((_8907 >> 1) ^ _8924)) + _8924)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8947 = _735_fa_retro.z > 0.5f;\n    if (_8947)\n    {\n        float3 param = c;\n        float3 _8952 = fa_linear_to_srgb(param);\n        c = _8952;\n    }\n    float _8957 = exp2(_735_fa_retro.x) - 1.0f;\n    float _8962;\n    if (_735_fa_retro.y > 0.5f)\n    {\n        float _8972;\n        if (gl_FragCoord.x >= _735_fa_stereo_px.x)\n        {\n            _8972 = _735_fa_stereo_px.x;\n        }\n        else\n        {\n            _8972 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8972, 0.0f);\n        _8962 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8962 = 0.5f;\n    }\n    c = floor((c * _8957) + _8962.xxx) / _8957.xxx;\n    if (_8947)\n    {\n        float3 param_2 = c;\n        float3 _9002 = fa_srgb_to_linear(param_2);\n        c = _9002;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11675 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11675 = -_11675;\n    }\n    float2 param = fa_uv;\n    float2 _10817 = fa_retro_uv(param);\n    bool _10824 = _735_fa_stereo_px.x > 0.0f;\n    bool _10832;\n    if (_10824)\n    {\n        _10832 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n    }\n    else\n    {\n        _10832 = _10824;\n    }\n    float4 _10833;\n    if (_10832)\n    {\n        _10833 = _735_fa_camera_pos_r;\n    }\n    else\n    {\n        _10833 = _735_fa_camera_pos;\n    }\n    float3 _10845 = normalize(_10833.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11688 = { fa_world_pos, _11675, fa_world_tangent, _10817, fa_vertex_color, _10845, gl_FrontFacing };\n    SurfaceInput param_2 = _11688;\n    Surface _10853 = fa_standard_surface(param_2);\n    float3 _11706 = _10853.albedo;\n    float _11707 = _10853.alpha;\n    float3 _11708 = _10853.normal;\n    float _11709 = _10853.metallic;\n    float _11710 = _10853.roughness;\n    float _11711 = _10853.occlusion;\n    float3 _11712 = _10853.emission;\n    float _11713 = _10853.clearcoat;\n    float _11714 = _10853.clearcoat_roughness;\n    float3 _11715 = _10853.sheen_color;\n    float _11716 = _10853.sheen_roughness;\n    float _11717 = _10853.anisotropy;\n    float _11718 = _10853.anisotropy_rotation;\n    float _11719 = _10853.specular;\n    float _11720 = _10853.ior;\n    float3 _11721 = _10853.specular_color;\n    float _11722 = _10853.transmission;\n    float _11723 = _10853.thickness;\n    float3 _11724 = _10853.attenuation_color;\n    float _11725 = _10853.attenuation_distance;\n    float _11726 = _10853.hair;\n    float _11727 = _10853.hair_shift;\n    float _11728 = _10853.hair_secondary_shift;\n    float3 _11729 = _10853.hair_secondary_color;\n    float _11730 = _10853.hair_wrap;\n    float2 _11731 = _10853.hair_flow;\n    SurfaceInput _11696 = { fa_world_pos, _11675, fa_world_tangent, _10817, fa_vertex_color, _10845, gl_FrontFacing };\n    SurfaceInput param_3 = _11696;\n    Surface param_4 = _10853;\n    surface(param_3, param_4);\n    _11706 = param_4.albedo;\n    _11707 = param_4.alpha;\n    _11708 = param_4.normal;\n    _11709 = param_4.metallic;\n    _11710 = param_4.roughness;\n    _11711 = param_4.occlusion;\n    _11712 = param_4.emission;\n    _11713 = param_4.clearcoat;\n    _11714 = param_4.clearcoat_roughness;\n    _11715 = param_4.sheen_color;\n    _11716 = param_4.sheen_roughness;\n    _11717 = param_4.anisotropy;\n    _11718 = param_4.anisotropy_rotation;\n    _11719 = param_4.specular;\n    _11720 = param_4.ior;\n    _11721 = param_4.specular_color;\n    _11722 = param_4.transmission;\n    _11723 = param_4.thickness;\n    _11724 = param_4.attenuation_color;\n    _11725 = param_4.attenuation_distance;\n    _11726 = param_4.hair;\n    _11727 = param_4.hair_shift;\n    _11728 = param_4.hair_secondary_shift;\n    _11729 = param_4.hair_secondary_color;\n    _11730 = param_4.hair_wrap;\n    _11731 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11675;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11706 = param_7;\n    _11708 = param_8;\n    if (_735_fa_emissive.w < 0.5f)\n    {\n        Surface _11837 = { _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725, _11726, _11727, _11728, _11729, _11730, _11731 };\n        Surface param_9 = _11837;\n        float3 param_10 = _11675;\n        fa_apply_weather(param_9, param_10);\n        _11706 = param_9.albedo;\n        _11707 = param_9.alpha;\n        _11708 = param_9.normal;\n        _11709 = param_9.metallic;\n        _11710 = param_9.roughness;\n        _11711 = param_9.occlusion;\n        _11712 = param_9.emission;\n        _11713 = param_9.clearcoat;\n        _11714 = param_9.clearcoat_roughness;\n        _11715 = param_9.sheen_color;\n        _11716 = param_9.sheen_roughness;\n        _11717 = param_9.anisotropy;\n        _11718 = param_9.anisotropy_rotation;\n        _11719 = param_9.specular;\n        _11720 = param_9.ior;\n        _11721 = param_9.specular_color;\n        _11722 = param_9.transmission;\n        _11723 = param_9.thickness;\n        _11724 = param_9.attenuation_color;\n        _11725 = param_9.attenuation_distance;\n        _11726 = param_9.hair;\n        _11727 = param_9.hair_shift;\n        _11728 = param_9.hair_secondary_shift;\n        _11729 = param_9.hair_secondary_color;\n        _11730 = param_9.hair_wrap;\n        _11731 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_735_fa_emissive.w > 0.5f)\n    {\n        result = _11706;\n    }\n    else\n    {\n        float3 _10905 = normalize(_11708);\n        float _10912 = clamp(_11709, 0.0f, 1.0f);\n        float _10916 = clamp(_11710, 0.0500000007450580596923828125f, 1.0f);\n        float _10920 = _10916 * _10916;\n        float _10924 = _10920 * _10920;\n        float _10929 = max(dot(_10905, _10845), 9.9999997473787516355514526367188e-05f);\n        float _10935 = 1.0f - _10912;\n        float _10936 = clamp(_11722, 0.0f, 1.0f) * _10935;\n        float3 _10945 = (_11706 * _10935) * (1.0f - _10936);\n        float3 _10952 = lerp(0.039999999105930328369140625f.xxx, _11706, _10912.xxx);\n        float3 f0 = _10952;\n        SurfaceInput _11704 = { fa_world_pos, _11675, fa_world_tangent, _10817, fa_vertex_color, _10845, gl_FrontFacing };\n        SurfaceInput param_11 = _11704;\n        Surface _11890 = { _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725, _11726, _11727, _11728, _11729, _11730, _11731 };\n        Surface param_12 = _11890;\n        float3 param_13 = _10905;\n        float3 param_14 = _10845;\n        float param_15 = _10912;\n        float param_16 = _10916;\n        float3 param_17 = _10952;\n        FaLayers _10968 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10905;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10945) * _11711;\n        if (_10968.on)\n        {\n            lit *= _10968.base_scale;\n        }\n        int _10990 = fa_cl_ndir + fa_cl_local;\n        float _11078;\n        for (int ln = 0; ln < _10990; ln++)\n        {\n            int param_19 = ln;\n            int _11003 = fa_cl_light(param_19);\n            int param_20 = _11003;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _11675;\n            bool _11016 = _735_fa_leaf_a.x > 0.0f;\n            bool _11023;\n            if (_11016)\n            {\n                int param_21 = _11003;\n                _11023 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _11023 = _11016;\n            }\n            if (_11023)\n            {\n                int param_22 = _11003;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _11675;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11003;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _11042 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11049 = dot(_10905, _11042.direction);\n            float _11050 = max(_11049, 0.0f);\n            float _11056 = _11042.attenuation * _11042.shadow;\n            float3 _11061 = normalize(_11042.direction + _10845);\n            float _11066 = max(dot(_10905, _11061), 0.0f);\n            float _11071 = max(dot(_10845, _11061), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10968.on)\n                {\n                    _11078 = _10968.f90;\n                }\n                else\n                {\n                    _11078 = 1.0f;\n                }\n                int param_28 = _11003;\n                float3 param_29 = fa_world_pos;\n                float3 param_30 = _10905;\n                float3 param_31 = _10845;\n                float3 param_32 = _10945;\n                float3 param_33 = f0;\n                float param_34 = _11078;\n                float param_35 = _10916;\n                float param_36 = _10929;\n                float param_37 = _11056;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10968.on)\n                {\n                    FaLayers param_38 = _10968;\n                    float3 param_39 = area;\n                    int param_40 = _11003;\n                    float3 param_41 = _10905;\n                    float3 param_42 = _10845;\n                    float3 param_43 = _11042.direction;\n                    float param_44 = _10929;\n                    float param_45 = _11056;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10968.on)\n                {\n                    FaLayers param_46 = _10968;\n                    float3 param_47 = _10945;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10905;\n                    float3 param_50 = _10845;\n                    float3 param_51 = _11042.direction;\n                    float3 param_52 = _11061;\n                    float param_53 = _11050;\n                    float param_54 = _10929;\n                    float param_55 = _11066;\n                    float param_56 = _11071;\n                    float param_57 = _10920;\n                    float param_58 = _10924;\n                    int param_59 = _11003;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11056));\n                }\n                else\n                {\n                    float _11180 = ((_11066 * _11066) * (_10924 - 1.0f)) + 1.0f;\n                    int param_60 = _11003;\n                    lit += (((_10945 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _11071, 5.0f))) * (((_10924 / ((3.1415927410125732421875f * _11180) * _11180)) * (0.5f / max(lerp((2.0f * _11050) * _10929, _11050 + _10929, _10920), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _11050))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11050 * _11056));\n                }\n            }\n            if (_11016 && (!fa_light_is_area))\n            {\n                float _11248 = clamp(-_11049, 0.0f, 1.0f);\n                if (_11248 > 0.0f)\n                {\n                    int param_61 = _11003;\n                    lit += (((_10945 * _735_fa_leaf_b.xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11056 * _11248) * pow(clamp(dot(_10845, -_11042.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _735_fa_leaf_a.y)) * _735_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10968;\n        float3 param_63 = _10905;\n        float3 param_64 = _10845;\n        float3 param_65 = f0;\n        float param_66 = _10916;\n        float param_67 = _11711;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10936 > 0.0f)\n        {\n            float _11309;\n            if (_10968.on)\n            {\n                _11309 = _10968.f90;\n            }\n            else\n            {\n                _11309 = 1.0f;\n            }\n            float _11317;\n            if (_10968.on)\n            {\n                _11317 = _10968.base_scale;\n            }\n            else\n            {\n                _11317 = 1.0f;\n            }\n            Surface _11917 = { _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725, _11726, _11727, _11728, _11729, _11730, _11731 };\n            Surface param_68 = _11917;\n            float3 param_69 = _10905;\n            float3 param_70 = _10845;\n            float param_71 = _10916;\n            float3 param_72 = f0;\n            float param_73 = _11309;\n            float param_74 = _11317;\n            float param_75 = _10936;\n            float param_76 = fa_tr_blend;\n            float3 _11341 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _11341;\n        }\n        result = lit;\n    }\n    float3 _11348 = result;\n    float3 _11349 = _11348 + _11712;\n    result = _11349;\n    float3 param_77 = _11349;\n    float3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _11358 = _735_fa_fog.w > 0.0f;\n    bool _11365;\n    if (!_11358)\n    {\n        _11365 = _735_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11365 = _11358;\n    }\n    if (_11365)\n    {\n        bool _11381;\n        if (_10824)\n        {\n            _11381 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n        }\n        else\n        {\n            _11381 = _10824;\n        }\n        float4 _11382;\n        if (_11381)\n        {\n            _11382 = _735_fa_camera_pos_r;\n        }\n        else\n        {\n            _11382 = _735_fa_camera_pos;\n        }\n        float3 _11392 = fa_world_pos - _11382.xyz;\n        float _11398 = dot(_11392, _735_fa_fog_c.xyz);\n        bool _11402 = _735_fa_fog_c.w > 0.5f;\n        float _11403;\n        if (_11402)\n        {\n            _11403 = _11398;\n        }\n        else\n        {\n            _11403 = length(_11392);\n        }\n        float _11415 = _11403 - _735_fa_fog_b.x;\n        if (_11415 > 0.0f)\n        {\n            float _11424 = _735_fa_fog.w * _11415;\n            float tau = _11424 * _11424;\n            if (_735_fa_fog_b.y > 0.0f)\n            {\n                float _11440;\n                if (_11402)\n                {\n                    _11440 = fa_world_pos.y - (_735_fa_fog_c.y * _11398);\n                }\n                else\n                {\n                    bool _11460;\n                    if (_10824)\n                    {\n                        _11460 = gl_FragCoord.x >= _735_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11460 = _10824;\n                    }\n                    float4 _11461;\n                    if (_11460)\n                    {\n                        _11461 = _735_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11461 = _735_fa_camera_pos;\n                    }\n                    _11440 = _11461.y;\n                }\n                float _11480 = lerp(_11440, fa_world_pos.y, clamp(_735_fa_fog_b.x / _11403, 0.0f, 1.0f));\n                float _11484 = fa_world_pos.y - _11480;\n                float _11489 = _11480 - _735_fa_fog_b.z;\n                float _11494 = fa_world_pos.y - _735_fa_fog_b.z;\n                bool _11497 = _11489 <= 0.0f;\n                bool _11498 = !_11497;\n                bool _11504;\n                if (_11498)\n                {\n                    _11504 = _735_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11504 = _11497;\n                }\n                float _11505;\n                if (_11504)\n                {\n                    _11505 = _735_fa_fog_b.y;\n                }\n                else\n                {\n                    _11505 = _735_fa_fog_b.y * exp(-min(_735_fa_fog_b.w * _11489, 80.0f));\n                }\n                bool _11532;\n                if (_11498)\n                {\n                    _11532 = _735_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11532 = _11497;\n                }\n                float _11533;\n                if (_11532)\n                {\n                    _11533 = _735_fa_fog_b.y * _11489;\n                }\n                else\n                {\n                    _11533 = (_735_fa_fog_b.y * (1.0f - exp(-min(_735_fa_fog_b.w * _11489, 80.0f)))) / _735_fa_fog_b.w;\n                }\n                bool _11558 = _11494 <= 0.0f;\n                bool _11565;\n                if (!_11558)\n                {\n                    _11565 = _735_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11565 = _11558;\n                }\n                float _11566;\n                if (_11565)\n                {\n                    _11566 = _735_fa_fog_b.y * _11494;\n                }\n                else\n                {\n                    _11566 = (_735_fa_fog_b.y * (1.0f - exp(-min(_735_fa_fog_b.w * _11494, 80.0f)))) / _735_fa_fog_b.w;\n                }\n                float _11593;\n                if (abs(_11484) < 0.001000000047497451305389404296875f)\n                {\n                    _11593 = _11505;\n                }\n                else\n                {\n                    _11593 = (_11566 - _11533) / _11484;\n                }\n                tau += (_11415 * max(_11593, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_735_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11403 - _735_fa_retro_b.x) / max(_735_fa_retro_b.y - _735_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _735_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _11646 = 1.0f - fa_tr_blend;\n        result /= _11646.xxx;\n        _11707 *= _11646;\n    }\n    if (_735_fa_retro.x > 0.0f)\n    {\n        float3 param_79 = result;\n        float3 _11663 = fa_retro_depth(param_79);\n        result = _11663;\n    }\n    fa_frag_color = float4(result, _11707);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_735",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8825",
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
            "inst_name": "_735",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8825",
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
            "inst_name": "_735",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8825",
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
            "inst_name": "_735",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8825",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _635 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _635;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0f);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_642 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _135_glow : packoffset(c0);\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _215_fa_camera_pos : packoffset(c0);\n    float4 _215_fa_ambient : packoffset(c1);\n    float4 _215_fa_base_color : packoffset(c2);\n    float4 _215_fa_emissive : packoffset(c3);\n    float4 _215_fa_model_emissive : packoffset(c4);\n    float4 _215_fa_pbr : packoffset(c5);\n    float4 _215_fa_maps : packoffset(c6);\n    float4 _215_fa_fog : packoffset(c7);\n    float4 _215_fa_fog_b : packoffset(c8);\n    float4 _215_fa_fog_c : packoffset(c9);\n    float4 _215_fa_counts : packoffset(c10);\n    float4 _215_fa_env_sky : packoffset(c11);\n    float4 _215_fa_env_horizon : packoffset(c12);\n    float4 _215_fa_time : packoffset(c13);\n    float4 _215_fa_cl_vpx : packoffset(c14);\n    float4 _215_fa_cl_vpy : packoffset(c15);\n    float4 _215_fa_cl_vpw : packoffset(c16);\n    float4 _215_fa_cl_fwd : packoffset(c17);\n    float4 _215_fa_cl_grid : packoffset(c18);\n    float4 _215_fa_cl_info : packoffset(c19);\n    float4 _215_fa_layers_a : packoffset(c20);\n    float4 _215_fa_layers_b : packoffset(c21);\n    float4 _215_fa_layers_c : packoffset(c22);\n    float4 _215_fa_layers_d : packoffset(c23);\n    float4 _215_fa_ct_a : packoffset(c24);\n    float4 _215_fa_ct_b : packoffset(c25);\n    float4 _215_fa_ct_vpx : packoffset(c26);\n    float4 _215_fa_ct_vpy : packoffset(c27);\n    float4 _215_fa_ct_vpw : packoffset(c28);\n    float4 _215_fa_ct_fwd : packoffset(c29);\n    float4 _215_fa_tr_a : packoffset(c30);\n    float4 _215_fa_tr_b : packoffset(c31);\n    float4 _215_fa_probe_sh[9] : packoffset(c32);\n    float4 _215_fa_atlas : packoffset(c41);\n    float4 _215_fa_rpa_tile : packoffset(c42);\n    float4 _215_fa_rpa_pos : packoffset(c43);\n    float4 _215_fa_rpa_bx : packoffset(c44);\n    float4 _215_fa_rpa_by : packoffset(c45);\n    float4 _215_fa_rpa_bz : packoffset(c46);\n    float4 _215_fa_rpb_tile : packoffset(c47);\n    float4 _215_fa_rpb_pos : packoffset(c48);\n    float4 _215_fa_rpb_bx : packoffset(c49);\n    float4 _215_fa_rpb_by : packoffset(c50);\n    float4 _215_fa_rpb_bz : packoffset(c51);\n    float4 _215_fa_gi : packoffset(c52);\n    float4 _215_fa_gi_px : packoffset(c53);\n    float4 _215_fa_retro : packoffset(c54);\n    float4 _215_fa_retro_b : packoffset(c55);\n    float4 _215_fa_layers_e : packoffset(c56);\n    float4 _215_fa_layers_f : packoffset(c57);\n    float4 _215_fa_leaf_a : packoffset(c58);\n    float4 _215_fa_leaf_b : packoffset(c59);\n    float4 _215_fa_weather : packoffset(c60);\n    float4 _215_fa_weather2 : packoffset(c61);\n    float4 _215_fa_weather3 : packoffset(c62);\n    float4 _215_fa_weather4 : packoffset(c63);\n    float4 _215_fa_camera_pos_r : packoffset(c64);\n    float4 _215_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _220;\n    if (_215_fa_retro_b.z > 0.5f)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _198 = fa_linear_to_srgb(param);\n        c = _198;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _207 = fa_srgb_to_linear(param_1);\n            c = _207;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w);\n    float param = _215_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _273 = fa_tex_fix(param_2, param_3);\n    float4 _983 = base_t;\n    _983.x = _273.x;\n    _983.y = _273.y;\n    _983.z = _273.z;\n    base_t = _983;\n    float4 _288 = (_983 * _215_fa_base_color) * i.vertex_color;\n    float3 _926 = i.world_normal;\n    float2 _949 = 0.0f.xx;\n    if (_215_fa_maps.z > 0.5f)\n    {\n        float param_4 = _215_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _326 = fa_tex_fix(param_6, param_7);\n        float3 m = (_326 * 2.0f) - 1.0f.xxx;\n        bool _334 = _215_fa_layers_f.w > 0.5f;\n        bool _341;\n        if (_334)\n        {\n            _341 = _215_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _341 = _334;\n        }\n        if (_341)\n        {\n            _949 = m.xy;\n        }\n        else\n        {\n            float3 _350 = m;\n            float2 _352 = _350.xy * _215_fa_maps.x;\n            float3 _991 = _350;\n            _991.x = _352.x;\n            _991.y = _352.y;\n            m = _991;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _991;\n            _926 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w);\n    float param_10 = _215_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _383 = fa_tex_fix(param_12, param_13);\n    float4 _994 = mrt;\n    _994.x = _383.x;\n    _994.y = _383.y;\n    _994.z = _383.z;\n    mrt = _994;\n    float4 _415 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w);\n    float param_14 = _215_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _415.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _427 = fa_tex_fix(param_16, param_17);\n    float param_18 = _215_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _215_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _459 = fa_tex_fix(param_20, param_21);\n    float _931 = _215_fa_layers_a.x;\n    float _932 = _215_fa_layers_a.y;\n    float _935 = _215_fa_layers_a.z;\n    float _934 = _215_fa_layers_b.w;\n    float _937 = _215_fa_layers_c.x;\n    if (_215_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_215_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _931 *= _427.y;\n            _932 *= _427.z;\n            _934 *= _415.w;\n        }\n        if (_215_fa_layers_c.z > 1.5f)\n        {\n            _935 *= mrt.x;\n            _937 *= mrt.w;\n        }\n    }\n    Surface _976 = { _288.xyz, _288.w, _926, clamp(_215_fa_pbr.x * _383.z, 0.0f, 1.0f), clamp(_215_fa_pbr.y * _383.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_215_fa_maps.y * (_427.x - 1.0f)), _215_fa_emissive.xyz + (_215_fa_model_emissive.xyz * _459), _931, _932, _215_fa_layers_b.xyz, _934, _935, _215_fa_layers_a.w, _937, _215_fa_layers_c.y, _215_fa_layers_d.xyz, _215_fa_tr_a.x, _215_fa_tr_a.y, _215_fa_tr_b.xyz, _215_fa_tr_a.z, _215_fa_layers_e.x, _215_fa_layers_e.y, _215_fa_layers_e.z, _215_fa_layers_f.xyz, _215_fa_layers_e.w, _949 };\n    return _976;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_135_glow.xyz * _135_glow.w);\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _797 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _797 = -_797;\n    }\n    float2 param = fa_uv;\n    float2 _629 = fa_retro_uv(param);\n    bool _637 = _215_fa_stereo_px.x > 0.0f;\n    bool _645;\n    if (_637)\n    {\n        _645 = gl_FragCoord.x >= _215_fa_stereo_px.x;\n    }\n    else\n    {\n        _645 = _637;\n    }\n    float4 _646;\n    if (_645)\n    {\n        _646 = _215_fa_camera_pos_r;\n    }\n    else\n    {\n        _646 = _215_fa_camera_pos;\n    }\n    float3 _659 = normalize(_646.xyz - fa_world_pos);\n    SurfaceInput _810 = { fa_world_pos, _797, fa_world_tangent, _629, fa_vertex_color, _659, gl_FrontFacing };\n    SurfaceInput param_1 = _810;\n    SurfaceInput _818 = { fa_world_pos, _797, fa_world_tangent, _629, fa_vertex_color, _659, gl_FrontFacing };\n    SurfaceInput param_2 = _818;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _674 = normalize(param_3.normal);\n    float3 _689 = normalize(float3(dot(fa_pre_r0, _674), dot(fa_pre_r1, _674), dot(fa_pre_r2, _674)));\n    float _701 = _689.z;\n    float2 e = _689.xy / ((abs(_689.x) + abs(_689.y)) + abs(_701)).xx;\n    if (_701 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _744 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _751;\n    if (_744)\n    {\n        _751 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _751 = _744;\n    }\n    if (_751)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
            "inst_name": "_135",
            "hlsl_register_b_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
