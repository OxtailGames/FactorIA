{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "b08eda4ce4e93a2ecd4b2179d3374bcce0a0ff7afcab0ef3c778db4304328105",
  "slang": "hlsl5",
  "params": [
    "alphaCutoff"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5081[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _682_fa_camera_pos : packoffset(c0);\n    float4 _682_fa_ambient : packoffset(c1);\n    float4 _682_fa_base_color : packoffset(c2);\n    float4 _682_fa_emissive : packoffset(c3);\n    float4 _682_fa_model_emissive : packoffset(c4);\n    float4 _682_fa_pbr : packoffset(c5);\n    float4 _682_fa_maps : packoffset(c6);\n    float4 _682_fa_fog : packoffset(c7);\n    float4 _682_fa_fog_b : packoffset(c8);\n    float4 _682_fa_fog_c : packoffset(c9);\n    float4 _682_fa_counts : packoffset(c10);\n    float4 _682_fa_env_sky : packoffset(c11);\n    float4 _682_fa_env_horizon : packoffset(c12);\n    float4 _682_fa_time : packoffset(c13);\n    float4 _682_fa_cl_vpx : packoffset(c14);\n    float4 _682_fa_cl_vpy : packoffset(c15);\n    float4 _682_fa_cl_vpw : packoffset(c16);\n    float4 _682_fa_cl_fwd : packoffset(c17);\n    float4 _682_fa_cl_grid : packoffset(c18);\n    float4 _682_fa_cl_info : packoffset(c19);\n    float4 _682_fa_layers_a : packoffset(c20);\n    float4 _682_fa_layers_b : packoffset(c21);\n    float4 _682_fa_layers_c : packoffset(c22);\n    float4 _682_fa_layers_d : packoffset(c23);\n    float4 _682_fa_ct_a : packoffset(c24);\n    float4 _682_fa_ct_b : packoffset(c25);\n    float4 _682_fa_ct_vpx : packoffset(c26);\n    float4 _682_fa_ct_vpy : packoffset(c27);\n    float4 _682_fa_ct_vpw : packoffset(c28);\n    float4 _682_fa_ct_fwd : packoffset(c29);\n    float4 _682_fa_tr_a : packoffset(c30);\n    float4 _682_fa_tr_b : packoffset(c31);\n    float4 _682_fa_probe_sh[9] : packoffset(c32);\n    float4 _682_fa_atlas : packoffset(c41);\n    float4 _682_fa_rpa_tile : packoffset(c42);\n    float4 _682_fa_rpa_pos : packoffset(c43);\n    float4 _682_fa_rpa_bx : packoffset(c44);\n    float4 _682_fa_rpa_by : packoffset(c45);\n    float4 _682_fa_rpa_bz : packoffset(c46);\n    float4 _682_fa_rpb_tile : packoffset(c47);\n    float4 _682_fa_rpb_pos : packoffset(c48);\n    float4 _682_fa_rpb_bx : packoffset(c49);\n    float4 _682_fa_rpb_by : packoffset(c50);\n    float4 _682_fa_rpb_bz : packoffset(c51);\n    float4 _682_fa_gi : packoffset(c52);\n    float4 _682_fa_gi_px : packoffset(c53);\n    float4 _682_fa_retro : packoffset(c54);\n    float4 _682_fa_retro_b : packoffset(c55);\n    float4 _682_fa_layers_e : packoffset(c56);\n    float4 _682_fa_layers_f : packoffset(c57);\n    float4 _682_fa_leaf_a : packoffset(c58);\n    float4 _682_fa_leaf_b : packoffset(c59);\n    float4 _682_fa_weather : packoffset(c60);\n    float4 _682_fa_weather2 : packoffset(c61);\n    float4 _682_fa_weather3 : packoffset(c62);\n    float4 _682_fa_weather4 : packoffset(c63);\n    float4 _682_fa_camera_pos_r : packoffset(c64);\n    float4 _682_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2471_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2471_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2471_fa_shadow_info[4] : packoffset(c20);\n    float4 _2471_fa_shadow_split : packoffset(c24);\n    float4 _2471_fa_shadow_cfg : packoffset(c25);\n    float4 _2471_fa_shadow_bias : packoffset(c26);\n    float4 _2471_fa_shadow_eye : packoffset(c27);\n    float4 _2471_fa_shadow_fwd : packoffset(c28);\n    float4 _2471_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8241_alphaCutoff : packoffset(c0);\n    float _8241_fa_pad0 : packoffset(c0.y);\n    float _8241_fa_pad1 : packoffset(c0.z);\n    float _8241_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8303;\n    if (_682_fa_retro_b.z > 0.5f)\n    {\n        _8303 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8303 = uv;\n    }\n    return _8303;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1739 = _682_fa_cl_info.x < 0.0f;\n    bool _1746;\n    if (!_1739)\n    {\n        _1746 = _682_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1746 = _1739;\n    }\n    bool _1754;\n    if (!_1746)\n    {\n        _1754 = _682_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1754 = _1746;\n    }\n    bool _1761;\n    if (!_1754)\n    {\n        _1761 = _682_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1761 = _1754;\n    }\n    bool _1768;\n    if (!_1761)\n    {\n        _1768 = _682_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1768 = _1761;\n    }\n    if (_1768)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1778 = float4(world_pos, 1.0f);\n    float _1784 = dot(_682_fa_cl_vpw, _1778);\n    if (!(_1784 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1806 = float2(dot(_682_fa_cl_vpx, _1778), dot(_682_fa_cl_vpy, _1778)) / _1784.xx;\n    int _1810 = int(_682_fa_cl_grid.x);\n    int _1814 = int(_682_fa_cl_grid.y);\n    int param = (int(_682_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_682_fa_cl_fwd.xyz, world_pos) + _682_fa_cl_fwd.w, _682_fa_cl_grid.w) / _682_fa_cl_grid.w) * _682_fa_cl_grid.z)), 0, int(_682_fa_cl_info.y) - 1) * _1814) + clamp(int(floor(((_1806.y * 0.5f) + 0.5f) * _682_fa_cl_grid.y)), 0, _1814 - 1)) * _1810)) + clamp(int(floor(((_1806.x * 0.5f) + 0.5f) * _682_fa_cl_grid.x)), 0, _1810 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1890 = fa_cluster_texel(param);\n    return int2(int(_1890.x), int(_1890.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7049 = dot(_682_fa_ct_fwd.xyz, world_pos) + _682_fa_ct_fwd.w;\n    float _7052 = fwidth(_7049);\n    bool _7055 = _682_fa_ct_b.y > 0.5f;\n    bool _7062;\n    if (!_7055)\n    {\n        _7062 = _682_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7062 = _7055;\n    }\n    if (_7062)\n    {\n        fa_rt_slope = min(1.5f * _7052, 0.100000001490116119384765625f * _7049);\n    }\n    fa_cl_ndir = int(_682_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7078 = fa_cluster_lookup(param);\n    fa_cl_slot = _7078.x;\n    fa_cl_local = _7078.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8287 = fa_linear_to_srgb(param);\n        c = _8287;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8295 = fa_srgb_to_linear(param_1);\n            c = _8295;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _606;\n    if (i.front_facing)\n    {\n        _606 = i.world_normal;\n    }\n    else\n    {\n        _606 = -i.world_normal;\n    }\n    float3 _630 = normalize(i.world_tangent.xyz - (_606 * dot(_606, i.world_tangent.xyz)));\n    float3 _657 = normalize(((_630 * m.x) + ((cross(_606, _630) * i.world_tangent.w) * m.y)) + (_606 * m.z));\n    float3 _660;\n    if (i.front_facing)\n    {\n        _660 = _657;\n    }\n    else\n    {\n        _660 = -_657;\n    }\n    return _660;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w);\n    float param = _682_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8449 = fa_tex_fix(param_2, param_3);\n    float4 _11875 = base_t;\n    _11875.x = _8449.x;\n    _11875.y = _8449.y;\n    _11875.z = _8449.z;\n    base_t = _11875;\n    float4 _8463 = (_11875 * _682_fa_base_color) * i.vertex_color;\n    float3 _11600 = i.world_normal;\n    float2 _11623 = 0.0f.xx;\n    if (_682_fa_maps.z > 0.5f)\n    {\n        float param_4 = _682_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8498 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8498 * 2.0f) - 1.0f.xxx;\n        bool _8505 = _682_fa_layers_f.w > 0.5f;\n        bool _8512;\n        if (_8505)\n        {\n            _8512 = _682_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8512 = _8505;\n        }\n        if (_8512)\n        {\n            _11623 = m.xy;\n        }\n        else\n        {\n            float3 _8521 = m;\n            float2 _8523 = _8521.xy * _682_fa_maps.x;\n            float3 _11883 = _8521;\n            _11883.x = _8523.x;\n            _11883.y = _8523.y;\n            m = _11883;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11883;\n            _11600 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w);\n    float param_10 = _682_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8553 = fa_tex_fix(param_12, param_13);\n    float4 _11886 = mrt;\n    _11886.x = _8553.x;\n    _11886.y = _8553.y;\n    _11886.z = _8553.z;\n    mrt = _11886;\n    float4 _8583 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w);\n    float param_14 = _682_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8583.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8594 = fa_tex_fix(param_16, param_17);\n    float param_18 = _682_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _682_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8626 = fa_tex_fix(param_20, param_21);\n    float _11605 = _682_fa_layers_a.x;\n    float _11606 = _682_fa_layers_a.y;\n    float _11609 = _682_fa_layers_a.z;\n    float _11608 = _682_fa_layers_b.w;\n    float _11611 = _682_fa_layers_c.x;\n    if (_682_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_682_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11605 *= _8594.y;\n            _11606 *= _8594.z;\n            _11608 *= _8583.w;\n        }\n        if (_682_fa_layers_c.z > 1.5f)\n        {\n            _11609 *= mrt.x;\n            _11611 *= mrt.w;\n        }\n    }\n    Surface _11650 = { _8463.xyz, _8463.w, _11600, clamp(_682_fa_pbr.x * _8553.z, 0.0f, 1.0f), clamp(_682_fa_pbr.y * _8553.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_682_fa_maps.y * (_8594.x - 1.0f)), _682_fa_emissive.xyz + (_682_fa_model_emissive.xyz * _8626), _11605, _11606, _682_fa_layers_b.xyz, _11608, _11609, _682_fa_layers_a.w, _11611, _682_fa_layers_c.y, _682_fa_layers_d.xyz, _682_fa_tr_a.x, _682_fa_tr_a.y, _682_fa_tr_b.xyz, _682_fa_tr_a.z, _682_fa_layers_e.x, _682_fa_layers_e.y, _682_fa_layers_e.z, _682_fa_layers_f.xyz, _682_fa_layers_e.w, _11623 };\n    return _11650;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1970 = rect.zw - rect.xy;\n    float2 _1974 = _1970 * atlas;\n    float2 _1978 = ddx * _1974;\n    float2 _1982 = ddy * _1974;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1970), clamp(0.5f * log2(max(max(dot(_1978, _1978), dot(_1982, _1982)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2015 = _682_fa_counts.y < 0.5f;\n    bool _2022;\n    if (!_2015)\n    {\n        _2022 = _682_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2022 = _2015;\n    }\n    if (_2022)\n    {\n        return;\n    }\n    float3 _2028 = ddx(world_pos);\n    float3 _2031 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2035 = fa_cluster_texel(param);\n    int _2039 = int(_2035.w);\n    if (_2039 < 1)\n    {\n        return;\n    }\n    int _2049 = int(_682_fa_counts.y + 0.5f);\n    int param_1 = _2049;\n    float4 _2053 = fa_light_texel(param_1);\n    float2 _2056 = _2053.yz;\n    int _2060 = int(_2053.w);\n    int param_2 = _2049 + 1;\n    float4 _2065 = fa_light_texel(param_2);\n    float _2066 = _2065.x;\n    int _2072 = int(_682_fa_counts.w + 0.5f) - 1;\n    int _2076 = int(_2035.z);\n    float3 _2341;\n    for (int k = 0; k < _2039; k++)\n    {\n        int _2089 = _2076 + k;\n        int param_3 = _2060 + (_2089 >> 2);\n        int _2106 = (_2049 + 2) + (int(fa_light_texel(param_3)[_2089 & 3]) * 7);\n        int param_4 = _2106 + 6;\n        float4 _2111 = fa_light_texel(param_4);\n        if (((int(_2111.w + 0.5f) >> _2072) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2106;\n        float4 _2126 = fa_light_texel(param_5);\n        int param_6 = _2106 + 1;\n        float4 _2131 = fa_light_texel(param_6);\n        int param_7 = _2106 + 2;\n        float4 _2136 = fa_light_texel(param_7);\n        float3 _2139 = _2126.xyz;\n        float _2144 = dot(_2139, world_pos) + _2126.w;\n        float3 _2146 = _2131.xyz;\n        float _2151 = dot(_2146, world_pos) + _2131.w;\n        float3 _2153 = _2136.xyz;\n        float _2158 = dot(_2153, world_pos) + _2136.w;\n        bool _2163 = abs(_2144) > 0.5f;\n        bool _2171;\n        if (!_2163)\n        {\n            _2171 = abs(_2151) > 0.5f;\n        }\n        else\n        {\n            _2171 = _2163;\n        }\n        bool _2179;\n        if (!_2171)\n        {\n            _2179 = abs(_2158) > 0.5f;\n        }\n        else\n        {\n            _2179 = _2171;\n        }\n        if (_2179)\n        {\n            continue;\n        }\n        float _2194 = clamp(dot(geo_normal, normalize(_2153)) * _2111.z, 0.0f, 1.0f);\n        if (_2194 <= 0.0f)\n        {\n            continue;\n        }\n        float _2214 = (clamp((0.5f - abs(_2158)) * 10.0f, 0.0f, 1.0f) * _2194) * _2111.x;\n        float2 _2222 = float2(_2144 + 0.5f, 0.5f - _2151);\n        float2 _2232 = float2(dot(_2139, _2028), dot(_2146, _2028));\n        float2 _2242 = float2(dot(_2139, _2031), dot(_2146, _2031));\n        int param_8 = _2106 + 5;\n        float4 _2247 = fa_light_texel(param_8);\n        int param_9 = _2106 + 3;\n        float4 _2252 = fa_light_texel(param_9);\n        int param_10 = _2106 + 4;\n        float4 _2257 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2247.xyz;\n        bool _2267 = _2252.z > _2252.x;\n        if (_2267)\n        {\n            float4 param_11 = _2252;\n            float2 param_12 = _2222;\n            float2 param_13 = _2056;\n            float2 param_14 = _2232;\n            float2 param_15 = _2242;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2066 > 0.5f) && (_2066 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2293 = fa_dc_to_linear(param_16);\n                float4 _11701 = tx;\n                _11701.x = _2293.x;\n                _11701.y = _2293.y;\n                _11701.z = _2293.z;\n                tx = _11701;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2214 * tex_a) * _2247.w, 0.0f, 1.0f).xxx);\n        if (_2257.z > _2257.x)\n        {\n            float4 param_17 = _2257;\n            float2 param_18 = _2222;\n            float2 param_19 = _2056;\n            float2 param_20 = _2232;\n            float2 param_21 = _2242;\n            float4 _2337 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2066 > 1.5f)\n            {\n                float3 param_22 = _2337.xyz;\n                float3 _2347 = fa_dc_to_srgb(param_22);\n                _2341 = _2347;\n            }\n            else\n            {\n                _2341 = _2337.xyz;\n            }\n            float3 _2356 = (_2341 * 2.0f) - 1.0f.xxx;\n            float2 _2361 = _2356.xy * _2111.y;\n            float3 _2383 = (normalize(_2139) * _2361.x) + (normalize(_2146) * _2361.y);\n            float3 _2386 = normalize(normal);\n            normal = normalize(lerp(_2386, normalize((_2386 * max(_2356.z, 0.0500000007450580596923828125f)) + (_2383 - (_2386 * dot(_2386, _2383)))), clamp(_2214 * (_2267 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8955 = ix < org.x;\n    bool _8964;\n    if (!_8955)\n    {\n        _8964 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8964 = _8955;\n    }\n    bool _8972;\n    if (!_8964)\n    {\n        _8972 = iz < org.y;\n    }\n    else\n    {\n        _8972 = _8964;\n    }\n    bool _8981;\n    if (!_8972)\n    {\n        _8981 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8981 = _8972;\n    }\n    if (_8981)\n    {\n        return 0.0f;\n    }\n    int _8991 = ((ix & 31) * 32) + (iz & 31);\n    int _8996 = base + (_8991 >> 2);\n    float4 _9007 = fa_light_tex.Load(int3(int2(_8996 & 1023, _8996 >> 10), 0));\n    int _9010 = _8991 & 3;\n    float _9014;\n    if (_9010 == 0)\n    {\n        _9014 = _9007.x;\n    }\n    else\n    {\n        float _9022;\n        if (_9010 == 1)\n        {\n            _9022 = _9007.y;\n        }\n        else\n        {\n            float _9030;\n            if (_9010 == 2)\n            {\n                _9030 = _9007.z;\n            }\n            else\n            {\n                _9030 = _9007.w;\n            }\n            _9022 = _9030;\n        }\n        _9014 = _9022;\n    }\n    return float(y < (_9014 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_682_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9060 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9065 = _9060.xz - 0.5f.xx;\n    float2 _9068 = floor(_9065);\n    float2 _9072 = _9065 - _9068;\n    int _9076 = int(_9068.x);\n    int _9080 = int(_9068.y);\n    int _9084 = int(_682_fa_weather3.x);\n    int2 _9092 = int2(int(_682_fa_weather3.y), int(_682_fa_weather3.z));\n    int param = _9076;\n    int param_1 = _9080;\n    float _9100 = _9060.y;\n    float param_2 = _9100;\n    int param_3 = _9084;\n    int2 param_4 = _9092;\n    int _9108 = _9076 + 1;\n    int param_5 = _9108;\n    int param_6 = _9080;\n    float param_7 = _9100;\n    int param_8 = _9084;\n    int2 param_9 = _9092;\n    int _9122 = _9080 + 1;\n    int param_10 = _9076;\n    int param_11 = _9122;\n    float param_12 = _9100;\n    int param_13 = _9084;\n    int2 param_14 = _9092;\n    int param_15 = _9108;\n    int param_16 = _9122;\n    float param_17 = _9100;\n    int param_18 = _9084;\n    int2 param_19 = _9092;\n    float _9152 = _9072.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9152), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9152), _9072.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _682_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8742 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8752 = _8742 + dot(_8742, _8742.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8752.x + _8752.y) * _8752.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8766 = floor(p);\n    float2 _8769 = frac(p);\n    float2 _8777 = (_8769 * _8769) * (3.0f.xx - (_8769 * 2.0f));\n    float2 _8782 = mod(_8766, period.xx);\n    float2 _8789 = mod(_8766 + 1.0f.xx, period.xx);\n    float2 param = _8782;\n    float2 param_1 = float2(_8789.x, _8782.y);\n    float _8801 = _8777.x;\n    float2 param_2 = float2(_8782.x, _8789.y);\n    float2 param_3 = _8789;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8801), lerp(fa_hash21(param_2), fa_hash21(param_3), _8801), _8777.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8844 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8844 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8852 = xz * 3.0f;\n    float2 _8858 = mod(floor(_8852), 3840.0f.xx);\n    float2 param = _8858 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8876 = frac(_8852) - 0.5f.xx;\n    float2 param_1 = _8858 + 3.0f.xx;\n    float2 param_2 = _8858 + 29.0f.xx;\n    float2 _8894 = _8876 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8858 + 17.0f.xx;\n    float _8906 = frac((_682_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8909 = length(_8894);\n    float _8914 = _8909 - (_8906 * 0.3499999940395355224609375f);\n    return (_8894 / max(_8909, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8914 * 70.0f) * (((1.0f - _8906) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8914)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8876.x), abs(_8876.y))))) * _8844);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9168 = clamp(_682_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9168;\n    float _9172 = clamp(_682_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9172;\n    float _9176 = clamp(_682_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9176;\n    if (((_9168 <= 0.0f) && (_9172 <= 0.0f)) && (_9176 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9194 = 1.0f - fa_shelter(param);\n    float _9196 = wet;\n    float _9197 = _9196 * _9194;\n    wet = _9197;\n    float _9199 = snow;\n    float _9200 = _9199 * _9194;\n    snow = _9200;\n    float _9202 = pud;\n    float _9203 = _9202 * _9194;\n    pud = _9203;\n    if (((_9197 <= 0.0f) && (_9200 <= 0.0f)) && (_9203 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9218 = s.normal;\n    float _9222 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9218).y);\n    float _9225 = s.metallic;\n    float _9227 = 1.0f - clamp(_9225, 0.0f, 1.0f);\n    float _9231 = 1.0f - _9222;\n    float _9232 = wet * _9231;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9232) * _9227));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9232);\n    float _9255 = (0.300000011920928955078125f * _9232) * _9227;\n    if (_9255 > s.clearcoat)\n    {\n        s.clearcoat = _9255;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9268;\n    if (pud > 0.0f)\n    {\n        _9268 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9268 = 0.0f;\n    }\n    if (_9268 > 0.0f)\n    {\n        float2 _9286 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9286 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9286 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9319 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9268) * _9231;\n        if (_9319 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9319.xxx);\n            float _9334 = clamp(_682_fa_weather2.x, 0.0f, 1.0f);\n            if (_9334 > 0.0f)\n            {\n                float2 param_5 = _9286;\n                float param_6 = _9334;\n                float param_7 = fa_footprint;\n                float2 _9346 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9346.x, 0.0f, _9346.y) * _9319);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9319));\n            s.metallic *= (1.0f - _9319);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9319);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9319);\n            s.clearcoat = max(s.clearcoat, _9319);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_682_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9222 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9231;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9222);\n    s.clearcoat *= _9231;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _8241_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _688;\n    if (gl_FragCoord.x >= _682_fa_stereo_px.x)\n    {\n        _688 = _682_fa_stereo_px.x;\n    }\n    else\n    {\n        _688 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_688, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_682_fa_gi.w != 0.0f)\n    {\n        float _716 = fa_dither_noise();\n        bool _719;\n        if (_682_fa_gi.w > 0.0f)\n        {\n            _719 = _716 >= _682_fa_gi.w;\n        }\n        else\n        {\n            _719 = _716 < (-_682_fa_gi.w);\n        }\n        if (_719)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5006 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5014 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5017 = int(_5006);\n    int _5020 = int(_5014);\n    float _5030 = _5014 - float(_5020);\n    int _5085 = (_5017 * 9) + _5020;\n    int _5105 = ((_5017 + 1) * 9) + _5020;\n    return lerp(lerp(_5081[_5085], _5081[_5085 + 1], _5030), lerp(_5081[_5105], _5081[_5105 + 1], _5030), _5006 - float(_5017));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11509 = false;\n    float _11510 = 1.0f;\n    float _11511 = 1.0f;\n    float _11512 = 1.0f;\n    float _11513 = 0.0f;\n    float _11514 = 0.0f;\n    float _11515 = 0.0f;\n    float _11516 = 0.0f;\n    float _11518 = 1.0f;\n    bool _11519 = false;\n    float3 _11520 = 0.0f.xxx;\n    float _11521 = 1.0f;\n    float _11522 = 1.0f;\n    float _11523 = 1.0f;\n    float _11524 = 0.0f;\n    float _11525 = 0.0f;\n    float3 _11526 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11527 = float3(0.0f, 0.0f, 1.0f);\n    float _11528 = 1.0f;\n    float _11529 = 1.0f;\n    bool _11530 = false;\n    float _11531 = 0.0f;\n    float3 _11532 = float3(1.0f, 0.0f, 0.0f);\n    float _11533 = 0.0f;\n    float _11534 = 0.0f;\n    float3 _11535 = 1.0f.xxx;\n    float _11536 = 0.0f;\n    float _5165 = clamp(s.specular, 0.0f, 1.0f);\n    float _5169 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5174 = (_5165 != 1.0f) || (_5169 != 1.5f);\n    bool _5183;\n    if (!_5174)\n    {\n        _5183 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5183 = _5174;\n    }\n    if (_5183)\n    {\n        float _5191 = (_5169 - 1.0f) / (_5169 + 1.0f);\n        f0 = lerp(min((_5191 * _5191).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5165, s.albedo, metallic.xxx);\n        _11510 = lerp(_5165, 1.0f, metallic);\n        _11509 = true;\n    }\n    float _5218 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5218 > 0.0f)\n    {\n        float _5226 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11513 = _5218;\n        _11514 = _5226;\n        float _5233 = _5226 * _5226;\n        _11515 = _5233;\n        _11516 = _5233 * _5233;\n        float _5245 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11518 = _5245;\n        _11511 = 1.0f - (_5218 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5245, 0.0f, 1.0f), 5.0f))));\n        _11509 = true;\n    }\n    float3 _5264 = max(s.sheen_color, 0.0f.xxx);\n    float _5273 = max(_5264.x, max(_5264.y, _5264.z));\n    if (_5273 > 0.0f)\n    {\n        float _5281 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11519 = true;\n        _11520 = _5264;\n        _11521 = _5281;\n        _11522 = _5281 * _5281;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5281;\n        float _5298 = fa_sheen_albedo(param, param_1);\n        _11524 = _5298;\n        _11523 = 1.0f - min(_5273 * _5298, 1.0f);\n        _11509 = true;\n    }\n    _11512 = _11511 * _11523;\n    float _5317 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5317 != 0.0f)\n    {\n        float3 _5332 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5332;\n        if (dot(_5332, _5332) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5344 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5344.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5344.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5344.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5348 = t;\n        float3 _5349 = normalize(_5348);\n        t = _5349;\n        float3 _5374 = normalize((_5349 * cos(s.anisotropy_rotation)) + ((cross(n, _5349) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11526 = _5374;\n        _11527 = cross(n, _5374);\n        float _5384 = roughness * roughness;\n        float _5390 = lerp(_5384, 1.0f, _5317 * _5317);\n        bool _5392 = _5317 > 0.0f;\n        _11528 = _5392 ? _5390 : _5384;\n        _11529 = _5392 ? _5384 : _5390;\n        _11525 = _5317;\n        _11509 = true;\n    }\n    float _5409 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5409 > 0.0f)\n    {\n        float3 _5424 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5424;\n        if (dot(_5424, _5424) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5435 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5435.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5435.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5435.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5439 = t_1;\n        float3 _5440 = normalize(_5439);\n        t_1 = _5440;\n        float3 _5449 = cross(n, _5440) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11532 = normalize((t_1 * s.hair_flow.x) + (_5449 * s.hair_flow.y));\n        }\n        else\n        {\n            _11532 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5449 * sin(s.anisotropy_rotation)));\n        }\n        _11530 = true;\n        _11531 = _5409;\n        _11533 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11534 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11535 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11536 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5409;\n        _11509 = true;\n    }\n    FaLayers _11565 = { _11509, _11510, _11511, _11512, _11513, _11514, _11515, _11516, i.world_normal, _11518, _11519, _11520, _11521, _11522, _11523, _11524, _11525, _11526, _11527, _11528, _11529, _11530, _11531, _11532, _11533, _11534, _11535, _11536 };\n    return _11565;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4220_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4220_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_682_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4161 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4161;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_682_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4817 = (1.0f - _682_fa_rpa_tile.w) - _682_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4822 = _682_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4817 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4822)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _682_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4817;\n            }\n        }\n        else\n        {\n            amb = _682_fa_ambient.xyz * _4817;\n        }\n    }\n    bool _4873 = _682_fa_rpa_tile.w > 0.0f;\n    if (_4873)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _682_fa_rpa_tile.xy;\n            float param_4 = _682_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _682_fa_rpa_tile.w);\n        }\n    }\n    bool _4904 = _682_fa_rpb_tile.w > 0.0f;\n    if (_4904)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _682_fa_rpb_tile.xy;\n            float param_7 = _682_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _682_fa_rpb_tile.w);\n        }\n    }\n    if ((_4822 || _4873) || _4904)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4181 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4184 = _4181.x;\n    float _4186 = _4181.z;\n    float2 e = float2(_4184, _4186);\n    if (_4181.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4186)) * ((_4184 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4184)) * ((_4186 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9435 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9440 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9445 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9450 = fa_light_texel(param_3);\n    bool _9453 = _9450.z < 0.5f;\n    bool _9461;\n    if (!_9453)\n    {\n        _9461 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9461 = _9453;\n    }\n    if (_9461)\n    {\n        return 0.0f.xxx;\n    }\n    float _9468 = max(_9435.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9471 = _9440.xyz;\n    float3 _9475 = _9435.xyz;\n    float3 _9479 = (fa_world_pos - _9475) / _9468.xxx;\n    float3 _9488 = min(_9479 + 0.5f.xxx, (_9471 - 0.5f.xxx) - _9479);\n    float _9497 = min(_9488.x, min(_9488.y, _9488.z));\n    if (!(_9497 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9512 = _9471 - 1.0f.xxx;\n    float3 _9513 = clamp(_9479, 0.0f.xxx, _9512);\n    float3 _9521 = min(floor(_9513), max(_9471 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9525 = _9513 - _9521;\n    float3 _9536 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9468));\n    int _9541 = int(_9445.y + 0.5f);\n    float _9546 = 0.3257350027561187744140625f * n.y;\n    float _9550 = 0.3257350027561187744140625f * n.z;\n    float _9554 = 0.3257350027561187744140625f * n.x;\n    float _9561 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9568 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9577 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9584 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9597 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9604 = 8 + int(_9450.w);\n    float _9631;\n    float _9644;\n    float _9658;\n    for (int k = 0; k < _9604; k++)\n    {\n        float _9617 = float(k & 1);\n        float _9621 = float((k >> 1) & 1);\n        float _9625 = float((k >> 2) & 1);\n        if (_9617 > 0.5f)\n        {\n            _9631 = _9525.x;\n        }\n        else\n        {\n            _9631 = 1.0f - _9525.x;\n        }\n        if (_9621 > 0.5f)\n        {\n            _9644 = _9525.y;\n        }\n        else\n        {\n            _9644 = 1.0f - _9525.y;\n        }\n        if (_9625 > 0.5f)\n        {\n            _9658 = _9525.z;\n        }\n        else\n        {\n            _9658 = 1.0f - _9525.z;\n        }\n        float _9668 = (_9631 * _9644) * _9658;\n        if (!(_9668 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9681 = min(_9521 + float3(_9617, _9621, _9625), _9512);\n        int _9701 = int(((_9445.x + _9681.x) + (_9440.x * (_9681.y + (_9440.y * _9681.z)))) + 0.5f);\n        float2 _9716 = float2(float(_9701 % _9541) * 10.0f, 1024.0f + (float(_9701 / _9541) * 11.0f));\n        float2 param_4 = _9716 + float2(9.5f, 10.5f);\n        float4 _9724 = fa_gi_fetch(param_4);\n        bool _9727 = _9724.y < 0.5f;\n        bool _9736;\n        if (!_9727)\n        {\n            _9736 = _9724.x > _9450.y;\n        }\n        else\n        {\n            _9736 = _9727;\n        }\n        if (_9736)\n        {\n            continue;\n        }\n        float3 _9748 = _9536 - (_9475 + (_9681 * _9468));\n        float _9751 = length(_9748);\n        float3 _9757 = _9748 / max(_9751, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9767 = max(9.9999997473787516355514526367188e-05f, (dot(-_9757, n) + 1.0f) * 0.5f);\n        float w = _9668 * (_9767 * _9767);\n        float3 param_5 = _9757;\n        float2 param_6 = (_9716 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9786 = fa_gi_fetch(param_6);\n        float _9793 = _9751 / max(_9445.z, 9.9999997473787516355514526367188e-05f);\n        float _9796 = _9786.x;\n        if (_9793 > _9796)\n        {\n            float _9809 = max(_9786.y - (_9796 * _9796), 0.0f);\n            float _9814 = _9793 - _9796;\n            float _9823 = _9809 / max(_9809 + (_9814 * _9814), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9823 * _9823) * _9823);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9716 + float2(0.5f, 10.5f);\n        float2 param_8 = _9716 + float2(1.5f, 10.5f);\n        float2 param_9 = _9716 + float2(2.5f, 10.5f);\n        float2 param_10 = _9716 + float2(3.5f, 10.5f);\n        float2 param_11 = _9716 + float2(4.5f, 10.5f);\n        float2 param_12 = _9716 + float2(5.5f, 10.5f);\n        float2 param_13 = _9716 + float2(6.5f, 10.5f);\n        float2 param_14 = _9716 + float2(7.5f, 10.5f);\n        float2 param_15 = _9716 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9546)) + (fa_gi_fetch(param_9).xyz * _9550)) + (fa_gi_fetch(param_10).xyz * _9554)) + (fa_gi_fetch(param_11).xyz * _9561)) + (fa_gi_fetch(param_12).xyz * _9568)) + (fa_gi_fetch(param_13).xyz * _9577)) + (fa_gi_fetch(param_14).xyz * _9584)) + (fa_gi_fetch(param_15).xyz * _9597)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9497 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9946;\n    if (_682_fa_gi.z > 0.5f)\n    {\n        _9946 = _9450.x;\n    }\n    else\n    {\n        _9946 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9445.w * _9946);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _9967 = _682_fa_stereo_px.x > 0.0f;\n    bool _9975;\n    if (_9967)\n    {\n        _9975 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n    }\n    else\n    {\n        _9975 = _9967;\n    }\n    float4 _9976;\n    if (_9975)\n    {\n        _9976 = _682_fa_camera_pos_r;\n    }\n    else\n    {\n        _9976 = _682_fa_camera_pos;\n    }\n    float3 _9988 = normalize(_9976.xyz - fa_world_pos);\n    int _9993 = int(_682_fa_gi.x + 0.5f);\n    int _9998 = int(_682_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9998) && (k < 8); k++)\n    {\n        int param = _9993 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9988;\n        float3 _10023 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10028 = param_3 * left;\n        acc += (_10023 * _10028);\n        left -= _10028;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_682_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10057 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10057;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_682_fa_gi_px.x > 0.5f)\n    {\n        float4 _10099 = float4(fa_world_pos, 1.0f);\n        float2 _10118 = float2(dot(_682_fa_ct_vpx, _10099), dot(_682_fa_ct_vpy, _10099)) / max(dot(_682_fa_ct_vpw, _10099), 9.9999997473787516355514526367188e-05f).xx;\n        float _10127;\n        if (_682_fa_ct_a.y > 0.5f)\n        {\n            _10127 = (_10118.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10127 = 0.5f - (_10118.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10118.x * 0.5f) + 0.5f, _10127) * _682_fa_ct_a.zw), int2(0, 0), int2(_682_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_682_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _682_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_682_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_682_fa_cl_info.x) + int(_682_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_682_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7019;\n    if (fa_lm.z > 0.5f)\n    {\n        _7019 = 0.0f;\n    }\n    else\n    {\n        _7019 = 1.0f - clamp(_682_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7030 = _7019 < 1.0f;\n    bool _7036;\n    if (_7030)\n    {\n        int param = li;\n        _7036 = fa_light_baked(param);\n    }\n    else\n    {\n        _7036 = _7030;\n    }\n    return _7036 ? _7019 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7251 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7257;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7257 = normalize(_7251);\n    }\n    else\n    {\n        _7257 = normalize(_7251 - world_pos);\n    }\n    float3 _7272;\n    if (dot(gn, _7257) < 0.0f)\n    {\n        _7272 = -gn;\n    }\n    else\n    {\n        _7272 = gn;\n    }\n    return _7272;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _850_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _850_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _969 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _982 = (c - (ru * hx)) - p;\n        float3 _988 = ru * (2.0f * hx);\n        float _994 = max(dot(_988, _988), 9.9999999392252902907785028219223e-09f);\n        float _998 = dot(_982, _988);\n        float t = clamp((-_998) / _994, 0.0f, 1.0f);\n        if (_969)\n        {\n            float _1013 = dot(r, _988);\n            float _1019 = _994 - (_1013 * _1013);\n            if (abs(_1019) > (9.9999997473787516355514526367188e-06f * _994))\n            {\n                t = clamp(((dot(r, _982) * _1013) - _998) / _1019, 0.0f, 1.0f);\n            }\n        }\n        return (p + _982) + (_988 * t);\n    }\n    float3 q = p;\n    float _1051 = dot(r, axis);\n    bool _1059;\n    if (_969)\n    {\n        _1059 = abs(_1051) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1059 = _969;\n    }\n    if (_1059)\n    {\n        float _1069 = dot(c - p, axis) / _1051;\n        if (_1069 > 0.0f)\n        {\n            q = p + (r * _1069);\n        }\n    }\n    float3 _1082 = q - c;\n    float2 xy = float2(dot(_1082, ru), dot(_1082, uu));\n    if (shape > 0.5f)\n    {\n        float _1097 = length(xy);\n        if (_1097 > hx)\n        {\n            xy *= (hx / _1097);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _736 = abs(d);\n    float _738 = _736.x;\n    float _740 = _736.y;\n    bool _741 = _738 >= _740;\n    bool _749;\n    if (_741)\n    {\n        _749 = _738 >= _736.z;\n    }\n    else\n    {\n        _749 = _741;\n    }\n    int _750;\n    if (_749)\n    {\n        _750 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _764;\n        if (_740 >= _736.z)\n        {\n            _764 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _764 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _750 = _764;\n    }\n    return _750;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _889 = dot(d, right);\n    float _893 = dot(d, up);\n    float _904;\n    if (((_889 * _889) + (_893 * _893)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _904 = atan2(_893, _889) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _904 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_904 - floor(_904)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1135 = fa_light_base(param);\n    bool _1139 = _682_fa_ambient.w > 4.5f;\n    int param_1 = _1135;\n    float4 _1143 = fa_light_texel(param_1);\n    int param_2 = _1135 + 1;\n    float4 _1148 = fa_light_texel(param_2);\n    float _1151 = _1148.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1163 = _1139 && (_1151 > 2.5f);\n    fa_light_is_area = _1163;\n    bool _1165 = _1151 < 0.5f;\n    float3 l;\n    if (_1165)\n    {\n        l = normalize(_1143.xyz);\n        if (_1139)\n        {\n            int param_3 = _1135 + 6;\n            float4 _1179 = fa_light_texel(param_3);\n            if (_1179.z > 0.5f)\n            {\n                int param_4 = _1135 + 4;\n                float4 _1189 = fa_light_texel(param_4);\n                int param_5 = _1135 + 5;\n                float4 _1194 = fa_light_texel(param_5);\n                float2 param_6 = _1179.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1189.xyz) * _1189.w, (-dot(world_pos, _1194.xyz)) * _1194.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1224 = _1143.xyz;\n        float3 _1226 = _1224 - world_pos;\n        float3 to_light = _1226;\n        float _1229 = length(_1226);\n        float reach = _1229;\n        bool front = true;\n        if (_1163)\n        {\n            int param_8 = _1135 + 7;\n            reach = max(_1229 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1135 + 4;\n            float4 _1253 = fa_light_texel(param_9);\n            int param_10 = _1135 + 5;\n            float4 _1258 = fa_light_texel(param_10);\n            int param_11 = _1135 + 6;\n            float4 _1263 = fa_light_texel(param_11);\n            float _1264 = _1263.w;\n            int param_12 = _1135 + 2;\n            float3 _1271 = normalize(fa_light_texel(param_12).xyz);\n            bool _1273 = _1264 > 1.5f;\n            bool _1281;\n            if (!_1273)\n            {\n                _1281 = dot(_1271, to_light) < 0.0f;\n            }\n            else\n            {\n                _1281 = _1273;\n            }\n            front = _1281;\n            float3 r = 0.0f.xxx;\n            bool _1287 = _682_fa_stereo_px.x > 0.0f;\n            bool _1295;\n            if (_1287)\n            {\n                _1295 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n            }\n            else\n            {\n                _1295 = _1287;\n            }\n            float4 _1296;\n            if (_1295)\n            {\n                _1296 = _682_fa_camera_pos_r;\n            }\n            else\n            {\n                _1296 = _682_fa_camera_pos;\n            }\n            float3 _1309 = _1296.xyz - world_pos;\n            bool _1313 = dot(n, n) > 0.5f;\n            bool _1321;\n            if (_1313)\n            {\n                _1321 = dot(_1309, _1309) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1321 = _1313;\n            }\n            if (_1321)\n            {\n                r = reflect(-normalize(_1309), normalize(n));\n            }\n            float3 param_13 = _1224;\n            float3 param_14 = _1271;\n            float3 param_15 = _1253.xyz;\n            float3 param_16 = _1258.xyz;\n            float param_17 = _1253.w;\n            float param_18 = _1258.w;\n            float param_19 = _1264;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1357 = length(to_light);\n        dist = _1357;\n        l = to_light / max(_1357, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1371 = reach / max(_1143.w, 0.001000000047497451305389404296875f);\n        float _1377 = clamp(1.0f - (_1371 * _1371), 0.0f, 1.0f);\n        float _1379;\n        if (front)\n        {\n            _1379 = _1377 * _1377;\n        }\n        else\n        {\n            _1379 = 0.0f;\n        }\n        atten = _1379;\n        bool _1390 = _1151 < 2.5f;\n        if ((_1151 > 1.5f) && _1390)\n        {\n            int param_22 = _1135 + 2;\n            float4 _1398 = fa_light_texel(param_22);\n            float _1408 = _1398.w;\n            int param_23 = _1135 + 3;\n            float4 _1413 = fa_light_texel(param_23);\n            float _1414 = _1413.x;\n            float cos_inner = _1414;\n            if (_1414 > 1.5f)\n            {\n                cos_inner = lerp(_1408, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1408, cos_inner, dot(-l, normalize(_1398.xyz)));\n        }\n        if (_1139 && (_1151 < 1.5f))\n        {\n            int param_24 = _1135 + 6;\n            float4 _1438 = fa_light_texel(param_24);\n            if (_1438.z > 0.5f)\n            {\n                float3 _1446 = -to_light;\n                int param_25 = _1135 + 4;\n                int param_26 = _1135 + 5;\n                float3 _1460 = fa_light_texel(param_25).xyz;\n                float3 _1464 = fa_light_texel(param_26).xyz;\n                float3 _1473 = float3(dot(_1446, _1460), dot(_1446, _1464), dot(_1446, cross(_1460, _1464)));\n                float3 param_27 = _1473;\n                int _1477 = fa_cube_face(param_27);\n                int param_28 = _1477;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1504 = float2(dot(_1473, cross(param_29, param_30)), dot(_1473, param_30)) / max(dot(_1473, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1508 = _1477 / 3;\n                float2 param_31 = _1438.xy + (float2(float(_1477 - (_1508 * 3)), float(_1508)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1504.x), 0.5f - (0.5f * _1504.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1135 + 7;\n            float4 _1538 = fa_light_texel(param_33);\n            if (_1538.z > 0.5f)\n            {\n                int param_34 = _1135 + 2;\n                int param_35 = _1135 + 4;\n                int param_36 = _1135 + 5;\n                float2 param_37 = _1538.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1139 && _1390)\n            {\n                int param_42 = _1135 + 6;\n                float4 _1585 = fa_light_texel(param_42);\n                int param_43 = _1135 + 7;\n                float4 _1590 = fa_light_texel(param_43);\n                bool _1593 = _1585.z > 0.5f;\n                bool _1600;\n                if (!_1593)\n                {\n                    _1600 = _1590.z > 0.5f;\n                }\n                else\n                {\n                    _1600 = _1593;\n                }\n                if (_1600)\n                {\n                    int param_44 = _1135 + 2;\n                    float4 _1607 = fa_light_texel(param_44);\n                    float3 _1611 = normalize(_1607.xyz);\n                    int param_45 = _1135 + 4;\n                    float4 _1616 = fa_light_texel(param_45);\n                    int param_46 = _1135 + 5;\n                    float4 _1621 = fa_light_texel(param_46);\n                    if (_1593)\n                    {\n                        float3 _1629 = -to_light;\n                        float _1636 = _1607.w;\n                        float _1652 = 0.5f / max(dot(_1629, _1611) * (sqrt(max(1.0f - (_1636 * _1636), 0.0f)) / max(_1636, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1585.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1629, _1616.xyz) * _1652), 0.5f - (dot(_1629, _1621.xyz) * _1652));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1590.z > 0.5f)\n                    {\n                        float2 param_49 = _1590.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1611;\n                        float3 param_52 = _1616.xyz;\n                        float3 param_53 = _1621.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11497 = _1148.xyz * atten;\n    if (_1139)\n    {\n        _11497 *= fa_light_tint;\n    }\n    int _1721;\n    if (_1165)\n    {\n        _1721 = 0;\n    }\n    else\n    {\n        _1721 = ((_1151 > 1.5f) && (_1151 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11508 = { l, _11497, atten, 1.0f, dist, _1721 };\n    return _11508;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2461;\n    if (i == 0)\n    {\n        _2461 = _2471_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2477;\n        if (i == 1)\n        {\n            _2477 = _2471_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2485;\n            if (i == 2)\n            {\n                _2485 = _2471_fa_shadow_split.z;\n            }\n            else\n            {\n                _2485 = _2471_fa_shadow_split.w;\n            }\n            _2477 = _2485;\n        }\n        _2461 = _2477;\n    }\n    return _2461;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2518 = fa_shadow_depth(param, param_1);\n    float _2522;\n    if (conv.x < 0.5f)\n    {\n        _2522 = _2518;\n    }\n    else\n    {\n        _2522 = (conv.y * conv.z) / (conv.z - (_2518 * (conv.z - conv.y)));\n    }\n    return _2522;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2425;\n    if (gl_FragCoord.x >= _682_fa_stereo_px.x)\n    {\n        _2425 = _682_fa_stereo_px.x;\n    }\n    else\n    {\n        _2425 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2425, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2568 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2574 = float2(cos(_2568), sin(_2568));\n    float2 dir = _2574;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2583;\n        if (k < 0.0f)\n        {\n            _2583 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2583 = k;\n        }\n        float _2602 = clamp((_2583 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2621 = sqrt((float(i) + 0.5f) * 0.0625f) * _2602;\n            float2 param_3 = uv + (dir * (_2471_fa_shadow_bias.zw * _2621));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2635 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2635 < (zr - (_2621 * plane)))\n            {\n                sum += _2635;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2663 = sum / cnt;\n        float _2673;\n        if (k < 0.0f)\n        {\n            _2673 = (-k) / max(_2663, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2673 = k;\n        }\n        radius = clamp(((max(zr - _2663, 0.0f) * unit) * _2673) / texel_m, 1.5f, 16.0f);\n        dir = _2574;\n    }\n    float lit = 0.0f;\n    int _2699 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2699; i_1++)\n    {\n        float _2718 = sqrt((float(i_1) + 0.5f) / float(_2699)) * radius;\n        float2 param_7 = uv + (dir * (_2471_fa_shadow_bias.zw * _2718));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2718 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2699);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2764 = max(_2471_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2769 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2775 = sqrt(1.0f - (_2769 * _2769));\n    float _2783 = min(_2775 / max(_2769, 0.20000000298023223876953125f), 4.0f);\n    float _2788;\n    if (_2471_fa_shadow_bias.y > 0.0f)\n    {\n        _2788 = _2471_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2788 = 1.5f * _2471_fa_shadow_info[ci].x;\n    }\n    float4 _2813 = mul(float4(world + (n * (_2788 * _2775)), 1.0f), _2471_fa_shadow_mat[ci]);\n    float _2820 = _2813.x;\n    bool _2823 = _2820 < _2471_fa_shadow_rect[ci].x;\n    bool _2832;\n    if (!_2823)\n    {\n        _2832 = _2820 > _2471_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2832 = _2823;\n    }\n    bool _2841;\n    if (!_2832)\n    {\n        _2841 = _2813.y < _2471_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2841 = _2832;\n    }\n    bool _2850;\n    if (!_2841)\n    {\n        _2850 = _2813.y > _2471_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2850 = _2841;\n    }\n    bool _2857;\n    if (!_2850)\n    {\n        _2857 = _2813.z > 1.0f;\n    }\n    else\n    {\n        _2857 = _2850;\n    }\n    if (_2857)\n    {\n        return -1.0f;\n    }\n    float _2865;\n    if (_2471_fa_shadow_bias.x > 0.0f)\n    {\n        _2865 = _2471_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2865 = 1.5f * _2471_fa_shadow_info[ci].x;\n    }\n    float2 param = _2813.xy;\n    float4 param_1 = _2471_fa_shadow_rect[ci];\n    float param_2 = _2813.z - ((_2865 * (1.0f + (0.5f * _2783))) / _2764);\n    float param_3 = _2471_fa_shadow_info[ci].x;\n    float param_4 = _2764;\n    float param_5 = _2764 * 0.25f;\n    float param_6 = ((_2471_fa_shadow_info[ci].x * min(_2783, 3.0f)) * 0.5f) / _2764;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2471_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2471_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_682_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3243 = int(_2471_fa_shadow_cfg.x + 0.5f);\n    if (_3243 < 1)\n    {\n        return 1.0f;\n    }\n    float _3258 = dot(world - _2471_fa_shadow_eye.xyz, _2471_fa_shadow_fwd.xyz);\n    int param = _3243 - 1;\n    if (_3258 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3270 = _3243 > 1;\n    bool _3277;\n    if (_3270)\n    {\n        _3277 = _3258 > _2471_fa_shadow_split.x;\n    }\n    else\n    {\n        _3277 = _3270;\n    }\n    if (_3277)\n    {\n        ci = 1;\n    }\n    bool _3281 = _3243 > 2;\n    bool _3288;\n    if (_3281)\n    {\n        _3288 = _3258 > _2471_fa_shadow_split.y;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    if (_3288)\n    {\n        ci = 2;\n    }\n    bool _3292 = _3243 > 3;\n    bool _3299;\n    if (_3292)\n    {\n        _3299 = _3258 > _2471_fa_shadow_split.z;\n    }\n    else\n    {\n        _3299 = _3292;\n    }\n    if (_3299)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3310 = min(_3243, 4);\n    float _3351;\n    for (int c = ci; c < _3310; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3330 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3330;\n            break;\n        }\n        if (_3330 < 0.0f)\n        {\n            continue;\n        }\n        s = _3330;\n        ci = c;\n        if (_2471_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3351 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3351 = _2471_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3370 = _2471_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3351, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3258 - (fa_shadow_split_at(param_7) - _3370)) / _3370, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3402;\n        if ((ci + 1) < _3243)\n        {\n            _3402 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3402 = 1.0f;\n        }\n        s = lerp(s, _3402, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _3510 = _682_fa_ct_b.y > 0.5f;\n    bool _3516;\n    if (_3510)\n    {\n        _3516 = _682_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3516 = _3510;\n    }\n    if (_3516)\n    {\n        float _3530 = dot(_682_fa_ct_fwd.xyz, fa_world_pos) + _682_fa_ct_fwd.w;\n        float4 _3538 = float4(fa_world_pos, 1.0f);\n        float _3544 = dot(_682_fa_ct_vpw, _3538);\n        if (_3544 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3563 = float2(dot(_682_fa_ct_vpx, _3538), dot(_682_fa_ct_vpy, _3538)) / _3544.xx;\n            float _3568 = (_3563.x * 0.5f) + 0.5f;\n            float _3572;\n            if (_682_fa_ct_a.y > 0.5f)\n            {\n                _3572 = (_3563.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3572 = 0.5f - (_3563.y * 0.5f);\n            }\n            bool _3588 = _3568 >= 0.0f;\n            bool _3594;\n            if (_3588)\n            {\n                _3594 = _3568 < 1.0f;\n            }\n            else\n            {\n                _3594 = _3588;\n            }\n            bool _3600;\n            if (_3594)\n            {\n                _3600 = _3572 >= 0.0f;\n            }\n            else\n            {\n                _3600 = _3594;\n            }\n            bool _3606;\n            if (_3600)\n            {\n                _3606 = _3572 < 1.0f;\n            }\n            else\n            {\n                _3606 = _3600;\n            }\n            if (_3606)\n            {\n                float4 _3631 = fa_screen_tex.Load(int3(clamp(int2(float2(_3568, _3572) * _682_fa_ct_a.zw), int2(0, 0), int2(_682_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3634 = _3631.w > 0.5f;\n                bool _3650;\n                if (_3634)\n                {\n                    _3650 = abs(_3530 - _3631.x) <= (((0.00200000009499490261077880859375f * _3530) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3650 = _3634;\n                }\n                if (_3650)\n                {\n                    rt_hit = true;\n                    rt_vis = _3631.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3657 = !rt_hit;\n    bool _3664;\n    if (!_3657)\n    {\n        _3664 = _682_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _3664 = _3657;\n    }\n    if (_3664)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3680;\n        if (_682_fa_ct_b.z > 0.5f)\n        {\n            _3680 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3680 = rt_vis;\n        }\n        return _3680;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _3703 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _3706 = _3703.w > 0.5f;\n    bool _3716;\n    if (_3706)\n    {\n        _3716 = abs(d - _3703.x) <= tol;\n    }\n    else\n    {\n        _3716 = _3706;\n    }\n    if (_3716)\n    {\n        best = min(best, mod(floor(_3703.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2923 = _682_fa_pbr.z < 0.5f;\n    bool _2930;\n    if (!_2923)\n    {\n        _2930 = _2471_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2930 = _2923;\n    }\n    if (_2930)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2471_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2943 = fa_light_texel(param);\n    float _2944 = _2943.x;\n    if (_2944 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2953 = int(_2944 + 0.5f);\n    int param_1 = _2953;\n    float4 _2957 = fa_light_texel(param_1);\n    int param_2 = _2953 + 1;\n    float4 _2962 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2965 = _2957.y;\n    if (_2965 > 0.0f)\n    {\n        float _2982 = 1.0f - smoothstep(0.75f * _2965, _2965, length(world - _2471_fa_shadow_eye.xyz));\n        fade = _2982;\n        if (_2982 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2957.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3006 = (_2953 + 2) + (face * 6);\n    int param_4 = _3006;\n    int param_5 = _3006 + 1;\n    int param_6 = _3006 + 3;\n    float4 _3020 = fa_light_texel(param_6);\n    int param_7 = _3006 + 4;\n    float4 _3025 = fa_light_texel(param_7);\n    int param_8 = _3006 + 5;\n    float4 _3030 = fa_light_texel(param_8);\n    float _3042 = _3030.x * max(dot(_3020, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3047 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3070 = clamp(dot(n, _3020.xyz), -1.0f, 1.0f);\n    float _3089 = min(sqrt(1.0f - (_3070 * _3070)) / max(abs(dot(n, world - lpos)) / max(dot(_3020, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3092 = _2962.y;\n    float _3094;\n    if (_3092 > 0.0f)\n    {\n        _3094 = _3092;\n    }\n    else\n    {\n        _3094 = 1.5f * _3042;\n    }\n    float4 _3114 = float4(world + (n * (_3094 * sqrt(1.0f - (_3047 * _3047)))), 1.0f);\n    float _3118 = dot(_3020, _3114);\n    float _3121 = _3030.y;\n    if (_3118 < _3121)\n    {\n        return 1.0f;\n    }\n    float2 _3136 = float2(dot(fa_light_texel(param_4), _3114), dot(fa_light_texel(param_5), _3114)) / _3118.xx;\n    float _3138 = _3136.x;\n    bool _3141 = _3138 < _3025.x;\n    bool _3150;\n    if (!_3141)\n    {\n        _3150 = _3138 > _3025.z;\n    }\n    else\n    {\n        _3150 = _3141;\n    }\n    bool _3159;\n    if (!_3150)\n    {\n        _3159 = _3136.y < _3025.y;\n    }\n    else\n    {\n        _3159 = _3150;\n    }\n    bool _3168;\n    if (!_3159)\n    {\n        _3168 = _3136.y > _3025.w;\n    }\n    else\n    {\n        _3168 = _3159;\n    }\n    if (_3168)\n    {\n        return 1.0f;\n    }\n    float _3174 = _2962.x;\n    float _3176;\n    if (_3174 > 0.0f)\n    {\n        _3176 = _3174;\n    }\n    else\n    {\n        _3176 = 1.5f * _3042;\n    }\n    float2 param_9 = _3136;\n    float4 param_10 = _3025;\n    float param_11 = _3118 - (_3176 * (1.0f + (0.5f * _3089)));\n    float param_12 = _3042;\n    float param_13 = 1.0f;\n    float param_14 = _3030.z * 0.25f;\n    float param_15 = (_3042 * min(_3089, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3121, _3030.z);\n    int param_17 = int(_2957.z + 0.5f);\n    float param_18 = _2957.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _3736 = _682_fa_ct_b.w > 0.5f;\n    bool _3742;\n    if (_3736)\n    {\n        _3742 = _682_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3742 = _3736;\n    }\n    bool _3748;\n    if (_3742)\n    {\n        _3748 = _2471_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3748 = _3742;\n    }\n    if (_3748)\n    {\n        int param = (int(_2471_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3760 = fa_light_texel(param);\n        float _3761 = _3760.z;\n        if (_3761 > 0.5f)\n        {\n            traced = true;\n            float _3774 = dot(_682_fa_ct_fwd.xyz, world) + _682_fa_ct_fwd.w;\n            float _3780 = ((0.00200000009499490261077880859375f * _3774) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _3786 = float4(world, 1.0f);\n            float _3791 = dot(_682_fa_ct_vpw, _3786);\n            if (_3791 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3808 = float2(dot(_682_fa_ct_vpx, _3786), dot(_682_fa_ct_vpy, _3786)) / _3791.xx;\n                float _3813 = (_3808.x * 0.5f) + 0.5f;\n                float _3817;\n                if (_682_fa_ct_a.y > 0.5f)\n                {\n                    _3817 = (_3808.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3817 = 0.5f - (_3808.y * 0.5f);\n                }\n                bool _3833 = _3813 >= 0.0f;\n                bool _3839;\n                if (_3833)\n                {\n                    _3839 = _3813 < 1.0f;\n                }\n                else\n                {\n                    _3839 = _3833;\n                }\n                bool _3845;\n                if (_3839)\n                {\n                    _3845 = _3817 >= 0.0f;\n                }\n                else\n                {\n                    _3845 = _3839;\n                }\n                bool _3851;\n                if (_3845)\n                {\n                    _3851 = _3817 < 1.0f;\n                }\n                else\n                {\n                    _3851 = _3845;\n                }\n                if (_3851)\n                {\n                    int2 _3858 = int2(_682_fa_ct_a.zw);\n                    int2 _3869 = clamp(int2(float2(_3813, _3817) * _682_fa_ct_a.zw), int2(0, 0), _3858 - int2(1, 1));\n                    float _3873;\n                    if (_3761 < 1.5f)\n                    {\n                        _3873 = 1.0f;\n                    }\n                    else\n                    {\n                        _3873 = (_3761 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3888 = fa_screen_tex.Load(int3(_3869, 0));\n                    bool _3891 = _3888.w > 0.5f;\n                    bool _3901;\n                    if (_3891)\n                    {\n                        _3901 = abs(_3774 - _3888.x) <= _3780;\n                    }\n                    else\n                    {\n                        _3901 = _3891;\n                    }\n                    if (_3901)\n                    {\n                        best = mod(floor(_3888.z / _3873), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3869 + int2(-1, -1);\n                        int2 param_2 = _3858;\n                        float param_3 = _3774;\n                        float param_4 = _3780;\n                        float param_5 = _3873;\n                        float param_6 = best;\n                        float _3927 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3927;\n                        int2 param_7 = _3869 + int2(0, -1);\n                        int2 param_8 = _3858;\n                        float param_9 = _3774;\n                        float param_10 = _3780;\n                        float param_11 = _3873;\n                        float param_12 = _3927;\n                        float _3942 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3942;\n                        int2 param_13 = _3869 + int2(1, -1);\n                        int2 param_14 = _3858;\n                        float param_15 = _3774;\n                        float param_16 = _3780;\n                        float param_17 = _3873;\n                        float param_18 = _3942;\n                        float _3957 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3957;\n                        int2 param_19 = _3869 + int2(-1, 0);\n                        int2 param_20 = _3858;\n                        float param_21 = _3774;\n                        float param_22 = _3780;\n                        float param_23 = _3873;\n                        float param_24 = _3957;\n                        float _3972 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3972;\n                        int2 param_25 = _3869 + int2(1, 0);\n                        int2 param_26 = _3858;\n                        float param_27 = _3774;\n                        float param_28 = _3780;\n                        float param_29 = _3873;\n                        float param_30 = _3972;\n                        float _3987 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3987;\n                        int2 param_31 = _3869 + int2(-1, 1);\n                        int2 param_32 = _3858;\n                        float param_33 = _3774;\n                        float param_34 = _3780;\n                        float param_35 = _3873;\n                        float param_36 = _3987;\n                        float _4002 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4002;\n                        int2 param_37 = _3869 + int2(0, 1);\n                        int2 param_38 = _3858;\n                        float param_39 = _3774;\n                        float param_40 = _3780;\n                        float param_41 = _3873;\n                        float param_42 = _4002;\n                        float _4017 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4017;\n                        int2 param_43 = _3869 + int2(1, 1);\n                        int2 param_44 = _3858;\n                        float param_45 = _3774;\n                        float param_46 = _3780;\n                        float param_47 = _3873;\n                        float param_48 = _4017;\n                        float _4032 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4032;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4035 = !traced;\n    bool _4042;\n    if (!_4035)\n    {\n        _4042 = _682_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4042 = _4035;\n    }\n    if (_4042)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6194 = _682_fa_ct_a.x < 0.5f;\n    bool _6201;\n    if (!_6194)\n    {\n        _6201 = _2471_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6201 = _6194;\n    }\n    if (_6201)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2471_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6214 = fa_light_texel(param);\n    float _6215 = _6214.y;\n    float len = _6215;\n    if (_6215 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6225 = _682_fa_stereo_px.x > 0.0f;\n    bool _6233;\n    if (_6225)\n    {\n        _6233 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n    }\n    else\n    {\n        _6233 = _6225;\n    }\n    float4 _6234;\n    if (_6233)\n    {\n        _6234 = _682_fa_camera_pos_r;\n    }\n    else\n    {\n        _6234 = _682_fa_camera_pos;\n    }\n    float _6245 = length(world - _6234.xyz);\n    float _6254 = 1.0f - smoothstep(0.5f * _682_fa_ct_b.x, _682_fa_ct_b.x, _6245);\n    if (_6254 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6260 = len;\n    float _6263 = min(_6260, 0.89999997615814208984375f * dist);\n    len = _6263;\n    float _6268 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6245);\n    float _6273 = _6268 + (0.5f * _6263);\n    float3 _6279 = world + (gn * _6268);\n    float _6281 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6342;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6296 = (float(k) + _6281) * 0.083333335816860198974609375f;\n        float3 _6304 = _6279 + (l * (_6296 * len));\n        float4 _6310 = float4(_6304, 1.0f);\n        float _6315 = dot(_682_fa_ct_vpw, _6310);\n        if (_6315 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6333 = float2(dot(_682_fa_ct_vpx, _6310), dot(_682_fa_ct_vpy, _6310)) / _6315.xx;\n        float _6337 = _6333.x * 0.5f;\n        float _6338 = _6337 + 0.5f;\n        if (_682_fa_ct_a.y > 0.5f)\n        {\n            _6342 = (_6333.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6342 = 0.5f - (_6333.y * 0.5f);\n        }\n        bool _6358 = _6338 < 0.0f;\n        bool _6365;\n        if (!_6358)\n        {\n            _6365 = _6338 >= 1.0f;\n        }\n        else\n        {\n            _6365 = _6358;\n        }\n        bool _6372;\n        if (!_6365)\n        {\n            _6372 = _6342 < 0.0f;\n        }\n        else\n        {\n            _6372 = _6365;\n        }\n        bool _6379;\n        if (!_6372)\n        {\n            _6379 = _6342 >= 1.0f;\n        }\n        else\n        {\n            _6379 = _6372;\n        }\n        if (_6379)\n        {\n            break;\n        }\n        float4 _6403 = fa_screen_tex.Load(int3(clamp(int2(float2(_6338, _6342) * _682_fa_ct_a.zw), int2(0, 0), int2(_682_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6403.w < 0.5f)\n        {\n            continue;\n        }\n        float _6421 = (dot(_682_fa_ct_fwd.xyz, _6304) + _682_fa_ct_fwd.w) - _6403.x;\n        if ((_6421 > _6268) && (_6421 < _6273))\n        {\n            occ = max(occ, (1.0f - (_6296 * _6296)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6338, 0.5f - _6337), min(_6342, 1.0f - _6342))));\n        }\n    }\n    return 1.0f - (occ * _6254);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7104 = fa_baked_keep(param);\n    if (_7104 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11578 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11578;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7130 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11580 = _7130.color;\n    float _11581 = _7130.attenuation;\n    float _11582 = _7130.shadow;\n    bool _7133 = _7130.type == 0;\n    if (_7133 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7130.direction;\n        float _7144 = fa_shadow_factor(param_5, param_6);\n        _11582 = _7144;\n        _11580 *= _7144;\n    }\n    else\n    {\n        bool _7155 = _7130.type != 0;\n        bool _7161;\n        if (_7155)\n        {\n            _7161 = _11581 > 0.0f;\n        }\n        else\n        {\n            _7161 = _7155;\n        }\n        if (_7161)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7130.direction;\n            float _7180 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11582 = _7180;\n            _11580 *= _7180;\n        }\n    }\n    bool _7190 = _682_fa_ct_a.x > 0.5f;\n    bool _7196;\n    if (_7190)\n    {\n        _7196 = _11581 > 0.0f;\n    }\n    else\n    {\n        _7196 = _7190;\n    }\n    if (_7196)\n    {\n        float _7203;\n        if (_7133)\n        {\n            _7203 = 1000000000.0f;\n        }\n        else\n        {\n            _7203 = _7130._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7130.direction;\n        float param_18 = _7203;\n        float _7221 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11582 *= _7221;\n        _11580 *= _7221;\n    }\n    float _7234 = _11581;\n    float _7235 = _7234 * _7104;\n    _11581 = _7235;\n    float3 _7239 = _11580;\n    float3 _7240 = _7239 * _7104;\n    _11580 = _7240;\n    LightSample _11597 = { _7130.direction, _7240, _7235, _11582, _7130._distance, _7130.type };\n    return _11597;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7311 = v - (n * dot(v, n));\n    float3 t = _7311;\n    float _7315 = dot(_7311, _7311);\n    float l2 = _7315;\n    if (_7315 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7325;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7325 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7325 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7325;\n        l2 = dot(_7325, _7325);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7712;\n    if ((j == 0) || (j == 7))\n    {\n        _7712 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7722;\n        if ((j == 3) || (j == 4))\n        {\n            _7722 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7722 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7712 = _7722;\n    }\n    float _7743;\n    if ((j == 1) || (j == 2))\n    {\n        _7743 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7752;\n        if ((j == 5) || (j == 6))\n        {\n            _7752 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7752 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7743 = _7752;\n    }\n    return (pc + (ex * _7712)) + (ey * _7743);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7360 = dot(a, a);\n    float _7364 = dot(b, b);\n    if ((_7360 < 1.0000000195414813782625560981111e-24f) || (_7364 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7378 = a * rsqrt(_7360);\n    float3 _7383 = b * rsqrt(_7364);\n    float _7387 = dot(_7378, _7383);\n    float _7390 = abs(_7387);\n    float g = (((((((((((0.0416471660137176513671875f * _7390) - 0.1924748718738555908203125f) * _7390) + 0.4179156124591827392578125f) * _7390) - 0.616057217121124267578125f) * _7390) + 0.777722418308258056640625f) * _7390) - 0.999542415142059326171875f) * _7390) + 1.570791721343994140625f;\n    if (_7387 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7387 * _7387), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7378, _7383) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7447 = a.z > 0.0f;\n    bool _7451 = b.z > 0.0f;\n    if (_7447 && _7451)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7447 != _7451)\n        {\n            float3 _7486 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7486.z = 0.0f;\n            if (_7447)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7486;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7486;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7486;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7486;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7535 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7561 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7587 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7613 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7535;\n    float3 param_1 = _7561;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7561;\n    float3 param_7 = _7587;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7587;\n    float3 param_13 = _7613;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7613;\n    float3 param_19 = _7535;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7781 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7799;\n    for (int k = 0; k < (2 * _7781); k++)\n    {\n        bool _7796 = k >= _7781;\n        if (_7796)\n        {\n            _7799 = k - _7781;\n        }\n        else\n        {\n            _7799 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7781 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7845 = 2 * _7799;\n            int param_4 = _7845 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7845 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7845 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7882 = _7796.xxxx;\n        float4 param_16 = float4(_7882.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7882.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7882.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7882.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7893 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7796)\n        {\n            float2 _11852 = sum;\n            _11852.y = _11852.y + _7893;\n            sum = _11852;\n        }\n        else\n        {\n            float2 _11855 = sum;\n            _11855.x = _11855.x + _7893;\n            sum = _11855;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7917 = fa_light_base(param);\n    int param_1 = _7917;\n    int param_2 = _7917 + 1;\n    int param_3 = _7917 + 2;\n    int param_4 = _7917 + 4;\n    float4 _7939 = fa_light_texel(param_4);\n    int param_5 = _7917 + 5;\n    float4 _7944 = fa_light_texel(param_5);\n    int param_6 = _7917 + 6;\n    float4 _7949 = fa_light_texel(param_6);\n    float _7950 = _7949.w;\n    float3 _7955 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7957 = _7950 < 1.5f;\n    bool _7964;\n    if (_7957)\n    {\n        _7964 = dot(normalize(fa_light_texel(param_3).xyz), _7955) >= 0.0f;\n    }\n    else\n    {\n        _7964 = _7957;\n    }\n    if (_7964)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7973 = (_7950 > 0.5f) && _7957;\n    float _7977 = _7973 ? 1.0539000034332275390625f : 1.0f;\n    float3 _7980 = _7939.xyz;\n    float _7982 = _7939.w;\n    float3 _7988 = _7944.xyz;\n    float _7990 = _7944.w;\n    float3 up = _7988 * (_7990 * _7977);\n    float _7996;\n    if (_7973)\n    {\n        _7996 = (3.1415927410125732421875f * _7982) * _7982;\n    }\n    else\n    {\n        _7996 = (4.0f * _7982) * _7990;\n    }\n    if (_7950 > 1.5f)\n    {\n        float3 _8022 = cross(_7980, -_7955);\n        float3 perp = _8022;\n        float _8026 = dot(_8022, _8022);\n        float3 _8029;\n        if (_8026 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8029 = perp * rsqrt(_8026);\n        }\n        else\n        {\n            _8029 = _7988;\n        }\n        perp = _8029;\n        up = _8029 * _7990;\n    }\n    float _8050 = max(_7996, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8060 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8060;\n    float3 param_10 = n;\n    float3 param_11 = _7955;\n    float3 param_12 = _8060;\n    float3 param_13 = n;\n    float3 param_14 = _7980 * (_7982 * _7977);\n    float3 param_15 = _8060;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8091 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8091;\n    float2 param_21 = _8091 + float2(64.0f, 0.0f);\n    float4 _8101 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7950;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8113 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8113.x) + (((f0 * _8101.x) + ((f90.xxx - f0) * _8101.y)) * _8113.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7955, _7955)) + _8050) / _8050) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5805 = 1.0f / alpha;\n    return ((2.0f + _5805) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5805)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5840 = max(dot(L.nc, l), 0.0f);\n    float _5846 = max(dot(L.nc, h), 0.0f);\n    float _5855 = ((_5846 * _5846) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5855) * _5855)) * (0.5f / max(lerp((2.0f * _5840) * L.coat_ndv, _5840 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5840)) * _5840;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8150;\n    if (L.sheen_on)\n    {\n        _8150 = L.sheen_scale;\n    }\n    else\n    {\n        _8150 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8150);\n    float3 _8163 = normalize(l + v);\n    int param = li;\n    float3 _8174 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8183 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8163), 0.0f);\n        float param_3 = _8183;\n        float param_4 = ndv;\n        result += ((L.sheen * _8174) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8183)) * _8183) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8163;\n        float param_8 = max(dot(v, _8163), 0.0f);\n        result += (_8174 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5708 = tdh / at;\n    float _5712 = bdh / ab;\n    float _5724 = ((_5708 * _5708) + (_5712 * _5712)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5724) * _5724);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5908 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5912 = max(_5908 * 0.25f, 1.0f);\n    float _5934 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5938 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5934) * pow(sqrt(max(1.0f - (_5934 * _5934), 0.0f)), _5908)) * (_5908 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5938) * pow(sqrt(max(1.0f - (_5938 * _5938), 0.0f)), _5912)) * (_5912 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5985 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _5998 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6064 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6064) * _6064);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_5998 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5985);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5998;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_5998 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _5985, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _5985));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _4970 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _4973 = _4970.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_4973 * _4973, exp2((-9.27999973297119140625f) * ndv)) * _4973) + _4970.y)) + _4970.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4401 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4408 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4415 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4421 = dot(bx.xyz, d);\n    float _4425 = dot(by.xyz, d);\n    float _4429 = dot(bz.xyz, d);\n    float _4435;\n    if (_4421 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4435 = (1.0f - _4401) / _4421;\n    }\n    else\n    {\n        float _4449;\n        if (_4421 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4449 = ((-1.0f) - _4401) / _4421;\n        }\n        else\n        {\n            _4449 = 1000000015047466219876688855040.0f;\n        }\n        _4435 = _4449;\n    }\n    float tx = _4435;\n    float _4466;\n    if (_4425 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4466 = (1.0f - _4408) / _4425;\n    }\n    else\n    {\n        float _4479;\n        if (_4425 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4479 = ((-1.0f) - _4408) / _4425;\n        }\n        else\n        {\n            _4479 = 1000000015047466219876688855040.0f;\n        }\n        _4466 = _4479;\n    }\n    float ty = _4466;\n    float _4495;\n    if (_4429 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4495 = (1.0f - _4415) / _4429;\n    }\n    else\n    {\n        float _4508;\n        if (_4429 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4508 = ((-1.0f) - _4415) / _4429;\n        }\n        else\n        {\n            _4508 = 1000000015047466219876688855040.0f;\n        }\n        _4495 = _4508;\n    }\n    float _4520 = tx;\n    float _4523 = (_4520 > 0.0f) ? _4520 : 1000000015047466219876688855040.0f;\n    tx = _4523;\n    float _4524 = ty;\n    float _4527 = (_4524 > 0.0f) ? _4524 : 1000000015047466219876688855040.0f;\n    ty = _4527;\n    float _4537 = min(_4523, min(_4527, (_4495 > 0.0f) ? _4495 : 1000000015047466219876688855040.0f));\n    if (_4537 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4553 = (fa_world_pos + (d * _4537)) - posw.xyz;\n    float3 _4558;\n    if (dot(_4553, _4553) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4558 = normalize(_4553);\n    }\n    else\n    {\n        _4558 = d;\n    }\n    return _4558;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4233;\n    if (lv == 0)\n    {\n        _4233 = 0.0f;\n    }\n    else\n    {\n        _4233 = res + 2.0f;\n    }\n    float _4243;\n    if (lv == 0)\n    {\n        _4243 = 0.0f;\n    }\n    else\n    {\n        _4243 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4233, _4243)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4289;\n    if (res > 64.5f)\n    {\n        _4289 = 5.0f;\n    }\n    else\n    {\n        _4289 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4304 = clamp(rough, 0.0f, 1.0f) * (_4289 - 1.0f);\n    int _4311 = int(min(floor(_4304), _4289 - 2.0f));\n    float _4316 = _4304 - float(_4311);\n    float3 param = d;\n    float2 _4320 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4311;\n    float2 param_4 = _4320;\n    float3 _4330 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4316 < 0.00200000009499490261077880859375f)\n    {\n        return _4330;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4311 + 1;\n    float2 param_8 = _4320;\n    return lerp(_4330, fa_probe_level(param_5, param_6, param_7, param_8), _4316.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4584 = (1.0f - _682_fa_rpa_tile.w) - _682_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4588 = _4584 > 0.0005000000237487256526947021484375f;\n    bool _4595;\n    if (_4588)\n    {\n        _4595 = _682_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4595 = _4588;\n    }\n    if (_4595)\n    {\n        float _4601 = rough * rough;\n        float _4632 = 0.60000002384185791015625f * _4601;\n        outc = lerp(lerp(_682_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_682_fa_env_horizon.xyz, _682_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4601)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4632, 0.0500000007450580596923828125f + _4632, d.y).xxx), ((_682_fa_env_sky.xyz + _682_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4601 * 0.60000002384185791015625f).xxx) * _4584;\n    }\n    float4 _4696;\n    float4 _4717;\n    float4 _4731;\n    float4 _4745;\n    float4 _4759;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _682_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4584;\n        bool _4686;\n        if (_4588)\n        {\n            _4686 = _682_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4686 = _4588;\n        }\n        bool run = _4686;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4696 = _682_fa_rpa_tile;\n            }\n            else\n            {\n                _4696 = _682_fa_rpb_tile;\n            }\n            origin = _4696.xy;\n            res = _4696.z;\n            wgt = _4696.w;\n            run = _4696.w > 0.0f;\n            if (t == 1)\n            {\n                _4717 = _682_fa_rpa_pos;\n            }\n            else\n            {\n                _4717 = _682_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4731 = _682_fa_rpa_bx;\n            }\n            else\n            {\n                _4731 = _682_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4745 = _682_fa_rpa_by;\n            }\n            else\n            {\n                _4745 = _682_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4759 = _682_fa_rpa_bz;\n            }\n            else\n            {\n                _4759 = _682_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4717;\n                float4 param_2 = _4731;\n                float4 param_3 = _4745;\n                float4 param_4 = _4759;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5528 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5528, _5528) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5528), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5556;\n            if (L.aniso >= 0.0f)\n            {\n                _5556 = L.b;\n            }\n            else\n            {\n                _5556 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5556, v), _5556), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5587 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5587.x) + (L.f90.xxx * _5587.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5657 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5657.x) + _5657.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_682_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_682_fa_ct_a.z, y);\n}\n\nfloat4 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0));\n}\n\nfloat4 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6524 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6528 = fa_xm_origin(param_1);\n    float2 _6534 = (uv * _6524) - 0.5f.xx;\n    float2 _6537 = frac(_6534);\n    float2 _6540 = floor(_6534);\n    float2 param_2 = _6524;\n    float2 param_3 = _6528;\n    float2 param_4 = _6540;\n    float2 param_5 = _6524;\n    float2 param_6 = _6528;\n    float2 param_7 = _6540 + float2(1.0f, 0.0f);\n    float2 param_8 = _6524;\n    float2 param_9 = _6528;\n    float2 param_10 = _6540 + float2(0.0f, 1.0f);\n    float2 param_11 = _6524;\n    float2 param_12 = _6528;\n    float2 param_13 = _6540 + 1.0f.xx;\n    float4 _6582 = _6537.x.xxxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6582), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6582), _6537.y.xxxx);\n}\n\nfloat4 fa_xm_sample(float2 uv, float lod)\n{\n    float _6601 = max(_682_fa_tr_b.w - 1.0f, 0.0f);\n    float _6605 = clamp(lod, 0.0f, _6601);\n    int _6609 = int(floor(_6605));\n    int param = _6609;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1);\n    float _6619 = float(_6609);\n    float _6620 = _6605 - _6619;\n    bool _6622 = _6620 > 0.001000000047497451305389404296875f;\n    bool _6629;\n    if (_6622)\n    {\n        _6629 = _6619 < _6601;\n    }\n    else\n    {\n        _6629 = _6622;\n    }\n    if (_6629)\n    {\n        int param_2 = _6609 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6620.xxxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6655 = fa_env_brdf(param, param_1);\n    float3 _6679 = ((1.0f.xxx - clamp((f0 * _6655.x) + (f90.xxx * _6655.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6679;\n    float _6685 = max(s.thickness, 0.0f);\n    bool _6690 = _6685 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6690)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6685);\n    }\n    bool _6715 = _682_fa_tr_a.w > 1.5f;\n    bool _6721;\n    if (_6715)\n    {\n        _6721 = _682_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6721 = _6715;\n    }\n    bool _6728;\n    if (!_6721)\n    {\n        _6728 = _682_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6728 = _6721;\n    }\n    if (_6728)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6743 = float4(fa_world_pos, 1.0f);\n    float _6748 = dot(_682_fa_ct_vpw, _6743);\n    float2 uv0 = 0.5f.xx;\n    if (_6748 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6766 = float2(dot(_682_fa_ct_vpx, _6743), dot(_682_fa_ct_vpy, _6743)) / _6748.xx;\n        float _6774;\n        if (_682_fa_ct_a.y > 0.5f)\n        {\n            _6774 = (_6766.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6774 = 0.5f - (_6766.y * 0.5f);\n        }\n        uv0 = float2((_6766.x * 0.5f) + 0.5f, _6774);\n    }\n    if (_682_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6795 = fa_xm_size(param_2);\n        float2 _6803 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6795);\n        if (fa_screen_tex.Load(int3(int2(_6803), 0)).w > 0.5f)\n        {\n            int _6823 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6846 = abs(dx) > _6823;\n                    bool _6854;\n                    if (!_6846)\n                    {\n                        _6854 = abs(dy) > _6823;\n                    }\n                    else\n                    {\n                        _6854 = _6846;\n                    }\n                    if (_6854)\n                    {\n                        continue;\n                    }\n                    float4 _6875 = fa_screen_tex.Load(int3(int2(clamp(_6803 + float2(float(dx), float(dy)), 0.0f.xx, _6795 - 1.0f.xx)), 0));\n                    if (_6875.w > 0.5f)\n                    {\n                        acc += _6875.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6679 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6690)\n    {\n        float4 _6923 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6685), 1.0f);\n        float _6928 = dot(_682_fa_ct_vpw, _6923);\n        uv = 0.5f.xx;\n        if (_6928 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6945 = float2(dot(_682_fa_ct_vpx, _6923), dot(_682_fa_ct_vpy, _6923)) / _6928.xx;\n            float _6953;\n            if (_682_fa_ct_a.y > 0.5f)\n            {\n                _6953 = (_6945.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6953 = 0.5f - (_6945.y * 0.5f);\n            }\n            uv = float2((_6945.x * 0.5f) + 0.5f, _6953);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_682_fa_tr_b.w - 1.0f, 0.0f);\n    float4 _6987 = fa_xm_sample(param_3, param_4);\n    bool _6991 = _682_fa_tr_a.w > 1.10000002384185791015625f;\n    bool _6997;\n    if (_6991)\n    {\n        _6997 = _682_fa_tr_a.w < 1.5f;\n    }\n    else\n    {\n        _6997 = _6991;\n    }\n    if (_6997)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx) * (1.0f - clamp(_6987.w, 0.0f, 1.0f)), 0.0f, 0.980000019073486328125f);\n    }\n    return through * _6987.xyz;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2471_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3430 = int(_2471_fa_shadow_cfg.x + 0.5f);\n    float _3440 = dot(world - _2471_fa_shadow_eye.xyz, _2471_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3445 = _3430 > 0;\n    bool _3454;\n    if (_3445)\n    {\n        int param = _3430 - 1;\n        _3454 = _3440 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3454 = _3445;\n    }\n    if (_3454)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3460 = _3430 > 1;\n        bool _3467;\n        if (_3460)\n        {\n            _3467 = _3440 > _2471_fa_shadow_split.x;\n        }\n        else\n        {\n            _3467 = _3460;\n        }\n        if (_3467)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3473 = _3430 > 2;\n        bool _3480;\n        if (_3473)\n        {\n            _3480 = _3440 > _2471_fa_shadow_split.y;\n        }\n        else\n        {\n            _3480 = _3473;\n        }\n        if (_3480)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3486 = _3430 > 3;\n        bool _3493;\n        if (_3486)\n        {\n            _3493 = _3440 > _2471_fa_shadow_split.z;\n        }\n        else\n        {\n            _3493 = _3486;\n        }\n        if (_3493)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8319 = int2(frag) & int2(3, 3);\n    int _8322 = _8319.x;\n    int _8325 = _8319.y;\n    int _8326 = _8325 & 1;\n    int _8339 = _8325 >> 1;\n    return (float((4 * ((2 * ((_8322 & 1) ^ _8326)) + _8326)) + ((2 * ((_8322 >> 1) ^ _8339)) + _8339)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8362 = _682_fa_retro.z > 0.5f;\n    if (_8362)\n    {\n        float3 param = c;\n        float3 _8367 = fa_linear_to_srgb(param);\n        c = _8367;\n    }\n    float _8372 = exp2(_682_fa_retro.x) - 1.0f;\n    float _8377;\n    if (_682_fa_retro.y > 0.5f)\n    {\n        float _8387;\n        if (gl_FragCoord.x >= _682_fa_stereo_px.x)\n        {\n            _8387 = _682_fa_stereo_px.x;\n        }\n        else\n        {\n            _8387 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8387, 0.0f);\n        _8377 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8377 = 0.5f;\n    }\n    c = floor((c * _8372) + _8377.xxx) / _8372.xxx;\n    if (_8362)\n    {\n        float3 param_2 = c;\n        float3 _8417 = fa_srgb_to_linear(param_2);\n        c = _8417;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11101 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11101 = -_11101;\n    }\n    float2 param = fa_uv;\n    float2 _10233 = fa_retro_uv(param);\n    bool _10240 = _682_fa_stereo_px.x > 0.0f;\n    bool _10248;\n    if (_10240)\n    {\n        _10248 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n    }\n    else\n    {\n        _10248 = _10240;\n    }\n    float4 _10249;\n    if (_10248)\n    {\n        _10249 = _682_fa_camera_pos_r;\n    }\n    else\n    {\n        _10249 = _682_fa_camera_pos;\n    }\n    float3 _10261 = normalize(_10249.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11114 = { fa_world_pos, _11101, fa_world_tangent, _10233, fa_vertex_color, _10261, gl_FrontFacing };\n    SurfaceInput param_2 = _11114;\n    Surface _10269 = fa_standard_surface(param_2);\n    float3 _11132 = _10269.albedo;\n    float _11133 = _10269.alpha;\n    float3 _11134 = _10269.normal;\n    float _11135 = _10269.metallic;\n    float _11136 = _10269.roughness;\n    float _11137 = _10269.occlusion;\n    float3 _11138 = _10269.emission;\n    float _11139 = _10269.clearcoat;\n    float _11140 = _10269.clearcoat_roughness;\n    float3 _11141 = _10269.sheen_color;\n    float _11142 = _10269.sheen_roughness;\n    float _11143 = _10269.anisotropy;\n    float _11144 = _10269.anisotropy_rotation;\n    float _11145 = _10269.specular;\n    float _11146 = _10269.ior;\n    float3 _11147 = _10269.specular_color;\n    float _11148 = _10269.transmission;\n    float _11149 = _10269.thickness;\n    float3 _11150 = _10269.attenuation_color;\n    float _11151 = _10269.attenuation_distance;\n    float _11152 = _10269.hair;\n    float _11153 = _10269.hair_shift;\n    float _11154 = _10269.hair_secondary_shift;\n    float3 _11155 = _10269.hair_secondary_color;\n    float _11156 = _10269.hair_wrap;\n    float2 _11157 = _10269.hair_flow;\n    SurfaceInput _11122 = { fa_world_pos, _11101, fa_world_tangent, _10233, fa_vertex_color, _10261, gl_FrontFacing };\n    SurfaceInput param_3 = _11122;\n    Surface param_4 = _10269;\n    surface(param_3, param_4);\n    _11132 = param_4.albedo;\n    _11133 = param_4.alpha;\n    _11134 = param_4.normal;\n    _11135 = param_4.metallic;\n    _11136 = param_4.roughness;\n    _11137 = param_4.occlusion;\n    _11138 = param_4.emission;\n    _11139 = param_4.clearcoat;\n    _11140 = param_4.clearcoat_roughness;\n    _11141 = param_4.sheen_color;\n    _11142 = param_4.sheen_roughness;\n    _11143 = param_4.anisotropy;\n    _11144 = param_4.anisotropy_rotation;\n    _11145 = param_4.specular;\n    _11146 = param_4.ior;\n    _11147 = param_4.specular_color;\n    _11148 = param_4.transmission;\n    _11149 = param_4.thickness;\n    _11150 = param_4.attenuation_color;\n    _11151 = param_4.attenuation_distance;\n    _11152 = param_4.hair;\n    _11153 = param_4.hair_shift;\n    _11154 = param_4.hair_secondary_shift;\n    _11155 = param_4.hair_secondary_color;\n    _11156 = param_4.hair_wrap;\n    _11157 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11101;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11132 = param_7;\n    _11134 = param_8;\n    if (_682_fa_emissive.w < 0.5f)\n    {\n        Surface _11263 = { _11132, _11133, _11134, _11135, _11136, _11137, _11138, _11139, _11140, _11141, _11142, _11143, _11144, _11145, _11146, _11147, _11148, _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157 };\n        Surface param_9 = _11263;\n        float3 param_10 = _11101;\n        fa_apply_weather(param_9, param_10);\n        _11132 = param_9.albedo;\n        _11133 = param_9.alpha;\n        _11134 = param_9.normal;\n        _11135 = param_9.metallic;\n        _11136 = param_9.roughness;\n        _11137 = param_9.occlusion;\n        _11138 = param_9.emission;\n        _11139 = param_9.clearcoat;\n        _11140 = param_9.clearcoat_roughness;\n        _11141 = param_9.sheen_color;\n        _11142 = param_9.sheen_roughness;\n        _11143 = param_9.anisotropy;\n        _11144 = param_9.anisotropy_rotation;\n        _11145 = param_9.specular;\n        _11146 = param_9.ior;\n        _11147 = param_9.specular_color;\n        _11148 = param_9.transmission;\n        _11149 = param_9.thickness;\n        _11150 = param_9.attenuation_color;\n        _11151 = param_9.attenuation_distance;\n        _11152 = param_9.hair;\n        _11153 = param_9.hair_shift;\n        _11154 = param_9.hair_secondary_shift;\n        _11155 = param_9.hair_secondary_color;\n        _11156 = param_9.hair_wrap;\n        _11157 = param_9.hair_flow;\n    }\n    float param_11 = _11133;\n    float _10308 = fa_alpha_clip(param_11);\n    _11133 = _10308;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_682_fa_emissive.w > 0.5f)\n    {\n        result = _11132;\n    }\n    else\n    {\n        float3 _10327 = normalize(_11134);\n        float _10334 = clamp(_11135, 0.0f, 1.0f);\n        float _10338 = clamp(_11136, 0.0500000007450580596923828125f, 1.0f);\n        float _10342 = _10338 * _10338;\n        float _10346 = _10342 * _10342;\n        float _10351 = max(dot(_10327, _10261), 9.9999997473787516355514526367188e-05f);\n        float _10357 = 1.0f - _10334;\n        float _10358 = clamp(_11148, 0.0f, 1.0f) * _10357;\n        float3 _10367 = (_11132 * _10357) * (1.0f - _10358);\n        float3 _10374 = lerp(0.039999999105930328369140625f.xxx, _11132, _10334.xxx);\n        float3 f0 = _10374;\n        SurfaceInput _11130 = { fa_world_pos, _11101, fa_world_tangent, _10233, fa_vertex_color, _10261, gl_FrontFacing };\n        SurfaceInput param_12 = _11130;\n        Surface _11316 = { _11132, _11133, _11134, _11135, _11136, _11137, _11138, _11139, _11140, _11141, _11142, _11143, _11144, _11145, _11146, _11147, _11148, _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157 };\n        Surface param_13 = _11316;\n        float3 param_14 = _10327;\n        float3 param_15 = _10261;\n        float param_16 = _10334;\n        float param_17 = _10338;\n        float3 param_18 = _10374;\n        FaLayers _10390 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _10327;\n        float3 lit = (fa_indirect_diffuse(param_19) * _10367) * _11137;\n        if (_10390.on)\n        {\n            lit *= _10390.base_scale;\n        }\n        int _10412 = fa_cl_ndir + fa_cl_local;\n        float _10500;\n        for (int ln = 0; ln < _10412; ln++)\n        {\n            int param_20 = ln;\n            int _10425 = fa_cl_light(param_20);\n            int param_21 = _10425;\n            if (fa_baked_keep(param_21) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _11101;\n            bool _10438 = _682_fa_leaf_a.x > 0.0f;\n            bool _10445;\n            if (_10438)\n            {\n                int param_22 = _10425;\n                _10445 = fa_light_type(param_22) < 2.5f;\n            }\n            else\n            {\n                _10445 = _10438;\n            }\n            if (_10445)\n            {\n                int param_23 = _10425;\n                float3 param_24 = fa_world_pos;\n                float3 param_25 = _11101;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            int param_26 = _10425;\n            float3 param_27 = fa_world_pos;\n            float3 param_28 = sgn;\n            LightSample _10464 = fa_light_shadowed(param_26, param_27, param_28);\n            float _10471 = dot(_10327, _10464.direction);\n            float _10472 = max(_10471, 0.0f);\n            float _10478 = _10464.attenuation * _10464.shadow;\n            float3 _10483 = normalize(_10464.direction + _10261);\n            float _10488 = max(dot(_10327, _10483), 0.0f);\n            float _10493 = max(dot(_10261, _10483), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10390.on)\n                {\n                    _10500 = _10390.f90;\n                }\n                else\n                {\n                    _10500 = 1.0f;\n                }\n                int param_29 = _10425;\n                float3 param_30 = fa_world_pos;\n                float3 param_31 = _10327;\n                float3 param_32 = _10261;\n                float3 param_33 = _10367;\n                float3 param_34 = f0;\n                float param_35 = _10500;\n                float param_36 = _10338;\n                float param_37 = _10351;\n                float param_38 = _10478;\n                float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                if (_10390.on)\n                {\n                    FaLayers param_39 = _10390;\n                    float3 param_40 = area;\n                    int param_41 = _10425;\n                    float3 param_42 = _10327;\n                    float3 param_43 = _10261;\n                    float3 param_44 = _10464.direction;\n                    float param_45 = _10351;\n                    float param_46 = _10478;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10390.on)\n                {\n                    FaLayers param_47 = _10390;\n                    float3 param_48 = _10367;\n                    float3 param_49 = f0;\n                    float3 param_50 = _10327;\n                    float3 param_51 = _10261;\n                    float3 param_52 = _10464.direction;\n                    float3 param_53 = _10483;\n                    float param_54 = _10472;\n                    float param_55 = _10351;\n                    float param_56 = _10488;\n                    float param_57 = _10493;\n                    float param_58 = _10342;\n                    float param_59 = _10346;\n                    int param_60 = _10425;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10478));\n                }\n                else\n                {\n                    float _10602 = ((_10488 * _10488) * (_10346 - 1.0f)) + 1.0f;\n                    int param_61 = _10425;\n                    lit += (((_10367 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10493, 5.0f))) * (((_10346 / ((3.1415927410125732421875f * _10602) * _10602)) * (0.5f / max(lerp((2.0f * _10472) * _10351, _10472 + _10351, _10342), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10472))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10472 * _10478));\n                }\n            }\n            if (_10438 && (!fa_light_is_area))\n            {\n                float _10670 = clamp(-_10471, 0.0f, 1.0f);\n                if (_10670 > 0.0f)\n                {\n                    int param_62 = _10425;\n                    lit += (((_10367 * _682_fa_leaf_b.xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10478 * _10670) * pow(clamp(dot(_10261, -_10464.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _682_fa_leaf_a.y)) * _682_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_63 = _10390;\n        float3 param_64 = _10327;\n        float3 param_65 = _10261;\n        float3 param_66 = f0;\n        float param_67 = _10338;\n        float param_68 = _11137;\n        lit += fa_layers_ibl(param_63, param_64, param_65, param_66, param_67, param_68);\n        if (_10358 > 0.0f)\n        {\n            float _10731;\n            if (_10390.on)\n            {\n                _10731 = _10390.f90;\n            }\n            else\n            {\n                _10731 = 1.0f;\n            }\n            float _10739;\n            if (_10390.on)\n            {\n                _10739 = _10390.base_scale;\n            }\n            else\n            {\n                _10739 = 1.0f;\n            }\n            Surface _11343 = { _11132, _11133, _11134, _11135, _11136, _11137, _11138, _11139, _11140, _11141, _11142, _11143, _11144, _11145, _11146, _11147, _11148, _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157 };\n            Surface param_69 = _11343;\n            float3 param_70 = _10327;\n            float3 param_71 = _10261;\n            float param_72 = _10338;\n            float3 param_73 = f0;\n            float param_74 = _10731;\n            float param_75 = _10739;\n            float param_76 = _10358;\n            float param_77 = fa_tr_blend;\n            float3 _10763 = fa_transmitted(param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, param_77);\n            fa_tr_blend = param_77;\n            lit += _10763;\n        }\n        result = lit;\n    }\n    float3 _10770 = result;\n    float3 _10771 = _10770 + _11138;\n    result = _10771;\n    float3 param_78 = _10771;\n    float3 param_79 = fa_world_pos;\n    result = fa_shadow_debug(param_78, param_79);\n    bool _10780 = _682_fa_fog.w > 0.0f;\n    bool _10787;\n    if (!_10780)\n    {\n        _10787 = _682_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10787 = _10780;\n    }\n    if (_10787)\n    {\n        bool _10803;\n        if (_10240)\n        {\n            _10803 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n        }\n        else\n        {\n            _10803 = _10240;\n        }\n        float4 _10804;\n        if (_10803)\n        {\n            _10804 = _682_fa_camera_pos_r;\n        }\n        else\n        {\n            _10804 = _682_fa_camera_pos;\n        }\n        float3 _10814 = fa_world_pos - _10804.xyz;\n        float _10820 = dot(_10814, _682_fa_fog_c.xyz);\n        bool _10824 = _682_fa_fog_c.w > 0.5f;\n        float _10825;\n        if (_10824)\n        {\n            _10825 = _10820;\n        }\n        else\n        {\n            _10825 = length(_10814);\n        }\n        float _10837 = _10825 - _682_fa_fog_b.x;\n        if (_10837 > 0.0f)\n        {\n            float _10846 = _682_fa_fog.w * _10837;\n            float tau = _10846 * _10846;\n            if (_682_fa_fog_b.y > 0.0f)\n            {\n                float _10862;\n                if (_10824)\n                {\n                    _10862 = fa_world_pos.y - (_682_fa_fog_c.y * _10820);\n                }\n                else\n                {\n                    bool _10882;\n                    if (_10240)\n                    {\n                        _10882 = gl_FragCoord.x >= _682_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10882 = _10240;\n                    }\n                    float4 _10883;\n                    if (_10882)\n                    {\n                        _10883 = _682_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10883 = _682_fa_camera_pos;\n                    }\n                    _10862 = _10883.y;\n                }\n                float _10902 = lerp(_10862, fa_world_pos.y, clamp(_682_fa_fog_b.x / _10825, 0.0f, 1.0f));\n                float _10906 = fa_world_pos.y - _10902;\n                float _10911 = _10902 - _682_fa_fog_b.z;\n                float _10916 = fa_world_pos.y - _682_fa_fog_b.z;\n                bool _10919 = _10911 <= 0.0f;\n                bool _10920 = !_10919;\n                bool _10926;\n                if (_10920)\n                {\n                    _10926 = _682_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10926 = _10919;\n                }\n                float _10927;\n                if (_10926)\n                {\n                    _10927 = _682_fa_fog_b.y;\n                }\n                else\n                {\n                    _10927 = _682_fa_fog_b.y * exp(-min(_682_fa_fog_b.w * _10911, 80.0f));\n                }\n                bool _10954;\n                if (_10920)\n                {\n                    _10954 = _682_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10954 = _10919;\n                }\n                float _10955;\n                if (_10954)\n                {\n                    _10955 = _682_fa_fog_b.y * _10911;\n                }\n                else\n                {\n                    _10955 = (_682_fa_fog_b.y * (1.0f - exp(-min(_682_fa_fog_b.w * _10911, 80.0f)))) / _682_fa_fog_b.w;\n                }\n                bool _10980 = _10916 <= 0.0f;\n                bool _10987;\n                if (!_10980)\n                {\n                    _10987 = _682_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10987 = _10980;\n                }\n                float _10988;\n                if (_10987)\n                {\n                    _10988 = _682_fa_fog_b.y * _10916;\n                }\n                else\n                {\n                    _10988 = (_682_fa_fog_b.y * (1.0f - exp(-min(_682_fa_fog_b.w * _10916, 80.0f)))) / _682_fa_fog_b.w;\n                }\n                float _11015;\n                if (abs(_10906) < 0.001000000047497451305389404296875f)\n                {\n                    _11015 = _10927;\n                }\n                else\n                {\n                    _11015 = (_10988 - _10955) / _10906;\n                }\n                tau += (_10837 * max(_11015, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_682_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10825 - _682_fa_retro_b.x) / max(_682_fa_retro_b.y - _682_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _682_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _11063 = fa_tr_blend;\n    float _11066 = max(_11063, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _11066;\n    if (_11066 > 0.0f)\n    {\n        float _11072 = 1.0f - fa_tr_blend;\n        result /= _11072.xxx;\n        _11133 *= _11072;\n    }\n    if (_682_fa_retro.x > 0.0f)\n    {\n        float3 param_80 = result;\n        float3 _11089 = fa_retro_depth(param_80);\n        result = _11089;\n    }\n    fa_frag_color = float4(result, _11133);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_682",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2471",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8241",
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
            "inst_name": "_682",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2471",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8241",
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
            "inst_name": "_682",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2471",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8241",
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
            "inst_name": "_682",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2471",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8241",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _155_fa_camera_pos : packoffset(c0);\n    float4 _155_fa_ambient : packoffset(c1);\n    float4 _155_fa_base_color : packoffset(c2);\n    float4 _155_fa_emissive : packoffset(c3);\n    float4 _155_fa_model_emissive : packoffset(c4);\n    float4 _155_fa_pbr : packoffset(c5);\n    float4 _155_fa_maps : packoffset(c6);\n    float4 _155_fa_fog : packoffset(c7);\n    float4 _155_fa_fog_b : packoffset(c8);\n    float4 _155_fa_fog_c : packoffset(c9);\n    float4 _155_fa_counts : packoffset(c10);\n    float4 _155_fa_env_sky : packoffset(c11);\n    float4 _155_fa_env_horizon : packoffset(c12);\n    float4 _155_fa_time : packoffset(c13);\n    float4 _155_fa_cl_vpx : packoffset(c14);\n    float4 _155_fa_cl_vpy : packoffset(c15);\n    float4 _155_fa_cl_vpw : packoffset(c16);\n    float4 _155_fa_cl_fwd : packoffset(c17);\n    float4 _155_fa_cl_grid : packoffset(c18);\n    float4 _155_fa_cl_info : packoffset(c19);\n    float4 _155_fa_layers_a : packoffset(c20);\n    float4 _155_fa_layers_b : packoffset(c21);\n    float4 _155_fa_layers_c : packoffset(c22);\n    float4 _155_fa_layers_d : packoffset(c23);\n    float4 _155_fa_ct_a : packoffset(c24);\n    float4 _155_fa_ct_b : packoffset(c25);\n    float4 _155_fa_ct_vpx : packoffset(c26);\n    float4 _155_fa_ct_vpy : packoffset(c27);\n    float4 _155_fa_ct_vpw : packoffset(c28);\n    float4 _155_fa_ct_fwd : packoffset(c29);\n    float4 _155_fa_tr_a : packoffset(c30);\n    float4 _155_fa_tr_b : packoffset(c31);\n    float4 _155_fa_probe_sh[9] : packoffset(c32);\n    float4 _155_fa_atlas : packoffset(c41);\n    float4 _155_fa_rpa_tile : packoffset(c42);\n    float4 _155_fa_rpa_pos : packoffset(c43);\n    float4 _155_fa_rpa_bx : packoffset(c44);\n    float4 _155_fa_rpa_by : packoffset(c45);\n    float4 _155_fa_rpa_bz : packoffset(c46);\n    float4 _155_fa_rpb_tile : packoffset(c47);\n    float4 _155_fa_rpb_pos : packoffset(c48);\n    float4 _155_fa_rpb_bx : packoffset(c49);\n    float4 _155_fa_rpb_by : packoffset(c50);\n    float4 _155_fa_rpb_bz : packoffset(c51);\n    float4 _155_fa_gi : packoffset(c52);\n    float4 _155_fa_gi_px : packoffset(c53);\n    float4 _155_fa_retro : packoffset(c54);\n    float4 _155_fa_retro_b : packoffset(c55);\n    float4 _155_fa_layers_e : packoffset(c56);\n    float4 _155_fa_layers_f : packoffset(c57);\n    float4 _155_fa_leaf_a : packoffset(c58);\n    float4 _155_fa_leaf_b : packoffset(c59);\n    float4 _155_fa_weather : packoffset(c60);\n    float4 _155_fa_weather2 : packoffset(c61);\n    float4 _155_fa_weather3 : packoffset(c62);\n    float4 _155_fa_weather4 : packoffset(c63);\n    float4 _155_fa_camera_pos_r : packoffset(c64);\n    float4 _155_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _210_alphaCutoff : packoffset(c0);\n    float _210_fa_pad0 : packoffset(c0.y);\n    float _210_fa_pad1 : packoffset(c0.z);\n    float _210_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _287;\n    if (_155_fa_retro_b.z > 0.5f)\n    {\n        _287 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _287 = uv;\n    }\n    return _287;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _270 = fa_linear_to_srgb(param);\n        c = _270;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _279 = fa_srgb_to_linear(param_1);\n            c = _279;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _76;\n    if (i.front_facing)\n    {\n        _76 = i.world_normal;\n    }\n    else\n    {\n        _76 = -i.world_normal;\n    }\n    float3 _101 = normalize(i.world_tangent.xyz - (_76 * dot(_76, i.world_tangent.xyz)));\n    float3 _129 = normalize(((_101 * m.x) + ((cross(_76, _101) * i.world_tangent.w) * m.y)) + (_76 * m.z));\n    float3 _132;\n    if (i.front_facing)\n    {\n        _132 = _129;\n    }\n    else\n    {\n        _132 = -_129;\n    }\n    return _132;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w);\n    float param = _155_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _337 = fa_tex_fix(param_2, param_3);\n    float4 _1053 = base_t;\n    _1053.x = _337.x;\n    _1053.y = _337.y;\n    _1053.z = _337.z;\n    base_t = _1053;\n    float4 _353 = (_1053 * _155_fa_base_color) * i.vertex_color;\n    float3 _996 = i.world_normal;\n    float2 _1019 = 0.0f.xx;\n    if (_155_fa_maps.z > 0.5f)\n    {\n        float param_4 = _155_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _391 = fa_tex_fix(param_6, param_7);\n        float3 m = (_391 * 2.0f) - 1.0f.xxx;\n        bool _399 = _155_fa_layers_f.w > 0.5f;\n        bool _406;\n        if (_399)\n        {\n            _406 = _155_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _406 = _399;\n        }\n        if (_406)\n        {\n            _1019 = m.xy;\n        }\n        else\n        {\n            float3 _415 = m;\n            float2 _417 = _415.xy * _155_fa_maps.x;\n            float3 _1061 = _415;\n            _1061.x = _417.x;\n            _1061.y = _417.y;\n            m = _1061;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1061;\n            _996 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w);\n    float param_10 = _155_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _448 = fa_tex_fix(param_12, param_13);\n    float4 _1064 = mrt;\n    _1064.x = _448.x;\n    _1064.y = _448.y;\n    _1064.z = _448.z;\n    mrt = _1064;\n    float4 _480 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w);\n    float param_14 = _155_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _480.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _492 = fa_tex_fix(param_16, param_17);\n    float param_18 = _155_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _524 = fa_tex_fix(param_20, param_21);\n    float _1001 = _155_fa_layers_a.x;\n    float _1002 = _155_fa_layers_a.y;\n    float _1005 = _155_fa_layers_a.z;\n    float _1004 = _155_fa_layers_b.w;\n    float _1007 = _155_fa_layers_c.x;\n    if (_155_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_155_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1001 *= _492.y;\n            _1002 *= _492.z;\n            _1004 *= _480.w;\n        }\n        if (_155_fa_layers_c.z > 1.5f)\n        {\n            _1005 *= mrt.x;\n            _1007 *= mrt.w;\n        }\n    }\n    Surface _1046 = { _353.xyz, _353.w, _996, clamp(_155_fa_pbr.x * _448.z, 0.0f, 1.0f), clamp(_155_fa_pbr.y * _448.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_155_fa_maps.y * (_492.x - 1.0f)), _155_fa_emissive.xyz + (_155_fa_model_emissive.xyz * _524), _1001, _1002, _155_fa_layers_b.xyz, _1004, _1005, _155_fa_layers_a.w, _1007, _155_fa_layers_c.y, _155_fa_layers_d.xyz, _155_fa_tr_a.x, _155_fa_tr_a.y, _155_fa_tr_b.xyz, _155_fa_tr_a.z, _155_fa_layers_e.x, _155_fa_layers_e.y, _155_fa_layers_e.z, _155_fa_layers_f.xyz, _155_fa_layers_e.w, _1019 };\n    return _1046;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _210_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _161;\n    if (gl_FragCoord.x >= _155_fa_stereo_px.x)\n    {\n        _161 = _155_fa_stereo_px.x;\n    }\n    else\n    {\n        _161 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_161, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_155_fa_gi.w != 0.0f)\n    {\n        float _189 = fa_dither_noise();\n        bool _192;\n        if (_155_fa_gi.w > 0.0f)\n        {\n            _192 = _189 >= _155_fa_gi.w;\n        }\n        else\n        {\n            _192 = _189 < (-_155_fa_gi.w);\n        }\n        if (_192)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _867 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _867 = -_867;\n    }\n    float2 param = fa_uv;\n    float2 _694 = fa_retro_uv(param);\n    bool _701 = _155_fa_stereo_px.x > 0.0f;\n    bool _709;\n    if (_701)\n    {\n        _709 = gl_FragCoord.x >= _155_fa_stereo_px.x;\n    }\n    else\n    {\n        _709 = _701;\n    }\n    float4 _710;\n    if (_709)\n    {\n        _710 = _155_fa_camera_pos_r;\n    }\n    else\n    {\n        _710 = _155_fa_camera_pos;\n    }\n    float3 _723 = normalize(_710.xyz - fa_world_pos);\n    SurfaceInput _880 = { fa_world_pos, _867, fa_world_tangent, _694, fa_vertex_color, _723, gl_FrontFacing };\n    SurfaceInput param_1 = _880;\n    Surface _728 = fa_standard_surface(param_1);\n    float3 _891 = _728.normal;\n    SurfaceInput _888 = { fa_world_pos, _867, fa_world_tangent, _694, fa_vertex_color, _723, gl_FrontFacing };\n    SurfaceInput param_2 = _888;\n    Surface param_3 = _728;\n    surface(param_2, param_3);\n    _891 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _738 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _744 = normalize(_891);\n    float3 _759 = normalize(float3(dot(fa_pre_r0, _744), dot(fa_pre_r1, _744), dot(fa_pre_r2, _744)));\n    float _771 = _759.z;\n    float2 e = _759.xy / ((abs(_759.x) + abs(_759.y)) + abs(_771)).xx;\n    if (_771 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _814 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _821;\n    if (_814)\n    {\n        _821 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _821 = _814;\n    }\n    if (_821)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_155",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_210",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_155",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_210",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_155",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_210",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_155",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_210",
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
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n    float4 _162_fa_wind_a : packoffset(c14);\n    float4 _162_fa_wind_b : packoffset(c15);\n    row_major float4x4 _162_fa_view_proj_r : packoffset(c16);\n    float4 _162_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _324 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _324;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _307 = _264.world_pos;\n    fa_world_pos = _307;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mul(float4(_307, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _217_fa_camera_pos : packoffset(c0);\n    float4 _217_fa_ambient : packoffset(c1);\n    float4 _217_fa_base_color : packoffset(c2);\n    float4 _217_fa_emissive : packoffset(c3);\n    float4 _217_fa_model_emissive : packoffset(c4);\n    float4 _217_fa_pbr : packoffset(c5);\n    float4 _217_fa_maps : packoffset(c6);\n    float4 _217_fa_fog : packoffset(c7);\n    float4 _217_fa_fog_b : packoffset(c8);\n    float4 _217_fa_fog_c : packoffset(c9);\n    float4 _217_fa_counts : packoffset(c10);\n    float4 _217_fa_env_sky : packoffset(c11);\n    float4 _217_fa_env_horizon : packoffset(c12);\n    float4 _217_fa_time : packoffset(c13);\n    float4 _217_fa_cl_vpx : packoffset(c14);\n    float4 _217_fa_cl_vpy : packoffset(c15);\n    float4 _217_fa_cl_vpw : packoffset(c16);\n    float4 _217_fa_cl_fwd : packoffset(c17);\n    float4 _217_fa_cl_grid : packoffset(c18);\n    float4 _217_fa_cl_info : packoffset(c19);\n    float4 _217_fa_layers_a : packoffset(c20);\n    float4 _217_fa_layers_b : packoffset(c21);\n    float4 _217_fa_layers_c : packoffset(c22);\n    float4 _217_fa_layers_d : packoffset(c23);\n    float4 _217_fa_ct_a : packoffset(c24);\n    float4 _217_fa_ct_b : packoffset(c25);\n    float4 _217_fa_ct_vpx : packoffset(c26);\n    float4 _217_fa_ct_vpy : packoffset(c27);\n    float4 _217_fa_ct_vpw : packoffset(c28);\n    float4 _217_fa_ct_fwd : packoffset(c29);\n    float4 _217_fa_tr_a : packoffset(c30);\n    float4 _217_fa_tr_b : packoffset(c31);\n    float4 _217_fa_probe_sh[9] : packoffset(c32);\n    float4 _217_fa_atlas : packoffset(c41);\n    float4 _217_fa_rpa_tile : packoffset(c42);\n    float4 _217_fa_rpa_pos : packoffset(c43);\n    float4 _217_fa_rpa_bx : packoffset(c44);\n    float4 _217_fa_rpa_by : packoffset(c45);\n    float4 _217_fa_rpa_bz : packoffset(c46);\n    float4 _217_fa_rpb_tile : packoffset(c47);\n    float4 _217_fa_rpb_pos : packoffset(c48);\n    float4 _217_fa_rpb_bx : packoffset(c49);\n    float4 _217_fa_rpb_by : packoffset(c50);\n    float4 _217_fa_rpb_bz : packoffset(c51);\n    float4 _217_fa_gi : packoffset(c52);\n    float4 _217_fa_gi_px : packoffset(c53);\n    float4 _217_fa_retro : packoffset(c54);\n    float4 _217_fa_retro_b : packoffset(c55);\n    float4 _217_fa_layers_e : packoffset(c56);\n    float4 _217_fa_layers_f : packoffset(c57);\n    float4 _217_fa_leaf_a : packoffset(c58);\n    float4 _217_fa_leaf_b : packoffset(c59);\n    float4 _217_fa_weather : packoffset(c60);\n    float4 _217_fa_weather2 : packoffset(c61);\n    float4 _217_fa_weather3 : packoffset(c62);\n    float4 _217_fa_weather4 : packoffset(c63);\n    float4 _217_fa_camera_pos_r : packoffset(c64);\n    float4 _217_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _628_alphaCutoff : packoffset(c0);\n    float _628_fa_pad0 : packoffset(c0.y);\n    float _628_fa_pad1 : packoffset(c0.z);\n    float _628_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _175 = fa_linear_to_srgb(param);\n        c = _175;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _184 = fa_srgb_to_linear(param_1);\n            c = _184;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _60;\n    if (i.front_facing)\n    {\n        _60 = i.world_normal;\n    }\n    else\n    {\n        _60 = -i.world_normal;\n    }\n    float3 _85 = normalize(i.world_tangent.xyz - (_60 * dot(_60, i.world_tangent.xyz)));\n    float3 _113 = normalize(((_85 * m.x) + ((cross(_60, _85) * i.world_tangent.w) * m.y)) + (_60 * m.z));\n    float3 _116;\n    if (i.front_facing)\n    {\n        _116 = _113;\n    }\n    else\n    {\n        _116 = -_113;\n    }\n    return _116;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w);\n    float param = _217_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _233 = fa_tex_fix(param_2, param_3);\n    float4 _829 = base_t;\n    _829.x = _233.x;\n    _829.y = _233.y;\n    _829.z = _233.z;\n    base_t = _829;\n    float4 _249 = (_829 * _217_fa_base_color) * i.vertex_color;\n    float3 _778 = i.world_normal;\n    float2 _801 = 0.0f.xx;\n    if (_217_fa_maps.z > 0.5f)\n    {\n        float param_4 = _217_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _288 = fa_tex_fix(param_6, param_7);\n        float3 m = (_288 * 2.0f) - 1.0f.xxx;\n        bool _296 = _217_fa_layers_f.w > 0.5f;\n        bool _303;\n        if (_296)\n        {\n            _303 = _217_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _303 = _296;\n        }\n        if (_303)\n        {\n            _801 = m.xy;\n        }\n        else\n        {\n            float3 _312 = m;\n            float2 _314 = _312.xy * _217_fa_maps.x;\n            float3 _837 = _312;\n            _837.x = _314.x;\n            _837.y = _314.y;\n            m = _837;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _837;\n            _778 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w);\n    float param_10 = _217_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _345 = fa_tex_fix(param_12, param_13);\n    float4 _840 = mrt;\n    _840.x = _345.x;\n    _840.y = _345.y;\n    _840.z = _345.z;\n    mrt = _840;\n    float4 _377 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w);\n    float param_14 = _217_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _377.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _389 = fa_tex_fix(param_16, param_17);\n    float param_18 = _217_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _217_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _421 = fa_tex_fix(param_20, param_21);\n    float _783 = _217_fa_layers_a.x;\n    float _784 = _217_fa_layers_a.y;\n    float _787 = _217_fa_layers_a.z;\n    float _786 = _217_fa_layers_b.w;\n    float _789 = _217_fa_layers_c.x;\n    if (_217_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_217_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _783 *= _389.y;\n            _784 *= _389.z;\n            _786 *= _377.w;\n        }\n        if (_217_fa_layers_c.z > 1.5f)\n        {\n            _787 *= mrt.x;\n            _789 *= mrt.w;\n        }\n    }\n    Surface _828 = { _249.xyz, _249.w, _778, clamp(_217_fa_pbr.x * _345.z, 0.0f, 1.0f), clamp(_217_fa_pbr.y * _345.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_217_fa_maps.y * (_389.x - 1.0f)), _217_fa_emissive.xyz + (_217_fa_model_emissive.xyz * _421), _783, _784, _217_fa_layers_b.xyz, _786, _787, _217_fa_layers_a.w, _789, _217_fa_layers_c.y, _217_fa_layers_d.xyz, _217_fa_tr_a.x, _217_fa_tr_a.y, _217_fa_tr_b.xyz, _217_fa_tr_a.z, _217_fa_layers_e.x, _217_fa_layers_e.y, _217_fa_layers_e.z, _217_fa_layers_f.xyz, _217_fa_layers_e.w, _801 };\n    return _828;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _649 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _649 = -_649;\n    }\n    bool _588 = _217_fa_stereo_px.x > 0.0f;\n    bool _598;\n    if (_588)\n    {\n        _598 = gl_FragCoord.x >= _217_fa_stereo_px.x;\n    }\n    else\n    {\n        _598 = _588;\n    }\n    float4 _599;\n    if (_598)\n    {\n        _599 = _217_fa_camera_pos_r;\n    }\n    else\n    {\n        _599 = _217_fa_camera_pos;\n    }\n    float3 _612 = normalize(_599.xyz - fa_world_pos);\n    SurfaceInput _662 = { fa_world_pos, _649, fa_world_tangent, fa_uv, fa_vertex_color, _612, gl_FrontFacing };\n    SurfaceInput param = _662;\n    SurfaceInput _670 = { fa_world_pos, _649, fa_world_tangent, fa_uv, fa_vertex_color, _612, gl_FrontFacing };\n    SurfaceInput param_1 = _670;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < _628_alphaCutoff)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "inst_name": "_162",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_628",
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
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _192_fa_view_proj : packoffset(c0);\n    row_major float4x4 _192_fa_light_vp : packoffset(c4);\n    float4 _192_fa_uv_scale : packoffset(c8);\n    float4 _192_fa_time : packoffset(c9);\n    float4 _192_fa_lm_so : packoffset(c10);\n    float4 _192_fa_retro : packoffset(c11);\n    float4 _192_fa_weather : packoffset(c12);\n    float4 _192_fa_weather2 : packoffset(c13);\n    float4 _192_fa_wind_a : packoffset(c14);\n    float4 _192_fa_wind_b : packoffset(c15);\n    row_major float4x4 _192_fa_view_proj_r : packoffset(c16);\n    float4 _192_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _257_fa_skin_info : packoffset(c0);\n    float4 _257_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(_257_fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexIndex >= _290)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexIndex) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _640 = { mul(float4(position, 1.0f), model).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _640;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _623 = _580.world_pos;\n    fa_world_pos = _623;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mul(float4(_623, 1.0f), _192_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "inst_name": "_192",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_257",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_628",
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
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _181_fa_view_proj : packoffset(c0);\n    row_major float4x4 _181_fa_light_vp : packoffset(c4);\n    float4 _181_fa_uv_scale : packoffset(c8);\n    float4 _181_fa_time : packoffset(c9);\n    float4 _181_fa_lm_so : packoffset(c10);\n    float4 _181_fa_retro : packoffset(c11);\n    float4 _181_fa_weather : packoffset(c12);\n    float4 _181_fa_weather2 : packoffset(c13);\n    float4 _181_fa_wind_a : packoffset(c14);\n    float4 _181_fa_wind_b : packoffset(c15);\n    row_major float4x4 _181_fa_view_proj_r : packoffset(c16);\n    float4 _181_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _268_fa_skin_info : packoffset(c0);\n    float4 _268_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_268_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _282 = int(_268_fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = asfloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0f) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0f)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0f))\n        {\n            float4 _415 = total.xxxx;\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _626 = { mul(float4(position, 1.0f), model).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _626;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_543, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _609 = _566.world_pos;\n    fa_world_pos = _609;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    gl_Position = mul(float4(_609, 1.0f), _181_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec2",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_181",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_268",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_628",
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
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _207_fa_view_proj : packoffset(c0);\n    row_major float4x4 _207_fa_light_vp : packoffset(c4);\n    float4 _207_fa_uv_scale : packoffset(c8);\n    float4 _207_fa_time : packoffset(c9);\n    float4 _207_fa_lm_so : packoffset(c10);\n    float4 _207_fa_retro : packoffset(c11);\n    float4 _207_fa_weather : packoffset(c12);\n    float4 _207_fa_weather2 : packoffset(c13);\n    float4 _207_fa_wind_a : packoffset(c14);\n    float4 _207_fa_wind_b : packoffset(c15);\n    row_major float4x4 _207_fa_view_proj_r : packoffset(c16);\n    float4 _207_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _294_fa_skin_info : packoffset(c0);\n    float4 _294_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_294_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _308 = int(_294_fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = asfloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0f) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0f)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0f))\n        {\n            float4 _441 = total.xxxx;\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(_294_fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexIndex >= _549)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexIndex) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _909 = { mul(float4(position, 1.0f), model).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _909;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_810, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _892 = _849.world_pos;\n    fa_world_pos = _892;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    gl_Position = mul(float4(_892, 1.0f), _207_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec2",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_207",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_294",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_628",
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
      "fsFrom": "shadow"
    }
  }
}
