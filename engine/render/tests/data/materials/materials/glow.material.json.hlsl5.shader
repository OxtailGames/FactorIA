{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ee87336b721b3f92fdff6e34cbb593b4913e474c021ac277b9ac506fcdc5e5b2",
  "slang": "hlsl5",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6552[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _851_fa_camera_pos : packoffset(c0);\n    float4 _851_fa_ambient : packoffset(c1);\n    float4 _851_fa_base_color : packoffset(c2);\n    float4 _851_fa_emissive : packoffset(c3);\n    float4 _851_fa_model_emissive : packoffset(c4);\n    float4 _851_fa_pbr : packoffset(c5);\n    float4 _851_fa_maps : packoffset(c6);\n    float4 _851_fa_fog : packoffset(c7);\n    float4 _851_fa_fog_b : packoffset(c8);\n    float4 _851_fa_fog_c : packoffset(c9);\n    float4 _851_fa_counts : packoffset(c10);\n    float4 _851_fa_env_sky : packoffset(c11);\n    float4 _851_fa_env_horizon : packoffset(c12);\n    float4 _851_fa_time : packoffset(c13);\n    float4 _851_fa_cl_vpx : packoffset(c14);\n    float4 _851_fa_cl_vpy : packoffset(c15);\n    float4 _851_fa_cl_vpw : packoffset(c16);\n    float4 _851_fa_cl_fwd : packoffset(c17);\n    float4 _851_fa_cl_grid : packoffset(c18);\n    float4 _851_fa_cl_info : packoffset(c19);\n    float4 _851_fa_layers_a : packoffset(c20);\n    float4 _851_fa_layers_b : packoffset(c21);\n    float4 _851_fa_layers_c : packoffset(c22);\n    float4 _851_fa_layers_d : packoffset(c23);\n    float4 _851_fa_ct_a : packoffset(c24);\n    float4 _851_fa_ct_b : packoffset(c25);\n    float4 _851_fa_ct_vpx : packoffset(c26);\n    float4 _851_fa_ct_vpy : packoffset(c27);\n    float4 _851_fa_ct_vpw : packoffset(c28);\n    float4 _851_fa_ct_fwd : packoffset(c29);\n    float4 _851_fa_tr_a : packoffset(c30);\n    float4 _851_fa_tr_b : packoffset(c31);\n    float4 _851_fa_probe_sh[9] : packoffset(c32);\n    float4 _851_fa_atlas : packoffset(c41);\n    float4 _851_fa_rpa_tile : packoffset(c42);\n    float4 _851_fa_rpa_pos : packoffset(c43);\n    float4 _851_fa_rpa_bx : packoffset(c44);\n    float4 _851_fa_rpa_by : packoffset(c45);\n    float4 _851_fa_rpa_bz : packoffset(c46);\n    float4 _851_fa_rpb_tile : packoffset(c47);\n    float4 _851_fa_rpb_pos : packoffset(c48);\n    float4 _851_fa_rpb_bx : packoffset(c49);\n    float4 _851_fa_rpb_by : packoffset(c50);\n    float4 _851_fa_rpb_bz : packoffset(c51);\n    float4 _851_fa_gi : packoffset(c52);\n    float4 _851_fa_gi_px : packoffset(c53);\n    float4 _851_fa_retro : packoffset(c54);\n    float4 _851_fa_retro_b : packoffset(c55);\n    float4 _851_fa_layers_e : packoffset(c56);\n    float4 _851_fa_layers_f : packoffset(c57);\n    float4 _851_fa_leaf_a : packoffset(c58);\n    float4 _851_fa_leaf_b : packoffset(c59);\n    float4 _851_fa_weather : packoffset(c60);\n    float4 _851_fa_weather2 : packoffset(c61);\n    float4 _851_fa_weather3 : packoffset(c62);\n    float4 _851_fa_weather4 : packoffset(c63);\n    float4 _851_fa_camera_pos_r : packoffset(c64);\n    float4 _851_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2575_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2575_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2575_fa_shadow_info[4] : packoffset(c20);\n    float4 _2575_fa_shadow_split : packoffset(c24);\n    float4 _2575_fa_shadow_cfg : packoffset(c25);\n    float4 _2575_fa_shadow_bias : packoffset(c26);\n    float4 _2575_fa_shadow_eye : packoffset(c27);\n    float4 _2575_fa_shadow_fwd : packoffset(c28);\n    float4 _2575_fa_shadow_lcfg : packoffset(c29);\n    float4 _2575_fa_vsm_win[12] : packoffset(c30);\n    float4 _2575_fa_vsm_ax : packoffset(c42);\n    float4 _2575_fa_vsm_ay : packoffset(c43);\n    float4 _2575_fa_vsm_az : packoffset(c44);\n    float4 _2575_fa_vsm_sel : packoffset(c45);\n    float4 _2575_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _9732_glow : packoffset(c0);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9795;\n    if (_851_fa_retro_b.z > 0.5f)\n    {\n        _9795 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9795 = uv;\n    }\n    return _9795;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1837 = _851_fa_cl_info.x < 0.0f;\n    bool _1844;\n    if (!_1837)\n    {\n        _1844 = _851_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1844 = _1837;\n    }\n    bool _1852;\n    if (!_1844)\n    {\n        _1852 = _851_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1852 = _1844;\n    }\n    bool _1859;\n    if (!_1852)\n    {\n        _1859 = _851_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1859 = _1852;\n    }\n    bool _1866;\n    if (!_1859)\n    {\n        _1866 = _851_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1866 = _1859;\n    }\n    if (_1866)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1876 = float4(world_pos, 1.0f);\n    float _1882 = dot(_851_fa_cl_vpw, _1876);\n    if (!(_1882 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1904 = float2(dot(_851_fa_cl_vpx, _1876), dot(_851_fa_cl_vpy, _1876)) / _1882.xx;\n    int _1908 = int(_851_fa_cl_grid.x);\n    int _1912 = int(_851_fa_cl_grid.y);\n    int param = (int(_851_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_851_fa_cl_fwd.xyz, world_pos) + _851_fa_cl_fwd.w, _851_fa_cl_grid.w) / _851_fa_cl_grid.w) * _851_fa_cl_grid.z)), 0, int(_851_fa_cl_info.y) - 1) * _1912) + clamp(int(floor(((_1904.y * 0.5f) + 0.5f) * _851_fa_cl_grid.y)), 0, _1912 - 1)) * _1908)) + clamp(int(floor(((_1904.x * 0.5f) + 0.5f) * _851_fa_cl_grid.x)), 0, _1908 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1988 = fa_cluster_texel(param);\n    return int2(int(_1988.x), int(_1988.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8501 = dot(_851_fa_ct_fwd.xyz, world_pos) + _851_fa_ct_fwd.w;\n    float _8504 = fwidth(_8501);\n    bool _8507 = _851_fa_ct_b.y > 0.5f;\n    bool _8514;\n    if (!_8507)\n    {\n        _8514 = _851_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8514 = _8507;\n    }\n    if (_8514)\n    {\n        fa_rt_slope = min(1.5f * _8504, 0.100000001490116119384765625f * _8501);\n    }\n    fa_cl_ndir = int(_851_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8529 = fa_cluster_lookup(param);\n    fa_cl_slot = _8529.x;\n    fa_cl_local = _8529.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9779 = fa_linear_to_srgb(param);\n        c = _9779;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9787 = fa_srgb_to_linear(param_1);\n            c = _9787;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _659;\n    if (i.front_facing)\n    {\n        _659 = i.world_normal;\n    }\n    else\n    {\n        _659 = -i.world_normal;\n    }\n    float3 _683 = normalize(i.world_tangent.xyz - (_659 * dot(_659, i.world_tangent.xyz)));\n    float3 _710 = normalize(((_683 * m.x) + ((cross(_659, _683) * i.world_tangent.w) * m.y)) + (_659 * m.z));\n    float3 _713;\n    if (i.front_facing)\n    {\n        _713 = _710;\n    }\n    else\n    {\n        _713 = -_710;\n    }\n    return _713;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _851_fa_env_horizon.w);\n    float param = _851_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9941 = fa_tex_fix(param_2, param_3);\n    float4 _13443 = base_t;\n    _13443.x = _9941.x;\n    _13443.y = _9941.y;\n    _13443.z = _9941.z;\n    base_t = _13443;\n    float4 _9955 = (_13443 * _851_fa_base_color) * i.vertex_color;\n    float3 _13116 = i.world_normal;\n    float2 _13139 = 0.0f.xx;\n    if (_851_fa_maps.z > 0.5f)\n    {\n        float param_4 = _851_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _851_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9990 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9990 * 2.0f) - 1.0f.xxx;\n        bool _9997 = _851_fa_layers_f.w > 0.5f;\n        bool _10004;\n        if (_9997)\n        {\n            _10004 = _851_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10004 = _9997;\n        }\n        if (_10004)\n        {\n            _13139 = m.xy;\n        }\n        else\n        {\n            float3 _10013 = m;\n            float2 _10015 = _10013.xy * _851_fa_maps.x;\n            float3 _13451 = _10013;\n            _13451.x = _10015.x;\n            _13451.y = _10015.y;\n            m = _13451;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13451;\n            _13116 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _851_fa_env_horizon.w);\n    float param_10 = _851_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10045 = fa_tex_fix(param_12, param_13);\n    float4 _13454 = mrt;\n    _13454.x = _10045.x;\n    _13454.y = _10045.y;\n    _13454.z = _10045.z;\n    mrt = _13454;\n    float4 _10075 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _851_fa_env_horizon.w);\n    float param_14 = _851_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10075.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10086 = fa_tex_fix(param_16, param_17);\n    float param_18 = _851_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _851_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10118 = fa_tex_fix(param_20, param_21);\n    float _13121 = _851_fa_layers_a.x;\n    float _13122 = _851_fa_layers_a.y;\n    float _13125 = _851_fa_layers_a.z;\n    float _13124 = _851_fa_layers_b.w;\n    float _13127 = _851_fa_layers_c.x;\n    if (_851_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_851_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _13121 *= _10086.y;\n            _13122 *= _10086.z;\n            _13124 *= _10075.w;\n        }\n        if (_851_fa_layers_c.z > 1.5f)\n        {\n            _13125 *= mrt.x;\n            _13127 *= mrt.w;\n        }\n    }\n    Surface _13166 = { _9955.xyz, _9955.w, _13116, clamp(_851_fa_pbr.x * _10045.z, 0.0f, 1.0f), clamp(_851_fa_pbr.y * _10045.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_851_fa_maps.y * (_10086.x - 1.0f)), _851_fa_emissive.xyz + (_851_fa_model_emissive.xyz * _10118), _13121, _13122, _851_fa_layers_b.xyz, _13124, _13125, _851_fa_layers_a.w, _13127, _851_fa_layers_c.y, _851_fa_layers_d.xyz, _851_fa_tr_a.x, _851_fa_tr_a.y, _851_fa_tr_b.xyz, _851_fa_tr_a.z, _851_fa_layers_e.x, _851_fa_layers_e.y, _851_fa_layers_e.z, _851_fa_layers_f.xyz, _851_fa_layers_e.w, _13139 };\n    return _13166;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_9732_glow.xyz * _9732_glow.w);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2068 = rect.zw - rect.xy;\n    float2 _2072 = _2068 * atlas;\n    float2 _2076 = ddx * _2072;\n    float2 _2080 = ddy * _2072;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2068), clamp(0.5f * log2(max(max(dot(_2076, _2076), dot(_2080, _2080)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2113 = _851_fa_counts.y < 0.5f;\n    bool _2120;\n    if (!_2113)\n    {\n        _2120 = _851_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2120 = _2113;\n    }\n    if (_2120)\n    {\n        return;\n    }\n    float3 _2126 = ddx(world_pos);\n    float3 _2129 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2133 = fa_cluster_texel(param);\n    int _2137 = int(_2133.w);\n    if (_2137 < 1)\n    {\n        return;\n    }\n    int _2147 = int(_851_fa_counts.y + 0.5f);\n    int param_1 = _2147;\n    float4 _2151 = fa_light_texel(param_1);\n    float2 _2154 = _2151.yz;\n    int _2158 = int(_2151.w);\n    int param_2 = _2147 + 1;\n    float4 _2163 = fa_light_texel(param_2);\n    float _2164 = _2163.x;\n    int _2170 = int(_851_fa_counts.w + 0.5f) - 1;\n    int _2174 = int(_2133.z);\n    float3 _2439;\n    for (int k = 0; k < _2137; k++)\n    {\n        int _2187 = _2174 + k;\n        int param_3 = _2158 + (_2187 >> 2);\n        int _2204 = (_2147 + 2) + (int(fa_light_texel(param_3)[_2187 & 3]) * 7);\n        int param_4 = _2204 + 6;\n        float4 _2209 = fa_light_texel(param_4);\n        if (((int(_2209.w + 0.5f) >> _2170) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2204;\n        float4 _2224 = fa_light_texel(param_5);\n        int param_6 = _2204 + 1;\n        float4 _2229 = fa_light_texel(param_6);\n        int param_7 = _2204 + 2;\n        float4 _2234 = fa_light_texel(param_7);\n        float3 _2237 = _2224.xyz;\n        float _2242 = dot(_2237, world_pos) + _2224.w;\n        float3 _2244 = _2229.xyz;\n        float _2249 = dot(_2244, world_pos) + _2229.w;\n        float3 _2251 = _2234.xyz;\n        float _2256 = dot(_2251, world_pos) + _2234.w;\n        bool _2261 = abs(_2242) > 0.5f;\n        bool _2269;\n        if (!_2261)\n        {\n            _2269 = abs(_2249) > 0.5f;\n        }\n        else\n        {\n            _2269 = _2261;\n        }\n        bool _2277;\n        if (!_2269)\n        {\n            _2277 = abs(_2256) > 0.5f;\n        }\n        else\n        {\n            _2277 = _2269;\n        }\n        if (_2277)\n        {\n            continue;\n        }\n        float _2292 = clamp(dot(geo_normal, normalize(_2251)) * _2209.z, 0.0f, 1.0f);\n        if (_2292 <= 0.0f)\n        {\n            continue;\n        }\n        float _2312 = (clamp((0.5f - abs(_2256)) * 10.0f, 0.0f, 1.0f) * _2292) * _2209.x;\n        float2 _2320 = float2(_2242 + 0.5f, 0.5f - _2249);\n        float2 _2330 = float2(dot(_2237, _2126), dot(_2244, _2126));\n        float2 _2340 = float2(dot(_2237, _2129), dot(_2244, _2129));\n        int param_8 = _2204 + 5;\n        float4 _2345 = fa_light_texel(param_8);\n        int param_9 = _2204 + 3;\n        float4 _2350 = fa_light_texel(param_9);\n        int param_10 = _2204 + 4;\n        float4 _2355 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2345.xyz;\n        bool _2365 = _2350.z > _2350.x;\n        if (_2365)\n        {\n            float4 param_11 = _2350;\n            float2 param_12 = _2320;\n            float2 param_13 = _2154;\n            float2 param_14 = _2330;\n            float2 param_15 = _2340;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2164 > 0.5f) && (_2164 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2391 = fa_dc_to_linear(param_16);\n                float4 _13217 = tx;\n                _13217.x = _2391.x;\n                _13217.y = _2391.y;\n                _13217.z = _2391.z;\n                tx = _13217;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2312 * tex_a) * _2345.w, 0.0f, 1.0f).xxx);\n        if (_2355.z > _2355.x)\n        {\n            float4 param_17 = _2355;\n            float2 param_18 = _2320;\n            float2 param_19 = _2154;\n            float2 param_20 = _2330;\n            float2 param_21 = _2340;\n            float4 _2435 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2164 > 1.5f)\n            {\n                float3 param_22 = _2435.xyz;\n                float3 _2445 = fa_dc_to_srgb(param_22);\n                _2439 = _2445;\n            }\n            else\n            {\n                _2439 = _2435.xyz;\n            }\n            float3 _2454 = (_2439 * 2.0f) - 1.0f.xxx;\n            float2 _2459 = _2454.xy * _2209.y;\n            float3 _2481 = (normalize(_2237) * _2459.x) + (normalize(_2244) * _2459.y);\n            float3 _2484 = normalize(normal);\n            normal = normalize(lerp(_2484, normalize((_2484 * max(_2454.z, 0.0500000007450580596923828125f)) + (_2481 - (_2484 * dot(_2484, _2481)))), clamp(_2312 * (_2365 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10447 = ix < org.x;\n    bool _10456;\n    if (!_10447)\n    {\n        _10456 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10456 = _10447;\n    }\n    bool _10464;\n    if (!_10456)\n    {\n        _10464 = iz < org.y;\n    }\n    else\n    {\n        _10464 = _10456;\n    }\n    bool _10473;\n    if (!_10464)\n    {\n        _10473 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10473 = _10464;\n    }\n    if (_10473)\n    {\n        return 0.0f;\n    }\n    int _10483 = ((ix & 31) * 32) + (iz & 31);\n    int _10488 = base + (_10483 >> 2);\n    float4 _10499 = fa_light_tex.Load(int3(int2(_10488 & 1023, _10488 >> 10), 0));\n    int _10502 = _10483 & 3;\n    float _10506;\n    if (_10502 == 0)\n    {\n        _10506 = _10499.x;\n    }\n    else\n    {\n        float _10514;\n        if (_10502 == 1)\n        {\n            _10514 = _10499.y;\n        }\n        else\n        {\n            float _10522;\n            if (_10502 == 2)\n            {\n                _10522 = _10499.z;\n            }\n            else\n            {\n                _10522 = _10499.w;\n            }\n            _10514 = _10522;\n        }\n        _10506 = _10514;\n    }\n    return float(y < (_10506 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_851_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10552 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10557 = _10552.xz - 0.5f.xx;\n    float2 _10560 = floor(_10557);\n    float2 _10564 = _10557 - _10560;\n    int _10568 = int(_10560.x);\n    int _10572 = int(_10560.y);\n    int _10576 = int(_851_fa_weather3.x);\n    int2 _10584 = int2(int(_851_fa_weather3.y), int(_851_fa_weather3.z));\n    int param = _10568;\n    int param_1 = _10572;\n    float _10592 = _10552.y;\n    float param_2 = _10592;\n    int param_3 = _10576;\n    int2 param_4 = _10584;\n    int _10600 = _10568 + 1;\n    int param_5 = _10600;\n    int param_6 = _10572;\n    float param_7 = _10592;\n    int param_8 = _10576;\n    int2 param_9 = _10584;\n    int _10614 = _10572 + 1;\n    int param_10 = _10568;\n    int param_11 = _10614;\n    float param_12 = _10592;\n    int param_13 = _10576;\n    int2 param_14 = _10584;\n    int param_15 = _10600;\n    int param_16 = _10614;\n    float param_17 = _10592;\n    int param_18 = _10576;\n    int2 param_19 = _10584;\n    float _10644 = _10564.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10644), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10644), _10564.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _851_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10234 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10244 = _10234 + dot(_10234, _10234.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10244.x + _10244.y) * _10244.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10258 = floor(p);\n    float2 _10261 = frac(p);\n    float2 _10269 = (_10261 * _10261) * (3.0f.xx - (_10261 * 2.0f));\n    float2 _10274 = mod(_10258, period.xx);\n    float2 _10281 = mod(_10258 + 1.0f.xx, period.xx);\n    float2 param = _10274;\n    float2 param_1 = float2(_10281.x, _10274.y);\n    float _10293 = _10269.x;\n    float2 param_2 = float2(_10274.x, _10281.y);\n    float2 param_3 = _10281;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10293), lerp(fa_hash21(param_2), fa_hash21(param_3), _10293), _10269.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10336 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10336 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10344 = xz * 3.0f;\n    float2 _10350 = mod(floor(_10344), 3840.0f.xx);\n    float2 param = _10350 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10368 = frac(_10344) - 0.5f.xx;\n    float2 param_1 = _10350 + 3.0f.xx;\n    float2 param_2 = _10350 + 29.0f.xx;\n    float2 _10386 = _10368 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10350 + 17.0f.xx;\n    float _10398 = frac((_851_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10401 = length(_10386);\n    float _10406 = _10401 - (_10398 * 0.3499999940395355224609375f);\n    return (_10386 / max(_10401, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10406 * 70.0f) * (((1.0f - _10398) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10406)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10368.x), abs(_10368.y))))) * _10336);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10660 = clamp(_851_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10660;\n    float _10664 = clamp(_851_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10664;\n    float _10668 = clamp(_851_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10668;\n    if (((_10660 <= 0.0f) && (_10664 <= 0.0f)) && (_10668 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10686 = 1.0f - fa_shelter(param);\n    float _10688 = wet;\n    float _10689 = _10688 * _10686;\n    wet = _10689;\n    float _10691 = snow;\n    float _10692 = _10691 * _10686;\n    snow = _10692;\n    float _10694 = pud;\n    float _10695 = _10694 * _10686;\n    pud = _10695;\n    if (((_10689 <= 0.0f) && (_10692 <= 0.0f)) && (_10695 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10710 = s.normal;\n    float _10714 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10710).y);\n    float _10717 = s.metallic;\n    float _10719 = 1.0f - clamp(_10717, 0.0f, 1.0f);\n    float _10723 = 1.0f - _10714;\n    float _10724 = wet * _10723;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10724) * _10719));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10724);\n    float _10747 = (0.300000011920928955078125f * _10724) * _10719;\n    if (_10747 > s.clearcoat)\n    {\n        s.clearcoat = _10747;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10760;\n    if (pud > 0.0f)\n    {\n        _10760 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10760 = 0.0f;\n    }\n    if (_10760 > 0.0f)\n    {\n        float2 _10778 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10778 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10778 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10811 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10760) * _10723;\n        if (_10811 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10811.xxx);\n            float _10826 = clamp(_851_fa_weather2.x, 0.0f, 1.0f);\n            if (_10826 > 0.0f)\n            {\n                float2 param_5 = _10778;\n                float param_6 = _10826;\n                float param_7 = fa_footprint;\n                float2 _10838 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10838.x, 0.0f, _10838.y) * _10811);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10811));\n            s.metallic *= (1.0f - _10811);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10811);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10811);\n            s.clearcoat = max(s.clearcoat, _10811);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_851_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10714 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10723;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10714);\n    s.clearcoat *= _10723;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6477 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6485 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6488 = int(_6477);\n    int _6491 = int(_6485);\n    float _6501 = _6485 - float(_6491);\n    int _6556 = (_6488 * 9) + _6491;\n    int _6576 = ((_6488 + 1) * 9) + _6491;\n    return lerp(lerp(_6552[_6556], _6552[_6556 + 1], _6501), lerp(_6552[_6576], _6552[_6576 + 1], _6501), _6477 - float(_6488));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13025 = false;\n    float _13026 = 1.0f;\n    float _13027 = 1.0f;\n    float _13028 = 1.0f;\n    float _13029 = 0.0f;\n    float _13030 = 0.0f;\n    float _13031 = 0.0f;\n    float _13032 = 0.0f;\n    float _13034 = 1.0f;\n    bool _13035 = false;\n    float3 _13036 = 0.0f.xxx;\n    float _13037 = 1.0f;\n    float _13038 = 1.0f;\n    float _13039 = 1.0f;\n    float _13040 = 0.0f;\n    float _13041 = 0.0f;\n    float3 _13042 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13043 = float3(0.0f, 0.0f, 1.0f);\n    float _13044 = 1.0f;\n    float _13045 = 1.0f;\n    bool _13046 = false;\n    float _13047 = 0.0f;\n    float3 _13048 = float3(1.0f, 0.0f, 0.0f);\n    float _13049 = 0.0f;\n    float _13050 = 0.0f;\n    float3 _13051 = 1.0f.xxx;\n    float _13052 = 0.0f;\n    float _6635 = clamp(s.specular, 0.0f, 1.0f);\n    float _6639 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6644 = (_6635 != 1.0f) || (_6639 != 1.5f);\n    bool _6652;\n    if (!_6644)\n    {\n        _6652 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6652 = _6644;\n    }\n    if (_6652)\n    {\n        float _6660 = (_6639 - 1.0f) / (_6639 + 1.0f);\n        f0 = lerp(min((_6660 * _6660).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6635, s.albedo, metallic.xxx);\n        _13026 = lerp(_6635, 1.0f, metallic);\n        _13025 = true;\n    }\n    float _6687 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6687 > 0.0f)\n    {\n        float _6695 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13029 = _6687;\n        _13030 = _6695;\n        float _6702 = _6695 * _6695;\n        _13031 = _6702;\n        _13032 = _6702 * _6702;\n        float _6714 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13034 = _6714;\n        _13027 = 1.0f - (_6687 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6714, 0.0f, 1.0f), 5.0f))));\n        _13025 = true;\n    }\n    float3 _6733 = max(s.sheen_color, 0.0f.xxx);\n    float _6742 = max(_6733.x, max(_6733.y, _6733.z));\n    if (_6742 > 0.0f)\n    {\n        float _6750 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13035 = true;\n        _13036 = _6733;\n        _13037 = _6750;\n        _13038 = _6750 * _6750;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6750;\n        float _6767 = fa_sheen_albedo(param, param_1);\n        _13040 = _6767;\n        _13039 = 1.0f - min(_6742 * _6767, 1.0f);\n        _13025 = true;\n    }\n    _13028 = _13027 * _13039;\n    float _6786 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6786 != 0.0f)\n    {\n        float3 _6801 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6801;\n        if (dot(_6801, _6801) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6813 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6813.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6813.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6813.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6817 = t;\n        float3 _6818 = normalize(_6817);\n        t = _6818;\n        float3 _6843 = normalize((_6818 * cos(s.anisotropy_rotation)) + ((cross(n, _6818) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13042 = _6843;\n        _13043 = cross(n, _6843);\n        float _6853 = roughness * roughness;\n        float _6859 = lerp(_6853, 1.0f, _6786 * _6786);\n        bool _6861 = _6786 > 0.0f;\n        _13044 = _6861 ? _6859 : _6853;\n        _13045 = _6861 ? _6853 : _6859;\n        _13041 = _6786;\n        _13025 = true;\n    }\n    float _6878 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6878 > 0.0f)\n    {\n        float3 _6893 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6893;\n        if (dot(_6893, _6893) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6904 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6904.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6904.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6904.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6908 = t_1;\n        float3 _6909 = normalize(_6908);\n        t_1 = _6909;\n        float3 _6918 = cross(n, _6909) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13048 = normalize((t_1 * s.hair_flow.x) + (_6918 * s.hair_flow.y));\n        }\n        else\n        {\n            _13048 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6918 * sin(s.anisotropy_rotation)));\n        }\n        _13046 = true;\n        _13047 = _6878;\n        _13049 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13050 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13051 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13052 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6878;\n        _13025 = true;\n    }\n    FaLayers _13081 = { _13025, _13026, _13027, _13028, _13029, _13030, _13031, _13032, i.world_normal, _13034, _13035, _13036, _13037, _13038, _13039, _13040, _13041, _13042, _13043, _13044, _13045, _13046, _13047, _13048, _13049, _13050, _13051, _13052 };\n    return _13081;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5696_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5696_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_851_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5637 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5637;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_851_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6289 = (1.0f - _851_fa_rpa_tile.w) - _851_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6294 = _851_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6289 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6294)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _851_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6289;\n            }\n        }\n        else\n        {\n            amb = _851_fa_ambient.xyz * _6289;\n        }\n    }\n    bool _6344 = _851_fa_rpa_tile.w > 0.0f;\n    if (_6344)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _851_fa_rpa_tile.xy;\n            float param_4 = _851_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _851_fa_rpa_tile.w);\n        }\n    }\n    bool _6375 = _851_fa_rpb_tile.w > 0.0f;\n    if (_6375)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _851_fa_rpb_tile.xy;\n            float param_7 = _851_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _851_fa_rpb_tile.w);\n        }\n    }\n    if ((_6294 || _6344) || _6375)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5657 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5660 = _5657.x;\n    float _5662 = _5657.z;\n    float2 e = float2(_5660, _5662);\n    if (_5657.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5662)) * ((_5660 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5660)) * ((_5662 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10926 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10931 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10936 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10941 = fa_light_texel(param_3);\n    bool _10944 = _10941.z < 0.5f;\n    bool _10952;\n    if (!_10944)\n    {\n        _10952 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10952 = _10944;\n    }\n    if (_10952)\n    {\n        return 0.0f.xxx;\n    }\n    float _10959 = max(_10926.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10962 = _10931.xyz;\n    float3 _10966 = _10926.xyz;\n    float3 _10970 = (fa_world_pos - _10966) / _10959.xxx;\n    float3 _10979 = min(_10970 + 0.5f.xxx, (_10962 - 0.5f.xxx) - _10970);\n    float _10988 = min(_10979.x, min(_10979.y, _10979.z));\n    if (!(_10988 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11003 = _10962 - 1.0f.xxx;\n    float3 _11004 = clamp(_10970, 0.0f.xxx, _11003);\n    float3 _11012 = min(floor(_11004), max(_10962 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11016 = _11004 - _11012;\n    float3 _11027 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10959));\n    int _11032 = int(_10936.y + 0.5f);\n    float _11037 = 0.3257350027561187744140625f * n.y;\n    float _11041 = 0.3257350027561187744140625f * n.z;\n    float _11045 = 0.3257350027561187744140625f * n.x;\n    float _11052 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11059 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11068 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11075 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11088 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11095 = 8 + int(_10941.w);\n    float _11122;\n    float _11135;\n    float _11149;\n    for (int k = 0; k < _11095; k++)\n    {\n        float _11108 = float(k & 1);\n        float _11112 = float((k >> 1) & 1);\n        float _11116 = float((k >> 2) & 1);\n        if (_11108 > 0.5f)\n        {\n            _11122 = _11016.x;\n        }\n        else\n        {\n            _11122 = 1.0f - _11016.x;\n        }\n        if (_11112 > 0.5f)\n        {\n            _11135 = _11016.y;\n        }\n        else\n        {\n            _11135 = 1.0f - _11016.y;\n        }\n        if (_11116 > 0.5f)\n        {\n            _11149 = _11016.z;\n        }\n        else\n        {\n            _11149 = 1.0f - _11016.z;\n        }\n        float _11159 = (_11122 * _11135) * _11149;\n        if (!(_11159 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11172 = min(_11012 + float3(_11108, _11112, _11116), _11003);\n        int _11192 = int(((_10936.x + _11172.x) + (_10931.x * (_11172.y + (_10931.y * _11172.z)))) + 0.5f);\n        float2 _11206 = float2(float(_11192 % _11032) * 10.0f, 1024.0f + (float(_11192 / _11032) * 11.0f));\n        float2 param_4 = _11206 + float2(9.5f, 10.5f);\n        float4 _11214 = fa_gi_fetch(param_4);\n        bool _11217 = _11214.y < 0.5f;\n        bool _11226;\n        if (!_11217)\n        {\n            _11226 = _11214.x > _10941.y;\n        }\n        else\n        {\n            _11226 = _11217;\n        }\n        if (_11226)\n        {\n            continue;\n        }\n        float3 _11238 = _11027 - (_10966 + (_11172 * _10959));\n        float _11241 = length(_11238);\n        float3 _11247 = _11238 / max(_11241, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11257 = max(9.9999997473787516355514526367188e-05f, (dot(-_11247, n) + 1.0f) * 0.5f);\n        float w = _11159 * (_11257 * _11257);\n        float3 param_5 = _11247;\n        float2 param_6 = (_11206 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11276 = fa_gi_fetch(param_6);\n        float _11283 = _11241 / max(_10936.z, 9.9999997473787516355514526367188e-05f);\n        float _11286 = _11276.x;\n        if (_11283 > _11286)\n        {\n            float _11299 = max(_11276.y - (_11286 * _11286), 0.0f);\n            float _11304 = _11283 - _11286;\n            float _11313 = _11299 / max(_11299 + (_11304 * _11304), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11313 * _11313) * _11313);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11206 + float2(0.5f, 10.5f);\n        float2 param_8 = _11206 + float2(1.5f, 10.5f);\n        float2 param_9 = _11206 + float2(2.5f, 10.5f);\n        float2 param_10 = _11206 + float2(3.5f, 10.5f);\n        float2 param_11 = _11206 + float2(4.5f, 10.5f);\n        float2 param_12 = _11206 + float2(5.5f, 10.5f);\n        float2 param_13 = _11206 + float2(6.5f, 10.5f);\n        float2 param_14 = _11206 + float2(7.5f, 10.5f);\n        float2 param_15 = _11206 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11037)) + (fa_gi_fetch(param_9).xyz * _11041)) + (fa_gi_fetch(param_10).xyz * _11045)) + (fa_gi_fetch(param_11).xyz * _11052)) + (fa_gi_fetch(param_12).xyz * _11059)) + (fa_gi_fetch(param_13).xyz * _11068)) + (fa_gi_fetch(param_14).xyz * _11075)) + (fa_gi_fetch(param_15).xyz * _11088)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10988 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11437;\n    if (_851_fa_gi.z > 0.5f)\n    {\n        _11437 = _10941.x;\n    }\n    else\n    {\n        _11437 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10936.w * _11437);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _11458 = _851_fa_stereo_px.x > 0.0f;\n    bool _11466;\n    if (_11458)\n    {\n        _11466 = gl_FragCoord.x >= _851_fa_stereo_px.x;\n    }\n    else\n    {\n        _11466 = _11458;\n    }\n    float4 _11467;\n    if (_11466)\n    {\n        _11467 = _851_fa_camera_pos_r;\n    }\n    else\n    {\n        _11467 = _851_fa_camera_pos;\n    }\n    float3 _11479 = normalize(_11467.xyz - fa_world_pos);\n    int _11484 = int(_851_fa_gi.x + 0.5f);\n    int _11489 = int(_851_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11489) && (k < 8); k++)\n    {\n        int param = _11484 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11479;\n        float3 _11514 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11519 = param_3 * left;\n        acc += (_11514 * _11519);\n        left -= _11519;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_851_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11548 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11548;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_851_fa_gi_px.x > 0.5f)\n    {\n        float4 _11589 = float4(fa_world_pos, 1.0f);\n        float2 _11608 = float2(dot(_851_fa_ct_vpx, _11589), dot(_851_fa_ct_vpy, _11589)) / max(dot(_851_fa_ct_vpw, _11589), 9.9999997473787516355514526367188e-05f).xx;\n        float _11617;\n        if (_851_fa_ct_a.y > 0.5f)\n        {\n            _11617 = (_11608.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _11617 = 0.5f - (_11608.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_11608.x * 0.5f) + 0.5f, _11617) * _851_fa_ct_a.zw), int2(0, 0), int2(_851_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_851_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _851_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_851_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_851_fa_cl_info.x) + int(_851_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_851_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_reaches(int li)\n{\n    if (_851_fa_gi_px.y < 0.5f)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5f) & (int(_851_fa_gi_px.y + 0.5f) - 1)) != 0;\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    int param = li;\n    if (!fa_light_reaches(param))\n    {\n        return 0.0f;\n    }\n    float _8472;\n    if (fa_lm.z > 0.5f)\n    {\n        _8472 = 0.0f;\n    }\n    else\n    {\n        _8472 = 1.0f - clamp(_851_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _8482 = _8472 < 1.0f;\n    bool _8488;\n    if (_8482)\n    {\n        int param_1 = li;\n        _8488 = fa_light_baked(param_1);\n    }\n    else\n    {\n        _8488 = _8482;\n    }\n    return _8488 ? _8472 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8743 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8749;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8749 = normalize(_8743);\n    }\n    else\n    {\n        _8749 = normalize(_8743 - world_pos);\n    }\n    float3 _8764;\n    if (dot(gn, _8749) < 0.0f)\n    {\n        _8764 = -gn;\n    }\n    else\n    {\n        _8764 = gn;\n    }\n    return _8764;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _945_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _945_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1064 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1077 = (c - (ru * hx)) - p;\n        float3 _1083 = ru * (2.0f * hx);\n        float _1089 = max(dot(_1083, _1083), 9.9999999392252902907785028219223e-09f);\n        float _1093 = dot(_1077, _1083);\n        float t = clamp((-_1093) / _1089, 0.0f, 1.0f);\n        if (_1064)\n        {\n            float _1108 = dot(r, _1083);\n            float _1114 = _1089 - (_1108 * _1108);\n            if (abs(_1114) > (9.9999997473787516355514526367188e-06f * _1089))\n            {\n                t = clamp(((dot(r, _1077) * _1108) - _1093) / _1114, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1077) + (_1083 * t);\n    }\n    float3 q = p;\n    float _1146 = dot(r, axis);\n    bool _1154;\n    if (_1064)\n    {\n        _1154 = abs(_1146) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1154 = _1064;\n    }\n    if (_1154)\n    {\n        float _1164 = dot(c - p, axis) / _1146;\n        if (_1164 > 0.0f)\n        {\n            q = p + (r * _1164);\n        }\n    }\n    float3 _1177 = q - c;\n    float2 xy = float2(dot(_1177, ru), dot(_1177, uu));\n    if (shape > 0.5f)\n    {\n        float _1192 = length(xy);\n        if (_1192 > hx)\n        {\n            xy *= (hx / _1192);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _725 = abs(d);\n    float _727 = _725.x;\n    float _729 = _725.y;\n    bool _730 = _727 >= _729;\n    bool _738;\n    if (_730)\n    {\n        _738 = _727 >= _725.z;\n    }\n    else\n    {\n        _738 = _730;\n    }\n    int _739;\n    if (_738)\n    {\n        _739 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _753;\n        if (_729 >= _725.z)\n        {\n            _753 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _753 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _739 = _753;\n    }\n    return _739;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _984 = dot(d, right);\n    float _988 = dot(d, up);\n    float _999;\n    if (((_984 * _984) + (_988 * _988)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _999 = atan2(_988, _984) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _999 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_999 - floor(_999)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1230 = fa_light_base(param);\n    bool _1234 = _851_fa_ambient.w > 4.5f;\n    int param_1 = _1230;\n    float4 _1238 = fa_light_texel(param_1);\n    int param_2 = _1230 + 1;\n    float4 _1243 = fa_light_texel(param_2);\n    float _1246 = _1243.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1258 = _1234 && (_1246 > 2.5f);\n    fa_light_is_area = _1258;\n    bool _1260 = _1246 < 0.5f;\n    float3 l;\n    if (_1260)\n    {\n        l = normalize(_1238.xyz);\n        if (_1234)\n        {\n            int param_3 = _1230 + 6;\n            float4 _1274 = fa_light_texel(param_3);\n            if (_1274.z > 0.5f)\n            {\n                int param_4 = _1230 + 4;\n                float4 _1284 = fa_light_texel(param_4);\n                int param_5 = _1230 + 5;\n                float4 _1289 = fa_light_texel(param_5);\n                float2 param_6 = _1274.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1284.xyz) * _1284.w, (-dot(world_pos, _1289.xyz)) * _1289.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1319 = _1238.xyz;\n        float3 _1321 = _1319 - world_pos;\n        float3 to_light = _1321;\n        float _1324 = length(_1321);\n        float reach = _1324;\n        bool front = true;\n        if (_1258)\n        {\n            int param_8 = _1230 + 7;\n            reach = max(_1324 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1230 + 4;\n            float4 _1347 = fa_light_texel(param_9);\n            int param_10 = _1230 + 5;\n            float4 _1352 = fa_light_texel(param_10);\n            int param_11 = _1230 + 6;\n            float4 _1357 = fa_light_texel(param_11);\n            float _1358 = _1357.w;\n            int param_12 = _1230 + 2;\n            float3 _1365 = normalize(fa_light_texel(param_12).xyz);\n            bool _1367 = _1358 > 1.5f;\n            bool _1375;\n            if (!_1367)\n            {\n                _1375 = dot(_1365, to_light) < 0.0f;\n            }\n            else\n            {\n                _1375 = _1367;\n            }\n            front = _1375;\n            float3 r = 0.0f.xxx;\n            bool _1382 = _851_fa_stereo_px.x > 0.0f;\n            bool _1393;\n            if (_1382)\n            {\n                _1393 = gl_FragCoord.x >= _851_fa_stereo_px.x;\n            }\n            else\n            {\n                _1393 = _1382;\n            }\n            float4 _1394;\n            if (_1393)\n            {\n                _1394 = _851_fa_camera_pos_r;\n            }\n            else\n            {\n                _1394 = _851_fa_camera_pos;\n            }\n            float3 _1407 = _1394.xyz - world_pos;\n            bool _1411 = dot(n, n) > 0.5f;\n            bool _1419;\n            if (_1411)\n            {\n                _1419 = dot(_1407, _1407) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1419 = _1411;\n            }\n            if (_1419)\n            {\n                r = reflect(-normalize(_1407), normalize(n));\n            }\n            float3 param_13 = _1319;\n            float3 param_14 = _1365;\n            float3 param_15 = _1347.xyz;\n            float3 param_16 = _1352.xyz;\n            float param_17 = _1347.w;\n            float param_18 = _1352.w;\n            float param_19 = _1358;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1455 = length(to_light);\n        dist = _1455;\n        l = to_light / max(_1455, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1469 = reach / max(_1238.w, 0.001000000047497451305389404296875f);\n        float _1475 = clamp(1.0f - (_1469 * _1469), 0.0f, 1.0f);\n        float _1477;\n        if (front)\n        {\n            _1477 = _1475 * _1475;\n        }\n        else\n        {\n            _1477 = 0.0f;\n        }\n        atten = _1477;\n        bool _1488 = _1246 < 2.5f;\n        if ((_1246 > 1.5f) && _1488)\n        {\n            int param_22 = _1230 + 2;\n            float4 _1496 = fa_light_texel(param_22);\n            float _1506 = _1496.w;\n            int param_23 = _1230 + 3;\n            float4 _1511 = fa_light_texel(param_23);\n            float _1512 = _1511.x;\n            float cos_inner = _1512;\n            if (_1512 > 1.5f)\n            {\n                cos_inner = lerp(_1506, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1506, cos_inner, dot(-l, normalize(_1496.xyz)));\n        }\n        if (_1234 && (_1246 < 1.5f))\n        {\n            int param_24 = _1230 + 6;\n            float4 _1536 = fa_light_texel(param_24);\n            if (_1536.z > 0.5f)\n            {\n                float3 _1544 = -to_light;\n                int param_25 = _1230 + 4;\n                int param_26 = _1230 + 5;\n                float3 _1558 = fa_light_texel(param_25).xyz;\n                float3 _1562 = fa_light_texel(param_26).xyz;\n                float3 _1571 = float3(dot(_1544, _1558), dot(_1544, _1562), dot(_1544, cross(_1558, _1562)));\n                float3 param_27 = _1571;\n                int _1575 = fa_cube_face(param_27);\n                int param_28 = _1575;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1602 = float2(dot(_1571, cross(param_29, param_30)), dot(_1571, param_30)) / max(dot(_1571, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1606 = _1575 / 3;\n                float2 param_31 = _1536.xy + (float2(float(_1575 - (_1606 * 3)), float(_1606)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1602.x), 0.5f - (0.5f * _1602.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1230 + 7;\n            float4 _1636 = fa_light_texel(param_33);\n            if (_1636.z > 0.5f)\n            {\n                int param_34 = _1230 + 2;\n                int param_35 = _1230 + 4;\n                int param_36 = _1230 + 5;\n                float2 param_37 = _1636.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1234 && _1488)\n            {\n                int param_42 = _1230 + 6;\n                float4 _1683 = fa_light_texel(param_42);\n                int param_43 = _1230 + 7;\n                float4 _1688 = fa_light_texel(param_43);\n                bool _1691 = _1683.z > 0.5f;\n                bool _1698;\n                if (!_1691)\n                {\n                    _1698 = _1688.z > 0.5f;\n                }\n                else\n                {\n                    _1698 = _1691;\n                }\n                if (_1698)\n                {\n                    int param_44 = _1230 + 2;\n                    float4 _1705 = fa_light_texel(param_44);\n                    float3 _1709 = normalize(_1705.xyz);\n                    int param_45 = _1230 + 4;\n                    float4 _1714 = fa_light_texel(param_45);\n                    int param_46 = _1230 + 5;\n                    float4 _1719 = fa_light_texel(param_46);\n                    if (_1691)\n                    {\n                        float3 _1727 = -to_light;\n                        float _1734 = _1705.w;\n                        float _1750 = 0.5f / max(dot(_1727, _1709) * (sqrt(max(1.0f - (_1734 * _1734), 0.0f)) / max(_1734, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1683.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1727, _1714.xyz) * _1750), 0.5f - (dot(_1727, _1719.xyz) * _1750));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1688.z > 0.5f)\n                    {\n                        float2 param_49 = _1688.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1709;\n                        float3 param_52 = _1714.xyz;\n                        float3 param_53 = _1719.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13013 = _1243.xyz * atten;\n    if (_1234)\n    {\n        _13013 *= fa_light_tint;\n    }\n    int _1819;\n    if (_1260)\n    {\n        _1819 = 0;\n    }\n    else\n    {\n        _1819 = ((_1246 > 1.5f) && (_1246 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13024 = { l, _13013, atten, 1.0f, dist, _1819 };\n    return _13024;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2563;\n    if (i == 0)\n    {\n        _2563 = _2575_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2581;\n        if (i == 1)\n        {\n            _2581 = _2575_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2589;\n            if (i == 2)\n            {\n                _2589 = _2575_fa_shadow_split.z;\n            }\n            else\n            {\n                _2589 = _2575_fa_shadow_split.w;\n            }\n            _2581 = _2589;\n        }\n        _2563 = _2581;\n    }\n    return _2563;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2575_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3032 = fa_vsm_texel(param);\n    int _3035 = entry & 3;\n    float _3038;\n    if (_3035 == 0)\n    {\n        _3038 = _3032.x;\n    }\n    else\n    {\n        float _3046;\n        if (_3035 == 1)\n        {\n            _3046 = _3032.y;\n        }\n        else\n        {\n            float _3054;\n            if (_3035 == 2)\n            {\n                _3054 = _3032.z;\n            }\n            else\n            {\n                _3054 = _3032.w;\n            }\n            _3046 = _3054;\n        }\n        _3038 = _3046;\n    }\n    return _3038;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3081 = 0.125f * exp2(float(level));\n    float _3087 = exp2(float(got - level));\n    float _3110 = _3081 * _3087;\n    return float4(_2575_fa_vsm_win[got].xy + (floor((page + floor(((_2575_fa_vsm_win[level].xy - _2575_fa_vsm_win[got].xy) / _3081.xx) + 0.5f.xx)) / _3087.xx) * _3110), _3110, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3129 = 0.125f * exp2(float(level));\n    float2 _3138 = floor((at - _2575_fa_vsm_win[level].xy) / _3129.xx);\n    float _3140 = _3138.x;\n    bool _3141 = _3140 < 0.0f;\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _3138.y < 0.0f;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    bool _3155;\n    if (!_3148)\n    {\n        _3155 = _3140 >= 64.0f;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    bool _3162;\n    if (!_3155)\n    {\n        _3162 = _3138.y >= 64.0f;\n    }\n    else\n    {\n        _3162 = _3155;\n    }\n    if (_3162)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3178 = (int2(_2575_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3138)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3178.y * 64) + _3178.x;\n    float _3190 = fa_vsm_entry(param, param_1);\n    if (_3190 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3202 = (int(_3190 + 0.5f) >> 14) & 15;\n    if (_3202 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3202;\n        float2 param_4 = _3138;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3190);\n    }\n    return float4(_2575_fa_vsm_win[level].xy + (_3138 * _3129), _3129, _3190);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3239 = int(found.w + 0.5f);\n    int _3247 = (_3239 & 16383) - 1;\n    int _3253 = int(_2575_fa_vsm_az.w + 0.5f);\n    float _3257 = found.z * 0.0078125f;\n    float _3262;\n    if (_2575_fa_shadow_bias.y > 0.0f)\n    {\n        _3262 = _2575_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3262 = found.z * 0.01171875f;\n    }\n    float _3275 = _3262 * b.z;\n    int _3301 = _3247 / _3253;\n    float2 _3312 = float2(float(_3247 - (_3301 * _3253)), float(_3301)) * 136.0f;\n    uv = ((_3312 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3275)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2575_fa_vsm_atlas.xy;\n    rect = float4((_3312 + 0.5f.xx) / _2575_fa_vsm_atlas.xy, (_3312 + 135.5f.xx) / _2575_fa_vsm_atlas.xy);\n    float _3346 = max(_2575_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3351;\n    if (_2575_fa_shadow_bias.x > 0.0f)\n    {\n        _3351 = _2575_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3351 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3275)) - _2575_fa_vsm_ax.w) * _2575_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3351 * (1.0f + (0.5f * b.w))) / _3346), _3257, _3346, ((_3257 * min(b.w, 3.0f)) * 0.5f) / _3346);\n    fa_vsm_fresh = float(_3239 >> 18);\n    return (_3239 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2879 = max(_2575_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2884 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2890 = sqrt(1.0f - (_2884 * _2884));\n    float _2898 = min(_2890 / max(_2884, 0.20000000298023223876953125f), 4.0f);\n    float _2903;\n    if (_2575_fa_shadow_bias.y > 0.0f)\n    {\n        _2903 = _2575_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2903 = 1.5f * _2575_fa_shadow_info[ci].x;\n    }\n    float4 _2928 = mul(float4(world + (n * (_2903 * _2890)), 1.0f), _2575_fa_shadow_mat[ci]);\n    rect = _2575_fa_shadow_rect[ci];\n    uv = _2928.xy;\n    z = 0.0f.xxxx;\n    float _2936 = _2928.x;\n    bool _2939 = _2936 < rect.x;\n    bool _2948;\n    if (!_2939)\n    {\n        _2948 = _2936 > rect.z;\n    }\n    else\n    {\n        _2948 = _2939;\n    }\n    bool _2957;\n    if (!_2948)\n    {\n        _2957 = _2928.y < rect.y;\n    }\n    else\n    {\n        _2957 = _2948;\n    }\n    bool _2966;\n    if (!_2957)\n    {\n        _2966 = _2928.y > rect.w;\n    }\n    else\n    {\n        _2966 = _2957;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2928.z > 1.0f;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    if (_2973)\n    {\n        return false;\n    }\n    float _2982;\n    if (_2575_fa_shadow_bias.x > 0.0f)\n    {\n        _2982 = _2575_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2982 = 1.5f * _2575_fa_shadow_info[ci].x;\n    }\n    z = float4(_2928.z - ((_2982 * (1.0f + (0.5f * _2898))) / _2879), _2575_fa_shadow_info[ci].x, _2879, ((_2575_fa_shadow_info[ci].x * min(_2898, 3.0f)) * 0.5f) / _2879);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2622 = fa_shadow_depth(param, param_1);\n    float _2626;\n    if (conv.x < 0.5f)\n    {\n        _2626 = _2622;\n    }\n    else\n    {\n        _2626 = (conv.y * conv.z) / (conv.z - (_2622 * (conv.z - conv.y)));\n    }\n    return _2626;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2524;\n    if (gl_FragCoord.x >= _851_fa_stereo_px.x)\n    {\n        _2524 = _851_fa_stereo_px.x;\n    }\n    else\n    {\n        _2524 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2524, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2672 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2678 = float2(cos(_2672), sin(_2672));\n    float2 dir = _2678;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2687;\n        if (k < 0.0f)\n        {\n            _2687 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2687 = k;\n        }\n        float _2710 = clamp((_2687 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2728 = sqrt((float(i) + 0.5f) * 0.0625f) * _2710;\n            float2 param_3 = uv + (dir * (_2575_fa_shadow_bias.zw * _2728));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2742 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2742 < (zr - (_2728 * plane)))\n            {\n                sum += _2742;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2770 = sum / cnt;\n        float _2780;\n        if (k < 0.0f)\n        {\n            _2780 = (-k) / max(_2770, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2780 = k;\n        }\n        fa_shadow_want = ((max(zr - _2770, 0.0f) * unit) * _2780) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2678;\n    }\n    float lit = 0.0f;\n    int _2814 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2814; i_1++)\n    {\n        float _2833 = sqrt((float(i_1) + 0.5f) / float(_2814)) * radius;\n        float2 param_7 = uv + (dir * (_2575_fa_shadow_bias.zw * _2833));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2833 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2814);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_851_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4335 = int(_2575_fa_shadow_cfg.x + 0.5f);\n    if (_4335 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4344 = _2575_fa_shadow_lcfg.y > 0.5f;\n    float _4354 = dot(world - _2575_fa_shadow_eye.xyz, _2575_fa_shadow_fwd.xyz);\n    float _4357;\n    if (_4344)\n    {\n        _4357 = _2575_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4335 - 1;\n        _4357 = fa_shadow_split_at(param);\n    }\n    if (_4354 > _4357)\n    {\n        return 1.0f;\n    }\n    int _4379 = int(_2575_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4344)\n    {\n        int _4396 = int(_2575_fa_vsm_sel.w + 0.5f);\n        float _4411 = log2(max(((_2575_fa_vsm_sel.x * _4354) + _2575_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2575_fa_vsm_sel.z;\n        int _4416 = clamp(int(floor(_4411)), 0, _4396);\n        own = _4416;\n        if (((_2575_fa_shadow_cfg.y > 0.0f) && (_4411 > 0.0f)) && (_4416 < _4396))\n        {\n            t = clamp((frac(_4411) - (1.0f - _2575_fa_shadow_cfg.y)) / _2575_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4441 = (_4379 == 2) && (own < _4396);\n        wide = _4441;\n        int _4443;\n        if (_4441)\n        {\n            _4443 = min((own + 2), _4396);\n        }\n        else\n        {\n            _4443 = own;\n        }\n        m = _4443;\n        end = _4396 + 1;\n        tries = _4396 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4459 = _4335 > 1;\n        bool _4466;\n        if (_4459)\n        {\n            _4466 = _4354 > _2575_fa_shadow_split.x;\n        }\n        else\n        {\n            _4466 = _4459;\n        }\n        if (_4466)\n        {\n            m = 1;\n        }\n        bool _4470 = _4335 > 2;\n        bool _4477;\n        if (_4470)\n        {\n            _4477 = _4354 > _2575_fa_shadow_split.y;\n        }\n        else\n        {\n            _4477 = _4470;\n        }\n        if (_4477)\n        {\n            m = 2;\n        }\n        bool _4481 = _4335 > 3;\n        bool _4488;\n        if (_4481)\n        {\n            _4488 = _4354 > _2575_fa_shadow_split.z;\n        }\n        else\n        {\n            _4488 = _4481;\n        }\n        if (_4488)\n        {\n            m = 3;\n        }\n        int _4492 = min(_4335, 4);\n        end = _4492;\n        tries = _4492;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4344)\n    {\n        pa = float4(dot(world, _2575_fa_vsm_ax.xyz), dot(world, _2575_fa_vsm_ay.xyz), dot(n, _2575_fa_vsm_ax.xyz), dot(n, _2575_fa_vsm_ay.xyz));\n        float _4528 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4534 = sqrt(1.0f - (_4528 * _4528));\n        pb = float4(dot(world, _2575_fa_vsm_az.xyz), dot(n, _2575_fa_vsm_az.xyz), _4534, min(_4534 / max(_4528, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4627;\n    int _4698;\n    float _4726;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4344)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4581 = fa_vsm_page_at(param_1, param_2);\n            float _4583 = _4581.w;\n            bool _4584 = _4583 >= 0.0f;\n            has = _4584;\n            none = (_4583 > (-1.5f)) && (!_4584);\n            if (_4584)\n            {\n                float4 param_3 = _4581;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4604 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4604;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4620 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4620;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4627 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4627 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4379;\n            float param_25 = _2575_fa_shadow_cfg.w;\n            float param_26 = _4627;\n            float _4669 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4669;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4698 = end;\n            }\n            else\n            {\n                _4698 = m + 1;\n            }\n            m = _4698;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4344)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2575_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4726 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4726 = _2575_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4745 = _2575_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4726, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4354 - (fa_shadow_split_at(param_29) - _4745)) / _4745, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4344)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4344)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4794 = max(_2575_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2575_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4354 - (_2575_fa_shadow_split.x - _4794)) / _4794, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4815;\n        if ((found + 1) < _4335)\n        {\n            _4815 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4815 = 1.0f;\n        }\n        s = lerp(s, _4815, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4987 = _851_fa_ct_b.y > 0.5f;\n    bool _4993;\n    if (_4987)\n    {\n        _4993 = _851_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4993 = _4987;\n    }\n    if (_4993)\n    {\n        float _5007 = dot(_851_fa_ct_fwd.xyz, fa_world_pos) + _851_fa_ct_fwd.w;\n        float4 _5015 = float4(fa_world_pos, 1.0f);\n        float _5021 = dot(_851_fa_ct_vpw, _5015);\n        if (_5021 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5040 = float2(dot(_851_fa_ct_vpx, _5015), dot(_851_fa_ct_vpy, _5015)) / _5021.xx;\n            float _5045 = (_5040.x * 0.5f) + 0.5f;\n            float _5049;\n            if (_851_fa_ct_a.y > 0.5f)\n            {\n                _5049 = (_5040.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5049 = 0.5f - (_5040.y * 0.5f);\n            }\n            bool _5065 = _5045 >= 0.0f;\n            bool _5071;\n            if (_5065)\n            {\n                _5071 = _5045 < 1.0f;\n            }\n            else\n            {\n                _5071 = _5065;\n            }\n            bool _5077;\n            if (_5071)\n            {\n                _5077 = _5049 >= 0.0f;\n            }\n            else\n            {\n                _5077 = _5071;\n            }\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5049 < 1.0f;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            if (_5083)\n            {\n                float4 _5108 = fa_screen_tex.Load(int3(clamp(int2(float2(_5045, _5049) * _851_fa_ct_a.zw), int2(0, 0), int2(_851_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5111 = _5108.w > 0.5f;\n                bool _5127;\n                if (_5111)\n                {\n                    _5127 = abs(_5007 - _5108.x) <= (((0.00200000009499490261077880859375f * _5007) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5127 = _5111;\n                }\n                if (_5127)\n                {\n                    rt_hit = true;\n                    rt_vis = _5108.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5134 = !rt_hit;\n    bool _5141;\n    if (!_5134)\n    {\n        _5141 = _851_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5141 = _5134;\n    }\n    if (_5141)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5150 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5150;\n    }\n    if (rt_hit)\n    {\n        float _5157;\n        if (_851_fa_ct_b.z > 0.5f)\n        {\n            _5157 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5157 = rt_vis;\n        }\n        return _5157;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5180 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5183 = _5180.w > 0.5f;\n    bool _5193;\n    if (_5183)\n    {\n        _5193 = abs(d - _5180.x) <= tol;\n    }\n    else\n    {\n        _5193 = _5183;\n    }\n    if (_5193)\n    {\n        best = min(best, mod(floor(_5180.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3410 = int(face.y + 0.5f);\n    int _3421 = 32 >> _3410;\n    int _3424 = 32 >> ((want < _3410) ? _3410 : want);\n    int n = _3424;\n    float2 _3436 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3448 = int2(clamp(floor(_3436 * float(_3424)), 0.0f.xx, float(_3424 - 1).xx));\n    int2 page = _3448;\n    int _3466 = (((((_3421 * _3421) - (_3424 * _3424)) * 4) / 3) + (_3448.y * _3424)) + _3448.x;\n    int param = int(face.x + 0.5f) + (_3466 >> 2);\n    float4 _3476 = fa_light_texel(param);\n    int _3479 = _3466 & 3;\n    float _3483;\n    if (_3479 == 0)\n    {\n        _3483 = _3476.x;\n    }\n    else\n    {\n        float _3491;\n        if (_3479 == 1)\n        {\n            _3491 = _3476.y;\n        }\n        else\n        {\n            float _3499;\n            if (_3479 == 2)\n            {\n                _3499 = _3476.z;\n            }\n            else\n            {\n                _3499 = _3476.w;\n            }\n            _3491 = _3499;\n        }\n        _3483 = _3491;\n    }\n    if (_3483 < 0.5f)\n    {\n        return -1;\n    }\n    int _3518 = int(_3483 + 0.5f);\n    int _3522 = (_3518 >> 14) & 15;\n    int _3524 = 32 >> _3522;\n    n = _3524;\n    float _3527 = float(_3524);\n    page = int2(clamp(floor(_3436 * _3527), 0.0f.xx, float(_3524 - 1).xx));\n    int _3539 = (_3518 & 16383) - 1;\n    int _3544 = int(_2575_fa_vsm_az.w + 0.5f);\n    float _3555 = ((2.0f * face.z) * q.z) / (_3527 * 128.0f);\n    float _3560;\n    if (biases.y > 0.0f)\n    {\n        _3560 = biases.y;\n    }\n    else\n    {\n        _3560 = 1.5f * _3555;\n    }\n    float3 _3574 = q + (dq * _3560);\n    float _3582 = _3574.z;\n    int _3602 = _3539 / _3544;\n    float2 _3612 = float2(float(_3539 - (_3602 * _3544)), float(_3602)) * 136.0f;\n    uv = ((_3612 + 4.0f.xx) + clamp(((((_3574.xy / ((2.0f * face.z) * max(_3582, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2575_fa_vsm_atlas.xy;\n    rect = float4((_3612 + 0.5f.xx) / _2575_fa_vsm_atlas.xy, (_3612 + 135.5f.xx) / _2575_fa_vsm_atlas.xy);\n    float _3642;\n    if (biases.x > 0.0f)\n    {\n        _3642 = biases.x;\n    }\n    else\n    {\n        _3642 = 1.5f * _3555;\n    }\n    z = float4(_3582 - (_3642 * (1.0f + (0.5f * biases.z))), _3555, (_3555 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3518 >> 18);\n    return _3522;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3676 = _851_fa_pbr.z < 0.5f;\n    bool _3683;\n    if (!_3676)\n    {\n        _3683 = _2575_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3683 = _3676;\n    }\n    if (_3683)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2575_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3696 = fa_light_texel(param);\n    float _3697 = _3696.x;\n    if (_3697 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3706 = int(_3697 + 0.5f);\n    int param_1 = _3706;\n    float4 _3710 = fa_light_texel(param_1);\n    int param_2 = _3706 + 1;\n    float4 _3715 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3718 = _3710.y;\n    if (_3718 > 0.0f)\n    {\n        float _3735 = 1.0f - smoothstep(0.75f * _3718, _3718, length(world - _2575_fa_shadow_eye.xyz));\n        fade = _3735;\n        if (_3735 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3743 = _3710.x;\n    bool _3744 = _3743 > 2.5f;\n    int face = 0;\n    bool _3748 = _3743 > 3.5f;\n    bool _3760;\n    if (!_3748)\n    {\n        bool _3753 = !_3744;\n        bool _3759;\n        if (_3753)\n        {\n            _3759 = _3743 > 1.5f;\n        }\n        else\n        {\n            _3759 = _3753;\n        }\n        _3760 = _3759;\n    }\n    else\n    {\n        _3760 = _3748;\n    }\n    if (_3760)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3774 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3780 = sqrt(1.0f - (_3774 * _3774));\n    int _3785 = int(_3710.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3744)\n    {\n        int param_4 = _3706 + 2;\n        float4 _3804 = fa_light_texel(param_4);\n        int param_5 = (_3706 + 3) + face;\n        float4 _3811 = fa_light_texel(param_5);\n        if (_3811.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3822 = world - lpos;\n        float3 axis;\n        if (_3748)\n        {\n            int param_6 = face;\n            float3 param_7 = _3822;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3780;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3706 + 4;\n            float3 _3852 = fa_light_texel(param_12).xyz;\n            int param_13 = _3706 + 5;\n            float3 _3858 = fa_light_texel(param_13).xyz;\n            int param_14 = _3706 + 6;\n            float3 _3864 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3822, _3852), dot(_3822, _3858), dot(_3822, _3864));\n            float3 _3884 = float3(dot(n, _3852), dot(n, _3858), dot(n, _3864));\n            axis = _3884;\n            dq = _3884 * _3780;\n        }\n        planes = _3804.xy;\n        bool _3894 = q.z < _3804.x;\n        bool _3903;\n        if (!_3894)\n        {\n            _3903 = q.z > planes.y;\n        }\n        else\n        {\n            _3903 = _3894;\n        }\n        bool _3916;\n        if (!_3903)\n        {\n            _3916 = abs(q.x) > (_3804.w * q.z);\n        }\n        else\n        {\n            _3916 = _3903;\n        }\n        bool _3929;\n        if (!_3916)\n        {\n            _3929 = abs(q.y) > (_3804.w * q.z);\n        }\n        else\n        {\n            _3929 = _3916;\n        }\n        if (_3929)\n        {\n            return 1.0f;\n        }\n        float _3936 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3715.xy, min(sqrt(1.0f - (_3936 * _3936)) / max(abs(dot(n, _3822)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3811.xy, _3804.w, 0.0f);\n        int _4009 = clamp(int(floor(log2(max(max((_2575_fa_vsm_sel.x * dot(world - _2575_fa_shadow_eye.xyz, _2575_fa_shadow_fwd.xyz)) + _2575_fa_vsm_sel.y, 0.0f) / max(_3804.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3715.z)), int(_3811.z + 0.5f), 5);\n        own = _4009;\n        bool _4014 = (_3785 == 2) && (_4009 < 5);\n        wide = _4014;\n        tries = _4014 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4023 = (_3706 + 2) + (face * 6);\n        int param_15 = _4023;\n        int param_16 = _4023 + 1;\n        int param_17 = _4023 + 3;\n        float4 _4037 = fa_light_texel(param_17);\n        int param_18 = _4023 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4023 + 5;\n        float4 _4046 = fa_light_texel(param_19);\n        float _4058 = _4046.x * max(dot(_4037, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4075 = clamp(dot(n, _4037.xyz), -1.0f, 1.0f);\n        float _4094 = min(sqrt(1.0f - (_4075 * _4075)) / max(abs(dot(n, world - lpos)) / max(dot(_4037, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4097 = _3715.y;\n        float _4099;\n        if (_4097 > 0.0f)\n        {\n            _4099 = _4097;\n        }\n        else\n        {\n            _4099 = 1.5f * _4058;\n        }\n        float4 _4119 = float4(world + (n * (_4099 * _3780)), 1.0f);\n        float _4123 = dot(_4037, _4119);\n        if (_4123 < _4046.y)\n        {\n            return 1.0f;\n        }\n        float2 _4140 = float2(dot(fa_light_texel(param_15), _4119), dot(fa_light_texel(param_16), _4119)) / _4123.xx;\n        uv = _4140;\n        bool _4145 = _4140.x < rect.x;\n        bool _4154;\n        if (!_4145)\n        {\n            _4154 = uv.x > rect.z;\n        }\n        else\n        {\n            _4154 = _4145;\n        }\n        bool _4163;\n        if (!_4154)\n        {\n            _4163 = uv.y < rect.y;\n        }\n        else\n        {\n            _4163 = _4154;\n        }\n        bool _4172;\n        if (!_4163)\n        {\n            _4172 = uv.y > rect.w;\n        }\n        else\n        {\n            _4172 = _4163;\n        }\n        if (_4172)\n        {\n            return 1.0f;\n        }\n        float _4178 = _3715.x;\n        float _4180;\n        if (_4178 > 0.0f)\n        {\n            _4180 = _4178;\n        }\n        else\n        {\n            _4180 = 1.5f * _4058;\n        }\n        z = float4(_4123 - (_4180 * (1.0f + (0.5f * _4094))), _4058, (_4058 * min(_4094, 3.0f)) * 0.5f, 0.0f);\n        planes = _4046.yz;\n    }\n    float s = -1.0f;\n    int _4220;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4252;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3744)\n        {\n            if (wide)\n            {\n                _4220 = min((own + 2), 5);\n            }\n            else\n            {\n                _4220 = own;\n            }\n            int param_20 = _4220;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4241 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4241;\n            if (_4241 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4252 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4252 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3785;\n        float param_37 = _3710.w;\n        float param_38 = _4252;\n        float _4295 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4295 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4295;\n        if (_3744)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4315;\n    if (s < 0.0f)\n    {\n        _4315 = 1.0f;\n    }\n    else\n    {\n        _4315 = lerp(1.0f, s, fade);\n    }\n    return _4315;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5213 = _851_fa_ct_b.w > 0.5f;\n    bool _5219;\n    if (_5213)\n    {\n        _5219 = _851_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5219 = _5213;\n    }\n    bool _5225;\n    if (_5219)\n    {\n        _5225 = _2575_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5225 = _5219;\n    }\n    if (_5225)\n    {\n        int param = (int(_2575_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5237 = fa_light_texel(param);\n        float _5238 = _5237.z;\n        if (_5238 > 0.5f)\n        {\n            traced = true;\n            float _5251 = dot(_851_fa_ct_fwd.xyz, world) + _851_fa_ct_fwd.w;\n            float _5257 = ((0.00200000009499490261077880859375f * _5251) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5263 = float4(world, 1.0f);\n            float _5268 = dot(_851_fa_ct_vpw, _5263);\n            if (_5268 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5285 = float2(dot(_851_fa_ct_vpx, _5263), dot(_851_fa_ct_vpy, _5263)) / _5268.xx;\n                float _5290 = (_5285.x * 0.5f) + 0.5f;\n                float _5294;\n                if (_851_fa_ct_a.y > 0.5f)\n                {\n                    _5294 = (_5285.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5294 = 0.5f - (_5285.y * 0.5f);\n                }\n                bool _5310 = _5290 >= 0.0f;\n                bool _5316;\n                if (_5310)\n                {\n                    _5316 = _5290 < 1.0f;\n                }\n                else\n                {\n                    _5316 = _5310;\n                }\n                bool _5322;\n                if (_5316)\n                {\n                    _5322 = _5294 >= 0.0f;\n                }\n                else\n                {\n                    _5322 = _5316;\n                }\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5294 < 1.0f;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                if (_5328)\n                {\n                    int2 _5335 = int2(_851_fa_ct_a.zw);\n                    int2 _5346 = clamp(int2(float2(_5290, _5294) * _851_fa_ct_a.zw), int2(0, 0), _5335 - int2(1, 1));\n                    float _5350;\n                    if (_5238 < 1.5f)\n                    {\n                        _5350 = 1.0f;\n                    }\n                    else\n                    {\n                        _5350 = (_5238 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5365 = fa_screen_tex.Load(int3(_5346, 0));\n                    bool _5368 = _5365.w > 0.5f;\n                    bool _5378;\n                    if (_5368)\n                    {\n                        _5378 = abs(_5251 - _5365.x) <= _5257;\n                    }\n                    else\n                    {\n                        _5378 = _5368;\n                    }\n                    if (_5378)\n                    {\n                        best = mod(floor(_5365.z / _5350), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5346 + int2(-1, -1);\n                        int2 param_2 = _5335;\n                        float param_3 = _5251;\n                        float param_4 = _5257;\n                        float param_5 = _5350;\n                        float param_6 = best;\n                        float _5403 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5403;\n                        int2 param_7 = _5346 + int2(0, -1);\n                        int2 param_8 = _5335;\n                        float param_9 = _5251;\n                        float param_10 = _5257;\n                        float param_11 = _5350;\n                        float param_12 = _5403;\n                        float _5418 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5418;\n                        int2 param_13 = _5346 + int2(1, -1);\n                        int2 param_14 = _5335;\n                        float param_15 = _5251;\n                        float param_16 = _5257;\n                        float param_17 = _5350;\n                        float param_18 = _5418;\n                        float _5433 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5433;\n                        int2 param_19 = _5346 + int2(-1, 0);\n                        int2 param_20 = _5335;\n                        float param_21 = _5251;\n                        float param_22 = _5257;\n                        float param_23 = _5350;\n                        float param_24 = _5433;\n                        float _5448 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5448;\n                        int2 param_25 = _5346 + int2(1, 0);\n                        int2 param_26 = _5335;\n                        float param_27 = _5251;\n                        float param_28 = _5257;\n                        float param_29 = _5350;\n                        float param_30 = _5448;\n                        float _5463 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5463;\n                        int2 param_31 = _5346 + int2(-1, 1);\n                        int2 param_32 = _5335;\n                        float param_33 = _5251;\n                        float param_34 = _5257;\n                        float param_35 = _5350;\n                        float param_36 = _5463;\n                        float _5478 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5478;\n                        int2 param_37 = _5346 + int2(0, 1);\n                        int2 param_38 = _5335;\n                        float param_39 = _5251;\n                        float param_40 = _5257;\n                        float param_41 = _5350;\n                        float param_42 = _5478;\n                        float _5493 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5493;\n                        int2 param_43 = _5346 + int2(1, 1);\n                        int2 param_44 = _5335;\n                        float param_45 = _5251;\n                        float param_46 = _5257;\n                        float param_47 = _5350;\n                        float param_48 = _5493;\n                        float _5508 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5508;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5511 = !traced;\n    bool _5518;\n    if (!_5511)\n    {\n        _5518 = _851_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5518 = _5511;\n    }\n    if (_5518)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5531 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5531;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7663 = _851_fa_ct_a.x < 0.5f;\n    bool _7670;\n    if (!_7663)\n    {\n        _7670 = _2575_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7670 = _7663;\n    }\n    if (_7670)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2575_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7683 = fa_light_texel(param);\n    float _7684 = _7683.y;\n    float len = _7684;\n    if (_7684 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7694 = _851_fa_stereo_px.x > 0.0f;\n    bool _7702;\n    if (_7694)\n    {\n        _7702 = gl_FragCoord.x >= _851_fa_stereo_px.x;\n    }\n    else\n    {\n        _7702 = _7694;\n    }\n    float4 _7703;\n    if (_7702)\n    {\n        _7703 = _851_fa_camera_pos_r;\n    }\n    else\n    {\n        _7703 = _851_fa_camera_pos;\n    }\n    float _7714 = length(world - _7703.xyz);\n    float _7723 = 1.0f - smoothstep(0.5f * _851_fa_ct_b.x, _851_fa_ct_b.x, _7714);\n    if (_7723 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7729 = len;\n    float _7732 = min(_7729, 0.89999997615814208984375f * dist);\n    len = _7732;\n    float _7737 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7714);\n    float _7742 = _7737 + (0.5f * _7732);\n    float3 _7748 = world + (gn * _7737);\n    float _7750 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7811;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7765 = (float(k) + _7750) * 0.083333335816860198974609375f;\n        float3 _7773 = _7748 + (l * (_7765 * len));\n        float4 _7779 = float4(_7773, 1.0f);\n        float _7784 = dot(_851_fa_ct_vpw, _7779);\n        if (_7784 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7802 = float2(dot(_851_fa_ct_vpx, _7779), dot(_851_fa_ct_vpy, _7779)) / _7784.xx;\n        float _7806 = _7802.x * 0.5f;\n        float _7807 = _7806 + 0.5f;\n        if (_851_fa_ct_a.y > 0.5f)\n        {\n            _7811 = (_7802.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7811 = 0.5f - (_7802.y * 0.5f);\n        }\n        bool _7827 = _7807 < 0.0f;\n        bool _7834;\n        if (!_7827)\n        {\n            _7834 = _7807 >= 1.0f;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        bool _7841;\n        if (!_7834)\n        {\n            _7841 = _7811 < 0.0f;\n        }\n        else\n        {\n            _7841 = _7834;\n        }\n        bool _7848;\n        if (!_7841)\n        {\n            _7848 = _7811 >= 1.0f;\n        }\n        else\n        {\n            _7848 = _7841;\n        }\n        if (_7848)\n        {\n            break;\n        }\n        float4 _7872 = fa_screen_tex.Load(int3(clamp(int2(float2(_7807, _7811) * _851_fa_ct_a.zw), int2(0, 0), int2(_851_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7872.w < 0.5f)\n        {\n            continue;\n        }\n        float _7890 = (dot(_851_fa_ct_fwd.xyz, _7773) + _851_fa_ct_fwd.w) - _7872.x;\n        if ((_7890 > _7737) && (_7890 < _7742))\n        {\n            occ = max(occ, (1.0f - (_7765 * _7765)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7807, 0.5f - _7806), min(_7811, 1.0f - _7811))));\n        }\n    }\n    return 1.0f - (occ * _7723);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8555 = fa_baked_keep(param);\n    if (_8555 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _13094 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _13094;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8581 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _13096 = _8581.color;\n    float _13097 = _8581.attenuation;\n    float _13098 = _8581.shadow;\n    bool _8585 = shadow_always || fa_light_is_area;\n    bool _8592;\n    if (!_8585)\n    {\n        _8592 = _2575_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8592 = _8585;\n    }\n    bool _8601;\n    if (!_8592)\n    {\n        _8601 = dot(seen, _8581.direction) > 0.0f;\n    }\n    else\n    {\n        _8601 = _8592;\n    }\n    bool _8610;\n    if (!_8601)\n    {\n        _8610 = dot(coat, _8581.direction) > 0.0f;\n    }\n    else\n    {\n        _8610 = _8601;\n    }\n    bool _8617;\n    if (_8610)\n    {\n        _8617 = _8581.type == 0;\n    }\n    else\n    {\n        _8617 = _8610;\n    }\n    if (_8617 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8581.direction;\n        float _8628 = fa_shadow_factor(param_5, param_6);\n        _13098 = _8628;\n        _13096 *= _8628;\n    }\n    else\n    {\n        bool _8643;\n        if (_8610)\n        {\n            _8643 = _8581.type != 0;\n        }\n        else\n        {\n            _8643 = _8610;\n        }\n        bool _8649;\n        if (_8643)\n        {\n            _8649 = _13097 > 0.0f;\n        }\n        else\n        {\n            _8649 = _8643;\n        }\n        if (_8649)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8581.direction;\n            float _8668 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13098 = _8668;\n            _13096 *= _8668;\n        }\n    }\n    bool _8682;\n    if (_8610)\n    {\n        _8682 = _851_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8682 = _8610;\n    }\n    bool _8688;\n    if (_8682)\n    {\n        _8688 = _13097 > 0.0f;\n    }\n    else\n    {\n        _8688 = _8682;\n    }\n    if (_8688)\n    {\n        float _8695;\n        if (_8581.type == 0)\n        {\n            _8695 = 1000000000.0f;\n        }\n        else\n        {\n            _8695 = _8581._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8581.direction;\n        float param_18 = _8695;\n        float _8713 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13098 *= _8713;\n        _13096 *= _8713;\n    }\n    float _8726 = _13097;\n    float _8727 = _8726 * _8555;\n    _13097 = _8727;\n    float3 _8731 = _13096;\n    float3 _8732 = _8731 * _8555;\n    _13096 = _8732;\n    LightSample _13113 = { _8581.direction, _8732, _8727, _13098, _8581._distance, _8581.type };\n    return _13113;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8803 = v - (n * dot(v, n));\n    float3 t = _8803;\n    float _8807 = dot(_8803, _8803);\n    float l2 = _8807;\n    if (_8807 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8817;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8817 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8817 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8817;\n        l2 = dot(_8817, _8817);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9204;\n    if ((j == 0) || (j == 7))\n    {\n        _9204 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9214;\n        if ((j == 3) || (j == 4))\n        {\n            _9214 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9214 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9204 = _9214;\n    }\n    float _9235;\n    if ((j == 1) || (j == 2))\n    {\n        _9235 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9244;\n        if ((j == 5) || (j == 6))\n        {\n            _9244 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9244 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9235 = _9244;\n    }\n    return (pc + (ex * _9204)) + (ey * _9235);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8852 = dot(a, a);\n    float _8856 = dot(b, b);\n    if ((_8852 < 1.0000000195414813782625560981111e-24f) || (_8856 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8870 = a * rsqrt(_8852);\n    float3 _8875 = b * rsqrt(_8856);\n    float _8879 = dot(_8870, _8875);\n    float _8882 = abs(_8879);\n    float g = (((((((((((0.0416471660137176513671875f * _8882) - 0.1924748718738555908203125f) * _8882) + 0.4179156124591827392578125f) * _8882) - 0.616057217121124267578125f) * _8882) + 0.777722418308258056640625f) * _8882) - 0.999542415142059326171875f) * _8882) + 1.570791721343994140625f;\n    if (_8879 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8879 * _8879), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8870, _8875) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8939 = a.z > 0.0f;\n    bool _8943 = b.z > 0.0f;\n    if (_8939 && _8943)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8939 != _8943)\n        {\n            float3 _8978 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8978.z = 0.0f;\n            if (_8939)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8978;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8978;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8978;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8978;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9027 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9053 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9079 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9105 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9027;\n    float3 param_1 = _9053;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9053;\n    float3 param_7 = _9079;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9079;\n    float3 param_13 = _9105;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9105;\n    float3 param_19 = _9027;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9273 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9291;\n    for (int k = 0; k < (2 * _9273); k++)\n    {\n        bool _9288 = k >= _9273;\n        if (_9288)\n        {\n            _9291 = k - _9273;\n        }\n        else\n        {\n            _9291 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9273 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9337 = 2 * _9291;\n            int param_4 = _9337 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9337 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9337 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9374 = _9288.xxxx;\n        float4 param_16 = float4(_9374.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9374.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9374.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9374.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9385 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9288)\n        {\n            float2 _13420 = sum;\n            _13420.y = _13420.y + _9385;\n            sum = _13420;\n        }\n        else\n        {\n            float2 _13423 = sum;\n            _13423.x = _13423.x + _9385;\n            sum = _13423;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9409 = fa_light_base(param);\n    int param_1 = _9409;\n    int param_2 = _9409 + 1;\n    int param_3 = _9409 + 2;\n    int param_4 = _9409 + 4;\n    float4 _9431 = fa_light_texel(param_4);\n    int param_5 = _9409 + 5;\n    float4 _9436 = fa_light_texel(param_5);\n    int param_6 = _9409 + 6;\n    float4 _9441 = fa_light_texel(param_6);\n    float _9442 = _9441.w;\n    float3 _9447 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9449 = _9442 < 1.5f;\n    bool _9456;\n    if (_9449)\n    {\n        _9456 = dot(normalize(fa_light_texel(param_3).xyz), _9447) >= 0.0f;\n    }\n    else\n    {\n        _9456 = _9449;\n    }\n    if (_9456)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9465 = (_9442 > 0.5f) && _9449;\n    float _9469 = _9465 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9472 = _9431.xyz;\n    float _9474 = _9431.w;\n    float3 _9480 = _9436.xyz;\n    float _9482 = _9436.w;\n    float3 up = _9480 * (_9482 * _9469);\n    float _9488;\n    if (_9465)\n    {\n        _9488 = (3.1415927410125732421875f * _9474) * _9474;\n    }\n    else\n    {\n        _9488 = (4.0f * _9474) * _9482;\n    }\n    if (_9442 > 1.5f)\n    {\n        float3 _9514 = cross(_9472, -_9447);\n        float3 perp = _9514;\n        float _9518 = dot(_9514, _9514);\n        float3 _9521;\n        if (_9518 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9521 = perp * rsqrt(_9518);\n        }\n        else\n        {\n            _9521 = _9480;\n        }\n        perp = _9521;\n        up = _9521 * _9482;\n    }\n    float _9542 = max(_9488, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9552 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9552;\n    float3 param_10 = n;\n    float3 param_11 = _9447;\n    float3 param_12 = _9552;\n    float3 param_13 = n;\n    float3 param_14 = _9472 * (_9474 * _9469);\n    float3 param_15 = _9552;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9583 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9583;\n    float2 param_21 = _9583 + float2(64.0f, 0.0f);\n    float4 _9593 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9442;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9605 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9605.x) + (((f0 * _9593.x) + ((f90.xxx - f0) * _9593.y)) * _9605.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9447, _9447)) + _9542) / _9542) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7274 = 1.0f / alpha;\n    return ((2.0f + _7274) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7274)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7309 = max(dot(L.nc, l), 0.0f);\n    float _7315 = max(dot(L.nc, h), 0.0f);\n    float _7324 = ((_7315 * _7315) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7324) * _7324)) * (0.5f / max(lerp((2.0f * _7309) * L.coat_ndv, _7309 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7309)) * _7309;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9642;\n    if (L.sheen_on)\n    {\n        _9642 = L.sheen_scale;\n    }\n    else\n    {\n        _9642 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9642);\n    float3 _9655 = normalize(l + v);\n    int param = li;\n    float3 _9666 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9675 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9655), 0.0f);\n        float param_3 = _9675;\n        float param_4 = ndv;\n        result += ((L.sheen * _9666) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9675)) * _9675) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9655;\n        float param_8 = max(dot(v, _9655), 0.0f);\n        result += (_9666 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7177 = tdh / at;\n    float _7181 = bdh / ab;\n    float _7193 = ((_7177 * _7177) + (_7181 * _7181)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7193) * _7193);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7377 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7381 = max(_7377 * 0.25f, 1.0f);\n    float _7403 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7407 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7403) * pow(sqrt(max(1.0f - (_7403 * _7403), 0.0f)), _7377)) * (_7377 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7407) * pow(sqrt(max(1.0f - (_7407 * _7407), 0.0f)), _7381)) * (_7381 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7454 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7467 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7533 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7533) * _7533);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7467 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7454);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7467;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7467 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7454, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7454));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6441 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6444 = _6441.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6444 * _6444, exp2((-9.27999973297119140625f) * ndv)) * _6444) + _6441.y)) + _6441.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5876 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5883 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5890 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5896 = dot(bx.xyz, d);\n    float _5900 = dot(by.xyz, d);\n    float _5904 = dot(bz.xyz, d);\n    float _5910;\n    if (_5896 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5910 = (1.0f - _5876) / _5896;\n    }\n    else\n    {\n        float _5924;\n        if (_5896 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5924 = ((-1.0f) - _5876) / _5896;\n        }\n        else\n        {\n            _5924 = 1000000015047466219876688855040.0f;\n        }\n        _5910 = _5924;\n    }\n    float tx = _5910;\n    float _5941;\n    if (_5900 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5941 = (1.0f - _5883) / _5900;\n    }\n    else\n    {\n        float _5954;\n        if (_5900 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5954 = ((-1.0f) - _5883) / _5900;\n        }\n        else\n        {\n            _5954 = 1000000015047466219876688855040.0f;\n        }\n        _5941 = _5954;\n    }\n    float ty = _5941;\n    float _5970;\n    if (_5904 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5970 = (1.0f - _5890) / _5904;\n    }\n    else\n    {\n        float _5983;\n        if (_5904 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5983 = ((-1.0f) - _5890) / _5904;\n        }\n        else\n        {\n            _5983 = 1000000015047466219876688855040.0f;\n        }\n        _5970 = _5983;\n    }\n    float _5995 = tx;\n    float _5998 = (_5995 > 0.0f) ? _5995 : 1000000015047466219876688855040.0f;\n    tx = _5998;\n    float _5999 = ty;\n    float _6002 = (_5999 > 0.0f) ? _5999 : 1000000015047466219876688855040.0f;\n    ty = _6002;\n    float _6012 = min(_5998, min(_6002, (_5970 > 0.0f) ? _5970 : 1000000015047466219876688855040.0f));\n    if (_6012 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6028 = (fa_world_pos + (d * _6012)) - posw.xyz;\n    float3 _6033;\n    if (dot(_6028, _6028) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6033 = normalize(_6028);\n    }\n    else\n    {\n        _6033 = d;\n    }\n    return _6033;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5709;\n    if (lv == 0)\n    {\n        _5709 = 0.0f;\n    }\n    else\n    {\n        _5709 = res + 2.0f;\n    }\n    float _5719;\n    if (lv == 0)\n    {\n        _5719 = 0.0f;\n    }\n    else\n    {\n        _5719 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5709, _5719)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5765;\n    if (res > 64.5f)\n    {\n        _5765 = 5.0f;\n    }\n    else\n    {\n        _5765 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5780 = clamp(rough, 0.0f, 1.0f) * (_5765 - 1.0f);\n    int _5787 = int(min(floor(_5780), _5765 - 2.0f));\n    float _5792 = _5780 - float(_5787);\n    float3 param = d;\n    float2 _5796 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5787;\n    float2 param_4 = _5796;\n    float3 _5806 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5792 < 0.00200000009499490261077880859375f)\n    {\n        return _5806;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5787 + 1;\n    float2 param_8 = _5796;\n    return lerp(_5806, fa_probe_level(param_5, param_6, param_7, param_8), _5792.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6059 = (1.0f - _851_fa_rpa_tile.w) - _851_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6063 = _6059 > 0.0005000000237487256526947021484375f;\n    bool _6069;\n    if (_6063)\n    {\n        _6069 = _851_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6069 = _6063;\n    }\n    if (_6069)\n    {\n        float _6075 = rough * rough;\n        float _6104 = 0.60000002384185791015625f * _6075;\n        outc = lerp(lerp(_851_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_851_fa_env_horizon.xyz, _851_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6075)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6104, 0.0500000007450580596923828125f + _6104, d.y).xxx), ((_851_fa_env_sky.xyz + _851_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6075 * 0.60000002384185791015625f).xxx) * _6059;\n    }\n    float4 _6168;\n    float4 _6189;\n    float4 _6203;\n    float4 _6217;\n    float4 _6231;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _851_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6059;\n        bool _6158;\n        if (_6063)\n        {\n            _6158 = _851_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6158 = _6063;\n        }\n        bool run = _6158;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6168 = _851_fa_rpa_tile;\n            }\n            else\n            {\n                _6168 = _851_fa_rpb_tile;\n            }\n            origin = _6168.xy;\n            res = _6168.z;\n            wgt = _6168.w;\n            run = _6168.w > 0.0f;\n            if (t == 1)\n            {\n                _6189 = _851_fa_rpa_pos;\n            }\n            else\n            {\n                _6189 = _851_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6203 = _851_fa_rpa_bx;\n            }\n            else\n            {\n                _6203 = _851_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6217 = _851_fa_rpa_by;\n            }\n            else\n            {\n                _6217 = _851_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6231 = _851_fa_rpa_bz;\n            }\n            else\n            {\n                _6231 = _851_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6189;\n                float4 param_2 = _6203;\n                float4 param_3 = _6217;\n                float4 param_4 = _6231;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6997 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6997, _6997) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6997), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7025;\n            if (L.aniso >= 0.0f)\n            {\n                _7025 = L.b;\n            }\n            else\n            {\n                _7025 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7025, v), _7025), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7056 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7056.x) + (L.f90.xxx * _7056.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7126 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7126.x) + _7126.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_851_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_851_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7993 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _7997 = fa_xm_origin(param_1);\n    float2 _8003 = (uv * _7993) - 0.5f.xx;\n    float2 _8006 = frac(_8003);\n    float2 _8009 = floor(_8003);\n    float2 param_2 = _7993;\n    float2 param_3 = _7997;\n    float2 param_4 = _8009;\n    float2 param_5 = _7993;\n    float2 param_6 = _7997;\n    float2 param_7 = _8009 + float2(1.0f, 0.0f);\n    float2 param_8 = _7993;\n    float2 param_9 = _7997;\n    float2 param_10 = _8009 + float2(0.0f, 1.0f);\n    float2 param_11 = _7993;\n    float2 param_12 = _7997;\n    float2 param_13 = _8009 + 1.0f.xx;\n    float3 _8051 = _8006.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8051), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8051), _8006.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8070 = max(_851_fa_tr_b.w - 1.0f, 0.0f);\n    float _8074 = clamp(lod, 0.0f, _8070);\n    int _8078 = int(floor(_8074));\n    int param = _8078;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8088 = float(_8078);\n    float _8089 = _8074 - _8088;\n    bool _8091 = _8089 > 0.001000000047497451305389404296875f;\n    bool _8098;\n    if (_8091)\n    {\n        _8098 = _8088 < _8070;\n    }\n    else\n    {\n        _8098 = _8091;\n    }\n    if (_8098)\n    {\n        int param_2 = _8078 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8089.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8124 = fa_env_brdf(param, param_1);\n    float3 _8148 = ((1.0f.xxx - clamp((f0 * _8124.x) + (f90.xxx * _8124.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8148;\n    float _8154 = max(s.thickness, 0.0f);\n    bool _8159 = _8154 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8159)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8154);\n    }\n    bool _8184 = _851_fa_tr_a.w > 1.5f;\n    bool _8190;\n    if (_8184)\n    {\n        _8190 = _851_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8190 = _8184;\n    }\n    bool _8197;\n    if (!_8190)\n    {\n        _8197 = _851_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8197 = _8190;\n    }\n    if (_8197)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8212 = float4(fa_world_pos, 1.0f);\n    float _8217 = dot(_851_fa_ct_vpw, _8212);\n    float2 uv0 = 0.5f.xx;\n    if (_8217 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8235 = float2(dot(_851_fa_ct_vpx, _8212), dot(_851_fa_ct_vpy, _8212)) / _8217.xx;\n        float _8243;\n        if (_851_fa_ct_a.y > 0.5f)\n        {\n            _8243 = (_8235.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8243 = 0.5f - (_8235.y * 0.5f);\n        }\n        uv0 = float2((_8235.x * 0.5f) + 0.5f, _8243);\n    }\n    if (_851_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8264 = fa_xm_size(param_2);\n        float2 _8272 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8264);\n        if (fa_screen_tex.Load(int3(int2(_8272), 0)).w > 0.5f)\n        {\n            int _8292 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8315 = abs(dx) > _8292;\n                    bool _8323;\n                    if (!_8315)\n                    {\n                        _8323 = abs(dy) > _8292;\n                    }\n                    else\n                    {\n                        _8323 = _8315;\n                    }\n                    if (_8323)\n                    {\n                        continue;\n                    }\n                    float4 _8344 = fa_screen_tex.Load(int3(int2(clamp(_8272 + float2(float(dx), float(dy)), 0.0f.xx, _8264 - 1.0f.xx)), 0));\n                    if (_8344.w > 0.5f)\n                    {\n                        acc += _8344.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8148 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8159)\n    {\n        float4 _8392 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8154), 1.0f);\n        float _8397 = dot(_851_fa_ct_vpw, _8392);\n        uv = 0.5f.xx;\n        if (_8397 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8414 = float2(dot(_851_fa_ct_vpx, _8392), dot(_851_fa_ct_vpy, _8392)) / _8397.xx;\n            float _8422;\n            if (_851_fa_ct_a.y > 0.5f)\n            {\n                _8422 = (_8414.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8422 = 0.5f - (_8414.y * 0.5f);\n            }\n            uv = float2((_8414.x * 0.5f) + 0.5f, _8422);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_851_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2575_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2575_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4859 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4862;\n            if (_4859 == 0)\n            {\n                _4862 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4870;\n                if (_4859 == 1)\n                {\n                    _4870 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4878;\n                    if (_4859 == 2)\n                    {\n                        _4878 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4886;\n                        if (_4859 == 3)\n                        {\n                            _4886 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4896 = (_4859 == 4).xxx;\n                            _4886 = float3(_4896.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4896.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4896.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4878 = _4886;\n                    }\n                    _4870 = _4878;\n                }\n                _4862 = _4870;\n            }\n            paint = lerp(_4862, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4918 = int(_2575_fa_shadow_cfg.x + 0.5f);\n    float _4928 = dot(world - _2575_fa_shadow_eye.xyz, _2575_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4931 = _4918 > 0;\n    bool _4940;\n    if (_4931)\n    {\n        int param = _4918 - 1;\n        _4940 = _4928 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4940 = _4931;\n    }\n    if (_4940)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4944 = _4918 > 1;\n        bool _4951;\n        if (_4944)\n        {\n            _4951 = _4928 > _2575_fa_shadow_split.x;\n        }\n        else\n        {\n            _4951 = _4944;\n        }\n        if (_4951)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4955 = _4918 > 2;\n        bool _4962;\n        if (_4955)\n        {\n            _4962 = _4928 > _2575_fa_shadow_split.y;\n        }\n        else\n        {\n            _4962 = _4955;\n        }\n        if (_4962)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4966 = _4918 > 3;\n        bool _4973;\n        if (_4966)\n        {\n            _4973 = _4928 > _2575_fa_shadow_split.z;\n        }\n        else\n        {\n            _4973 = _4966;\n        }\n        if (_4973)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9811 = int2(frag) & int2(3, 3);\n    int _9814 = _9811.x;\n    int _9817 = _9811.y;\n    int _9818 = _9817 & 1;\n    int _9831 = _9817 >> 1;\n    return (float((4 * ((2 * ((_9814 & 1) ^ _9818)) + _9818)) + ((2 * ((_9814 >> 1) ^ _9831)) + _9831)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9854 = _851_fa_retro.z > 0.5f;\n    if (_9854)\n    {\n        float3 param = c;\n        float3 _9859 = fa_linear_to_srgb(param);\n        c = _9859;\n    }\n    float _9864 = exp2(_851_fa_retro.x) - 1.0f;\n    float _9869;\n    if (_851_fa_retro.y > 0.5f)\n    {\n        float _9879;\n        if (gl_FragCoord.x >= _851_fa_stereo_px.x)\n        {\n            _9879 = _851_fa_stereo_px.x;\n        }\n        else\n        {\n            _9879 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9879, 0.0f);\n        _9869 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9869 = 0.5f;\n    }\n    c = floor((c * _9864) + _9869.xxx) / _9864.xxx;\n    if (_9854)\n    {\n        float3 param_2 = c;\n        float3 _9909 = fa_srgb_to_linear(param_2);\n        c = _9909;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12617 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12617 = -_12617;\n    }\n    float2 param = fa_uv;\n    float2 _11723 = fa_retro_uv(param);\n    bool _11730 = _851_fa_stereo_px.x > 0.0f;\n    bool _11738;\n    if (_11730)\n    {\n        _11738 = gl_FragCoord.x >= _851_fa_stereo_px.x;\n    }\n    else\n    {\n        _11738 = _11730;\n    }\n    float4 _11739;\n    if (_11738)\n    {\n        _11739 = _851_fa_camera_pos_r;\n    }\n    else\n    {\n        _11739 = _851_fa_camera_pos;\n    }\n    float3 _11751 = normalize(_11739.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12630 = { fa_world_pos, _12617, fa_world_tangent, _11723, fa_vertex_color, _11751, gl_FrontFacing };\n    SurfaceInput param_2 = _12630;\n    Surface _11759 = fa_standard_surface(param_2);\n    float3 _12648 = _11759.albedo;\n    float _12649 = _11759.alpha;\n    float3 _12650 = _11759.normal;\n    float _12651 = _11759.metallic;\n    float _12652 = _11759.roughness;\n    float _12653 = _11759.occlusion;\n    float3 _12654 = _11759.emission;\n    float _12655 = _11759.clearcoat;\n    float _12656 = _11759.clearcoat_roughness;\n    float3 _12657 = _11759.sheen_color;\n    float _12658 = _11759.sheen_roughness;\n    float _12659 = _11759.anisotropy;\n    float _12660 = _11759.anisotropy_rotation;\n    float _12661 = _11759.specular;\n    float _12662 = _11759.ior;\n    float3 _12663 = _11759.specular_color;\n    float _12664 = _11759.transmission;\n    float _12665 = _11759.thickness;\n    float3 _12666 = _11759.attenuation_color;\n    float _12667 = _11759.attenuation_distance;\n    float _12668 = _11759.hair;\n    float _12669 = _11759.hair_shift;\n    float _12670 = _11759.hair_secondary_shift;\n    float3 _12671 = _11759.hair_secondary_color;\n    float _12672 = _11759.hair_wrap;\n    float2 _12673 = _11759.hair_flow;\n    SurfaceInput _12638 = { fa_world_pos, _12617, fa_world_tangent, _11723, fa_vertex_color, _11751, gl_FrontFacing };\n    SurfaceInput param_3 = _12638;\n    Surface param_4 = _11759;\n    surface(param_3, param_4);\n    _12648 = param_4.albedo;\n    _12649 = param_4.alpha;\n    _12650 = param_4.normal;\n    _12651 = param_4.metallic;\n    _12652 = param_4.roughness;\n    _12653 = param_4.occlusion;\n    _12654 = param_4.emission;\n    _12655 = param_4.clearcoat;\n    _12656 = param_4.clearcoat_roughness;\n    _12657 = param_4.sheen_color;\n    _12658 = param_4.sheen_roughness;\n    _12659 = param_4.anisotropy;\n    _12660 = param_4.anisotropy_rotation;\n    _12661 = param_4.specular;\n    _12662 = param_4.ior;\n    _12663 = param_4.specular_color;\n    _12664 = param_4.transmission;\n    _12665 = param_4.thickness;\n    _12666 = param_4.attenuation_color;\n    _12667 = param_4.attenuation_distance;\n    _12668 = param_4.hair;\n    _12669 = param_4.hair_shift;\n    _12670 = param_4.hair_secondary_shift;\n    _12671 = param_4.hair_secondary_color;\n    _12672 = param_4.hair_wrap;\n    _12673 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _12617;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12648 = param_7;\n    _12650 = param_8;\n    if (_851_fa_emissive.w < 0.5f)\n    {\n        Surface _12779 = { _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669, _12670, _12671, _12672, _12673 };\n        Surface param_9 = _12779;\n        float3 param_10 = _12617;\n        fa_apply_weather(param_9, param_10);\n        _12648 = param_9.albedo;\n        _12649 = param_9.alpha;\n        _12650 = param_9.normal;\n        _12651 = param_9.metallic;\n        _12652 = param_9.roughness;\n        _12653 = param_9.occlusion;\n        _12654 = param_9.emission;\n        _12655 = param_9.clearcoat;\n        _12656 = param_9.clearcoat_roughness;\n        _12657 = param_9.sheen_color;\n        _12658 = param_9.sheen_roughness;\n        _12659 = param_9.anisotropy;\n        _12660 = param_9.anisotropy_rotation;\n        _12661 = param_9.specular;\n        _12662 = param_9.ior;\n        _12663 = param_9.specular_color;\n        _12664 = param_9.transmission;\n        _12665 = param_9.thickness;\n        _12666 = param_9.attenuation_color;\n        _12667 = param_9.attenuation_distance;\n        _12668 = param_9.hair;\n        _12669 = param_9.hair_shift;\n        _12670 = param_9.hair_secondary_shift;\n        _12671 = param_9.hair_secondary_color;\n        _12672 = param_9.hair_wrap;\n        _12673 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_851_fa_emissive.w > 0.5f)\n    {\n        result = _12648;\n    }\n    else\n    {\n        float3 _11811 = normalize(_12650);\n        float _11818 = clamp(_12651, 0.0f, 1.0f);\n        float _11822 = clamp(_12652, 0.0500000007450580596923828125f, 1.0f);\n        float _11826 = _11822 * _11822;\n        float _11830 = _11826 * _11826;\n        float _11835 = max(dot(_11811, _11751), 9.9999997473787516355514526367188e-05f);\n        float _11841 = 1.0f - _11818;\n        float _11842 = clamp(_12664, 0.0f, 1.0f) * _11841;\n        float3 _11851 = (_12648 * _11841) * (1.0f - _11842);\n        float3 _11858 = lerp(0.039999999105930328369140625f.xxx, _12648, _11818.xxx);\n        float3 f0 = _11858;\n        SurfaceInput _12646 = { fa_world_pos, _12617, fa_world_tangent, _11723, fa_vertex_color, _11751, gl_FrontFacing };\n        SurfaceInput param_11 = _12646;\n        Surface _12832 = { _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669, _12670, _12671, _12672, _12673 };\n        Surface param_12 = _12832;\n        float3 param_13 = _11811;\n        float3 param_14 = _11751;\n        float param_15 = _11818;\n        float param_16 = _11822;\n        float3 param_17 = _11858;\n        FaLayers _11874 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _11811;\n        float3 lit = (fa_indirect_diffuse(param_18) * _11851) * _12653;\n        if (_11874.on)\n        {\n            lit *= _11874.base_scale;\n        }\n        int _11896 = fa_cl_ndir + fa_cl_local;\n        float3 _11949;\n        float _12020;\n        for (int ln = 0; ln < _11896; ln++)\n        {\n            int param_19 = ln;\n            int _11909 = fa_cl_light(param_19);\n            int param_20 = _11909;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _12617;\n            bool _11922 = _851_fa_leaf_a.x > 0.0f;\n            bool _11929;\n            if (_11922)\n            {\n                int param_21 = _11909;\n                _11929 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _11929 = _11922;\n            }\n            if (_11929)\n            {\n                int param_22 = _11909;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _12617;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _11948;\n            if (_11874.on)\n            {\n                _11948 = _11874.coat > 0.0f;\n            }\n            else\n            {\n                _11948 = _11874.on;\n            }\n            if (_11948)\n            {\n                _11949 = _11874.nc;\n            }\n            else\n            {\n                _11949 = _11811;\n            }\n            bool _11969;\n            if (!_11922)\n            {\n                _11969 = _11874.on && _11874.hair_on;\n            }\n            else\n            {\n                _11969 = _11922;\n            }\n            int param_25 = _11909;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            float3 param_28 = _11811;\n            float3 param_29 = _11949;\n            bool param_30 = _11969;\n            LightSample _11984 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _11991 = dot(_11811, _11984.direction);\n            float _11992 = max(_11991, 0.0f);\n            float _11998 = _11984.attenuation * _11984.shadow;\n            float3 _12003 = normalize(_11984.direction + _11751);\n            float _12008 = max(dot(_11811, _12003), 0.0f);\n            float _12013 = max(dot(_11751, _12003), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_11874.on)\n                {\n                    _12020 = _11874.f90;\n                }\n                else\n                {\n                    _12020 = 1.0f;\n                }\n                int param_31 = _11909;\n                float3 param_32 = fa_world_pos;\n                float3 param_33 = _11811;\n                float3 param_34 = _11751;\n                float3 param_35 = _11851;\n                float3 param_36 = f0;\n                float param_37 = _12020;\n                float param_38 = _11822;\n                float param_39 = _11835;\n                float param_40 = _11998;\n                float3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_11874.on)\n                {\n                    FaLayers param_41 = _11874;\n                    float3 param_42 = area;\n                    int param_43 = _11909;\n                    float3 param_44 = _11811;\n                    float3 param_45 = _11751;\n                    float3 param_46 = _11984.direction;\n                    float param_47 = _11835;\n                    float param_48 = _11998;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11874.on)\n                {\n                    FaLayers param_49 = _11874;\n                    float3 param_50 = _11851;\n                    float3 param_51 = f0;\n                    float3 param_52 = _11811;\n                    float3 param_53 = _11751;\n                    float3 param_54 = _11984.direction;\n                    float3 param_55 = _12003;\n                    float param_56 = _11992;\n                    float param_57 = _11835;\n                    float param_58 = _12008;\n                    float param_59 = _12013;\n                    float param_60 = _11826;\n                    float param_61 = _11830;\n                    int param_62 = _11909;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _11998));\n                }\n                else\n                {\n                    float _12122 = ((_12008 * _12008) * (_11830 - 1.0f)) + 1.0f;\n                    int param_63 = _11909;\n                    lit += (((_11851 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _12013, 5.0f))) * (((_11830 / ((3.1415927410125732421875f * _12122) * _12122)) * (0.5f / max(lerp((2.0f * _11992) * _11835, _11992 + _11835, _11826), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _11992))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_11992 * _11998));\n                }\n            }\n            if (_11922 && (!fa_light_is_area))\n            {\n                float _12190 = clamp(-_11991, 0.0f, 1.0f);\n                if (_12190 > 0.0f)\n                {\n                    int param_64 = _11909;\n                    lit += (((_11851 * _851_fa_leaf_b.xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_11998 * _12190) * pow(clamp(dot(_11751, -_11984.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _851_fa_leaf_a.y)) * _851_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_65 = _11874;\n        float3 param_66 = _11811;\n        float3 param_67 = _11751;\n        float3 param_68 = f0;\n        float param_69 = _11822;\n        float param_70 = _12653;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_11842 > 0.0f)\n        {\n            float _12251;\n            if (_11874.on)\n            {\n                _12251 = _11874.f90;\n            }\n            else\n            {\n                _12251 = 1.0f;\n            }\n            float _12259;\n            if (_11874.on)\n            {\n                _12259 = _11874.base_scale;\n            }\n            else\n            {\n                _12259 = 1.0f;\n            }\n            Surface _12859 = { _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669, _12670, _12671, _12672, _12673 };\n            Surface param_71 = _12859;\n            float3 param_72 = _11811;\n            float3 param_73 = _11751;\n            float param_74 = _11822;\n            float3 param_75 = f0;\n            float param_76 = _12251;\n            float param_77 = _12259;\n            float param_78 = _11842;\n            float param_79 = fa_tr_blend;\n            float3 _12283 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _12283;\n        }\n        result = lit;\n    }\n    float3 _12290 = result;\n    float3 _12291 = _12290 + _12654;\n    result = _12291;\n    float3 param_80 = _12291;\n    float3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _12300 = _851_fa_fog.w > 0.0f;\n    bool _12307;\n    if (!_12300)\n    {\n        _12307 = _851_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12307 = _12300;\n    }\n    if (_12307)\n    {\n        bool _12323;\n        if (_11730)\n        {\n            _12323 = gl_FragCoord.x >= _851_fa_stereo_px.x;\n        }\n        else\n        {\n            _12323 = _11730;\n        }\n        float4 _12324;\n        if (_12323)\n        {\n            _12324 = _851_fa_camera_pos_r;\n        }\n        else\n        {\n            _12324 = _851_fa_camera_pos;\n        }\n        float3 _12334 = fa_world_pos - _12324.xyz;\n        float _12340 = dot(_12334, _851_fa_fog_c.xyz);\n        bool _12344 = _851_fa_fog_c.w > 0.5f;\n        float _12345;\n        if (_12344)\n        {\n            _12345 = _12340;\n        }\n        else\n        {\n            _12345 = length(_12334);\n        }\n        float _12357 = _12345 - _851_fa_fog_b.x;\n        if (_12357 > 0.0f)\n        {\n            float _12366 = _851_fa_fog.w * _12357;\n            float tau = _12366 * _12366;\n            if (_851_fa_fog_b.y > 0.0f)\n            {\n                float _12382;\n                if (_12344)\n                {\n                    _12382 = fa_world_pos.y - (_851_fa_fog_c.y * _12340);\n                }\n                else\n                {\n                    bool _12402;\n                    if (_11730)\n                    {\n                        _12402 = gl_FragCoord.x >= _851_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12402 = _11730;\n                    }\n                    float4 _12403;\n                    if (_12402)\n                    {\n                        _12403 = _851_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12403 = _851_fa_camera_pos;\n                    }\n                    _12382 = _12403.y;\n                }\n                float _12422 = lerp(_12382, fa_world_pos.y, clamp(_851_fa_fog_b.x / _12345, 0.0f, 1.0f));\n                float _12426 = fa_world_pos.y - _12422;\n                float _12431 = _12422 - _851_fa_fog_b.z;\n                float _12436 = fa_world_pos.y - _851_fa_fog_b.z;\n                bool _12439 = _12431 <= 0.0f;\n                bool _12440 = !_12439;\n                bool _12446;\n                if (_12440)\n                {\n                    _12446 = _851_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12446 = _12439;\n                }\n                float _12447;\n                if (_12446)\n                {\n                    _12447 = _851_fa_fog_b.y;\n                }\n                else\n                {\n                    _12447 = _851_fa_fog_b.y * exp(-min(_851_fa_fog_b.w * _12431, 80.0f));\n                }\n                bool _12474;\n                if (_12440)\n                {\n                    _12474 = _851_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12474 = _12439;\n                }\n                float _12475;\n                if (_12474)\n                {\n                    _12475 = _851_fa_fog_b.y * _12431;\n                }\n                else\n                {\n                    _12475 = (_851_fa_fog_b.y * (1.0f - exp(-min(_851_fa_fog_b.w * _12431, 80.0f)))) / _851_fa_fog_b.w;\n                }\n                bool _12500 = _12436 <= 0.0f;\n                bool _12507;\n                if (!_12500)\n                {\n                    _12507 = _851_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12507 = _12500;\n                }\n                float _12508;\n                if (_12507)\n                {\n                    _12508 = _851_fa_fog_b.y * _12436;\n                }\n                else\n                {\n                    _12508 = (_851_fa_fog_b.y * (1.0f - exp(-min(_851_fa_fog_b.w * _12436, 80.0f)))) / _851_fa_fog_b.w;\n                }\n                float _12535;\n                if (abs(_12426) < 0.001000000047497451305389404296875f)\n                {\n                    _12535 = _12447;\n                }\n                else\n                {\n                    _12535 = (_12508 - _12475) / _12426;\n                }\n                tau += (_12357 * max(_12535, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_851_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12345 - _851_fa_retro_b.x) / max(_851_fa_retro_b.y - _851_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _851_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _12588 = 1.0f - fa_tr_blend;\n        result /= _12588.xxx;\n        _12649 *= _12588;\n    }\n    if (_851_fa_retro.x > 0.0f)\n    {\n        float3 param_82 = result;\n        float3 _12605 = fa_retro_depth(param_82);\n        result = _12605;\n    }\n    fa_frag_color = float4(result, _12649);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_851",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2575",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9732",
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
            "inst_name": "_851",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2575",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9732",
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
            "inst_name": "_851",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2575",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9732",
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
            "inst_name": "_851",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2575",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_9732",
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
