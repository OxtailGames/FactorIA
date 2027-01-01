{
  "format": "factoria.shader/1",
  "engine": "0.85.0",
  "template": "e7ab4f46ee1961c80b76735e18c54c746e01f917723be2f71980bbecd0f6cfa0",
  "slang": "hlsl5",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _481 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _481;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _488 = _309.world_pos;\n    fa_world_pos = _488;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_488, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _493 = clip;\n        inside = _493.w + (_356 * _493.x);\n        _493.x = (0.5f * _493.x) + ((0.5f * _356) * _493.w);\n        clip = _493;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5437[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _706_fa_camera_pos : packoffset(c0);\n    float4 _706_fa_ambient : packoffset(c1);\n    float4 _706_fa_base_color : packoffset(c2);\n    float4 _706_fa_emissive : packoffset(c3);\n    float4 _706_fa_model_emissive : packoffset(c4);\n    float4 _706_fa_pbr : packoffset(c5);\n    float4 _706_fa_maps : packoffset(c6);\n    float4 _706_fa_fog : packoffset(c7);\n    float4 _706_fa_fog_b : packoffset(c8);\n    float4 _706_fa_fog_c : packoffset(c9);\n    float4 _706_fa_counts : packoffset(c10);\n    float4 _706_fa_env_sky : packoffset(c11);\n    float4 _706_fa_env_horizon : packoffset(c12);\n    float4 _706_fa_time : packoffset(c13);\n    float4 _706_fa_cl_vpx : packoffset(c14);\n    float4 _706_fa_cl_vpy : packoffset(c15);\n    float4 _706_fa_cl_vpw : packoffset(c16);\n    float4 _706_fa_cl_fwd : packoffset(c17);\n    float4 _706_fa_cl_grid : packoffset(c18);\n    float4 _706_fa_cl_info : packoffset(c19);\n    float4 _706_fa_layers_a : packoffset(c20);\n    float4 _706_fa_layers_b : packoffset(c21);\n    float4 _706_fa_layers_c : packoffset(c22);\n    float4 _706_fa_layers_d : packoffset(c23);\n    float4 _706_fa_ct_a : packoffset(c24);\n    float4 _706_fa_ct_b : packoffset(c25);\n    float4 _706_fa_ct_vpx : packoffset(c26);\n    float4 _706_fa_ct_vpy : packoffset(c27);\n    float4 _706_fa_ct_vpw : packoffset(c28);\n    float4 _706_fa_ct_fwd : packoffset(c29);\n    float4 _706_fa_tr_a : packoffset(c30);\n    float4 _706_fa_tr_b : packoffset(c31);\n    float4 _706_fa_probe_sh[9] : packoffset(c32);\n    float4 _706_fa_atlas : packoffset(c41);\n    float4 _706_fa_rpa_tile : packoffset(c42);\n    float4 _706_fa_rpa_pos : packoffset(c43);\n    float4 _706_fa_rpa_bx : packoffset(c44);\n    float4 _706_fa_rpa_by : packoffset(c45);\n    float4 _706_fa_rpa_bz : packoffset(c46);\n    float4 _706_fa_rpb_tile : packoffset(c47);\n    float4 _706_fa_rpb_pos : packoffset(c48);\n    float4 _706_fa_rpb_bx : packoffset(c49);\n    float4 _706_fa_rpb_by : packoffset(c50);\n    float4 _706_fa_rpb_bz : packoffset(c51);\n    float4 _706_fa_gi : packoffset(c52);\n    float4 _706_fa_gi_px : packoffset(c53);\n    float4 _706_fa_retro : packoffset(c54);\n    float4 _706_fa_retro_b : packoffset(c55);\n    float4 _706_fa_layers_e : packoffset(c56);\n    float4 _706_fa_layers_f : packoffset(c57);\n    float4 _706_fa_leaf_a : packoffset(c58);\n    float4 _706_fa_leaf_b : packoffset(c59);\n    float4 _706_fa_weather : packoffset(c60);\n    float4 _706_fa_weather2 : packoffset(c61);\n    float4 _706_fa_weather3 : packoffset(c62);\n    float4 _706_fa_weather4 : packoffset(c63);\n    float4 _706_fa_camera_pos_r : packoffset(c64);\n    float4 _706_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2491_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2491_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2491_fa_shadow_info[4] : packoffset(c20);\n    float4 _2491_fa_shadow_split : packoffset(c24);\n    float4 _2491_fa_shadow_cfg : packoffset(c25);\n    float4 _2491_fa_shadow_bias : packoffset(c26);\n    float4 _2491_fa_shadow_eye : packoffset(c27);\n    float4 _2491_fa_shadow_fwd : packoffset(c28);\n    float4 _2491_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _8613_alphaCutoff : packoffset(c0);\n    float _8613_fa_pad0 : packoffset(c0.y);\n    float _8613_fa_pad1 : packoffset(c0.z);\n    float _8613_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> mask : register(t6);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8675;\n    if (_706_fa_retro_b.z > 0.5f)\n    {\n        _8675 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8675 = uv;\n    }\n    return _8675;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1759 = _706_fa_cl_info.x < 0.0f;\n    bool _1766;\n    if (!_1759)\n    {\n        _1766 = _706_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1766 = _1759;\n    }\n    bool _1774;\n    if (!_1766)\n    {\n        _1774 = _706_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1774 = _1766;\n    }\n    bool _1781;\n    if (!_1774)\n    {\n        _1781 = _706_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1781 = _1774;\n    }\n    bool _1788;\n    if (!_1781)\n    {\n        _1788 = _706_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1788 = _1781;\n    }\n    if (_1788)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1798 = float4(world_pos, 1.0f);\n    float _1804 = dot(_706_fa_cl_vpw, _1798);\n    if (!(_1804 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1826 = float2(dot(_706_fa_cl_vpx, _1798), dot(_706_fa_cl_vpy, _1798)) / _1804.xx;\n    int _1830 = int(_706_fa_cl_grid.x);\n    int _1834 = int(_706_fa_cl_grid.y);\n    int param = (int(_706_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_706_fa_cl_fwd.xyz, world_pos) + _706_fa_cl_fwd.w, _706_fa_cl_grid.w) / _706_fa_cl_grid.w) * _706_fa_cl_grid.z)), 0, int(_706_fa_cl_info.y) - 1) * _1834) + clamp(int(floor(((_1826.y * 0.5f) + 0.5f) * _706_fa_cl_grid.y)), 0, _1834 - 1)) * _1830)) + clamp(int(floor(((_1826.x * 0.5f) + 0.5f) * _706_fa_cl_grid.x)), 0, _1830 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1910 = fa_cluster_texel(param);\n    return int2(int(_1910.x), int(_1910.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7404 = dot(_706_fa_ct_fwd.xyz, world_pos) + _706_fa_ct_fwd.w;\n    float _7407 = fwidth(_7404);\n    bool _7410 = _706_fa_ct_b.y > 0.5f;\n    bool _7417;\n    if (!_7410)\n    {\n        _7417 = _706_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7417 = _7410;\n    }\n    if (_7417)\n    {\n        fa_rt_slope = min(1.5f * _7407, 0.100000001490116119384765625f * _7404);\n    }\n    fa_cl_ndir = int(_706_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7432 = fa_cluster_lookup(param);\n    fa_cl_slot = _7432.x;\n    fa_cl_local = _7432.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8659 = fa_linear_to_srgb(param);\n        c = _8659;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8667 = fa_srgb_to_linear(param_1);\n            c = _8667;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _630;\n    if (i.front_facing)\n    {\n        _630 = i.world_normal;\n    }\n    else\n    {\n        _630 = -i.world_normal;\n    }\n    float3 _654 = normalize(i.world_tangent.xyz - (_630 * dot(_630, i.world_tangent.xyz)));\n    float3 _681 = normalize(((_654 * m.x) + ((cross(_630, _654) * i.world_tangent.w) * m.y)) + (_630 * m.z));\n    float3 _684;\n    if (i.front_facing)\n    {\n        _684 = _681;\n    }\n    else\n    {\n        _684 = -_681;\n    }\n    return _684;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w);\n    float param = _706_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8821 = fa_tex_fix(param_2, param_3);\n    float4 _12295 = base_t;\n    _12295.x = _8821.x;\n    _12295.y = _8821.y;\n    _12295.z = _8821.z;\n    base_t = _12295;\n    float4 _8835 = (_12295 * _706_fa_base_color) * i.vertex_color;\n    float3 _12013 = i.world_normal;\n    float2 _12036 = 0.0f.xx;\n    if (_706_fa_maps.z > 0.5f)\n    {\n        float param_4 = _706_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8870 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8870 * 2.0f) - 1.0f.xxx;\n        bool _8877 = _706_fa_layers_f.w > 0.5f;\n        bool _8884;\n        if (_8877)\n        {\n            _8884 = _706_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8884 = _8877;\n        }\n        if (_8884)\n        {\n            _12036 = m.xy;\n        }\n        else\n        {\n            float3 _8893 = m;\n            float2 _8895 = _8893.xy * _706_fa_maps.x;\n            float3 _12303 = _8893;\n            _12303.x = _8895.x;\n            _12303.y = _8895.y;\n            m = _12303;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12303;\n            _12013 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w);\n    float param_10 = _706_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8925 = fa_tex_fix(param_12, param_13);\n    float4 _12306 = mrt;\n    _12306.x = _8925.x;\n    _12306.y = _8925.y;\n    _12306.z = _8925.z;\n    mrt = _12306;\n    float4 _8955 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w);\n    float param_14 = _706_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8955.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8966 = fa_tex_fix(param_16, param_17);\n    float param_18 = _706_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _706_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8998 = fa_tex_fix(param_20, param_21);\n    float _12018 = _706_fa_layers_a.x;\n    float _12019 = _706_fa_layers_a.y;\n    float _12022 = _706_fa_layers_a.z;\n    float _12021 = _706_fa_layers_b.w;\n    float _12024 = _706_fa_layers_c.x;\n    if (_706_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_706_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12018 *= _8966.y;\n            _12019 *= _8966.z;\n            _12021 *= _8955.w;\n        }\n        if (_706_fa_layers_c.z > 1.5f)\n        {\n            _12022 *= mrt.x;\n            _12024 *= mrt.w;\n        }\n    }\n    Surface _12063 = { _8835.xyz, _8835.w, _12013, clamp(_706_fa_pbr.x * _8925.z, 0.0f, 1.0f), clamp(_706_fa_pbr.y * _8925.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_706_fa_maps.y * (_8966.x - 1.0f)), _706_fa_emissive.xyz + (_706_fa_model_emissive.xyz * _8998), _12018, _12019, _706_fa_layers_b.xyz, _12021, _12022, _706_fa_layers_a.w, _12024, _706_fa_layers_c.y, _706_fa_layers_d.xyz, _706_fa_tr_a.x, _706_fa_tr_a.y, _706_fa_tr_b.xyz, _706_fa_tr_a.z, _706_fa_layers_e.x, _706_fa_layers_e.y, _706_fa_layers_e.z, _706_fa_layers_f.xyz, _706_fa_layers_e.w, _12036 };\n    return _12063;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1990 = rect.zw - rect.xy;\n    float2 _1994 = _1990 * atlas;\n    float2 _1998 = ddx * _1994;\n    float2 _2002 = ddy * _1994;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1990), clamp(0.5f * log2(max(max(dot(_1998, _1998), dot(_2002, _2002)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2035 = _706_fa_counts.y < 0.5f;\n    bool _2042;\n    if (!_2035)\n    {\n        _2042 = _706_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2042 = _2035;\n    }\n    if (_2042)\n    {\n        return;\n    }\n    float3 _2048 = ddx(world_pos);\n    float3 _2051 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2055 = fa_cluster_texel(param);\n    int _2059 = int(_2055.w);\n    if (_2059 < 1)\n    {\n        return;\n    }\n    int _2069 = int(_706_fa_counts.y + 0.5f);\n    int param_1 = _2069;\n    float4 _2073 = fa_light_texel(param_1);\n    float2 _2076 = _2073.yz;\n    int _2080 = int(_2073.w);\n    int param_2 = _2069 + 1;\n    float4 _2085 = fa_light_texel(param_2);\n    float _2086 = _2085.x;\n    int _2092 = int(_706_fa_counts.w + 0.5f) - 1;\n    int _2096 = int(_2055.z);\n    float3 _2361;\n    for (int k = 0; k < _2059; k++)\n    {\n        int _2109 = _2096 + k;\n        int param_3 = _2080 + (_2109 >> 2);\n        int _2126 = (_2069 + 2) + (int(fa_light_texel(param_3)[_2109 & 3]) * 7);\n        int param_4 = _2126 + 6;\n        float4 _2131 = fa_light_texel(param_4);\n        if (((int(_2131.w + 0.5f) >> _2092) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2126;\n        float4 _2146 = fa_light_texel(param_5);\n        int param_6 = _2126 + 1;\n        float4 _2151 = fa_light_texel(param_6);\n        int param_7 = _2126 + 2;\n        float4 _2156 = fa_light_texel(param_7);\n        float3 _2159 = _2146.xyz;\n        float _2164 = dot(_2159, world_pos) + _2146.w;\n        float3 _2166 = _2151.xyz;\n        float _2171 = dot(_2166, world_pos) + _2151.w;\n        float3 _2173 = _2156.xyz;\n        float _2178 = dot(_2173, world_pos) + _2156.w;\n        bool _2183 = abs(_2164) > 0.5f;\n        bool _2191;\n        if (!_2183)\n        {\n            _2191 = abs(_2171) > 0.5f;\n        }\n        else\n        {\n            _2191 = _2183;\n        }\n        bool _2199;\n        if (!_2191)\n        {\n            _2199 = abs(_2178) > 0.5f;\n        }\n        else\n        {\n            _2199 = _2191;\n        }\n        if (_2199)\n        {\n            continue;\n        }\n        float _2214 = clamp(dot(geo_normal, normalize(_2173)) * _2131.z, 0.0f, 1.0f);\n        if (_2214 <= 0.0f)\n        {\n            continue;\n        }\n        float _2234 = (clamp((0.5f - abs(_2178)) * 10.0f, 0.0f, 1.0f) * _2214) * _2131.x;\n        float2 _2242 = float2(_2164 + 0.5f, 0.5f - _2171);\n        float2 _2252 = float2(dot(_2159, _2048), dot(_2166, _2048));\n        float2 _2262 = float2(dot(_2159, _2051), dot(_2166, _2051));\n        int param_8 = _2126 + 5;\n        float4 _2267 = fa_light_texel(param_8);\n        int param_9 = _2126 + 3;\n        float4 _2272 = fa_light_texel(param_9);\n        int param_10 = _2126 + 4;\n        float4 _2277 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2267.xyz;\n        bool _2287 = _2272.z > _2272.x;\n        if (_2287)\n        {\n            float4 param_11 = _2272;\n            float2 param_12 = _2242;\n            float2 param_13 = _2076;\n            float2 param_14 = _2252;\n            float2 param_15 = _2262;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2086 > 0.5f) && (_2086 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2313 = fa_dc_to_linear(param_16);\n                float4 _12114 = tx;\n                _12114.x = _2313.x;\n                _12114.y = _2313.y;\n                _12114.z = _2313.z;\n                tx = _12114;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2234 * tex_a) * _2267.w, 0.0f, 1.0f).xxx);\n        if (_2277.z > _2277.x)\n        {\n            float4 param_17 = _2277;\n            float2 param_18 = _2242;\n            float2 param_19 = _2076;\n            float2 param_20 = _2252;\n            float2 param_21 = _2262;\n            float4 _2357 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2086 > 1.5f)\n            {\n                float3 param_22 = _2357.xyz;\n                float3 _2367 = fa_dc_to_srgb(param_22);\n                _2361 = _2367;\n            }\n            else\n            {\n                _2361 = _2357.xyz;\n            }\n            float3 _2376 = (_2361 * 2.0f) - 1.0f.xxx;\n            float2 _2381 = _2376.xy * _2131.y;\n            float3 _2403 = (normalize(_2159) * _2381.x) + (normalize(_2166) * _2381.y);\n            float3 _2406 = normalize(normal);\n            normal = normalize(lerp(_2406, normalize((_2406 * max(_2376.z, 0.0500000007450580596923828125f)) + (_2403 - (_2406 * dot(_2406, _2403)))), clamp(_2234 * (_2287 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9327 = ix < org.x;\n    bool _9336;\n    if (!_9327)\n    {\n        _9336 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9336 = _9327;\n    }\n    bool _9344;\n    if (!_9336)\n    {\n        _9344 = iz < org.y;\n    }\n    else\n    {\n        _9344 = _9336;\n    }\n    bool _9353;\n    if (!_9344)\n    {\n        _9353 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9353 = _9344;\n    }\n    if (_9353)\n    {\n        return 0.0f;\n    }\n    int _9363 = ((ix & 31) * 32) + (iz & 31);\n    int _9368 = base + (_9363 >> 2);\n    float4 _9379 = fa_light_tex.Load(int3(int2(_9368 & 1023, _9368 >> 10), 0));\n    int _9382 = _9363 & 3;\n    float _9386;\n    if (_9382 == 0)\n    {\n        _9386 = _9379.x;\n    }\n    else\n    {\n        float _9394;\n        if (_9382 == 1)\n        {\n            _9394 = _9379.y;\n        }\n        else\n        {\n            float _9402;\n            if (_9382 == 2)\n            {\n                _9402 = _9379.z;\n            }\n            else\n            {\n                _9402 = _9379.w;\n            }\n            _9394 = _9402;\n        }\n        _9386 = _9394;\n    }\n    return float(y < (_9386 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_706_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9432 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9437 = _9432.xz - 0.5f.xx;\n    float2 _9440 = floor(_9437);\n    float2 _9444 = _9437 - _9440;\n    int _9448 = int(_9440.x);\n    int _9452 = int(_9440.y);\n    int _9456 = int(_706_fa_weather3.x);\n    int2 _9464 = int2(int(_706_fa_weather3.y), int(_706_fa_weather3.z));\n    int param = _9448;\n    int param_1 = _9452;\n    float _9472 = _9432.y;\n    float param_2 = _9472;\n    int param_3 = _9456;\n    int2 param_4 = _9464;\n    int _9480 = _9448 + 1;\n    int param_5 = _9480;\n    int param_6 = _9452;\n    float param_7 = _9472;\n    int param_8 = _9456;\n    int2 param_9 = _9464;\n    int _9494 = _9452 + 1;\n    int param_10 = _9448;\n    int param_11 = _9494;\n    float param_12 = _9472;\n    int param_13 = _9456;\n    int2 param_14 = _9464;\n    int param_15 = _9480;\n    int param_16 = _9494;\n    float param_17 = _9472;\n    int param_18 = _9456;\n    int2 param_19 = _9464;\n    float _9524 = _9444.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9524), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9524), _9444.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _706_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9114 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9124 = _9114 + dot(_9114, _9114.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9124.x + _9124.y) * _9124.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9138 = floor(p);\n    float2 _9141 = frac(p);\n    float2 _9149 = (_9141 * _9141) * (3.0f.xx - (_9141 * 2.0f));\n    float2 _9154 = mod(_9138, period.xx);\n    float2 _9161 = mod(_9138 + 1.0f.xx, period.xx);\n    float2 param = _9154;\n    float2 param_1 = float2(_9161.x, _9154.y);\n    float _9173 = _9149.x;\n    float2 param_2 = float2(_9154.x, _9161.y);\n    float2 param_3 = _9161;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9173), lerp(fa_hash21(param_2), fa_hash21(param_3), _9173), _9149.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9216 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9216 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9224 = xz * 3.0f;\n    float2 _9230 = mod(floor(_9224), 3840.0f.xx);\n    float2 param = _9230 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9248 = frac(_9224) - 0.5f.xx;\n    float2 param_1 = _9230 + 3.0f.xx;\n    float2 param_2 = _9230 + 29.0f.xx;\n    float2 _9266 = _9248 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9230 + 17.0f.xx;\n    float _9278 = frac((_706_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9281 = length(_9266);\n    float _9286 = _9281 - (_9278 * 0.3499999940395355224609375f);\n    return (_9266 / max(_9281, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9286 * 70.0f) * (((1.0f - _9278) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9286)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9248.x), abs(_9248.y))))) * _9216);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9540 = clamp(_706_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9540;\n    float _9544 = clamp(_706_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9544;\n    float _9548 = clamp(_706_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9548;\n    if (((_9540 <= 0.0f) && (_9544 <= 0.0f)) && (_9548 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9566 = 1.0f - fa_shelter(param);\n    float _9568 = wet;\n    float _9569 = _9568 * _9566;\n    wet = _9569;\n    float _9571 = snow;\n    float _9572 = _9571 * _9566;\n    snow = _9572;\n    float _9574 = pud;\n    float _9575 = _9574 * _9566;\n    pud = _9575;\n    if (((_9569 <= 0.0f) && (_9572 <= 0.0f)) && (_9575 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9590 = s.normal;\n    float _9594 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9590).y);\n    float _9597 = s.metallic;\n    float _9599 = 1.0f - clamp(_9597, 0.0f, 1.0f);\n    float _9603 = 1.0f - _9594;\n    float _9604 = wet * _9603;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9604) * _9599));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9604);\n    float _9627 = (0.300000011920928955078125f * _9604) * _9599;\n    if (_9627 > s.clearcoat)\n    {\n        s.clearcoat = _9627;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9640;\n    if (pud > 0.0f)\n    {\n        _9640 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9640 = 0.0f;\n    }\n    if (_9640 > 0.0f)\n    {\n        float2 _9658 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9658 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9658 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9691 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9640) * _9603;\n        if (_9691 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9691.xxx);\n            float _9706 = clamp(_706_fa_weather2.x, 0.0f, 1.0f);\n            if (_9706 > 0.0f)\n            {\n                float2 param_5 = _9658;\n                float param_6 = _9706;\n                float param_7 = fa_footprint;\n                float2 _9718 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9718.x, 0.0f, _9718.y) * _9691);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9691));\n            s.metallic *= (1.0f - _9691);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9691);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9691);\n            s.clearcoat = max(s.clearcoat, _9691);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_706_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9594 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9603;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9594);\n    s.clearcoat *= _9603;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _8613_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _712;\n    if (gl_FragCoord.x >= _706_fa_stereo_px.x)\n    {\n        _712 = _706_fa_stereo_px.x;\n    }\n    else\n    {\n        _712 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_712, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_706_fa_gi.w != 0.0f)\n    {\n        float _740 = fa_dither_noise();\n        bool _743;\n        if (_706_fa_gi.w > 0.0f)\n        {\n            _743 = _740 >= _706_fa_gi.w;\n        }\n        else\n        {\n            _743 = _740 < (-_706_fa_gi.w);\n        }\n        if (_743)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5363 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5371 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5374 = int(_5363);\n    int _5377 = int(_5371);\n    float _5387 = _5371 - float(_5377);\n    int _5441 = (_5374 * 9) + _5377;\n    int _5461 = ((_5374 + 1) * 9) + _5377;\n    return lerp(lerp(_5437[_5441], _5437[_5441 + 1], _5387), lerp(_5437[_5461], _5437[_5461 + 1], _5387), _5363 - float(_5374));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11922 = false;\n    float _11923 = 1.0f;\n    float _11924 = 1.0f;\n    float _11925 = 1.0f;\n    float _11926 = 0.0f;\n    float _11927 = 0.0f;\n    float _11928 = 0.0f;\n    float _11929 = 0.0f;\n    float _11931 = 1.0f;\n    bool _11932 = false;\n    float3 _11933 = 0.0f.xxx;\n    float _11934 = 1.0f;\n    float _11935 = 1.0f;\n    float _11936 = 1.0f;\n    float _11937 = 0.0f;\n    float _11938 = 0.0f;\n    float3 _11939 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11940 = float3(0.0f, 0.0f, 1.0f);\n    float _11941 = 1.0f;\n    float _11942 = 1.0f;\n    bool _11943 = false;\n    float _11944 = 0.0f;\n    float3 _11945 = float3(1.0f, 0.0f, 0.0f);\n    float _11946 = 0.0f;\n    float _11947 = 0.0f;\n    float3 _11948 = 1.0f.xxx;\n    float _11949 = 0.0f;\n    float _5521 = clamp(s.specular, 0.0f, 1.0f);\n    float _5525 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5530 = (_5521 != 1.0f) || (_5525 != 1.5f);\n    bool _5539;\n    if (!_5530)\n    {\n        _5539 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5539 = _5530;\n    }\n    if (_5539)\n    {\n        float _5547 = (_5525 - 1.0f) / (_5525 + 1.0f);\n        f0 = lerp(min((_5547 * _5547).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5521, s.albedo, metallic.xxx);\n        _11923 = lerp(_5521, 1.0f, metallic);\n        _11922 = true;\n    }\n    float _5574 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5574 > 0.0f)\n    {\n        float _5582 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11926 = _5574;\n        _11927 = _5582;\n        float _5589 = _5582 * _5582;\n        _11928 = _5589;\n        _11929 = _5589 * _5589;\n        float _5601 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11931 = _5601;\n        _11924 = 1.0f - (_5574 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5601, 0.0f, 1.0f), 5.0f))));\n        _11922 = true;\n    }\n    float3 _5620 = max(s.sheen_color, 0.0f.xxx);\n    float _5629 = max(_5620.x, max(_5620.y, _5620.z));\n    if (_5629 > 0.0f)\n    {\n        float _5637 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11932 = true;\n        _11933 = _5620;\n        _11934 = _5637;\n        _11935 = _5637 * _5637;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5637;\n        float _5654 = fa_sheen_albedo(param, param_1);\n        _11937 = _5654;\n        _11936 = 1.0f - min(_5629 * _5654, 1.0f);\n        _11922 = true;\n    }\n    _11925 = _11924 * _11936;\n    float _5673 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5673 != 0.0f)\n    {\n        float3 _5688 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5688;\n        if (dot(_5688, _5688) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5700 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5700.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5700.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5700.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5704 = t;\n        float3 _5705 = normalize(_5704);\n        t = _5705;\n        float3 _5730 = normalize((_5705 * cos(s.anisotropy_rotation)) + ((cross(n, _5705) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11939 = _5730;\n        _11940 = cross(n, _5730);\n        float _5740 = roughness * roughness;\n        float _5746 = lerp(_5740, 1.0f, _5673 * _5673);\n        bool _5748 = _5673 > 0.0f;\n        _11941 = _5748 ? _5746 : _5740;\n        _11942 = _5748 ? _5740 : _5746;\n        _11938 = _5673;\n        _11922 = true;\n    }\n    float _5765 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5765 > 0.0f)\n    {\n        float3 _5780 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5780;\n        if (dot(_5780, _5780) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5791 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5791.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5791.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5791.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5795 = t_1;\n        float3 _5796 = normalize(_5795);\n        t_1 = _5796;\n        float3 _5805 = cross(n, _5796) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11945 = normalize((t_1 * s.hair_flow.x) + (_5805 * s.hair_flow.y));\n        }\n        else\n        {\n            _11945 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5805 * sin(s.anisotropy_rotation)));\n        }\n        _11943 = true;\n        _11944 = _5765;\n        _11946 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11947 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11948 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11949 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5765;\n        _11922 = true;\n    }\n    FaLayers _11978 = { _11922, _11923, _11924, _11925, _11926, _11927, _11928, _11929, i.world_normal, _11931, _11932, _11933, _11934, _11935, _11936, _11937, _11938, _11939, _11940, _11941, _11942, _11943, _11944, _11945, _11946, _11947, _11948, _11949 };\n    return _11978;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4577_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4577_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_706_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4518 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4518;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_706_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5174 = (1.0f - _706_fa_rpa_tile.w) - _706_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5179 = _706_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5174 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5179)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _706_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5174;\n            }\n        }\n        else\n        {\n            amb = _706_fa_ambient.xyz * _5174;\n        }\n    }\n    bool _5230 = _706_fa_rpa_tile.w > 0.0f;\n    if (_5230)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _706_fa_rpa_tile.xy;\n            float param_4 = _706_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _706_fa_rpa_tile.w);\n        }\n    }\n    bool _5261 = _706_fa_rpb_tile.w > 0.0f;\n    if (_5261)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _706_fa_rpb_tile.xy;\n            float param_7 = _706_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _706_fa_rpb_tile.w);\n        }\n    }\n    if ((_5179 || _5230) || _5261)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4538 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4541 = _4538.x;\n    float _4543 = _4538.z;\n    float2 e = float2(_4541, _4543);\n    if (_4538.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4543)) * ((_4541 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4541)) * ((_4543 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9807 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9812 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9817 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9822 = fa_light_texel(param_3);\n    bool _9825 = _9822.z < 0.5f;\n    bool _9833;\n    if (!_9825)\n    {\n        _9833 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9833 = _9825;\n    }\n    if (_9833)\n    {\n        return 0.0f.xxx;\n    }\n    float _9840 = max(_9807.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9843 = _9812.xyz;\n    float3 _9847 = _9807.xyz;\n    float3 _9851 = (fa_world_pos - _9847) / _9840.xxx;\n    float3 _9860 = min(_9851 + 0.5f.xxx, (_9843 - 0.5f.xxx) - _9851);\n    float _9869 = min(_9860.x, min(_9860.y, _9860.z));\n    if (!(_9869 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9884 = _9843 - 1.0f.xxx;\n    float3 _9885 = clamp(_9851, 0.0f.xxx, _9884);\n    float3 _9893 = min(floor(_9885), max(_9843 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9897 = _9885 - _9893;\n    float3 _9908 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9840));\n    int _9913 = int(_9817.y + 0.5f);\n    float _9918 = 0.3257350027561187744140625f * n.y;\n    float _9922 = 0.3257350027561187744140625f * n.z;\n    float _9926 = 0.3257350027561187744140625f * n.x;\n    float _9933 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9940 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9949 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9956 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9969 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9976 = 8 + int(_9822.w);\n    float _10003;\n    float _10016;\n    float _10030;\n    for (int k = 0; k < _9976; k++)\n    {\n        float _9989 = float(k & 1);\n        float _9993 = float((k >> 1) & 1);\n        float _9997 = float((k >> 2) & 1);\n        if (_9989 > 0.5f)\n        {\n            _10003 = _9897.x;\n        }\n        else\n        {\n            _10003 = 1.0f - _9897.x;\n        }\n        if (_9993 > 0.5f)\n        {\n            _10016 = _9897.y;\n        }\n        else\n        {\n            _10016 = 1.0f - _9897.y;\n        }\n        if (_9997 > 0.5f)\n        {\n            _10030 = _9897.z;\n        }\n        else\n        {\n            _10030 = 1.0f - _9897.z;\n        }\n        float _10040 = (_10003 * _10016) * _10030;\n        if (!(_10040 > 0.0f))\n        {\n            continue;\n        }\n        float3 _10053 = min(_9893 + float3(_9989, _9993, _9997), _9884);\n        int _10073 = int(((_9817.x + _10053.x) + (_9812.x * (_10053.y + (_9812.y * _10053.z)))) + 0.5f);\n        float2 _10088 = float2(float(_10073 % _9913) * 10.0f, 1024.0f + (float(_10073 / _9913) * 11.0f));\n        float2 param_4 = _10088 + float2(9.5f, 10.5f);\n        float4 _10096 = fa_gi_fetch(param_4);\n        bool _10099 = _10096.y < 0.5f;\n        bool _10108;\n        if (!_10099)\n        {\n            _10108 = _10096.x > _9822.y;\n        }\n        else\n        {\n            _10108 = _10099;\n        }\n        if (_10108)\n        {\n            continue;\n        }\n        float3 _10120 = _9908 - (_9847 + (_10053 * _9840));\n        float _10123 = length(_10120);\n        float3 _10129 = _10120 / max(_10123, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10139 = max(9.9999997473787516355514526367188e-05f, (dot(-_10129, n) + 1.0f) * 0.5f);\n        float w = _10040 * (_10139 * _10139);\n        float3 param_5 = _10129;\n        float2 param_6 = (_10088 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10158 = fa_gi_fetch(param_6);\n        float _10165 = _10123 / max(_9817.z, 9.9999997473787516355514526367188e-05f);\n        float _10168 = _10158.x;\n        if (_10165 > _10168)\n        {\n            float _10181 = max(_10158.y - (_10168 * _10168), 0.0f);\n            float _10186 = _10165 - _10168;\n            float _10195 = _10181 / max(_10181 + (_10186 * _10186), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10195 * _10195) * _10195);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10088 + float2(0.5f, 10.5f);\n        float2 param_8 = _10088 + float2(1.5f, 10.5f);\n        float2 param_9 = _10088 + float2(2.5f, 10.5f);\n        float2 param_10 = _10088 + float2(3.5f, 10.5f);\n        float2 param_11 = _10088 + float2(4.5f, 10.5f);\n        float2 param_12 = _10088 + float2(5.5f, 10.5f);\n        float2 param_13 = _10088 + float2(6.5f, 10.5f);\n        float2 param_14 = _10088 + float2(7.5f, 10.5f);\n        float2 param_15 = _10088 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9918)) + (fa_gi_fetch(param_9).xyz * _9922)) + (fa_gi_fetch(param_10).xyz * _9926)) + (fa_gi_fetch(param_11).xyz * _9933)) + (fa_gi_fetch(param_12).xyz * _9940)) + (fa_gi_fetch(param_13).xyz * _9949)) + (fa_gi_fetch(param_14).xyz * _9956)) + (fa_gi_fetch(param_15).xyz * _9969)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9869 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10318;\n    if (_706_fa_gi.z > 0.5f)\n    {\n        _10318 = _9822.x;\n    }\n    else\n    {\n        _10318 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9817.w * _10318);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _10339 = _706_fa_stereo_px.x > 0.0f;\n    bool _10347;\n    if (_10339)\n    {\n        _10347 = gl_FragCoord.x >= _706_fa_stereo_px.x;\n    }\n    else\n    {\n        _10347 = _10339;\n    }\n    float4 _10348;\n    if (_10347)\n    {\n        _10348 = _706_fa_camera_pos_r;\n    }\n    else\n    {\n        _10348 = _706_fa_camera_pos;\n    }\n    float3 _10360 = normalize(_10348.xyz - fa_world_pos);\n    int _10365 = int(_706_fa_gi.x + 0.5f);\n    int _10370 = int(_706_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10370) && (k < 8); k++)\n    {\n        int param = _10365 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10360;\n        float3 _10395 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10400 = param_3 * left;\n        acc += (_10395 * _10400);\n        left -= _10400;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_706_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10429 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10429;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_706_fa_gi_px.x > 0.5f)\n    {\n        float4 _10471 = float4(fa_world_pos, 1.0f);\n        float2 _10490 = float2(dot(_706_fa_ct_vpx, _10471), dot(_706_fa_ct_vpy, _10471)) / max(dot(_706_fa_ct_vpw, _10471), 9.9999997473787516355514526367188e-05f).xx;\n        float _10499;\n        if (_706_fa_ct_a.y > 0.5f)\n        {\n            _10499 = (_10490.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10499 = 0.5f - (_10490.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10490.x * 0.5f) + 0.5f, _10499) * _706_fa_ct_a.zw), int2(0, 0), int2(_706_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_706_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _706_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_706_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_706_fa_cl_info.x) + int(_706_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_706_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7374;\n    if (fa_lm.z > 0.5f)\n    {\n        _7374 = 0.0f;\n    }\n    else\n    {\n        _7374 = 1.0f - clamp(_706_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7385 = _7374 < 1.0f;\n    bool _7391;\n    if (_7385)\n    {\n        int param = li;\n        _7391 = fa_light_baked(param);\n    }\n    else\n    {\n        _7391 = _7385;\n    }\n    return _7391 ? _7374 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7612 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7618;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7618 = normalize(_7612);\n    }\n    else\n    {\n        _7618 = normalize(_7612 - world_pos);\n    }\n    float3 _7633;\n    if (dot(gn, _7618) < 0.0f)\n    {\n        _7633 = -gn;\n    }\n    else\n    {\n        _7633 = gn;\n    }\n    return _7633;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _873_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _873_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _991 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1004 = (c - (ru * hx)) - p;\n        float3 _1010 = ru * (2.0f * hx);\n        float _1016 = max(dot(_1010, _1010), 9.9999999392252902907785028219223e-09f);\n        float _1020 = dot(_1004, _1010);\n        float t = clamp((-_1020) / _1016, 0.0f, 1.0f);\n        if (_991)\n        {\n            float _1035 = dot(r, _1010);\n            float _1041 = _1016 - (_1035 * _1035);\n            if (abs(_1041) > (9.9999997473787516355514526367188e-06f * _1016))\n            {\n                t = clamp(((dot(r, _1004) * _1035) - _1020) / _1041, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1004) + (_1010 * t);\n    }\n    float3 q = p;\n    float _1073 = dot(r, axis);\n    bool _1081;\n    if (_991)\n    {\n        _1081 = abs(_1073) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1081 = _991;\n    }\n    if (_1081)\n    {\n        float _1091 = dot(c - p, axis) / _1073;\n        if (_1091 > 0.0f)\n        {\n            q = p + (r * _1091);\n        }\n    }\n    float3 _1104 = q - c;\n    float2 xy = float2(dot(_1104, ru), dot(_1104, uu));\n    if (shape > 0.5f)\n    {\n        float _1119 = length(xy);\n        if (_1119 > hx)\n        {\n            xy *= (hx / _1119);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _760 = abs(d);\n    float _762 = _760.x;\n    float _764 = _760.y;\n    bool _765 = _762 >= _764;\n    bool _773;\n    if (_765)\n    {\n        _773 = _762 >= _760.z;\n    }\n    else\n    {\n        _773 = _765;\n    }\n    int _774;\n    if (_773)\n    {\n        _774 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _787;\n        if (_764 >= _760.z)\n        {\n            _787 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _787 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _774 = _787;\n    }\n    return _774;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _911 = dot(d, right);\n    float _915 = dot(d, up);\n    float _926;\n    if (((_911 * _911) + (_915 * _915)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _926 = atan2(_915, _911) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _926 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_926 - floor(_926)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1157 = fa_light_base(param);\n    bool _1161 = _706_fa_ambient.w > 4.5f;\n    int param_1 = _1157;\n    float4 _1165 = fa_light_texel(param_1);\n    int param_2 = _1157 + 1;\n    float4 _1170 = fa_light_texel(param_2);\n    float _1173 = _1170.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1183 = _1161 && (_1173 > 2.5f);\n    fa_light_is_area = _1183;\n    bool _1185 = _1173 < 0.5f;\n    float3 l;\n    if (_1185)\n    {\n        l = normalize(_1165.xyz);\n        if (_1161)\n        {\n            int param_3 = _1157 + 6;\n            float4 _1199 = fa_light_texel(param_3);\n            if (_1199.z > 0.5f)\n            {\n                int param_4 = _1157 + 4;\n                float4 _1209 = fa_light_texel(param_4);\n                int param_5 = _1157 + 5;\n                float4 _1214 = fa_light_texel(param_5);\n                float2 param_6 = _1199.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1209.xyz) * _1209.w, (-dot(world_pos, _1214.xyz)) * _1214.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1244 = _1165.xyz;\n        float3 _1246 = _1244 - world_pos;\n        float3 to_light = _1246;\n        float _1249 = length(_1246);\n        float reach = _1249;\n        bool front = true;\n        if (_1183)\n        {\n            int param_8 = _1157 + 7;\n            reach = max(_1249 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1157 + 4;\n            float4 _1273 = fa_light_texel(param_9);\n            int param_10 = _1157 + 5;\n            float4 _1278 = fa_light_texel(param_10);\n            int param_11 = _1157 + 6;\n            float4 _1283 = fa_light_texel(param_11);\n            float _1284 = _1283.w;\n            int param_12 = _1157 + 2;\n            float3 _1291 = normalize(fa_light_texel(param_12).xyz);\n            bool _1293 = _1284 > 1.5f;\n            bool _1301;\n            if (!_1293)\n            {\n                _1301 = dot(_1291, to_light) < 0.0f;\n            }\n            else\n            {\n                _1301 = _1293;\n            }\n            front = _1301;\n            float3 r = 0.0f.xxx;\n            bool _1307 = _706_fa_stereo_px.x > 0.0f;\n            bool _1315;\n            if (_1307)\n            {\n                _1315 = gl_FragCoord.x >= _706_fa_stereo_px.x;\n            }\n            else\n            {\n                _1315 = _1307;\n            }\n            float4 _1316;\n            if (_1315)\n            {\n                _1316 = _706_fa_camera_pos_r;\n            }\n            else\n            {\n                _1316 = _706_fa_camera_pos;\n            }\n            float3 _1329 = _1316.xyz - world_pos;\n            bool _1333 = dot(n, n) > 0.5f;\n            bool _1341;\n            if (_1333)\n            {\n                _1341 = dot(_1329, _1329) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1341 = _1333;\n            }\n            if (_1341)\n            {\n                r = reflect(-normalize(_1329), normalize(n));\n            }\n            float3 param_13 = _1244;\n            float3 param_14 = _1291;\n            float3 param_15 = _1273.xyz;\n            float3 param_16 = _1278.xyz;\n            float param_17 = _1273.w;\n            float param_18 = _1278.w;\n            float param_19 = _1284;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1377 = length(to_light);\n        dist = _1377;\n        l = to_light / max(_1377, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1391 = reach / max(_1165.w, 0.001000000047497451305389404296875f);\n        float _1397 = clamp(1.0f - (_1391 * _1391), 0.0f, 1.0f);\n        float _1399;\n        if (front)\n        {\n            _1399 = _1397 * _1397;\n        }\n        else\n        {\n            _1399 = 0.0f;\n        }\n        atten = _1399;\n        bool _1410 = _1173 < 2.5f;\n        if ((_1173 > 1.5f) && _1410)\n        {\n            int param_22 = _1157 + 2;\n            float4 _1418 = fa_light_texel(param_22);\n            float _1428 = _1418.w;\n            int param_23 = _1157 + 3;\n            float4 _1433 = fa_light_texel(param_23);\n            float _1434 = _1433.x;\n            float cos_inner = _1434;\n            if (_1434 > 1.5f)\n            {\n                cos_inner = lerp(_1428, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1428, cos_inner, dot(-l, normalize(_1418.xyz)));\n        }\n        if (_1161 && (_1173 < 1.5f))\n        {\n            int param_24 = _1157 + 6;\n            float4 _1458 = fa_light_texel(param_24);\n            if (_1458.z > 0.5f)\n            {\n                float3 _1466 = -to_light;\n                int param_25 = _1157 + 4;\n                int param_26 = _1157 + 5;\n                float3 _1480 = fa_light_texel(param_25).xyz;\n                float3 _1484 = fa_light_texel(param_26).xyz;\n                float3 _1493 = float3(dot(_1466, _1480), dot(_1466, _1484), dot(_1466, cross(_1480, _1484)));\n                float3 param_27 = _1493;\n                int _1497 = fa_cube_face(param_27);\n                int param_28 = _1497;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1524 = float2(dot(_1493, cross(param_29, param_30)), dot(_1493, param_30)) / max(dot(_1493, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1528 = _1497 / 3;\n                float2 param_31 = _1458.xy + (float2(float(_1497 - (_1528 * 3)), float(_1528)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1524.x), 0.5f - (0.5f * _1524.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1157 + 7;\n            float4 _1558 = fa_light_texel(param_33);\n            if (_1558.z > 0.5f)\n            {\n                int param_34 = _1157 + 2;\n                int param_35 = _1157 + 4;\n                int param_36 = _1157 + 5;\n                float2 param_37 = _1558.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1161 && _1410)\n            {\n                int param_42 = _1157 + 6;\n                float4 _1605 = fa_light_texel(param_42);\n                int param_43 = _1157 + 7;\n                float4 _1610 = fa_light_texel(param_43);\n                bool _1613 = _1605.z > 0.5f;\n                bool _1620;\n                if (!_1613)\n                {\n                    _1620 = _1610.z > 0.5f;\n                }\n                else\n                {\n                    _1620 = _1613;\n                }\n                if (_1620)\n                {\n                    int param_44 = _1157 + 2;\n                    float4 _1627 = fa_light_texel(param_44);\n                    float3 _1631 = normalize(_1627.xyz);\n                    int param_45 = _1157 + 4;\n                    float4 _1636 = fa_light_texel(param_45);\n                    int param_46 = _1157 + 5;\n                    float4 _1641 = fa_light_texel(param_46);\n                    if (_1613)\n                    {\n                        float3 _1649 = -to_light;\n                        float _1656 = _1627.w;\n                        float _1672 = 0.5f / max(dot(_1649, _1631) * (sqrt(max(1.0f - (_1656 * _1656), 0.0f)) / max(_1656, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1605.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1649, _1636.xyz) * _1672), 0.5f - (dot(_1649, _1641.xyz) * _1672));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1610.z > 0.5f)\n                    {\n                        float2 param_49 = _1610.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1631;\n                        float3 param_52 = _1636.xyz;\n                        float3 param_53 = _1641.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11910 = _1170.xyz * atten;\n    if (_1161)\n    {\n        _11910 *= fa_light_tint;\n    }\n    int _1741;\n    if (_1185)\n    {\n        _1741 = 0;\n    }\n    else\n    {\n        _1741 = ((_1173 > 1.5f) && (_1173 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11921 = { l, _11910, atten, 1.0f, dist, _1741 };\n    return _11921;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2481;\n    if (i == 0)\n    {\n        _2481 = _2491_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2497;\n        if (i == 1)\n        {\n            _2497 = _2491_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2505;\n            if (i == 2)\n            {\n                _2505 = _2491_fa_shadow_split.z;\n            }\n            else\n            {\n                _2505 = _2491_fa_shadow_split.w;\n            }\n            _2497 = _2505;\n        }\n        _2481 = _2497;\n    }\n    return _2481;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2538 = fa_shadow_depth(param, param_1);\n    float _2542;\n    if (conv.x < 0.5f)\n    {\n        _2542 = _2538;\n    }\n    else\n    {\n        _2542 = (conv.y * conv.z) / (conv.z - (_2538 * (conv.z - conv.y)));\n    }\n    return _2542;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2445;\n    if (gl_FragCoord.x >= _706_fa_stereo_px.x)\n    {\n        _2445 = _706_fa_stereo_px.x;\n    }\n    else\n    {\n        _2445 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2445, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2588 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2594 = float2(cos(_2588), sin(_2588));\n    float2 dir = _2594;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2603;\n        if (k < 0.0f)\n        {\n            _2603 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2603 = k;\n        }\n        float _2622 = clamp((_2603 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2641 = sqrt((float(i) + 0.5f) * 0.0625f) * _2622;\n            float2 param_3 = uv + (dir * (_2491_fa_shadow_bias.zw * _2641));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2655 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2655 < (zr - (_2641 * plane)))\n            {\n                sum += _2655;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2683 = sum / cnt;\n        float _2693;\n        if (k < 0.0f)\n        {\n            _2693 = (-k) / max(_2683, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2693 = k;\n        }\n        radius = clamp(((max(zr - _2683, 0.0f) * unit) * _2693) / texel_m, 1.5f, 16.0f);\n        dir = _2594;\n    }\n    float lit = 0.0f;\n    int _2719 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2719; i_1++)\n    {\n        float _2738 = sqrt((float(i_1) + 0.5f) / float(_2719)) * radius;\n        float2 param_7 = uv + (dir * (_2491_fa_shadow_bias.zw * _2738));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2738 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2719);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2784 = max(_2491_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2789 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2795 = sqrt(1.0f - (_2789 * _2789));\n    float _2803 = min(_2795 / max(_2789, 0.20000000298023223876953125f), 4.0f);\n    float _2808;\n    if (_2491_fa_shadow_bias.y > 0.0f)\n    {\n        _2808 = _2491_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2808 = 1.5f * _2491_fa_shadow_info[ci].x;\n    }\n    float4 _2833 = mul(float4(world + (n * (_2808 * _2795)), 1.0f), _2491_fa_shadow_mat[ci]);\n    float _2840 = _2833.x;\n    bool _2843 = _2840 < _2491_fa_shadow_rect[ci].x;\n    bool _2852;\n    if (!_2843)\n    {\n        _2852 = _2840 > _2491_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2852 = _2843;\n    }\n    bool _2861;\n    if (!_2852)\n    {\n        _2861 = _2833.y < _2491_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2861 = _2852;\n    }\n    bool _2870;\n    if (!_2861)\n    {\n        _2870 = _2833.y > _2491_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2870 = _2861;\n    }\n    bool _2877;\n    if (!_2870)\n    {\n        _2877 = _2833.z > 1.0f;\n    }\n    else\n    {\n        _2877 = _2870;\n    }\n    if (_2877)\n    {\n        return -1.0f;\n    }\n    float _2885;\n    if (_2491_fa_shadow_bias.x > 0.0f)\n    {\n        _2885 = _2491_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2885 = 1.5f * _2491_fa_shadow_info[ci].x;\n    }\n    float2 param = _2833.xy;\n    float4 param_1 = _2491_fa_shadow_rect[ci];\n    float param_2 = _2833.z - ((_2885 * (1.0f + (0.5f * _2803))) / _2784);\n    float param_3 = _2491_fa_shadow_info[ci].x;\n    float param_4 = _2784;\n    float param_5 = _2784 * 0.25f;\n    float param_6 = ((_2491_fa_shadow_info[ci].x * min(_2803, 3.0f)) * 0.5f) / _2784;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2491_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2491_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_706_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3263 = int(_2491_fa_shadow_cfg.x + 0.5f);\n    if (_3263 < 1)\n    {\n        return 1.0f;\n    }\n    float _3278 = dot(world - _2491_fa_shadow_eye.xyz, _2491_fa_shadow_fwd.xyz);\n    int param = _3263 - 1;\n    if (_3278 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3290 = _3263 > 1;\n    bool _3297;\n    if (_3290)\n    {\n        _3297 = _3278 > _2491_fa_shadow_split.x;\n    }\n    else\n    {\n        _3297 = _3290;\n    }\n    if (_3297)\n    {\n        ci = 1;\n    }\n    bool _3301 = _3263 > 2;\n    bool _3308;\n    if (_3301)\n    {\n        _3308 = _3278 > _2491_fa_shadow_split.y;\n    }\n    else\n    {\n        _3308 = _3301;\n    }\n    if (_3308)\n    {\n        ci = 2;\n    }\n    bool _3312 = _3263 > 3;\n    bool _3319;\n    if (_3312)\n    {\n        _3319 = _3278 > _2491_fa_shadow_split.z;\n    }\n    else\n    {\n        _3319 = _3312;\n    }\n    if (_3319)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3330 = min(_3263, 4);\n    float _3371;\n    for (int c = ci; c < _3330; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3350 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3350;\n            break;\n        }\n        if (_3350 < 0.0f)\n        {\n            continue;\n        }\n        s = _3350;\n        ci = c;\n        if (_2491_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3371 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3371 = _2491_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3390 = _2491_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3371, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3278 - (fa_shadow_split_at(param_7) - _3390)) / _3390, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3422;\n        if ((ci + 1) < _3263)\n        {\n            _3422 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3422 = 1.0f;\n        }\n        s = lerp(s, _3422, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3532 = _706_fa_ct_b.y > 0.5f;\n    bool _3538;\n    if (_3532)\n    {\n        _3538 = _706_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3538 = _3532;\n    }\n    if (_3538)\n    {\n        float _3552 = dot(_706_fa_ct_fwd.xyz, fa_world_pos) + _706_fa_ct_fwd.w;\n        float4 _3560 = float4(fa_world_pos, 1.0f);\n        float _3566 = dot(_706_fa_ct_vpw, _3560);\n        if (_3566 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3585 = float2(dot(_706_fa_ct_vpx, _3560), dot(_706_fa_ct_vpy, _3560)) / _3566.xx;\n            float _3590 = (_3585.x * 0.5f) + 0.5f;\n            float _3594;\n            if (_706_fa_ct_a.y > 0.5f)\n            {\n                _3594 = (_3585.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3594 = 0.5f - (_3585.y * 0.5f);\n            }\n            bool _3610 = _3590 >= 0.0f;\n            bool _3616;\n            if (_3610)\n            {\n                _3616 = _3590 < 1.0f;\n            }\n            else\n            {\n                _3616 = _3610;\n            }\n            bool _3622;\n            if (_3616)\n            {\n                _3622 = _3594 >= 0.0f;\n            }\n            else\n            {\n                _3622 = _3616;\n            }\n            bool _3628;\n            if (_3622)\n            {\n                _3628 = _3594 < 1.0f;\n            }\n            else\n            {\n                _3628 = _3622;\n            }\n            if (_3628)\n            {\n                float4 _3652 = fa_screen_tex.Load(int3(clamp(int2(float2(_3590, _3594) * _706_fa_ct_a.zw), int2(0, 0), int2(_706_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _3655 = _3652.w > 0.5f;\n                bool _3671;\n                if (_3655)\n                {\n                    _3671 = abs(_3552 - _3652.x) <= (((0.00200000009499490261077880859375f * _3552) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3671 = _3655;\n                }\n                if (_3671)\n                {\n                    rt_hit = true;\n                    rt_vis = _3652.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3680 = _706_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _3680)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3698;\n        if (_3680)\n        {\n            _3698 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3698 = rt_vis;\n        }\n        return _3698;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _3716 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3723 = fa_screen_tex.Load(int3(_3716, 0));\n    bool _3726 = _3723.w > 0.5f;\n    bool _3736;\n    if (_3726)\n    {\n        _3736 = abs(d - _3723.x) <= tol;\n    }\n    else\n    {\n        _3736 = _3726;\n    }\n    if (_3736)\n    {\n        best = min(best, mod(floor(_3723.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _3716;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2943 = _706_fa_pbr.z < 0.5f;\n    bool _2950;\n    if (!_2943)\n    {\n        _2950 = _2491_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    if (_2950)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2491_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2963 = fa_light_texel(param);\n    float _2964 = _2963.x;\n    if (_2964 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2973 = int(_2964 + 0.5f);\n    int param_1 = _2973;\n    float4 _2977 = fa_light_texel(param_1);\n    int param_2 = _2973 + 1;\n    float4 _2982 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2985 = _2977.y;\n    if (_2985 > 0.0f)\n    {\n        float _3002 = 1.0f - smoothstep(0.75f * _2985, _2985, length(world - _2491_fa_shadow_eye.xyz));\n        fade = _3002;\n        if (_3002 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2977.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3026 = (_2973 + 2) + (face * 6);\n    int param_4 = _3026;\n    int param_5 = _3026 + 1;\n    int param_6 = _3026 + 3;\n    float4 _3040 = fa_light_texel(param_6);\n    int param_7 = _3026 + 4;\n    float4 _3045 = fa_light_texel(param_7);\n    int param_8 = _3026 + 5;\n    float4 _3050 = fa_light_texel(param_8);\n    float _3062 = _3050.x * max(dot(_3040, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3067 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3090 = clamp(dot(n, _3040.xyz), -1.0f, 1.0f);\n    float _3109 = min(sqrt(1.0f - (_3090 * _3090)) / max(abs(dot(n, world - lpos)) / max(dot(_3040, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3112 = _2982.y;\n    float _3114;\n    if (_3112 > 0.0f)\n    {\n        _3114 = _3112;\n    }\n    else\n    {\n        _3114 = 1.5f * _3062;\n    }\n    float4 _3134 = float4(world + (n * (_3114 * sqrt(1.0f - (_3067 * _3067)))), 1.0f);\n    float _3138 = dot(_3040, _3134);\n    float _3141 = _3050.y;\n    if (_3138 < _3141)\n    {\n        return 1.0f;\n    }\n    float2 _3156 = float2(dot(fa_light_texel(param_4), _3134), dot(fa_light_texel(param_5), _3134)) / _3138.xx;\n    float _3158 = _3156.x;\n    bool _3161 = _3158 < _3045.x;\n    bool _3170;\n    if (!_3161)\n    {\n        _3170 = _3158 > _3045.z;\n    }\n    else\n    {\n        _3170 = _3161;\n    }\n    bool _3179;\n    if (!_3170)\n    {\n        _3179 = _3156.y < _3045.y;\n    }\n    else\n    {\n        _3179 = _3170;\n    }\n    bool _3188;\n    if (!_3179)\n    {\n        _3188 = _3156.y > _3045.w;\n    }\n    else\n    {\n        _3188 = _3179;\n    }\n    if (_3188)\n    {\n        return 1.0f;\n    }\n    float _3194 = _2982.x;\n    float _3196;\n    if (_3194 > 0.0f)\n    {\n        _3196 = _3194;\n    }\n    else\n    {\n        _3196 = 1.5f * _3062;\n    }\n    float2 param_9 = _3156;\n    float4 param_10 = _3045;\n    float param_11 = _3138 - (_3196 * (1.0f + (0.5f * _3109)));\n    float param_12 = _3062;\n    float param_13 = 1.0f;\n    float param_14 = _3050.z * 0.25f;\n    float param_15 = (_3062 * min(_3109, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3141, _3050.z);\n    int param_17 = int(_2977.z + 0.5f);\n    float param_18 = _2977.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4101 = _706_fa_ct_b.w > 0.5f;\n    bool _4107;\n    if (_4101)\n    {\n        _4107 = _706_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4107 = _4101;\n    }\n    bool _4113;\n    if (_4107)\n    {\n        _4113 = _2491_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4113 = _4107;\n    }\n    if (_4113)\n    {\n        int param = (int(_2491_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4125 = fa_light_texel(param);\n        float _4126 = _4125.z;\n        if (_4126 > 0.5f)\n        {\n            traced = true;\n            float _4139 = dot(_706_fa_ct_fwd.xyz, world) + _706_fa_ct_fwd.w;\n            float _4144 = fa_rt_slope;\n            float _4145 = ((0.00200000009499490261077880859375f * _4139) + 0.00999999977648258209228515625f) + _4144;\n            float4 _4151 = float4(world, 1.0f);\n            float _4156 = dot(_706_fa_ct_vpw, _4151);\n            if (_4156 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4173 = float2(dot(_706_fa_ct_vpx, _4151), dot(_706_fa_ct_vpy, _4151)) / _4156.xx;\n                float _4178 = (_4173.x * 0.5f) + 0.5f;\n                float _4182;\n                if (_706_fa_ct_a.y > 0.5f)\n                {\n                    _4182 = (_4173.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4182 = 0.5f - (_4173.y * 0.5f);\n                }\n                bool _4198 = _4178 >= 0.0f;\n                bool _4204;\n                if (_4198)\n                {\n                    _4204 = _4178 < 1.0f;\n                }\n                else\n                {\n                    _4204 = _4198;\n                }\n                bool _4210;\n                if (_4204)\n                {\n                    _4210 = _4182 >= 0.0f;\n                }\n                else\n                {\n                    _4210 = _4204;\n                }\n                bool _4216;\n                if (_4210)\n                {\n                    _4216 = _4182 < 1.0f;\n                }\n                else\n                {\n                    _4216 = _4210;\n                }\n                if (_4216)\n                {\n                    int2 _4223 = int2(_706_fa_ct_a.zw);\n                    int2 _4234 = clamp(int2(float2(_4178, _4182) * _706_fa_ct_a.zw), int2(0, 0), _4223 - int2(1, 1));\n                    float _4238;\n                    if (_4126 < 1.5f)\n                    {\n                        _4238 = 1.0f;\n                    }\n                    else\n                    {\n                        _4238 = (_4126 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4253 = fa_screen_tex.Load(int3(_4234, 0));\n                    bool _4256 = _4253.w > 0.5f;\n                    bool _4266;\n                    if (_4256)\n                    {\n                        _4266 = abs(_4139 - _4253.x) <= _4145;\n                    }\n                    else\n                    {\n                        _4266 = _4256;\n                    }\n                    if (_4266)\n                    {\n                        best = mod(floor(_4253.z / _4238), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _4234;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4234 + int2(-1, -1);\n                        int2 param_2 = _4223;\n                        float param_3 = _4139;\n                        float param_4 = _4145;\n                        float param_5 = _4238;\n                        float param_6 = best;\n                        float _4291 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4291;\n                        int2 param_7 = _4234 + int2(0, -1);\n                        int2 param_8 = _4223;\n                        float param_9 = _4139;\n                        float param_10 = _4145;\n                        float param_11 = _4238;\n                        float param_12 = _4291;\n                        float _4305 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4305;\n                        int2 param_13 = _4234 + int2(1, -1);\n                        int2 param_14 = _4223;\n                        float param_15 = _4139;\n                        float param_16 = _4145;\n                        float param_17 = _4238;\n                        float param_18 = _4305;\n                        float _4319 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4319;\n                        int2 param_19 = _4234 + int2(-1, 0);\n                        int2 param_20 = _4223;\n                        float param_21 = _4139;\n                        float param_22 = _4145;\n                        float param_23 = _4238;\n                        float param_24 = _4319;\n                        float _4333 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4333;\n                        int2 param_25 = _4234 + int2(1, 0);\n                        int2 param_26 = _4223;\n                        float param_27 = _4139;\n                        float param_28 = _4145;\n                        float param_29 = _4238;\n                        float param_30 = _4333;\n                        float _4347 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4347;\n                        int2 param_31 = _4234 + int2(-1, 1);\n                        int2 param_32 = _4223;\n                        float param_33 = _4139;\n                        float param_34 = _4145;\n                        float param_35 = _4238;\n                        float param_36 = _4347;\n                        float _4361 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4361;\n                        int2 param_37 = _4234 + int2(0, 1);\n                        int2 param_38 = _4223;\n                        float param_39 = _4139;\n                        float param_40 = _4145;\n                        float param_41 = _4238;\n                        float param_42 = _4361;\n                        float _4375 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4375;\n                        int2 param_43 = _4234 + int2(1, 1);\n                        int2 param_44 = _4223;\n                        float param_45 = _4139;\n                        float param_46 = _4145;\n                        float param_47 = _4238;\n                        float param_48 = _4375;\n                        float _4389 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4389;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4392 = !traced;\n    bool _4399;\n    if (!_4392)\n    {\n        _4399 = _706_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4399 = _4392;\n    }\n    if (_4399)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6550 = _706_fa_ct_a.x < 0.5f;\n    bool _6557;\n    if (!_6550)\n    {\n        _6557 = _2491_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6557 = _6550;\n    }\n    if (_6557)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2491_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6570 = fa_light_texel(param);\n    float _6571 = _6570.y;\n    float len = _6571;\n    if (_6571 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6581 = _706_fa_stereo_px.x > 0.0f;\n    bool _6589;\n    if (_6581)\n    {\n        _6589 = gl_FragCoord.x >= _706_fa_stereo_px.x;\n    }\n    else\n    {\n        _6589 = _6581;\n    }\n    float4 _6590;\n    if (_6589)\n    {\n        _6590 = _706_fa_camera_pos_r;\n    }\n    else\n    {\n        _6590 = _706_fa_camera_pos;\n    }\n    float _6601 = length(world - _6590.xyz);\n    float _6610 = 1.0f - smoothstep(0.5f * _706_fa_ct_b.x, _706_fa_ct_b.x, _6601);\n    if (_6610 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6616 = len;\n    float _6619 = min(_6616, 0.89999997615814208984375f * dist);\n    len = _6619;\n    float _6624 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6601);\n    float _6629 = _6624 + (0.5f * _6619);\n    float3 _6635 = world + (gn * _6624);\n    float _6637 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6698;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6652 = (float(k) + _6637) * 0.083333335816860198974609375f;\n        float3 _6660 = _6635 + (l * (_6652 * len));\n        float4 _6666 = float4(_6660, 1.0f);\n        float _6671 = dot(_706_fa_ct_vpw, _6666);\n        if (_6671 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6689 = float2(dot(_706_fa_ct_vpx, _6666), dot(_706_fa_ct_vpy, _6666)) / _6671.xx;\n        float _6693 = _6689.x * 0.5f;\n        float _6694 = _6693 + 0.5f;\n        if (_706_fa_ct_a.y > 0.5f)\n        {\n            _6698 = (_6689.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6698 = 0.5f - (_6689.y * 0.5f);\n        }\n        bool _6714 = _6694 < 0.0f;\n        bool _6721;\n        if (!_6714)\n        {\n            _6721 = _6694 >= 1.0f;\n        }\n        else\n        {\n            _6721 = _6714;\n        }\n        bool _6728;\n        if (!_6721)\n        {\n            _6728 = _6698 < 0.0f;\n        }\n        else\n        {\n            _6728 = _6721;\n        }\n        bool _6735;\n        if (!_6728)\n        {\n            _6735 = _6698 >= 1.0f;\n        }\n        else\n        {\n            _6735 = _6728;\n        }\n        if (_6735)\n        {\n            break;\n        }\n        float4 _6759 = fa_screen_tex.Load(int3(clamp(int2(float2(_6694, _6698) * _706_fa_ct_a.zw), int2(0, 0), int2(_706_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6759.w < 0.5f)\n        {\n            continue;\n        }\n        float _6777 = (dot(_706_fa_ct_fwd.xyz, _6660) + _706_fa_ct_fwd.w) - _6759.x;\n        if ((_6777 > _6624) && (_6777 < _6629))\n        {\n            occ = max(occ, (1.0f - (_6652 * _6652)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6694, 0.5f - _6693), min(_6698, 1.0f - _6698))));\n        }\n    }\n    return 1.0f - (occ * _6610);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7458 = fa_baked_keep(param);\n    if (_7458 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11991 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11991;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7484 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11993 = _7484.color;\n    float _11994 = _7484.attenuation;\n    float _11995 = _7484.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7487 = _7484.type == 0;\n    if (_7487 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7484.direction;\n        float _7498 = fa_shadow_factor(param_5, param_6);\n        _11995 = _7498;\n        _11993 = (_11993 * _7498) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7511 = _7484.type != 0;\n        bool _7517;\n        if (_7511)\n        {\n            _7517 = _11994 > 0.0f;\n        }\n        else\n        {\n            _7517 = _7511;\n        }\n        if (_7517)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7484.direction;\n            float _7536 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11995 = _7536;\n            _11993 = (_11993 * _7536) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7551 = _706_fa_ct_a.x > 0.5f;\n    bool _7557;\n    if (_7551)\n    {\n        _7557 = _11994 > 0.0f;\n    }\n    else\n    {\n        _7557 = _7551;\n    }\n    if (_7557)\n    {\n        float _7564;\n        if (_7487)\n        {\n            _7564 = 1000000000.0f;\n        }\n        else\n        {\n            _7564 = _7484._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7484.direction;\n        float param_18 = _7564;\n        float _7582 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11995 *= _7582;\n        _11993 *= _7582;\n    }\n    float _7595 = _11994;\n    float _7596 = _7595 * _7458;\n    _11994 = _7596;\n    float3 _7600 = _11993;\n    float3 _7601 = _7600 * _7458;\n    _11993 = _7601;\n    LightSample _12010 = { _7484.direction, _7601, _7596, _11995, _7484._distance, _7484.type };\n    return _12010;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7672 = v - (n * dot(v, n));\n    float3 t = _7672;\n    float _7676 = dot(_7672, _7672);\n    float l2 = _7676;\n    if (_7676 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7686;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7686 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7686 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7686;\n        l2 = dot(_7686, _7686);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _8073;\n    if ((j == 0) || (j == 7))\n    {\n        _8073 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8083;\n        if ((j == 3) || (j == 4))\n        {\n            _8083 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8083 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8073 = _8083;\n    }\n    float _8104;\n    if ((j == 1) || (j == 2))\n    {\n        _8104 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8113;\n        if ((j == 5) || (j == 6))\n        {\n            _8113 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8113 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8104 = _8113;\n    }\n    return (pc + (ex * _8073)) + (ey * _8104);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7721 = dot(a, a);\n    float _7725 = dot(b, b);\n    if ((_7721 < 1.0000000195414813782625560981111e-24f) || (_7725 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7739 = a * rsqrt(_7721);\n    float3 _7744 = b * rsqrt(_7725);\n    float _7748 = dot(_7739, _7744);\n    float _7751 = abs(_7748);\n    float g = (((((((((((0.0416471660137176513671875f * _7751) - 0.1924748718738555908203125f) * _7751) + 0.4179156124591827392578125f) * _7751) - 0.616057217121124267578125f) * _7751) + 0.777722418308258056640625f) * _7751) - 0.999542415142059326171875f) * _7751) + 1.570791721343994140625f;\n    if (_7748 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7748 * _7748), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7739, _7744) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7808 = a.z > 0.0f;\n    bool _7812 = b.z > 0.0f;\n    if (_7808 && _7812)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7808 != _7812)\n        {\n            float3 _7847 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7847.z = 0.0f;\n            if (_7808)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7847;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7847;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7847;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7847;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7896 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7922 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7948 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7974 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7896;\n    float3 param_1 = _7922;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7922;\n    float3 param_7 = _7948;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7948;\n    float3 param_13 = _7974;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7974;\n    float3 param_19 = _7896;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _8142 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _8160;\n    for (int k = 0; k < (2 * _8142); k++)\n    {\n        bool _8157 = k >= _8142;\n        if (_8157)\n        {\n            _8160 = k - _8142;\n        }\n        else\n        {\n            _8160 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8142 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8206 = 2 * _8160;\n            int param_4 = _8206 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8206 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8206 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _8243 = _8157.xxxx;\n        float4 param_16 = float4(_8243.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _8243.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _8243.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _8243.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8254 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8157)\n        {\n            float2 _12272 = sum;\n            _12272.y = _12272.y + _8254;\n            sum = _12272;\n        }\n        else\n        {\n            float2 _12275 = sum;\n            _12275.x = _12275.x + _8254;\n            sum = _12275;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8278 = fa_light_base(param);\n    int param_1 = _8278;\n    int param_2 = _8278 + 1;\n    int param_3 = _8278 + 2;\n    int param_4 = _8278 + 4;\n    float4 _8300 = fa_light_texel(param_4);\n    int param_5 = _8278 + 5;\n    float4 _8305 = fa_light_texel(param_5);\n    int param_6 = _8278 + 6;\n    float4 _8310 = fa_light_texel(param_6);\n    float _8311 = _8310.w;\n    float3 _8316 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8318 = _8311 < 1.5f;\n    bool _8325;\n    if (_8318)\n    {\n        _8325 = dot(normalize(fa_light_texel(param_3).xyz), _8316) >= 0.0f;\n    }\n    else\n    {\n        _8325 = _8318;\n    }\n    if (_8325)\n    {\n        return 0.0f.xxx;\n    }\n    bool _8334 = (_8311 > 0.5f) && _8318;\n    float _8338 = _8334 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8341 = _8300.xyz;\n    float _8343 = _8300.w;\n    float3 _8349 = _8305.xyz;\n    float _8351 = _8305.w;\n    float3 up = _8349 * (_8351 * _8338);\n    float _8357;\n    if (_8334)\n    {\n        _8357 = (3.1415927410125732421875f * _8343) * _8343;\n    }\n    else\n    {\n        _8357 = (4.0f * _8343) * _8351;\n    }\n    if (_8311 > 1.5f)\n    {\n        float3 _8383 = cross(_8341, -_8316);\n        float3 perp = _8383;\n        float _8387 = dot(_8383, _8383);\n        float3 _8390;\n        if (_8387 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8390 = perp * rsqrt(_8387);\n        }\n        else\n        {\n            _8390 = _8349;\n        }\n        perp = _8390;\n        up = _8390 * _8351;\n    }\n    float _8411 = max(_8357, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8421 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8421;\n    float3 param_10 = n;\n    float3 param_11 = _8316;\n    float3 param_12 = _8421;\n    float3 param_13 = n;\n    float3 param_14 = _8341 * (_8343 * _8338);\n    float3 param_15 = _8421;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8452 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8452;\n    float2 param_21 = _8452 + float2(64.0f, 0.0f);\n    float4 _8462 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8311;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8474 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8474.x) + (((f0 * _8462.x) + ((f90.xxx - f0) * _8462.y)) * _8474.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_8316, _8316)) + _8411) / _8411) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6161 = 1.0f / alpha;\n    return ((2.0f + _6161) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _6161)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _6196 = max(dot(L.nc, l), 0.0f);\n    float _6202 = max(dot(L.nc, h), 0.0f);\n    float _6211 = ((_6202 * _6202) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _6211) * _6211)) * (0.5f / max(lerp((2.0f * _6196) * L.coat_ndv, _6196 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _6196)) * _6196;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8511;\n    if (L.sheen_on)\n    {\n        _8511 = L.sheen_scale;\n    }\n    else\n    {\n        _8511 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8511);\n    float3 _8524 = normalize(l + v);\n    int param = li;\n    float3 _8535 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8544 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8524), 0.0f);\n        float param_3 = _8544;\n        float param_4 = ndv;\n        result += ((L.sheen * _8535) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8544)) * _8544) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8524;\n        float param_8 = max(dot(v, _8524), 0.0f);\n        result += (_8535 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6064 = tdh / at;\n    float _6068 = bdh / ab;\n    float _6080 = ((_6064 * _6064) + (_6068 * _6068)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _6080) * _6080);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _6264 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _6268 = max(_6264 * 0.25f, 1.0f);\n    float _6290 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6294 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _6290) * pow(sqrt(max(1.0f - (_6290 * _6290), 0.0f)), _6264)) * (_6264 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _6294) * pow(sqrt(max(1.0f - (_6294 * _6294), 0.0f)), _6268)) * (_6268 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6341 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6354 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6420 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6420) * _6420);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6354 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6341);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6354;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6354 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6341, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6341));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _3758 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3765 = fa_screen_tex.Load(int3(_3758, 0));\n    float _3771 = abs(d - _3765.x);\n    if ((_3765.w > 0.5f) && (_3771 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3771;\n        fa_rt_many_px = _3758;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _3788 = float4(world, 1.0f);\n    float2 _3807 = float2(dot(_706_fa_ct_vpx, _3788), dot(_706_fa_ct_vpy, _3788)) / max(dot(_706_fa_ct_vpw, _3788), 9.9999997473787516355514526367188e-05f).xx;\n    float _3816;\n    if (_706_fa_ct_a.y > 0.5f)\n    {\n        _3816 = (_3807.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _3816 = 0.5f - (_3807.y * 0.5f);\n    }\n    int2 _3834 = int2(_706_fa_ct_a.zw);\n    int2 _3845 = clamp(int2(float2((_3807.x * 0.5f) + 0.5f, _3816) * _706_fa_ct_a.zw), int2(0, 0), _3834 - int2(1, 1));\n    float _3854 = dot(_706_fa_ct_fwd.xyz, world) + _706_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _3845;\n    int2 param_1 = _3834;\n    float param_2 = _3854;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _3854)))\n    {\n        int2 param_3 = _3845 + int2(-1, 0);\n        int2 param_4 = _3834;\n        float param_5 = _3854;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _3845 + int2(1, 0);\n        int2 param_7 = _3834;\n        float param_8 = _3854;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _3845 + int2(0, -1);\n        int2 param_10 = _3834;\n        float param_11 = _3854;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _3845 + int2(0, 1);\n        int2 param_13 = _3834;\n        float param_14 = _3854;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _3845 + int2(-1, -1);\n        int2 param_16 = _3834;\n        float param_17 = _3854;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _3845 + int2(1, -1);\n        int2 param_19 = _3834;\n        float param_20 = _3854;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _3845 + int2(-1, 1);\n        int2 param_22 = _3834;\n        float param_23 = _3854;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _3845 + int2(1, 1);\n        int2 param_25 = _3834;\n        float param_26 = _3854;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _3845 + int2(-2, 0);\n        int2 param_28 = _3834;\n        float param_29 = _3854;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _3845 + int2(2, 0);\n        int2 param_31 = _3834;\n        float param_32 = _3854;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _3845 + int2(0, -2);\n        int2 param_34 = _3834;\n        float param_35 = _3854;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _3845 + int2(0, 2);\n        int2 param_37 = _3834;\n        float param_38 = _3854;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _3845 + int2(-2, -2);\n        int2 param_40 = _3834;\n        float param_41 = _3854;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _3845 + int2(2, -2);\n        int2 param_43 = _3834;\n        float param_44 = _3854;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _3845 + int2(-2, 2);\n        int2 param_46 = _3834;\n        float param_47 = _3854;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _3845 + int2(2, 2);\n        int2 param_49 = _3834;\n        float param_50 = _3854;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _3845 + int2(-3, 0);\n        int2 param_52 = _3834;\n        float param_53 = _3854;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _3845 + int2(3, 0);\n        int2 param_55 = _3834;\n        float param_56 = _3854;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _3845 + int2(0, -3);\n        int2 param_58 = _3834;\n        float param_59 = _3854;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _3845 + int2(0, 3);\n        int2 param_61 = _3834;\n        float param_62 = _3854;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _4069 = _3834.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _4069, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_4069, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5327 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5330 = _5327.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5330 * _5330, exp2((-9.27999973297119140625f) * ndv)) * _5330) + _5327.y)) + _5327.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4758 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4765 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4772 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4778 = dot(bx.xyz, d);\n    float _4782 = dot(by.xyz, d);\n    float _4786 = dot(bz.xyz, d);\n    float _4792;\n    if (_4778 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4792 = (1.0f - _4758) / _4778;\n    }\n    else\n    {\n        float _4806;\n        if (_4778 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4806 = ((-1.0f) - _4758) / _4778;\n        }\n        else\n        {\n            _4806 = 1000000015047466219876688855040.0f;\n        }\n        _4792 = _4806;\n    }\n    float tx = _4792;\n    float _4823;\n    if (_4782 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4823 = (1.0f - _4765) / _4782;\n    }\n    else\n    {\n        float _4836;\n        if (_4782 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4836 = ((-1.0f) - _4765) / _4782;\n        }\n        else\n        {\n            _4836 = 1000000015047466219876688855040.0f;\n        }\n        _4823 = _4836;\n    }\n    float ty = _4823;\n    float _4852;\n    if (_4786 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4852 = (1.0f - _4772) / _4786;\n    }\n    else\n    {\n        float _4865;\n        if (_4786 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4865 = ((-1.0f) - _4772) / _4786;\n        }\n        else\n        {\n            _4865 = 1000000015047466219876688855040.0f;\n        }\n        _4852 = _4865;\n    }\n    float _4877 = tx;\n    float _4880 = (_4877 > 0.0f) ? _4877 : 1000000015047466219876688855040.0f;\n    tx = _4880;\n    float _4881 = ty;\n    float _4884 = (_4881 > 0.0f) ? _4881 : 1000000015047466219876688855040.0f;\n    ty = _4884;\n    float _4894 = min(_4880, min(_4884, (_4852 > 0.0f) ? _4852 : 1000000015047466219876688855040.0f));\n    if (_4894 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4910 = (fa_world_pos + (d * _4894)) - posw.xyz;\n    float3 _4915;\n    if (dot(_4910, _4910) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4915 = normalize(_4910);\n    }\n    else\n    {\n        _4915 = d;\n    }\n    return _4915;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4590;\n    if (lv == 0)\n    {\n        _4590 = 0.0f;\n    }\n    else\n    {\n        _4590 = res + 2.0f;\n    }\n    float _4600;\n    if (lv == 0)\n    {\n        _4600 = 0.0f;\n    }\n    else\n    {\n        _4600 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4590, _4600)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4646;\n    if (res > 64.5f)\n    {\n        _4646 = 5.0f;\n    }\n    else\n    {\n        _4646 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4661 = clamp(rough, 0.0f, 1.0f) * (_4646 - 1.0f);\n    int _4668 = int(min(floor(_4661), _4646 - 2.0f));\n    float _4673 = _4661 - float(_4668);\n    float3 param = d;\n    float2 _4677 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4668;\n    float2 param_4 = _4677;\n    float3 _4687 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4673 < 0.00200000009499490261077880859375f)\n    {\n        return _4687;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4668 + 1;\n    float2 param_8 = _4677;\n    return lerp(_4687, fa_probe_level(param_5, param_6, param_7, param_8), _4673.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4941 = (1.0f - _706_fa_rpa_tile.w) - _706_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4945 = _4941 > 0.0005000000237487256526947021484375f;\n    bool _4952;\n    if (_4945)\n    {\n        _4952 = _706_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4952 = _4945;\n    }\n    if (_4952)\n    {\n        float _4958 = rough * rough;\n        float _4989 = 0.60000002384185791015625f * _4958;\n        outc = lerp(lerp(_706_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_706_fa_env_horizon.xyz, _706_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4958)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4989, 0.0500000007450580596923828125f + _4989, d.y).xxx), ((_706_fa_env_sky.xyz + _706_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4958 * 0.60000002384185791015625f).xxx) * _4941;\n    }\n    float4 _5053;\n    float4 _5074;\n    float4 _5088;\n    float4 _5102;\n    float4 _5116;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _706_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4941;\n        bool _5043;\n        if (_4945)\n        {\n            _5043 = _706_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5043 = _4945;\n        }\n        bool run = _5043;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5053 = _706_fa_rpa_tile;\n            }\n            else\n            {\n                _5053 = _706_fa_rpb_tile;\n            }\n            origin = _5053.xy;\n            res = _5053.z;\n            wgt = _5053.w;\n            run = _5053.w > 0.0f;\n            if (t == 1)\n            {\n                _5074 = _706_fa_rpa_pos;\n            }\n            else\n            {\n                _5074 = _706_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5088 = _706_fa_rpa_bx;\n            }\n            else\n            {\n                _5088 = _706_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5102 = _706_fa_rpa_by;\n            }\n            else\n            {\n                _5102 = _706_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5116 = _706_fa_rpa_bz;\n            }\n            else\n            {\n                _5116 = _706_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5074;\n                float4 param_2 = _5088;\n                float4 param_3 = _5102;\n                float4 param_4 = _5116;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5884 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5884, _5884) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5884), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5912;\n            if (L.aniso >= 0.0f)\n            {\n                _5912 = L.b;\n            }\n            else\n            {\n                _5912 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5912, v), _5912), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5943 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5943.x) + (L.f90.xxx * _5943.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6013 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6013.x) + _6013.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_706_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_706_fa_ct_a.z, y);\n}\n\nfloat4 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0));\n}\n\nfloat4 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6880 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6884 = fa_xm_origin(param_1);\n    float2 _6890 = (uv * _6880) - 0.5f.xx;\n    float2 _6893 = frac(_6890);\n    float2 _6896 = floor(_6890);\n    float2 param_2 = _6880;\n    float2 param_3 = _6884;\n    float2 param_4 = _6896;\n    float2 param_5 = _6880;\n    float2 param_6 = _6884;\n    float2 param_7 = _6896 + float2(1.0f, 0.0f);\n    float2 param_8 = _6880;\n    float2 param_9 = _6884;\n    float2 param_10 = _6896 + float2(0.0f, 1.0f);\n    float2 param_11 = _6880;\n    float2 param_12 = _6884;\n    float2 param_13 = _6896 + 1.0f.xx;\n    float4 _6938 = _6893.x.xxxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6938), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6938), _6893.y.xxxx);\n}\n\nfloat4 fa_xm_sample(float2 uv, float lod)\n{\n    float _6957 = max(_706_fa_tr_b.w - 1.0f, 0.0f);\n    float _6961 = clamp(lod, 0.0f, _6957);\n    int _6965 = int(floor(_6961));\n    int param = _6965;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1);\n    float _6975 = float(_6965);\n    float _6976 = _6961 - _6975;\n    bool _6978 = _6976 > 0.001000000047497451305389404296875f;\n    bool _6985;\n    if (_6978)\n    {\n        _6985 = _6975 < _6957;\n    }\n    else\n    {\n        _6985 = _6978;\n    }\n    if (_6985)\n    {\n        int param_2 = _6965 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6976.xxxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7011 = fa_env_brdf(param, param_1);\n    float3 _7035 = ((1.0f.xxx - clamp((f0 * _7011.x) + (f90.xxx * _7011.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _7035;\n    float _7041 = max(s.thickness, 0.0f);\n    bool _7046 = _7041 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _7046)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _7041);\n    }\n    bool _7071 = _706_fa_tr_a.w > 1.5f;\n    bool _7077;\n    if (_7071)\n    {\n        _7077 = _706_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _7077 = _7071;\n    }\n    bool _7084;\n    if (!_7077)\n    {\n        _7084 = _706_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _7084 = _7077;\n    }\n    if (_7084)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _7099 = float4(fa_world_pos, 1.0f);\n    float _7104 = dot(_706_fa_ct_vpw, _7099);\n    float2 uv0 = 0.5f.xx;\n    if (_7104 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _7122 = float2(dot(_706_fa_ct_vpx, _7099), dot(_706_fa_ct_vpy, _7099)) / _7104.xx;\n        float _7130;\n        if (_706_fa_ct_a.y > 0.5f)\n        {\n            _7130 = (_7122.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7130 = 0.5f - (_7122.y * 0.5f);\n        }\n        uv0 = float2((_7122.x * 0.5f) + 0.5f, _7130);\n    }\n    if (_706_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _7151 = fa_xm_size(param_2);\n        float2 _7159 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _7151);\n        if (fa_screen_tex.Load(int3(int2(_7159), 0)).w > 0.5f)\n        {\n            int _7179 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7201 = abs(dx) > _7179;\n                    bool _7209;\n                    if (!_7201)\n                    {\n                        _7209 = abs(dy) > _7179;\n                    }\n                    else\n                    {\n                        _7209 = _7201;\n                    }\n                    if (_7209)\n                    {\n                        continue;\n                    }\n                    float4 _7230 = fa_screen_tex.Load(int3(int2(clamp(_7159 + float2(float(dx), float(dy)), 0.0f.xx, _7151 - 1.0f.xx)), 0));\n                    if (_7230.w > 0.5f)\n                    {\n                        acc += _7230.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _7035 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_7046)\n    {\n        float4 _7278 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _7041), 1.0f);\n        float _7283 = dot(_706_fa_ct_vpw, _7278);\n        uv = 0.5f.xx;\n        if (_7283 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _7300 = float2(dot(_706_fa_ct_vpx, _7278), dot(_706_fa_ct_vpy, _7278)) / _7283.xx;\n            float _7308;\n            if (_706_fa_ct_a.y > 0.5f)\n            {\n                _7308 = (_7300.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _7308 = 0.5f - (_7300.y * 0.5f);\n            }\n            uv = float2((_7300.x * 0.5f) + 0.5f, _7308);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_706_fa_tr_b.w - 1.0f, 0.0f);\n    float4 _7342 = fa_xm_sample(param_3, param_4);\n    bool _7346 = _706_fa_tr_a.w > 1.10000002384185791015625f;\n    bool _7352;\n    if (_7346)\n    {\n        _7352 = _706_fa_tr_a.w < 1.5f;\n    }\n    else\n    {\n        _7352 = _7346;\n    }\n    if (_7352)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx) * (1.0f - clamp(_7342.w, 0.0f, 1.0f)), 0.0f, 0.980000019073486328125f);\n    }\n    return through * _7342.xyz;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2491_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3450 = int(_2491_fa_shadow_cfg.x + 0.5f);\n    float _3460 = dot(world - _2491_fa_shadow_eye.xyz, _2491_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3465 = _3450 > 0;\n    bool _3474;\n    if (_3465)\n    {\n        int param = _3450 - 1;\n        _3474 = _3460 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3474 = _3465;\n    }\n    if (_3474)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3480 = _3450 > 1;\n        bool _3487;\n        if (_3480)\n        {\n            _3487 = _3460 > _2491_fa_shadow_split.x;\n        }\n        else\n        {\n            _3487 = _3480;\n        }\n        if (_3487)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3493 = _3450 > 2;\n        bool _3500;\n        if (_3493)\n        {\n            _3500 = _3460 > _2491_fa_shadow_split.y;\n        }\n        else\n        {\n            _3500 = _3493;\n        }\n        if (_3500)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3506 = _3450 > 3;\n        bool _3513;\n        if (_3506)\n        {\n            _3513 = _3460 > _2491_fa_shadow_split.z;\n        }\n        else\n        {\n            _3513 = _3506;\n        }\n        if (_3513)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8691 = int2(frag) & int2(3, 3);\n    int _8694 = _8691.x;\n    int _8697 = _8691.y;\n    int _8698 = _8697 & 1;\n    int _8711 = _8697 >> 1;\n    return (float((4 * ((2 * ((_8694 & 1) ^ _8698)) + _8698)) + ((2 * ((_8694 >> 1) ^ _8711)) + _8711)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8734 = _706_fa_retro.z > 0.5f;\n    if (_8734)\n    {\n        float3 param = c;\n        float3 _8739 = fa_linear_to_srgb(param);\n        c = _8739;\n    }\n    float _8744 = exp2(_706_fa_retro.x) - 1.0f;\n    float _8749;\n    if (_706_fa_retro.y > 0.5f)\n    {\n        float _8759;\n        if (gl_FragCoord.x >= _706_fa_stereo_px.x)\n        {\n            _8759 = _706_fa_stereo_px.x;\n        }\n        else\n        {\n            _8759 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8759, 0.0f);\n        _8749 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8749 = 0.5f;\n    }\n    c = floor((c * _8744) + _8749.xxx) / _8744.xxx;\n    if (_8734)\n    {\n        float3 param_2 = c;\n        float3 _8789 = fa_srgb_to_linear(param_2);\n        c = _8789;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11514 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11514 = -_11514;\n    }\n    float2 param = fa_uv;\n    float2 _10605 = fa_retro_uv(param);\n    bool _10612 = _706_fa_stereo_px.x > 0.0f;\n    bool _10620;\n    if (_10612)\n    {\n        _10620 = gl_FragCoord.x >= _706_fa_stereo_px.x;\n    }\n    else\n    {\n        _10620 = _10612;\n    }\n    float4 _10621;\n    if (_10620)\n    {\n        _10621 = _706_fa_camera_pos_r;\n    }\n    else\n    {\n        _10621 = _706_fa_camera_pos;\n    }\n    float3 _10633 = normalize(_10621.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11527 = { fa_world_pos, _11514, fa_world_tangent, _10605, fa_vertex_color, _10633, gl_FrontFacing };\n    SurfaceInput param_2 = _11527;\n    Surface _10641 = fa_standard_surface(param_2);\n    float3 _11545 = _10641.albedo;\n    float _11546 = _10641.alpha;\n    float3 _11547 = _10641.normal;\n    float _11548 = _10641.metallic;\n    float _11549 = _10641.roughness;\n    float _11550 = _10641.occlusion;\n    float3 _11551 = _10641.emission;\n    float _11552 = _10641.clearcoat;\n    float _11553 = _10641.clearcoat_roughness;\n    float3 _11554 = _10641.sheen_color;\n    float _11555 = _10641.sheen_roughness;\n    float _11556 = _10641.anisotropy;\n    float _11557 = _10641.anisotropy_rotation;\n    float _11558 = _10641.specular;\n    float _11559 = _10641.ior;\n    float3 _11560 = _10641.specular_color;\n    float _11561 = _10641.transmission;\n    float _11562 = _10641.thickness;\n    float3 _11563 = _10641.attenuation_color;\n    float _11564 = _10641.attenuation_distance;\n    float _11565 = _10641.hair;\n    float _11566 = _10641.hair_shift;\n    float _11567 = _10641.hair_secondary_shift;\n    float3 _11568 = _10641.hair_secondary_color;\n    float _11569 = _10641.hair_wrap;\n    float2 _11570 = _10641.hair_flow;\n    SurfaceInput _11535 = { fa_world_pos, _11514, fa_world_tangent, _10605, fa_vertex_color, _10633, gl_FrontFacing };\n    SurfaceInput param_3 = _11535;\n    Surface param_4 = _10641;\n    surface(param_3, param_4);\n    _11545 = param_4.albedo;\n    _11546 = param_4.alpha;\n    _11547 = param_4.normal;\n    _11548 = param_4.metallic;\n    _11549 = param_4.roughness;\n    _11550 = param_4.occlusion;\n    _11551 = param_4.emission;\n    _11552 = param_4.clearcoat;\n    _11553 = param_4.clearcoat_roughness;\n    _11554 = param_4.sheen_color;\n    _11555 = param_4.sheen_roughness;\n    _11556 = param_4.anisotropy;\n    _11557 = param_4.anisotropy_rotation;\n    _11558 = param_4.specular;\n    _11559 = param_4.ior;\n    _11560 = param_4.specular_color;\n    _11561 = param_4.transmission;\n    _11562 = param_4.thickness;\n    _11563 = param_4.attenuation_color;\n    _11564 = param_4.attenuation_distance;\n    _11565 = param_4.hair;\n    _11566 = param_4.hair_shift;\n    _11567 = param_4.hair_secondary_shift;\n    _11568 = param_4.hair_secondary_color;\n    _11569 = param_4.hair_wrap;\n    _11570 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11514;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11545 = param_7;\n    _11547 = param_8;\n    if (_706_fa_emissive.w < 0.5f)\n    {\n        Surface _11676 = { _11545, _11546, _11547, _11548, _11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570 };\n        Surface param_9 = _11676;\n        float3 param_10 = _11514;\n        fa_apply_weather(param_9, param_10);\n        _11545 = param_9.albedo;\n        _11546 = param_9.alpha;\n        _11547 = param_9.normal;\n        _11548 = param_9.metallic;\n        _11549 = param_9.roughness;\n        _11550 = param_9.occlusion;\n        _11551 = param_9.emission;\n        _11552 = param_9.clearcoat;\n        _11553 = param_9.clearcoat_roughness;\n        _11554 = param_9.sheen_color;\n        _11555 = param_9.sheen_roughness;\n        _11556 = param_9.anisotropy;\n        _11557 = param_9.anisotropy_rotation;\n        _11558 = param_9.specular;\n        _11559 = param_9.ior;\n        _11560 = param_9.specular_color;\n        _11561 = param_9.transmission;\n        _11562 = param_9.thickness;\n        _11563 = param_9.attenuation_color;\n        _11564 = param_9.attenuation_distance;\n        _11565 = param_9.hair;\n        _11566 = param_9.hair_shift;\n        _11567 = param_9.hair_secondary_shift;\n        _11568 = param_9.hair_secondary_color;\n        _11569 = param_9.hair_wrap;\n        _11570 = param_9.hair_flow;\n    }\n    float param_11 = _11546;\n    float _10680 = fa_alpha_clip(param_11);\n    _11546 = _10680;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_706_fa_emissive.w > 0.5f)\n    {\n        result = _11545;\n    }\n    else\n    {\n        float3 _10699 = normalize(_11547);\n        float _10706 = clamp(_11548, 0.0f, 1.0f);\n        float _10710 = clamp(_11549, 0.0500000007450580596923828125f, 1.0f);\n        float _10714 = _10710 * _10710;\n        float _10718 = _10714 * _10714;\n        float _10723 = max(dot(_10699, _10633), 9.9999997473787516355514526367188e-05f);\n        float _10729 = 1.0f - _10706;\n        float _10730 = clamp(_11561, 0.0f, 1.0f) * _10729;\n        float3 _10739 = (_11545 * _10729) * (1.0f - _10730);\n        float3 _10746 = lerp(0.039999999105930328369140625f.xxx, _11545, _10706.xxx);\n        float3 f0 = _10746;\n        SurfaceInput _11543 = { fa_world_pos, _11514, fa_world_tangent, _10605, fa_vertex_color, _10633, gl_FrontFacing };\n        SurfaceInput param_12 = _11543;\n        Surface _11729 = { _11545, _11546, _11547, _11548, _11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570 };\n        Surface param_13 = _11729;\n        float3 param_14 = _10699;\n        float3 param_15 = _10633;\n        float param_16 = _10706;\n        float param_17 = _10710;\n        float3 param_18 = _10746;\n        FaLayers _10762 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _10699;\n        float3 lit = (fa_indirect_diffuse(param_19) * _10739) * _11550;\n        if (_10762.on)\n        {\n            lit *= _10762.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_706_fa_gi_px.y > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float _10895;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_20 = ln;\n            int _10803 = fa_cl_light(param_20);\n            int param_21 = _10803;\n            if (fa_baked_keep(param_21) <= 0.0f)\n            {\n                continue;\n            }\n            bool _10817 = (_706_fa_gi_px.y > 0.5f) && (ln >= fa_cl_ndir);\n            bool _10824;\n            if (_10817)\n            {\n                int param_22 = _10803;\n                _10824 = !fa_light_baked(param_22);\n            }\n            else\n            {\n                _10824 = _10817;\n            }\n            if (_10824)\n            {\n                continue;\n            }\n            float3 sgn = _11514;\n            bool _10833 = _706_fa_leaf_a.x > 0.0f;\n            bool _10840;\n            if (_10833)\n            {\n                int param_23 = _10803;\n                _10840 = fa_light_type(param_23) < 2.5f;\n            }\n            else\n            {\n                _10840 = _10833;\n            }\n            if (_10840)\n            {\n                int param_24 = _10803;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _11514;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            int param_27 = _10803;\n            float3 param_28 = fa_world_pos;\n            float3 param_29 = sgn;\n            LightSample _10859 = fa_light_shadowed(param_27, param_28, param_29);\n            float _10866 = dot(_10699, _10859.direction);\n            float _10867 = max(_10866, 0.0f);\n            float _10873 = _10859.attenuation * _10859.shadow;\n            float3 _10878 = normalize(_10859.direction + _10633);\n            float _10883 = max(dot(_10699, _10878), 0.0f);\n            float _10888 = max(dot(_10633, _10878), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10762.on)\n                {\n                    _10895 = _10762.f90;\n                }\n                else\n                {\n                    _10895 = 1.0f;\n                }\n                int param_30 = _10803;\n                float3 param_31 = fa_world_pos;\n                float3 param_32 = _10699;\n                float3 param_33 = _10633;\n                float3 param_34 = _10739;\n                float3 param_35 = f0;\n                float param_36 = _10895;\n                float param_37 = _10710;\n                float param_38 = _10723;\n                float param_39 = _10873;\n                float3 area = fa_area_shade(param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                if (_10762.on)\n                {\n                    FaLayers param_40 = _10762;\n                    float3 param_41 = area;\n                    int param_42 = _10803;\n                    float3 param_43 = _10699;\n                    float3 param_44 = _10633;\n                    float3 param_45 = _10859.direction;\n                    float param_46 = _10723;\n                    float param_47 = _10873;\n                    area = fa_area_layers(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10762.on)\n                {\n                    FaLayers param_48 = _10762;\n                    float3 param_49 = _10739;\n                    float3 param_50 = f0;\n                    float3 param_51 = _10699;\n                    float3 param_52 = _10633;\n                    float3 param_53 = _10859.direction;\n                    float3 param_54 = _10878;\n                    float param_55 = _10867;\n                    float param_56 = _10723;\n                    float param_57 = _10883;\n                    float param_58 = _10888;\n                    float param_59 = _10714;\n                    float param_60 = _10718;\n                    int param_61 = _10803;\n                    lit += (fa_layers_light(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60) * ((fa_light_rgb(param_61) * fa_light_tint) * _10873));\n                }\n                else\n                {\n                    float _10999 = ((_10883 * _10883) * (_10718 - 1.0f)) + 1.0f;\n                    int param_62 = _10803;\n                    lit += (((_10739 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10888, 5.0f))) * (((_10718 / ((3.1415927410125732421875f * _10999) * _10999)) * (0.5f / max(lerp((2.0f * _10867) * _10723, _10867 + _10723, _10714), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10867))) * (fa_light_rgb(param_62) * fa_light_tint)) * (_10867 * _10873));\n                }\n            }\n            if (_10833 && (!fa_light_is_area))\n            {\n                float _11067 = clamp(-_10866, 0.0f, 1.0f);\n                if (_11067 > 0.0f)\n                {\n                    int param_63 = _10803;\n                    lit += (((_10739 * _706_fa_leaf_b.xyz) * (fa_light_rgb(param_63) * fa_light_tint)) * (((_10873 * _11067) * pow(clamp(dot(_10633, -_10859.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _706_fa_leaf_a.y)) * _706_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_706_fa_gi_px.y > 0.5f)\n        {\n            float3 param_64 = fa_world_pos;\n            float3 param_65 = _10739;\n            float3 param_66 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _11119 = fa_rt_many(param_64, param_65, param_66);\n            lit += _11119;\n        }\n        FaLayers param_67 = _10762;\n        float3 param_68 = _10699;\n        float3 param_69 = _10633;\n        float3 param_70 = f0;\n        float param_71 = _10710;\n        float param_72 = _11550;\n        lit += fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72);\n        if (_10730 > 0.0f)\n        {\n            float _11144;\n            if (_10762.on)\n            {\n                _11144 = _10762.f90;\n            }\n            else\n            {\n                _11144 = 1.0f;\n            }\n            float _11152;\n            if (_10762.on)\n            {\n                _11152 = _10762.base_scale;\n            }\n            else\n            {\n                _11152 = 1.0f;\n            }\n            Surface _11756 = { _11545, _11546, _11547, _11548, _11549, _11550, _11551, _11552, _11553, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570 };\n            Surface param_73 = _11756;\n            float3 param_74 = _10699;\n            float3 param_75 = _10633;\n            float param_76 = _10710;\n            float3 param_77 = f0;\n            float param_78 = _11144;\n            float param_79 = _11152;\n            float param_80 = _10730;\n            float param_81 = fa_tr_blend;\n            float3 _11176 = fa_transmitted(param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, param_81);\n            fa_tr_blend = param_81;\n            lit += _11176;\n        }\n        result = lit;\n    }\n    float3 _11183 = result;\n    float3 _11184 = _11183 + _11551;\n    result = _11184;\n    float3 param_82 = _11184;\n    float3 param_83 = fa_world_pos;\n    result = fa_shadow_debug(param_82, param_83);\n    bool _11193 = _706_fa_fog.w > 0.0f;\n    bool _11200;\n    if (!_11193)\n    {\n        _11200 = _706_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11200 = _11193;\n    }\n    if (_11200)\n    {\n        bool _11216;\n        if (_10612)\n        {\n            _11216 = gl_FragCoord.x >= _706_fa_stereo_px.x;\n        }\n        else\n        {\n            _11216 = _10612;\n        }\n        float4 _11217;\n        if (_11216)\n        {\n            _11217 = _706_fa_camera_pos_r;\n        }\n        else\n        {\n            _11217 = _706_fa_camera_pos;\n        }\n        float3 _11227 = fa_world_pos - _11217.xyz;\n        float _11233 = dot(_11227, _706_fa_fog_c.xyz);\n        bool _11237 = _706_fa_fog_c.w > 0.5f;\n        float _11238;\n        if (_11237)\n        {\n            _11238 = _11233;\n        }\n        else\n        {\n            _11238 = length(_11227);\n        }\n        float _11250 = _11238 - _706_fa_fog_b.x;\n        if (_11250 > 0.0f)\n        {\n            float _11259 = _706_fa_fog.w * _11250;\n            float tau = _11259 * _11259;\n            if (_706_fa_fog_b.y > 0.0f)\n            {\n                float _11275;\n                if (_11237)\n                {\n                    _11275 = fa_world_pos.y - (_706_fa_fog_c.y * _11233);\n                }\n                else\n                {\n                    bool _11295;\n                    if (_10612)\n                    {\n                        _11295 = gl_FragCoord.x >= _706_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11295 = _10612;\n                    }\n                    float4 _11296;\n                    if (_11295)\n                    {\n                        _11296 = _706_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11296 = _706_fa_camera_pos;\n                    }\n                    _11275 = _11296.y;\n                }\n                float _11315 = lerp(_11275, fa_world_pos.y, clamp(_706_fa_fog_b.x / _11238, 0.0f, 1.0f));\n                float _11319 = fa_world_pos.y - _11315;\n                float _11324 = _11315 - _706_fa_fog_b.z;\n                float _11329 = fa_world_pos.y - _706_fa_fog_b.z;\n                bool _11332 = _11324 <= 0.0f;\n                bool _11333 = !_11332;\n                bool _11339;\n                if (_11333)\n                {\n                    _11339 = _706_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11339 = _11332;\n                }\n                float _11340;\n                if (_11339)\n                {\n                    _11340 = _706_fa_fog_b.y;\n                }\n                else\n                {\n                    _11340 = _706_fa_fog_b.y * exp(-min(_706_fa_fog_b.w * _11324, 80.0f));\n                }\n                bool _11367;\n                if (_11333)\n                {\n                    _11367 = _706_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11367 = _11332;\n                }\n                float _11368;\n                if (_11367)\n                {\n                    _11368 = _706_fa_fog_b.y * _11324;\n                }\n                else\n                {\n                    _11368 = (_706_fa_fog_b.y * (1.0f - exp(-min(_706_fa_fog_b.w * _11324, 80.0f)))) / _706_fa_fog_b.w;\n                }\n                bool _11393 = _11329 <= 0.0f;\n                bool _11400;\n                if (!_11393)\n                {\n                    _11400 = _706_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11400 = _11393;\n                }\n                float _11401;\n                if (_11400)\n                {\n                    _11401 = _706_fa_fog_b.y * _11329;\n                }\n                else\n                {\n                    _11401 = (_706_fa_fog_b.y * (1.0f - exp(-min(_706_fa_fog_b.w * _11329, 80.0f)))) / _706_fa_fog_b.w;\n                }\n                float _11428;\n                if (abs(_11319) < 0.001000000047497451305389404296875f)\n                {\n                    _11428 = _11340;\n                }\n                else\n                {\n                    _11428 = (_11401 - _11368) / _11319;\n                }\n                tau += (_11250 * max(_11428, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_706_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11238 - _706_fa_retro_b.x) / max(_706_fa_retro_b.y - _706_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _706_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _11476 = fa_tr_blend;\n    float _11479 = max(_11476, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _11479;\n    if (_11479 > 0.0f)\n    {\n        float _11485 = 1.0f - fa_tr_blend;\n        result /= _11485.xxx;\n        _11546 *= _11485;\n    }\n    if (_706_fa_retro.x > 0.0f)\n    {\n        float3 param_84 = result;\n        float3 _11502 = fa_retro_depth(param_84);\n        result = _11502;\n    }\n    fa_frag_color = float4(result, _11546);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_706",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2491",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8613",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
      }
    },
    "mesh_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _788 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _788;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _795 = _602.world_pos;\n    fa_world_pos = _795;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_795, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _808 = clip;\n        inside = _808.w + (_649 * _808.x);\n        _808.x = (0.5f * _808.x) + ((0.5f * _649) * _808.w);\n        clip = _808;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_706",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2491",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8613",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_376_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _389 = int(_376_fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = asfloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0f) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0f)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0f))\n        {\n            float4 _522 = total.xxxx;\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _777 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _777;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _784 = _596.world_pos;\n    fa_world_pos = _784;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = mul(float4(_784, 1.0f), fa_view_proj_eye());\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _643 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _801 = clip;\n        inside = _801.w + (_643 * _801.x);\n        _801.x = (0.5f * _801.x) + ((0.5f * _643) * _801.w);\n        clip = _801;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_737, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_706",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2491",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8613",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
    "mesh_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1057 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1057;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1064 = _861.world_pos;\n    fa_world_pos = _1064;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1064, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1089 = clip;\n        inside = _1089.w + (_908 * _1089.x);\n        _1089.x = (0.5f * _1089.x) + ((0.5f * _908) * _1089.w);\n        clip = _1089;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_706",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2491",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8613",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _641 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _641;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _648 = _391.world_pos;\n    float4 _401 = float4(_648, 1.0f);\n    fa_world_pos = _648;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_648 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _155_fa_camera_pos : packoffset(c0);\n    float4 _155_fa_ambient : packoffset(c1);\n    float4 _155_fa_base_color : packoffset(c2);\n    float4 _155_fa_emissive : packoffset(c3);\n    float4 _155_fa_model_emissive : packoffset(c4);\n    float4 _155_fa_pbr : packoffset(c5);\n    float4 _155_fa_maps : packoffset(c6);\n    float4 _155_fa_fog : packoffset(c7);\n    float4 _155_fa_fog_b : packoffset(c8);\n    float4 _155_fa_fog_c : packoffset(c9);\n    float4 _155_fa_counts : packoffset(c10);\n    float4 _155_fa_env_sky : packoffset(c11);\n    float4 _155_fa_env_horizon : packoffset(c12);\n    float4 _155_fa_time : packoffset(c13);\n    float4 _155_fa_cl_vpx : packoffset(c14);\n    float4 _155_fa_cl_vpy : packoffset(c15);\n    float4 _155_fa_cl_vpw : packoffset(c16);\n    float4 _155_fa_cl_fwd : packoffset(c17);\n    float4 _155_fa_cl_grid : packoffset(c18);\n    float4 _155_fa_cl_info : packoffset(c19);\n    float4 _155_fa_layers_a : packoffset(c20);\n    float4 _155_fa_layers_b : packoffset(c21);\n    float4 _155_fa_layers_c : packoffset(c22);\n    float4 _155_fa_layers_d : packoffset(c23);\n    float4 _155_fa_ct_a : packoffset(c24);\n    float4 _155_fa_ct_b : packoffset(c25);\n    float4 _155_fa_ct_vpx : packoffset(c26);\n    float4 _155_fa_ct_vpy : packoffset(c27);\n    float4 _155_fa_ct_vpw : packoffset(c28);\n    float4 _155_fa_ct_fwd : packoffset(c29);\n    float4 _155_fa_tr_a : packoffset(c30);\n    float4 _155_fa_tr_b : packoffset(c31);\n    float4 _155_fa_probe_sh[9] : packoffset(c32);\n    float4 _155_fa_atlas : packoffset(c41);\n    float4 _155_fa_rpa_tile : packoffset(c42);\n    float4 _155_fa_rpa_pos : packoffset(c43);\n    float4 _155_fa_rpa_bx : packoffset(c44);\n    float4 _155_fa_rpa_by : packoffset(c45);\n    float4 _155_fa_rpa_bz : packoffset(c46);\n    float4 _155_fa_rpb_tile : packoffset(c47);\n    float4 _155_fa_rpb_pos : packoffset(c48);\n    float4 _155_fa_rpb_bx : packoffset(c49);\n    float4 _155_fa_rpb_by : packoffset(c50);\n    float4 _155_fa_rpb_bz : packoffset(c51);\n    float4 _155_fa_gi : packoffset(c52);\n    float4 _155_fa_gi_px : packoffset(c53);\n    float4 _155_fa_retro : packoffset(c54);\n    float4 _155_fa_retro_b : packoffset(c55);\n    float4 _155_fa_layers_e : packoffset(c56);\n    float4 _155_fa_layers_f : packoffset(c57);\n    float4 _155_fa_leaf_a : packoffset(c58);\n    float4 _155_fa_leaf_b : packoffset(c59);\n    float4 _155_fa_weather : packoffset(c60);\n    float4 _155_fa_weather2 : packoffset(c61);\n    float4 _155_fa_weather3 : packoffset(c62);\n    float4 _155_fa_weather4 : packoffset(c63);\n    float4 _155_fa_camera_pos_r : packoffset(c64);\n    float4 _155_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _228_alphaCutoff : packoffset(c0);\n    float _228_fa_pad0 : packoffset(c0.y);\n    float _228_fa_pad1 : packoffset(c0.z);\n    float _228_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _305;\n    if (_155_fa_retro_b.z > 0.5f)\n    {\n        _305 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _305 = uv;\n    }\n    return _305;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _288 = fa_linear_to_srgb(param);\n        c = _288;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _297 = fa_srgb_to_linear(param_1);\n            c = _297;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _76;\n    if (i.front_facing)\n    {\n        _76 = i.world_normal;\n    }\n    else\n    {\n        _76 = -i.world_normal;\n    }\n    float3 _101 = normalize(i.world_tangent.xyz - (_76 * dot(_76, i.world_tangent.xyz)));\n    float3 _129 = normalize(((_101 * m.x) + ((cross(_76, _101) * i.world_tangent.w) * m.y)) + (_76 * m.z));\n    float3 _132;\n    if (i.front_facing)\n    {\n        _132 = _129;\n    }\n    else\n    {\n        _132 = -_129;\n    }\n    return _132;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w);\n    float param = _155_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _349 = fa_tex_fix(param_2, param_3);\n    float4 _1064 = base_t;\n    _1064.x = _349.x;\n    _1064.y = _349.y;\n    _1064.z = _349.z;\n    base_t = _1064;\n    float4 _365 = (_1064 * _155_fa_base_color) * i.vertex_color;\n    float3 _1007 = i.world_normal;\n    float2 _1030 = 0.0f.xx;\n    if (_155_fa_maps.z > 0.5f)\n    {\n        float param_4 = _155_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _403 = fa_tex_fix(param_6, param_7);\n        float3 m = (_403 * 2.0f) - 1.0f.xxx;\n        bool _410 = _155_fa_layers_f.w > 0.5f;\n        bool _417;\n        if (_410)\n        {\n            _417 = _155_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _417 = _410;\n        }\n        if (_417)\n        {\n            _1030 = m.xy;\n        }\n        else\n        {\n            float3 _426 = m;\n            float2 _428 = _426.xy * _155_fa_maps.x;\n            float3 _1072 = _426;\n            _1072.x = _428.x;\n            _1072.y = _428.y;\n            m = _1072;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1072;\n            _1007 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w);\n    float param_10 = _155_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _459 = fa_tex_fix(param_12, param_13);\n    float4 _1075 = mrt;\n    _1075.x = _459.x;\n    _1075.y = _459.y;\n    _1075.z = _459.z;\n    mrt = _1075;\n    float4 _491 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w);\n    float param_14 = _155_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _491.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _503 = fa_tex_fix(param_16, param_17);\n    float param_18 = _155_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _155_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _535 = fa_tex_fix(param_20, param_21);\n    float _1012 = _155_fa_layers_a.x;\n    float _1013 = _155_fa_layers_a.y;\n    float _1016 = _155_fa_layers_a.z;\n    float _1015 = _155_fa_layers_b.w;\n    float _1018 = _155_fa_layers_c.x;\n    if (_155_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_155_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1012 *= _503.y;\n            _1013 *= _503.z;\n            _1015 *= _491.w;\n        }\n        if (_155_fa_layers_c.z > 1.5f)\n        {\n            _1016 *= mrt.x;\n            _1018 *= mrt.w;\n        }\n    }\n    Surface _1057 = { _365.xyz, _365.w, _1007, clamp(_155_fa_pbr.x * _459.z, 0.0f, 1.0f), clamp(_155_fa_pbr.y * _459.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_155_fa_maps.y * (_503.x - 1.0f)), _155_fa_emissive.xyz + (_155_fa_model_emissive.xyz * _535), _1012, _1013, _155_fa_layers_b.xyz, _1015, _1016, _155_fa_layers_a.w, _1018, _155_fa_layers_c.y, _155_fa_layers_d.xyz, _155_fa_tr_a.x, _155_fa_tr_a.y, _155_fa_tr_b.xyz, _155_fa_tr_a.z, _155_fa_layers_e.x, _155_fa_layers_e.y, _155_fa_layers_e.z, _155_fa_layers_f.xyz, _155_fa_layers_e.w, _1030 };\n    return _1057;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < _228_alphaCutoff)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _161;\n    if (gl_FragCoord.x >= _155_fa_stereo_px.x)\n    {\n        _161 = _155_fa_stereo_px.x;\n    }\n    else\n    {\n        _161 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_161, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nvoid fa_lod_dither()\n{\n    if (_155_fa_gi.w != 0.0f)\n    {\n        float _189 = fa_dither_noise();\n        bool _192;\n        if (_155_fa_gi.w > 0.0f)\n        {\n            _192 = _189 >= _155_fa_gi.w;\n        }\n        else\n        {\n            _192 = _189 < (-_155_fa_gi.w);\n        }\n        if (_192)\n        {\n            discard;\n        }\n    }\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _878 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _878 = -_878;\n    }\n    float2 param = fa_uv;\n    float2 _705 = fa_retro_uv(param);\n    bool _712 = _155_fa_stereo_px.x > 0.0f;\n    bool _720;\n    if (_712)\n    {\n        _720 = gl_FragCoord.x >= _155_fa_stereo_px.x;\n    }\n    else\n    {\n        _720 = _712;\n    }\n    float4 _721;\n    if (_720)\n    {\n        _721 = _155_fa_camera_pos_r;\n    }\n    else\n    {\n        _721 = _155_fa_camera_pos;\n    }\n    float3 _734 = normalize(_721.xyz - fa_world_pos);\n    SurfaceInput _891 = { fa_world_pos, _878, fa_world_tangent, _705, fa_vertex_color, _734, gl_FrontFacing };\n    SurfaceInput param_1 = _891;\n    Surface _739 = fa_standard_surface(param_1);\n    float3 _902 = _739.normal;\n    SurfaceInput _899 = { fa_world_pos, _878, fa_world_tangent, _705, fa_vertex_color, _734, gl_FrontFacing };\n    SurfaceInput param_2 = _899;\n    Surface param_3 = _739;\n    surface(param_2, param_3);\n    _902 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _749 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    float3 _755 = normalize(_902);\n    float3 _770 = normalize(float3(dot(fa_pre_r0, _755), dot(fa_pre_r1, _755), dot(fa_pre_r2, _755)));\n    float _782 = _770.z;\n    float2 e = _770.xy / ((abs(_770.x) + abs(_770.y)) + abs(_782)).xx;\n    if (_782 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _825 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _832;\n    if (_825)\n    {\n        _832 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _832 = _825;\n    }\n    if (_832)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_228",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1111 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1111;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1118 = _843.world_pos;\n    float4 _853 = float4(_1118, 1.0f);\n    fa_world_pos = _1118;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1118 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_228",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n    float4 _108_fa_wind_a : packoffset(c14);\n    float4 _108_fa_wind_b : packoffset(c15);\n    row_major float4x4 _108_fa_view_proj_r : packoffset(c16);\n    float4 _108_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _403_fa_skin_info : packoffset(c0);\n    float4 _403_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _883_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _883_fa_vel_prev_vp : packoffset(c4);\n    float4 _883_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _415 = int(_403_fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = asfloat(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0f) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0f)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0f))\n        {\n            float4 _548 = total.xxxx;\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _108_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1174 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1174;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _115 = _108_fa_stereo.x > 0.5f;\n    bool _125;\n    if (_115)\n    {\n        _125 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108_fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108_fa_view_proj;\n    }\n    return _127;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _143 = _108_fa_retro.x > 0.0f;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0f;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108_fa_retro.x * _108_fa_retro.y, _108_fa_retro.x) * 0.5f;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / _167.xx) * _163) + 0.5f.xx) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _191;\n    if (_108_fa_retro.z > 0.5f)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _633 = int(_403_fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = asfloat(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0f) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0f)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0f))\n        {\n            float4 _765 = total.xxxx;\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1071, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1181 = _902.world_pos;\n    float4 _912 = float4(_1181, 1.0f);\n    fa_world_pos = _1181;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = mul(_912, fa_view_proj_eye());\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_912, _108_fa_light_vp).z;\n    fa_pre_r0 = float3(_108_fa_light_vp[0].x, _108_fa_light_vp[1].x, _108_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108_fa_light_vp[0].y, _108_fa_light_vp[1].y, _108_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108_fa_light_vp[0].z, _108_fa_light_vp[1].z, _108_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_912, _883_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1181 + mul(_1000, fa_prev_model()).xyz) - mul(_1000, model).xyz, 1.0f), _883_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1131, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_228",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1610 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1610;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1617 = _1321.world_pos;\n    float4 _1331 = float4(_1617, 1.0f);\n    fa_world_pos = _1617;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1617 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_228",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _162_fa_view_proj : packoffset(c0);\n    row_major float4x4 _162_fa_light_vp : packoffset(c4);\n    float4 _162_fa_uv_scale : packoffset(c8);\n    float4 _162_fa_time : packoffset(c9);\n    float4 _162_fa_lm_so : packoffset(c10);\n    float4 _162_fa_retro : packoffset(c11);\n    float4 _162_fa_weather : packoffset(c12);\n    float4 _162_fa_weather2 : packoffset(c13);\n    float4 _162_fa_wind_a : packoffset(c14);\n    float4 _162_fa_wind_b : packoffset(c15);\n    row_major float4x4 _162_fa_view_proj_r : packoffset(c16);\n    float4 _162_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _330 = { mul(float4(position, 1.0f), model).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _330;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _313 = _264.world_pos;\n    fa_world_pos = _313;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mul(float4(_313, 1.0f), _162_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _229_fa_camera_pos : packoffset(c0);\n    float4 _229_fa_ambient : packoffset(c1);\n    float4 _229_fa_base_color : packoffset(c2);\n    float4 _229_fa_emissive : packoffset(c3);\n    float4 _229_fa_model_emissive : packoffset(c4);\n    float4 _229_fa_pbr : packoffset(c5);\n    float4 _229_fa_maps : packoffset(c6);\n    float4 _229_fa_fog : packoffset(c7);\n    float4 _229_fa_fog_b : packoffset(c8);\n    float4 _229_fa_fog_c : packoffset(c9);\n    float4 _229_fa_counts : packoffset(c10);\n    float4 _229_fa_env_sky : packoffset(c11);\n    float4 _229_fa_env_horizon : packoffset(c12);\n    float4 _229_fa_time : packoffset(c13);\n    float4 _229_fa_cl_vpx : packoffset(c14);\n    float4 _229_fa_cl_vpy : packoffset(c15);\n    float4 _229_fa_cl_vpw : packoffset(c16);\n    float4 _229_fa_cl_fwd : packoffset(c17);\n    float4 _229_fa_cl_grid : packoffset(c18);\n    float4 _229_fa_cl_info : packoffset(c19);\n    float4 _229_fa_layers_a : packoffset(c20);\n    float4 _229_fa_layers_b : packoffset(c21);\n    float4 _229_fa_layers_c : packoffset(c22);\n    float4 _229_fa_layers_d : packoffset(c23);\n    float4 _229_fa_ct_a : packoffset(c24);\n    float4 _229_fa_ct_b : packoffset(c25);\n    float4 _229_fa_ct_vpx : packoffset(c26);\n    float4 _229_fa_ct_vpy : packoffset(c27);\n    float4 _229_fa_ct_vpw : packoffset(c28);\n    float4 _229_fa_ct_fwd : packoffset(c29);\n    float4 _229_fa_tr_a : packoffset(c30);\n    float4 _229_fa_tr_b : packoffset(c31);\n    float4 _229_fa_probe_sh[9] : packoffset(c32);\n    float4 _229_fa_atlas : packoffset(c41);\n    float4 _229_fa_rpa_tile : packoffset(c42);\n    float4 _229_fa_rpa_pos : packoffset(c43);\n    float4 _229_fa_rpa_bx : packoffset(c44);\n    float4 _229_fa_rpa_by : packoffset(c45);\n    float4 _229_fa_rpa_bz : packoffset(c46);\n    float4 _229_fa_rpb_tile : packoffset(c47);\n    float4 _229_fa_rpb_pos : packoffset(c48);\n    float4 _229_fa_rpb_bx : packoffset(c49);\n    float4 _229_fa_rpb_by : packoffset(c50);\n    float4 _229_fa_rpb_bz : packoffset(c51);\n    float4 _229_fa_gi : packoffset(c52);\n    float4 _229_fa_gi_px : packoffset(c53);\n    float4 _229_fa_retro : packoffset(c54);\n    float4 _229_fa_retro_b : packoffset(c55);\n    float4 _229_fa_layers_e : packoffset(c56);\n    float4 _229_fa_layers_f : packoffset(c57);\n    float4 _229_fa_leaf_a : packoffset(c58);\n    float4 _229_fa_leaf_b : packoffset(c59);\n    float4 _229_fa_weather : packoffset(c60);\n    float4 _229_fa_weather2 : packoffset(c61);\n    float4 _229_fa_weather3 : packoffset(c62);\n    float4 _229_fa_weather4 : packoffset(c63);\n    float4 _229_fa_camera_pos_r : packoffset(c64);\n    float4 _229_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _639_alphaCutoff : packoffset(c0);\n    float _639_fa_pad0 : packoffset(c0.y);\n    float _639_fa_pad1 : packoffset(c0.z);\n    float _639_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> mask : register(t5);\nSamplerState mask_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _194 = fa_linear_to_srgb(param);\n        c = _194;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _203 = fa_srgb_to_linear(param_1);\n            c = _203;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _60;\n    if (i.front_facing)\n    {\n        _60 = i.world_normal;\n    }\n    else\n    {\n        _60 = -i.world_normal;\n    }\n    float3 _85 = normalize(i.world_tangent.xyz - (_60 * dot(_60, i.world_tangent.xyz)));\n    float3 _113 = normalize(((_85 * m.x) + ((cross(_60, _85) * i.world_tangent.w) * m.y)) + (_60 * m.z));\n    float3 _116;\n    if (i.front_facing)\n    {\n        _116 = _113;\n    }\n    else\n    {\n        _116 = -_113;\n    }\n    return _116;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _229_fa_env_horizon.w);\n    float param = _229_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _245 = fa_tex_fix(param_2, param_3);\n    float4 _840 = base_t;\n    _840.x = _245.x;\n    _840.y = _245.y;\n    _840.z = _245.z;\n    base_t = _840;\n    float4 _261 = (_840 * _229_fa_base_color) * i.vertex_color;\n    float3 _789 = i.world_normal;\n    float2 _812 = 0.0f.xx;\n    if (_229_fa_maps.z > 0.5f)\n    {\n        float param_4 = _229_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _229_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _300 = fa_tex_fix(param_6, param_7);\n        float3 m = (_300 * 2.0f) - 1.0f.xxx;\n        bool _307 = _229_fa_layers_f.w > 0.5f;\n        bool _314;\n        if (_307)\n        {\n            _314 = _229_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _314 = _307;\n        }\n        if (_314)\n        {\n            _812 = m.xy;\n        }\n        else\n        {\n            float3 _323 = m;\n            float2 _325 = _323.xy * _229_fa_maps.x;\n            float3 _848 = _323;\n            _848.x = _325.x;\n            _848.y = _325.y;\n            m = _848;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _848;\n            _789 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _229_fa_env_horizon.w);\n    float param_10 = _229_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _356 = fa_tex_fix(param_12, param_13);\n    float4 _851 = mrt;\n    _851.x = _356.x;\n    _851.y = _356.y;\n    _851.z = _356.z;\n    mrt = _851;\n    float4 _388 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _229_fa_env_horizon.w);\n    float param_14 = _229_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _388.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _400 = fa_tex_fix(param_16, param_17);\n    float param_18 = _229_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _229_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _432 = fa_tex_fix(param_20, param_21);\n    float _794 = _229_fa_layers_a.x;\n    float _795 = _229_fa_layers_a.y;\n    float _798 = _229_fa_layers_a.z;\n    float _797 = _229_fa_layers_b.w;\n    float _800 = _229_fa_layers_c.x;\n    if (_229_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_229_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _794 *= _400.y;\n            _795 *= _400.z;\n            _797 *= _388.w;\n        }\n        if (_229_fa_layers_c.z > 1.5f)\n        {\n            _798 *= mrt.x;\n            _800 *= mrt.w;\n        }\n    }\n    Surface _839 = { _261.xyz, _261.w, _789, clamp(_229_fa_pbr.x * _356.z, 0.0f, 1.0f), clamp(_229_fa_pbr.y * _356.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_229_fa_maps.y * (_400.x - 1.0f)), _229_fa_emissive.xyz + (_229_fa_model_emissive.xyz * _432), _794, _795, _229_fa_layers_b.xyz, _797, _798, _229_fa_layers_a.w, _800, _229_fa_layers_c.y, _229_fa_layers_d.xyz, _229_fa_tr_a.x, _229_fa_tr_a.y, _229_fa_tr_b.xyz, _229_fa_tr_a.z, _229_fa_layers_e.x, _229_fa_layers_e.y, _229_fa_layers_e.z, _229_fa_layers_f.xyz, _229_fa_layers_e.w, _812 };\n    return _839;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = mask.Sample(mask_smp, i.uv * 2.0f).x;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    float3 _660 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _660 = -_660;\n    }\n    bool _599 = _229_fa_stereo_px.x > 0.0f;\n    bool _609;\n    if (_599)\n    {\n        _609 = gl_FragCoord.x >= _229_fa_stereo_px.x;\n    }\n    else\n    {\n        _609 = _599;\n    }\n    float4 _610;\n    if (_609)\n    {\n        _610 = _229_fa_camera_pos_r;\n    }\n    else\n    {\n        _610 = _229_fa_camera_pos;\n    }\n    float3 _623 = normalize(_610.xyz - fa_world_pos);\n    SurfaceInput _673 = { fa_world_pos, _660, fa_world_tangent, fa_uv, fa_vertex_color, _623, gl_FrontFacing };\n    SurfaceInput param = _673;\n    SurfaceInput _681 = { fa_world_pos, _660, fa_world_tangent, fa_uv, fa_vertex_color, _623, gl_FrontFacing };\n    SurfaceInput param_1 = _681;\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < _639_alphaCutoff)\n    {\n        discard;\n    }\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_229",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_639",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _192_fa_view_proj : packoffset(c0);\n    row_major float4x4 _192_fa_light_vp : packoffset(c4);\n    float4 _192_fa_uv_scale : packoffset(c8);\n    float4 _192_fa_time : packoffset(c9);\n    float4 _192_fa_lm_so : packoffset(c10);\n    float4 _192_fa_retro : packoffset(c11);\n    float4 _192_fa_weather : packoffset(c12);\n    float4 _192_fa_weather2 : packoffset(c13);\n    float4 _192_fa_wind_a : packoffset(c14);\n    float4 _192_fa_wind_b : packoffset(c15);\n    row_major float4x4 _192_fa_view_proj_r : packoffset(c16);\n    float4 _192_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _257_fa_skin_info : packoffset(c0);\n    float4 _257_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(_257_fa_skin_info.y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    float4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexIndex >= _290)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        float4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexIndex) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _424 = tangent;\n    float3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(_257_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_299 & 2) != 0)\n        {\n            float4 _456 = tangent;\n            float4 _458 = tangent;\n            float4 _463 = tangent;\n            float3 _465 = _463.xyz * rsqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _642 = { mul(float4(position, 1.0f), model).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * _192_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _642;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _625 = _580.world_pos;\n    fa_world_pos = _625;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mul(float4(_625, 1.0f), _192_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_229",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_639",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _181_fa_view_proj : packoffset(c0);\n    row_major float4x4 _181_fa_light_vp : packoffset(c4);\n    float4 _181_fa_uv_scale : packoffset(c8);\n    float4 _181_fa_time : packoffset(c9);\n    float4 _181_fa_lm_so : packoffset(c10);\n    float4 _181_fa_retro : packoffset(c11);\n    float4 _181_fa_weather : packoffset(c12);\n    float4 _181_fa_weather2 : packoffset(c13);\n    float4 _181_fa_wind_a : packoffset(c14);\n    float4 _181_fa_wind_b : packoffset(c15);\n    row_major float4x4 _181_fa_view_proj_r : packoffset(c16);\n    float4 _181_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _268_fa_skin_info : packoffset(c0);\n    float4 _268_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_268_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _282 = int(_268_fa_skin_layout.x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = asfloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0f) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0f)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0f))\n        {\n            float4 _415 = total.xxxx;\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _628 = { mul(float4(position, 1.0f), model).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * _181_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _628;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_543, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    float3 _611 = _566.world_pos;\n    fa_world_pos = _611;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    gl_Position = mul(float4(_611, 1.0f), _181_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_229",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_639",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _207_fa_view_proj : packoffset(c0);\n    row_major float4x4 _207_fa_light_vp : packoffset(c4);\n    float4 _207_fa_uv_scale : packoffset(c8);\n    float4 _207_fa_time : packoffset(c9);\n    float4 _207_fa_lm_so : packoffset(c10);\n    float4 _207_fa_retro : packoffset(c11);\n    float4 _207_fa_weather : packoffset(c12);\n    float4 _207_fa_weather2 : packoffset(c13);\n    float4 _207_fa_wind_a : packoffset(c14);\n    float4 _207_fa_wind_b : packoffset(c15);\n    row_major float4x4 _207_fa_view_proj_r : packoffset(c16);\n    float4 _207_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _294_fa_skin_info : packoffset(c0);\n    float4 _294_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_294_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _308 = int(_294_fa_skin_layout.x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = asfloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0f) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0f)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0f))\n        {\n            float4 _441 = total.xxxx;\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(_294_fa_skin_info.y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    float4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexIndex >= _549)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        float4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexIndex) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _683 = tangent;\n    float3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(_294_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_558 & 2) != 0)\n        {\n            float4 _715 = tangent;\n            float4 _717 = tangent;\n            float4 _722 = tangent;\n            float3 _724 = _722.xyz * rsqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _911 = { mul(float4(position, 1.0f), model).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _207_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _911;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _810 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_810, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    float3 _894 = _849.world_pos;\n    fa_world_pos = _894;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    gl_Position = mul(float4(_894, 1.0f), _207_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_229",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_639",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
