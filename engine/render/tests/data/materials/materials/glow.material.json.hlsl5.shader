{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "e2b3fe2231edcaa25d5bb9a231293e35dfc9514abde64760b09195950b157c7d",
  "slang": "hlsl5",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5125[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _725_fa_camera_pos : packoffset(c0);\n    float4 _725_fa_ambient : packoffset(c1);\n    float4 _725_fa_base_color : packoffset(c2);\n    float4 _725_fa_emissive : packoffset(c3);\n    float4 _725_fa_model_emissive : packoffset(c4);\n    float4 _725_fa_pbr : packoffset(c5);\n    float4 _725_fa_maps : packoffset(c6);\n    float4 _725_fa_fog : packoffset(c7);\n    float4 _725_fa_fog_b : packoffset(c8);\n    float4 _725_fa_fog_c : packoffset(c9);\n    float4 _725_fa_counts : packoffset(c10);\n    float4 _725_fa_env_sky : packoffset(c11);\n    float4 _725_fa_env_horizon : packoffset(c12);\n    float4 _725_fa_time : packoffset(c13);\n    float4 _725_fa_cl_vpx : packoffset(c14);\n    float4 _725_fa_cl_vpy : packoffset(c15);\n    float4 _725_fa_cl_vpw : packoffset(c16);\n    float4 _725_fa_cl_fwd : packoffset(c17);\n    float4 _725_fa_cl_grid : packoffset(c18);\n    float4 _725_fa_cl_info : packoffset(c19);\n    float4 _725_fa_layers_a : packoffset(c20);\n    float4 _725_fa_layers_b : packoffset(c21);\n    float4 _725_fa_layers_c : packoffset(c22);\n    float4 _725_fa_layers_d : packoffset(c23);\n    float4 _725_fa_ct_a : packoffset(c24);\n    float4 _725_fa_ct_b : packoffset(c25);\n    float4 _725_fa_ct_vpx : packoffset(c26);\n    float4 _725_fa_ct_vpy : packoffset(c27);\n    float4 _725_fa_ct_vpw : packoffset(c28);\n    float4 _725_fa_ct_fwd : packoffset(c29);\n    float4 _725_fa_tr_a : packoffset(c30);\n    float4 _725_fa_tr_b : packoffset(c31);\n    float4 _725_fa_probe_sh[9] : packoffset(c32);\n    float4 _725_fa_atlas : packoffset(c41);\n    float4 _725_fa_rpa_tile : packoffset(c42);\n    float4 _725_fa_rpa_pos : packoffset(c43);\n    float4 _725_fa_rpa_bx : packoffset(c44);\n    float4 _725_fa_rpa_by : packoffset(c45);\n    float4 _725_fa_rpa_bz : packoffset(c46);\n    float4 _725_fa_rpb_tile : packoffset(c47);\n    float4 _725_fa_rpb_pos : packoffset(c48);\n    float4 _725_fa_rpb_bx : packoffset(c49);\n    float4 _725_fa_rpb_by : packoffset(c50);\n    float4 _725_fa_rpb_bz : packoffset(c51);\n    float4 _725_fa_gi : packoffset(c52);\n    float4 _725_fa_gi_px : packoffset(c53);\n    float4 _725_fa_retro : packoffset(c54);\n    float4 _725_fa_retro_b : packoffset(c55);\n    float4 _725_fa_layers_e : packoffset(c56);\n    float4 _725_fa_layers_f : packoffset(c57);\n    float4 _725_fa_leaf_a : packoffset(c58);\n    float4 _725_fa_leaf_b : packoffset(c59);\n    float4 _725_fa_weather : packoffset(c60);\n    float4 _725_fa_weather2 : packoffset(c61);\n    float4 _725_fa_weather3 : packoffset(c62);\n    float4 _725_fa_weather4 : packoffset(c63);\n    float4 _725_fa_camera_pos_r : packoffset(c64);\n    float4 _725_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2419_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2419_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2419_fa_shadow_info[4] : packoffset(c20);\n    float4 _2419_fa_shadow_split : packoffset(c24);\n    float4 _2419_fa_shadow_cfg : packoffset(c25);\n    float4 _2419_fa_shadow_bias : packoffset(c26);\n    float4 _2419_fa_shadow_eye : packoffset(c27);\n    float4 _2419_fa_shadow_fwd : packoffset(c28);\n    float4 _2419_fa_shadow_lcfg : packoffset(c29);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float4 _8266_glow : packoffset(c0);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8329;\n    if (_725_fa_retro_b.z > 0.5f)\n    {\n        _8329 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8329 = uv;\n    }\n    return _8329;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1683 = _725_fa_cl_info.x < 0.0f;\n    bool _1690;\n    if (!_1683)\n    {\n        _1690 = _725_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1690 = _1683;\n    }\n    bool _1698;\n    if (!_1690)\n    {\n        _1698 = _725_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1698 = _1690;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = _725_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    bool _1712;\n    if (!_1705)\n    {\n        _1712 = _725_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1712 = _1705;\n    }\n    if (_1712)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1722 = float4(world_pos, 1.0f);\n    float _1728 = dot(_725_fa_cl_vpw, _1722);\n    if (!(_1728 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1750 = float2(dot(_725_fa_cl_vpx, _1722), dot(_725_fa_cl_vpy, _1722)) / _1728.xx;\n    int _1754 = int(_725_fa_cl_grid.x);\n    int _1758 = int(_725_fa_cl_grid.y);\n    int param = (int(_725_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_725_fa_cl_fwd.xyz, world_pos) + _725_fa_cl_fwd.w, _725_fa_cl_grid.w) / _725_fa_cl_grid.w) * _725_fa_cl_grid.z)), 0, int(_725_fa_cl_info.y) - 1) * _1758) + clamp(int(floor(((_1750.y * 0.5f) + 0.5f) * _725_fa_cl_grid.y)), 0, _1758 - 1)) * _1754)) + clamp(int(floor(((_1750.x * 0.5f) + 0.5f) * _725_fa_cl_grid.x)), 0, _1754 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1834 = fa_cluster_texel(param);\n    return int2(int(_1834.x), int(_1834.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7071 = dot(_725_fa_ct_fwd.xyz, world_pos) + _725_fa_ct_fwd.w;\n    float _7074 = fwidth(_7071);\n    bool _7077 = _725_fa_ct_b.y > 0.5f;\n    bool _7084;\n    if (!_7077)\n    {\n        _7084 = _725_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7084 = _7077;\n    }\n    if (_7084)\n    {\n        fa_rt_slope = min(1.5f * _7074, 0.100000001490116119384765625f * _7071);\n    }\n    fa_cl_ndir = int(_725_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7100 = fa_cluster_lookup(param);\n    fa_cl_slot = _7100.x;\n    fa_cl_local = _7100.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8313 = fa_linear_to_srgb(param);\n        c = _8313;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8321 = fa_srgb_to_linear(param_1);\n            c = _8321;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _609;\n    if (i.front_facing)\n    {\n        _609 = i.world_normal;\n    }\n    else\n    {\n        _609 = -i.world_normal;\n    }\n    float3 _633 = normalize(i.world_tangent.xyz - (_609 * dot(_609, i.world_tangent.xyz)));\n    float3 _660 = normalize(((_633 * m.x) + ((cross(_609, _633) * i.world_tangent.w) * m.y)) + (_609 * m.z));\n    float3 _663;\n    if (i.front_facing)\n    {\n        _663 = _660;\n    }\n    else\n    {\n        _663 = -_660;\n    }\n    return _663;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w);\n    float param = _725_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8475 = fa_tex_fix(param_2, param_3);\n    float4 _11895 = base_t;\n    _11895.x = _8475.x;\n    _11895.y = _8475.y;\n    _11895.z = _8475.z;\n    base_t = _11895;\n    float4 _8489 = (_11895 * _725_fa_base_color) * i.vertex_color;\n    float3 _11617 = i.world_normal;\n    float2 _11640 = 0.0f.xx;\n    if (_725_fa_maps.z > 0.5f)\n    {\n        float param_4 = _725_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8524 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8524 * 2.0f) - 1.0f.xxx;\n        bool _8531 = _725_fa_layers_f.w > 0.5f;\n        bool _8538;\n        if (_8531)\n        {\n            _8538 = _725_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8538 = _8531;\n        }\n        if (_8538)\n        {\n            _11640 = m.xy;\n        }\n        else\n        {\n            float3 _8547 = m;\n            float2 _8549 = _8547.xy * _725_fa_maps.x;\n            float3 _11903 = _8547;\n            _11903.x = _8549.x;\n            _11903.y = _8549.y;\n            m = _11903;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11903;\n            _11617 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w);\n    float param_10 = _725_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8579 = fa_tex_fix(param_12, param_13);\n    float4 _11906 = mrt;\n    _11906.x = _8579.x;\n    _11906.y = _8579.y;\n    _11906.z = _8579.z;\n    mrt = _11906;\n    float4 _8609 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w);\n    float param_14 = _725_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8609.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8620 = fa_tex_fix(param_16, param_17);\n    float param_18 = _725_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _725_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8652 = fa_tex_fix(param_20, param_21);\n    float _11622 = _725_fa_layers_a.x;\n    float _11623 = _725_fa_layers_a.y;\n    float _11626 = _725_fa_layers_a.z;\n    float _11625 = _725_fa_layers_b.w;\n    float _11628 = _725_fa_layers_c.x;\n    if (_725_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_725_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11622 *= _8620.y;\n            _11623 *= _8620.z;\n            _11625 *= _8609.w;\n        }\n        if (_725_fa_layers_c.z > 1.5f)\n        {\n            _11626 *= mrt.x;\n            _11628 *= mrt.w;\n        }\n    }\n    Surface _11667 = { _8489.xyz, _8489.w, _11617, clamp(_725_fa_pbr.x * _8579.z, 0.0f, 1.0f), clamp(_725_fa_pbr.y * _8579.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_725_fa_maps.y * (_8620.x - 1.0f)), _725_fa_emissive.xyz + (_725_fa_model_emissive.xyz * _8652), _11622, _11623, _725_fa_layers_b.xyz, _11625, _11626, _725_fa_layers_a.w, _11628, _725_fa_layers_c.y, _725_fa_layers_d.xyz, _725_fa_tr_a.x, _725_fa_tr_a.y, _725_fa_tr_b.xyz, _725_fa_tr_a.z, _725_fa_layers_e.x, _725_fa_layers_e.y, _725_fa_layers_e.z, _725_fa_layers_f.xyz, _725_fa_layers_e.w, _11640 };\n    return _11667;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (_8266_glow.xyz * _8266_glow.w);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1914 = rect.zw - rect.xy;\n    float2 _1918 = _1914 * atlas;\n    float2 _1922 = ddx * _1918;\n    float2 _1926 = ddy * _1918;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1914), clamp(0.5f * log2(max(max(dot(_1922, _1922), dot(_1926, _1926)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1959 = _725_fa_counts.y < 0.5f;\n    bool _1966;\n    if (!_1959)\n    {\n        _1966 = _725_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1966 = _1959;\n    }\n    if (_1966)\n    {\n        return;\n    }\n    float3 _1972 = ddx(world_pos);\n    float3 _1975 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1979 = fa_cluster_texel(param);\n    int _1983 = int(_1979.w);\n    if (_1983 < 1)\n    {\n        return;\n    }\n    int _1993 = int(_725_fa_counts.y + 0.5f);\n    int param_1 = _1993;\n    float4 _1997 = fa_light_texel(param_1);\n    float2 _2000 = _1997.yz;\n    int _2004 = int(_1997.w);\n    int param_2 = _1993 + 1;\n    float4 _2009 = fa_light_texel(param_2);\n    float _2010 = _2009.x;\n    int _2016 = int(_725_fa_counts.w + 0.5f) - 1;\n    int _2020 = int(_1979.z);\n    float3 _2285;\n    for (int k = 0; k < _1983; k++)\n    {\n        int _2033 = _2020 + k;\n        int param_3 = _2004 + (_2033 >> 2);\n        int _2050 = (_1993 + 2) + (int(fa_light_texel(param_3)[_2033 & 3]) * 7);\n        int param_4 = _2050 + 6;\n        float4 _2055 = fa_light_texel(param_4);\n        if (((int(_2055.w + 0.5f) >> _2016) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2050;\n        float4 _2070 = fa_light_texel(param_5);\n        int param_6 = _2050 + 1;\n        float4 _2075 = fa_light_texel(param_6);\n        int param_7 = _2050 + 2;\n        float4 _2080 = fa_light_texel(param_7);\n        float3 _2083 = _2070.xyz;\n        float _2088 = dot(_2083, world_pos) + _2070.w;\n        float3 _2090 = _2075.xyz;\n        float _2095 = dot(_2090, world_pos) + _2075.w;\n        float3 _2097 = _2080.xyz;\n        float _2102 = dot(_2097, world_pos) + _2080.w;\n        bool _2107 = abs(_2088) > 0.5f;\n        bool _2115;\n        if (!_2107)\n        {\n            _2115 = abs(_2095) > 0.5f;\n        }\n        else\n        {\n            _2115 = _2107;\n        }\n        bool _2123;\n        if (!_2115)\n        {\n            _2123 = abs(_2102) > 0.5f;\n        }\n        else\n        {\n            _2123 = _2115;\n        }\n        if (_2123)\n        {\n            continue;\n        }\n        float _2138 = clamp(dot(geo_normal, normalize(_2097)) * _2055.z, 0.0f, 1.0f);\n        if (_2138 <= 0.0f)\n        {\n            continue;\n        }\n        float _2158 = (clamp((0.5f - abs(_2102)) * 10.0f, 0.0f, 1.0f) * _2138) * _2055.x;\n        float2 _2166 = float2(_2088 + 0.5f, 0.5f - _2095);\n        float2 _2176 = float2(dot(_2083, _1972), dot(_2090, _1972));\n        float2 _2186 = float2(dot(_2083, _1975), dot(_2090, _1975));\n        int param_8 = _2050 + 5;\n        float4 _2191 = fa_light_texel(param_8);\n        int param_9 = _2050 + 3;\n        float4 _2196 = fa_light_texel(param_9);\n        int param_10 = _2050 + 4;\n        float4 _2201 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2191.xyz;\n        bool _2211 = _2196.z > _2196.x;\n        if (_2211)\n        {\n            float4 param_11 = _2196;\n            float2 param_12 = _2166;\n            float2 param_13 = _2000;\n            float2 param_14 = _2176;\n            float2 param_15 = _2186;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2010 > 0.5f) && (_2010 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2237 = fa_dc_to_linear(param_16);\n                float4 _11718 = tx;\n                _11718.x = _2237.x;\n                _11718.y = _2237.y;\n                _11718.z = _2237.z;\n                tx = _11718;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2158 * tex_a) * _2191.w, 0.0f, 1.0f).xxx);\n        if (_2201.z > _2201.x)\n        {\n            float4 param_17 = _2201;\n            float2 param_18 = _2166;\n            float2 param_19 = _2000;\n            float2 param_20 = _2176;\n            float2 param_21 = _2186;\n            float4 _2281 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2010 > 1.5f)\n            {\n                float3 param_22 = _2281.xyz;\n                float3 _2291 = fa_dc_to_srgb(param_22);\n                _2285 = _2291;\n            }\n            else\n            {\n                _2285 = _2281.xyz;\n            }\n            float3 _2300 = (_2285 * 2.0f) - 1.0f.xxx;\n            float2 _2305 = _2300.xy * _2055.y;\n            float3 _2327 = (normalize(_2083) * _2305.x) + (normalize(_2090) * _2305.y);\n            float3 _2330 = normalize(normal);\n            normal = normalize(lerp(_2330, normalize((_2330 * max(_2300.z, 0.0500000007450580596923828125f)) + (_2327 - (_2330 * dot(_2330, _2327)))), clamp(_2158 * (_2211 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8981 = ix < org.x;\n    bool _8990;\n    if (!_8981)\n    {\n        _8990 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8990 = _8981;\n    }\n    bool _8998;\n    if (!_8990)\n    {\n        _8998 = iz < org.y;\n    }\n    else\n    {\n        _8998 = _8990;\n    }\n    bool _9007;\n    if (!_8998)\n    {\n        _9007 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9007 = _8998;\n    }\n    if (_9007)\n    {\n        return 0.0f;\n    }\n    int _9017 = ((ix & 31) * 32) + (iz & 31);\n    int _9022 = base + (_9017 >> 2);\n    float4 _9033 = fa_light_tex.Load(int3(int2(_9022 & 1023, _9022 >> 10), 0));\n    int _9036 = _9017 & 3;\n    float _9040;\n    if (_9036 == 0)\n    {\n        _9040 = _9033.x;\n    }\n    else\n    {\n        float _9048;\n        if (_9036 == 1)\n        {\n            _9048 = _9033.y;\n        }\n        else\n        {\n            float _9056;\n            if (_9036 == 2)\n            {\n                _9056 = _9033.z;\n            }\n            else\n            {\n                _9056 = _9033.w;\n            }\n            _9048 = _9056;\n        }\n        _9040 = _9048;\n    }\n    return float(y < (_9040 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_725_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9086 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9091 = _9086.xz - 0.5f.xx;\n    float2 _9094 = floor(_9091);\n    float2 _9098 = _9091 - _9094;\n    int _9102 = int(_9094.x);\n    int _9106 = int(_9094.y);\n    int _9110 = int(_725_fa_weather3.x);\n    int2 _9118 = int2(int(_725_fa_weather3.y), int(_725_fa_weather3.z));\n    int param = _9102;\n    int param_1 = _9106;\n    float _9126 = _9086.y;\n    float param_2 = _9126;\n    int param_3 = _9110;\n    int2 param_4 = _9118;\n    int _9134 = _9102 + 1;\n    int param_5 = _9134;\n    int param_6 = _9106;\n    float param_7 = _9126;\n    int param_8 = _9110;\n    int2 param_9 = _9118;\n    int _9148 = _9106 + 1;\n    int param_10 = _9102;\n    int param_11 = _9148;\n    float param_12 = _9126;\n    int param_13 = _9110;\n    int2 param_14 = _9118;\n    int param_15 = _9134;\n    int param_16 = _9148;\n    float param_17 = _9126;\n    int param_18 = _9110;\n    int2 param_19 = _9118;\n    float _9178 = _9098.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9178), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9178), _9098.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _725_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8768 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8778 = _8768 + dot(_8768, _8768.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8778.x + _8778.y) * _8778.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8792 = floor(p);\n    float2 _8795 = frac(p);\n    float2 _8803 = (_8795 * _8795) * (3.0f.xx - (_8795 * 2.0f));\n    float2 _8808 = mod(_8792, period.xx);\n    float2 _8815 = mod(_8792 + 1.0f.xx, period.xx);\n    float2 param = _8808;\n    float2 param_1 = float2(_8815.x, _8808.y);\n    float _8827 = _8803.x;\n    float2 param_2 = float2(_8808.x, _8815.y);\n    float2 param_3 = _8815;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8827), lerp(fa_hash21(param_2), fa_hash21(param_3), _8827), _8803.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8870 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8870 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8878 = xz * 3.0f;\n    float2 _8884 = mod(floor(_8878), 3840.0f.xx);\n    float2 param = _8884 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8902 = frac(_8878) - 0.5f.xx;\n    float2 param_1 = _8884 + 3.0f.xx;\n    float2 param_2 = _8884 + 29.0f.xx;\n    float2 _8920 = _8902 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8884 + 17.0f.xx;\n    float _8932 = frac((_725_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8935 = length(_8920);\n    float _8940 = _8935 - (_8932 * 0.3499999940395355224609375f);\n    return (_8920 / max(_8935, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8940 * 70.0f) * (((1.0f - _8932) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8940)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8902.x), abs(_8902.y))))) * _8870);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9194 = clamp(_725_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9194;\n    float _9198 = clamp(_725_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9198;\n    float _9202 = clamp(_725_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9202;\n    if (((_9194 <= 0.0f) && (_9198 <= 0.0f)) && (_9202 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9220 = 1.0f - fa_shelter(param);\n    float _9222 = wet;\n    float _9223 = _9222 * _9220;\n    wet = _9223;\n    float _9225 = snow;\n    float _9226 = _9225 * _9220;\n    snow = _9226;\n    float _9228 = pud;\n    float _9229 = _9228 * _9220;\n    pud = _9229;\n    if (((_9223 <= 0.0f) && (_9226 <= 0.0f)) && (_9229 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9244 = s.normal;\n    float _9248 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9244).y);\n    float _9251 = s.metallic;\n    float _9253 = 1.0f - clamp(_9251, 0.0f, 1.0f);\n    float _9257 = 1.0f - _9248;\n    float _9258 = wet * _9257;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9258) * _9253));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9258);\n    float _9281 = (0.300000011920928955078125f * _9258) * _9253;\n    if (_9281 > s.clearcoat)\n    {\n        s.clearcoat = _9281;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9294;\n    if (pud > 0.0f)\n    {\n        _9294 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9294 = 0.0f;\n    }\n    if (_9294 > 0.0f)\n    {\n        float2 _9312 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9312 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9312 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9345 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9294) * _9257;\n        if (_9345 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9345.xxx);\n            float _9360 = clamp(_725_fa_weather2.x, 0.0f, 1.0f);\n            if (_9360 > 0.0f)\n            {\n                float2 param_5 = _9312;\n                float param_6 = _9360;\n                float param_7 = fa_footprint;\n                float2 _9372 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9372.x, 0.0f, _9372.y) * _9345);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9345));\n            s.metallic *= (1.0f - _9345);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9345);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9345);\n            s.clearcoat = max(s.clearcoat, _9345);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_725_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9248 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9257;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9248);\n    s.clearcoat *= _9257;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5050 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5058 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5061 = int(_5050);\n    int _5064 = int(_5058);\n    float _5074 = _5058 - float(_5064);\n    int _5129 = (_5061 * 9) + _5064;\n    int _5149 = ((_5061 + 1) * 9) + _5064;\n    return lerp(lerp(_5125[_5129], _5125[_5129 + 1], _5074), lerp(_5125[_5149], _5125[_5149 + 1], _5074), _5050 - float(_5061));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11526 = false;\n    float _11527 = 1.0f;\n    float _11528 = 1.0f;\n    float _11529 = 1.0f;\n    float _11530 = 0.0f;\n    float _11531 = 0.0f;\n    float _11532 = 0.0f;\n    float _11533 = 0.0f;\n    float _11535 = 1.0f;\n    bool _11536 = false;\n    float3 _11537 = 0.0f.xxx;\n    float _11538 = 1.0f;\n    float _11539 = 1.0f;\n    float _11540 = 1.0f;\n    float _11541 = 0.0f;\n    float _11542 = 0.0f;\n    float3 _11543 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11544 = float3(0.0f, 0.0f, 1.0f);\n    float _11545 = 1.0f;\n    float _11546 = 1.0f;\n    bool _11547 = false;\n    float _11548 = 0.0f;\n    float3 _11549 = float3(1.0f, 0.0f, 0.0f);\n    float _11550 = 0.0f;\n    float _11551 = 0.0f;\n    float3 _11552 = 1.0f.xxx;\n    float _11553 = 0.0f;\n    float _5209 = clamp(s.specular, 0.0f, 1.0f);\n    float _5213 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5218 = (_5209 != 1.0f) || (_5213 != 1.5f);\n    bool _5227;\n    if (!_5218)\n    {\n        _5227 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5227 = _5218;\n    }\n    if (_5227)\n    {\n        float _5235 = (_5213 - 1.0f) / (_5213 + 1.0f);\n        f0 = lerp(min((_5235 * _5235).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5209, s.albedo, metallic.xxx);\n        _11527 = lerp(_5209, 1.0f, metallic);\n        _11526 = true;\n    }\n    float _5262 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5262 > 0.0f)\n    {\n        float _5270 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11530 = _5262;\n        _11531 = _5270;\n        float _5277 = _5270 * _5270;\n        _11532 = _5277;\n        _11533 = _5277 * _5277;\n        float _5289 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11535 = _5289;\n        _11528 = 1.0f - (_5262 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5289, 0.0f, 1.0f), 5.0f))));\n        _11526 = true;\n    }\n    float3 _5308 = max(s.sheen_color, 0.0f.xxx);\n    float _5317 = max(_5308.x, max(_5308.y, _5308.z));\n    if (_5317 > 0.0f)\n    {\n        float _5325 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11536 = true;\n        _11537 = _5308;\n        _11538 = _5325;\n        _11539 = _5325 * _5325;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5325;\n        float _5342 = fa_sheen_albedo(param, param_1);\n        _11541 = _5342;\n        _11540 = 1.0f - min(_5317 * _5342, 1.0f);\n        _11526 = true;\n    }\n    _11529 = _11528 * _11540;\n    float _5361 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5361 != 0.0f)\n    {\n        float3 _5376 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5376;\n        if (dot(_5376, _5376) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5388 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5388.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5388.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5388.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5392 = t;\n        float3 _5393 = normalize(_5392);\n        t = _5393;\n        float3 _5418 = normalize((_5393 * cos(s.anisotropy_rotation)) + ((cross(n, _5393) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11543 = _5418;\n        _11544 = cross(n, _5418);\n        float _5428 = roughness * roughness;\n        float _5434 = lerp(_5428, 1.0f, _5361 * _5361);\n        bool _5436 = _5361 > 0.0f;\n        _11545 = _5436 ? _5434 : _5428;\n        _11546 = _5436 ? _5428 : _5434;\n        _11542 = _5361;\n        _11526 = true;\n    }\n    float _5453 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5453 > 0.0f)\n    {\n        float3 _5468 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5468;\n        if (dot(_5468, _5468) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5479 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5479.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5479.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5479.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5483 = t_1;\n        float3 _5484 = normalize(_5483);\n        t_1 = _5484;\n        float3 _5493 = cross(n, _5484) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11549 = normalize((t_1 * s.hair_flow.x) + (_5493 * s.hair_flow.y));\n        }\n        else\n        {\n            _11549 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5493 * sin(s.anisotropy_rotation)));\n        }\n        _11547 = true;\n        _11548 = _5453;\n        _11550 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11551 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11552 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11553 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5453;\n        _11526 = true;\n    }\n    FaLayers _11582 = { _11526, _11527, _11528, _11529, _11530, _11531, _11532, _11533, i.world_normal, _11535, _11536, _11537, _11538, _11539, _11540, _11541, _11542, _11543, _11544, _11545, _11546, _11547, _11548, _11549, _11550, _11551, _11552, _11553 };\n    return _11582;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4264_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4264_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_725_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4205 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4205;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_725_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _4861 = (1.0f - _725_fa_rpa_tile.w) - _725_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _4866 = _725_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_4861 > 0.0005000000237487256526947021484375f)\n    {\n        if (_4866)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _725_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4861;\n            }\n        }\n        else\n        {\n            amb = _725_fa_ambient.xyz * _4861;\n        }\n    }\n    bool _4917 = _725_fa_rpa_tile.w > 0.0f;\n    if (_4917)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _725_fa_rpa_tile.xy;\n            float param_4 = _725_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _725_fa_rpa_tile.w);\n        }\n    }\n    bool _4948 = _725_fa_rpb_tile.w > 0.0f;\n    if (_4948)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _725_fa_rpb_tile.xy;\n            float param_7 = _725_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _725_fa_rpb_tile.w);\n        }\n    }\n    if ((_4866 || _4917) || _4948)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4225 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4228 = _4225.x;\n    float _4230 = _4225.z;\n    float2 e = float2(_4228, _4230);\n    if (_4225.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4230)) * ((_4228 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4228)) * ((_4230 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9461 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9466 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9471 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9476 = fa_light_texel(param_3);\n    bool _9479 = _9476.z < 0.5f;\n    bool _9487;\n    if (!_9479)\n    {\n        _9487 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9487 = _9479;\n    }\n    if (_9487)\n    {\n        return 0.0f.xxx;\n    }\n    float _9494 = max(_9461.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9497 = _9466.xyz;\n    float3 _9501 = _9461.xyz;\n    float3 _9505 = (fa_world_pos - _9501) / _9494.xxx;\n    float3 _9514 = min(_9505 + 0.5f.xxx, (_9497 - 0.5f.xxx) - _9505);\n    float _9523 = min(_9514.x, min(_9514.y, _9514.z));\n    if (!(_9523 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9538 = _9497 - 1.0f.xxx;\n    float3 _9539 = clamp(_9505, 0.0f.xxx, _9538);\n    float3 _9547 = min(floor(_9539), max(_9497 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9551 = _9539 - _9547;\n    float3 _9562 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9494));\n    int _9567 = int(_9471.y + 0.5f);\n    float _9572 = 0.3257350027561187744140625f * n.y;\n    float _9576 = 0.3257350027561187744140625f * n.z;\n    float _9580 = 0.3257350027561187744140625f * n.x;\n    float _9587 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9594 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9603 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9610 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9623 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9630 = 8 + int(_9476.w);\n    float _9657;\n    float _9670;\n    float _9684;\n    for (int k = 0; k < _9630; k++)\n    {\n        float _9643 = float(k & 1);\n        float _9647 = float((k >> 1) & 1);\n        float _9651 = float((k >> 2) & 1);\n        if (_9643 > 0.5f)\n        {\n            _9657 = _9551.x;\n        }\n        else\n        {\n            _9657 = 1.0f - _9551.x;\n        }\n        if (_9647 > 0.5f)\n        {\n            _9670 = _9551.y;\n        }\n        else\n        {\n            _9670 = 1.0f - _9551.y;\n        }\n        if (_9651 > 0.5f)\n        {\n            _9684 = _9551.z;\n        }\n        else\n        {\n            _9684 = 1.0f - _9551.z;\n        }\n        float _9694 = (_9657 * _9670) * _9684;\n        if (!(_9694 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9707 = min(_9547 + float3(_9643, _9647, _9651), _9538);\n        int _9727 = int(((_9471.x + _9707.x) + (_9466.x * (_9707.y + (_9466.y * _9707.z)))) + 0.5f);\n        float2 _9742 = float2(float(_9727 % _9567) * 10.0f, 1024.0f + (float(_9727 / _9567) * 11.0f));\n        float2 param_4 = _9742 + float2(9.5f, 10.5f);\n        float4 _9750 = fa_gi_fetch(param_4);\n        bool _9753 = _9750.y < 0.5f;\n        bool _9762;\n        if (!_9753)\n        {\n            _9762 = _9750.x > _9476.y;\n        }\n        else\n        {\n            _9762 = _9753;\n        }\n        if (_9762)\n        {\n            continue;\n        }\n        float3 _9774 = _9562 - (_9501 + (_9707 * _9494));\n        float _9777 = length(_9774);\n        float3 _9783 = _9774 / max(_9777, 9.9999997473787516355514526367188e-05f).xxx;\n        float _9793 = max(9.9999997473787516355514526367188e-05f, (dot(-_9783, n) + 1.0f) * 0.5f);\n        float w = _9694 * (_9793 * _9793);\n        float3 param_5 = _9783;\n        float2 param_6 = (_9742 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _9812 = fa_gi_fetch(param_6);\n        float _9819 = _9777 / max(_9471.z, 9.9999997473787516355514526367188e-05f);\n        float _9822 = _9812.x;\n        if (_9819 > _9822)\n        {\n            float _9835 = max(_9812.y - (_9822 * _9822), 0.0f);\n            float _9840 = _9819 - _9822;\n            float _9849 = _9835 / max(_9835 + (_9840 * _9840), 9.9999999600419720025001879548654e-13f);\n            w *= ((_9849 * _9849) * _9849);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _9742 + float2(0.5f, 10.5f);\n        float2 param_8 = _9742 + float2(1.5f, 10.5f);\n        float2 param_9 = _9742 + float2(2.5f, 10.5f);\n        float2 param_10 = _9742 + float2(3.5f, 10.5f);\n        float2 param_11 = _9742 + float2(4.5f, 10.5f);\n        float2 param_12 = _9742 + float2(5.5f, 10.5f);\n        float2 param_13 = _9742 + float2(6.5f, 10.5f);\n        float2 param_14 = _9742 + float2(7.5f, 10.5f);\n        float2 param_15 = _9742 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9572)) + (fa_gi_fetch(param_9).xyz * _9576)) + (fa_gi_fetch(param_10).xyz * _9580)) + (fa_gi_fetch(param_11).xyz * _9587)) + (fa_gi_fetch(param_12).xyz * _9594)) + (fa_gi_fetch(param_13).xyz * _9603)) + (fa_gi_fetch(param_14).xyz * _9610)) + (fa_gi_fetch(param_15).xyz * _9623)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9523 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _9973;\n    if (_725_fa_gi.z > 0.5f)\n    {\n        _9973 = _9476.x;\n    }\n    else\n    {\n        _9973 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9471.w * _9973);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _9994 = _725_fa_stereo_px.x > 0.0f;\n    bool _10002;\n    if (_9994)\n    {\n        _10002 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _10002 = _9994;\n    }\n    float4 _10003;\n    if (_10002)\n    {\n        _10003 = _725_fa_camera_pos_r;\n    }\n    else\n    {\n        _10003 = _725_fa_camera_pos;\n    }\n    float3 _10015 = normalize(_10003.xyz - fa_world_pos);\n    int _10020 = int(_725_fa_gi.x + 0.5f);\n    int _10025 = int(_725_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10025) && (k < 8); k++)\n    {\n        int param = _10020 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10015;\n        float3 _10050 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10055 = param_3 * left;\n        acc += (_10050 * _10055);\n        left -= _10055;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_725_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10084 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10084;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_725_fa_gi_px.x > 0.5f)\n    {\n        float4 _10126 = float4(fa_world_pos, 1.0f);\n        float2 _10145 = float2(dot(_725_fa_ct_vpx, _10126), dot(_725_fa_ct_vpy, _10126)) / max(dot(_725_fa_ct_vpw, _10126), 9.9999997473787516355514526367188e-05f).xx;\n        float _10154;\n        if (_725_fa_ct_a.y > 0.5f)\n        {\n            _10154 = (_10145.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10154 = 0.5f - (_10145.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10145.x * 0.5f) + 0.5f, _10154) * _725_fa_ct_a.zw), int2(0, 0), int2(_725_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_725_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _725_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_725_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_725_fa_cl_info.x) + int(_725_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_725_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7041;\n    if (fa_lm.z > 0.5f)\n    {\n        _7041 = 0.0f;\n    }\n    else\n    {\n        _7041 = 1.0f - clamp(_725_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7052 = _7041 < 1.0f;\n    bool _7058;\n    if (_7052)\n    {\n        int param = li;\n        _7058 = fa_light_baked(param);\n    }\n    else\n    {\n        _7058 = _7052;\n    }\n    return _7058 ? _7041 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7277 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7283;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7283 = normalize(_7277);\n    }\n    else\n    {\n        _7283 = normalize(_7277 - world_pos);\n    }\n    float3 _7298;\n    if (dot(gn, _7283) < 0.0f)\n    {\n        _7298 = -gn;\n    }\n    else\n    {\n        _7298 = gn;\n    }\n    return _7298;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _793_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _793_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _911 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _924 = (c - (ru * hx)) - p;\n        float3 _930 = ru * (2.0f * hx);\n        float _936 = max(dot(_930, _930), 9.9999999392252902907785028219223e-09f);\n        float _940 = dot(_924, _930);\n        float t = clamp((-_940) / _936, 0.0f, 1.0f);\n        if (_911)\n        {\n            float _955 = dot(r, _930);\n            float _961 = _936 - (_955 * _955);\n            if (abs(_961) > (9.9999997473787516355514526367188e-06f * _936))\n            {\n                t = clamp(((dot(r, _924) * _955) - _940) / _961, 0.0f, 1.0f);\n            }\n        }\n        return (p + _924) + (_930 * t);\n    }\n    float3 q = p;\n    float _993 = dot(r, axis);\n    bool _1001;\n    if (_911)\n    {\n        _1001 = abs(_993) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1001 = _911;\n    }\n    if (_1001)\n    {\n        float _1011 = dot(c - p, axis) / _993;\n        if (_1011 > 0.0f)\n        {\n            q = p + (r * _1011);\n        }\n    }\n    float3 _1024 = q - c;\n    float2 xy = float2(dot(_1024, ru), dot(_1024, uu));\n    if (shape > 0.5f)\n    {\n        float _1039 = length(xy);\n        if (_1039 > hx)\n        {\n            xy *= (hx / _1039);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _702;\n        if (_679 >= _675.z)\n        {\n            _702 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _702 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _689 = _702;\n    }\n    return _689;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _831 = dot(d, right);\n    float _835 = dot(d, up);\n    float _846;\n    if (((_831 * _831) + (_835 * _835)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _846 = atan2(_835, _831) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _846 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_846 - floor(_846)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1077 = fa_light_base(param);\n    bool _1081 = _725_fa_ambient.w > 4.5f;\n    int param_1 = _1077;\n    float4 _1085 = fa_light_texel(param_1);\n    int param_2 = _1077 + 1;\n    float4 _1090 = fa_light_texel(param_2);\n    float _1093 = _1090.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1103 = _1081 && (_1093 > 2.5f);\n    fa_light_is_area = _1103;\n    bool _1105 = _1093 < 0.5f;\n    float3 l;\n    if (_1105)\n    {\n        l = normalize(_1085.xyz);\n        if (_1081)\n        {\n            int param_3 = _1077 + 6;\n            float4 _1119 = fa_light_texel(param_3);\n            if (_1119.z > 0.5f)\n            {\n                int param_4 = _1077 + 4;\n                float4 _1129 = fa_light_texel(param_4);\n                int param_5 = _1077 + 5;\n                float4 _1134 = fa_light_texel(param_5);\n                float2 param_6 = _1119.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1129.xyz) * _1129.w, (-dot(world_pos, _1134.xyz)) * _1134.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1164 = _1085.xyz;\n        float3 _1166 = _1164 - world_pos;\n        float3 to_light = _1166;\n        float _1169 = length(_1166);\n        float reach = _1169;\n        bool front = true;\n        if (_1103)\n        {\n            int param_8 = _1077 + 7;\n            reach = max(_1169 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1077 + 4;\n            float4 _1193 = fa_light_texel(param_9);\n            int param_10 = _1077 + 5;\n            float4 _1198 = fa_light_texel(param_10);\n            int param_11 = _1077 + 6;\n            float4 _1203 = fa_light_texel(param_11);\n            float _1204 = _1203.w;\n            int param_12 = _1077 + 2;\n            float3 _1211 = normalize(fa_light_texel(param_12).xyz);\n            bool _1213 = _1204 > 1.5f;\n            bool _1221;\n            if (!_1213)\n            {\n                _1221 = dot(_1211, to_light) < 0.0f;\n            }\n            else\n            {\n                _1221 = _1213;\n            }\n            front = _1221;\n            float3 r = 0.0f.xxx;\n            bool _1228 = _725_fa_stereo_px.x > 0.0f;\n            bool _1239;\n            if (_1228)\n            {\n                _1239 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n            }\n            else\n            {\n                _1239 = _1228;\n            }\n            float4 _1240;\n            if (_1239)\n            {\n                _1240 = _725_fa_camera_pos_r;\n            }\n            else\n            {\n                _1240 = _725_fa_camera_pos;\n            }\n            float3 _1253 = _1240.xyz - world_pos;\n            bool _1257 = dot(n, n) > 0.5f;\n            bool _1265;\n            if (_1257)\n            {\n                _1265 = dot(_1253, _1253) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1265 = _1257;\n            }\n            if (_1265)\n            {\n                r = reflect(-normalize(_1253), normalize(n));\n            }\n            float3 param_13 = _1164;\n            float3 param_14 = _1211;\n            float3 param_15 = _1193.xyz;\n            float3 param_16 = _1198.xyz;\n            float param_17 = _1193.w;\n            float param_18 = _1198.w;\n            float param_19 = _1204;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1301 = length(to_light);\n        dist = _1301;\n        l = to_light / max(_1301, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1315 = reach / max(_1085.w, 0.001000000047497451305389404296875f);\n        float _1321 = clamp(1.0f - (_1315 * _1315), 0.0f, 1.0f);\n        float _1323;\n        if (front)\n        {\n            _1323 = _1321 * _1321;\n        }\n        else\n        {\n            _1323 = 0.0f;\n        }\n        atten = _1323;\n        bool _1334 = _1093 < 2.5f;\n        if ((_1093 > 1.5f) && _1334)\n        {\n            int param_22 = _1077 + 2;\n            float4 _1342 = fa_light_texel(param_22);\n            float _1352 = _1342.w;\n            int param_23 = _1077 + 3;\n            float4 _1357 = fa_light_texel(param_23);\n            float _1358 = _1357.x;\n            float cos_inner = _1358;\n            if (_1358 > 1.5f)\n            {\n                cos_inner = lerp(_1352, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1352, cos_inner, dot(-l, normalize(_1342.xyz)));\n        }\n        if (_1081 && (_1093 < 1.5f))\n        {\n            int param_24 = _1077 + 6;\n            float4 _1382 = fa_light_texel(param_24);\n            if (_1382.z > 0.5f)\n            {\n                float3 _1390 = -to_light;\n                int param_25 = _1077 + 4;\n                int param_26 = _1077 + 5;\n                float3 _1404 = fa_light_texel(param_25).xyz;\n                float3 _1408 = fa_light_texel(param_26).xyz;\n                float3 _1417 = float3(dot(_1390, _1404), dot(_1390, _1408), dot(_1390, cross(_1404, _1408)));\n                float3 param_27 = _1417;\n                int _1421 = fa_cube_face(param_27);\n                int param_28 = _1421;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1448 = float2(dot(_1417, cross(param_29, param_30)), dot(_1417, param_30)) / max(dot(_1417, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1452 = _1421 / 3;\n                float2 param_31 = _1382.xy + (float2(float(_1421 - (_1452 * 3)), float(_1452)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1448.x), 0.5f - (0.5f * _1448.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1077 + 7;\n            float4 _1482 = fa_light_texel(param_33);\n            if (_1482.z > 0.5f)\n            {\n                int param_34 = _1077 + 2;\n                int param_35 = _1077 + 4;\n                int param_36 = _1077 + 5;\n                float2 param_37 = _1482.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1081 && _1334)\n            {\n                int param_42 = _1077 + 6;\n                float4 _1529 = fa_light_texel(param_42);\n                int param_43 = _1077 + 7;\n                float4 _1534 = fa_light_texel(param_43);\n                bool _1537 = _1529.z > 0.5f;\n                bool _1544;\n                if (!_1537)\n                {\n                    _1544 = _1534.z > 0.5f;\n                }\n                else\n                {\n                    _1544 = _1537;\n                }\n                if (_1544)\n                {\n                    int param_44 = _1077 + 2;\n                    float4 _1551 = fa_light_texel(param_44);\n                    float3 _1555 = normalize(_1551.xyz);\n                    int param_45 = _1077 + 4;\n                    float4 _1560 = fa_light_texel(param_45);\n                    int param_46 = _1077 + 5;\n                    float4 _1565 = fa_light_texel(param_46);\n                    if (_1537)\n                    {\n                        float3 _1573 = -to_light;\n                        float _1580 = _1551.w;\n                        float _1596 = 0.5f / max(dot(_1573, _1555) * (sqrt(max(1.0f - (_1580 * _1580), 0.0f)) / max(_1580, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1529.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1573, _1560.xyz) * _1596), 0.5f - (dot(_1573, _1565.xyz) * _1596));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1534.z > 0.5f)\n                    {\n                        float2 param_49 = _1534.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1555;\n                        float3 param_52 = _1560.xyz;\n                        float3 param_53 = _1565.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11514 = _1090.xyz * atten;\n    if (_1081)\n    {\n        _11514 *= fa_light_tint;\n    }\n    int _1665;\n    if (_1105)\n    {\n        _1665 = 0;\n    }\n    else\n    {\n        _1665 = ((_1093 > 1.5f) && (_1093 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11525 = { l, _11514, atten, 1.0f, dist, _1665 };\n    return _11525;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2409;\n    if (i == 0)\n    {\n        _2409 = _2419_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2425;\n        if (i == 1)\n        {\n            _2425 = _2419_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2433;\n            if (i == 2)\n            {\n                _2433 = _2419_fa_shadow_split.z;\n            }\n            else\n            {\n                _2433 = _2419_fa_shadow_split.w;\n            }\n            _2425 = _2433;\n        }\n        _2409 = _2425;\n    }\n    return _2409;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2466 = fa_shadow_depth(param, param_1);\n    float _2470;\n    if (conv.x < 0.5f)\n    {\n        _2470 = _2466;\n    }\n    else\n    {\n        _2470 = (conv.y * conv.z) / (conv.z - (_2466 * (conv.z - conv.y)));\n    }\n    return _2470;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2370;\n    if (gl_FragCoord.x >= _725_fa_stereo_px.x)\n    {\n        _2370 = _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _2370 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2370, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2516 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2522 = float2(cos(_2516), sin(_2516));\n    float2 dir = _2522;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2531;\n        if (k < 0.0f)\n        {\n            _2531 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2531 = k;\n        }\n        float _2550 = clamp((_2531 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2569 = sqrt((float(i) + 0.5f) * 0.0625f) * _2550;\n            float2 param_3 = uv + (dir * (_2419_fa_shadow_bias.zw * _2569));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2583 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2583 < (zr - (_2569 * plane)))\n            {\n                sum += _2583;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2611 = sum / cnt;\n        float _2621;\n        if (k < 0.0f)\n        {\n            _2621 = (-k) / max(_2611, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2621 = k;\n        }\n        radius = clamp(((max(zr - _2611, 0.0f) * unit) * _2621) / texel_m, 1.5f, 16.0f);\n        dir = _2522;\n    }\n    float lit = 0.0f;\n    int _2647 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2647; i_1++)\n    {\n        float _2666 = sqrt((float(i_1) + 0.5f) / float(_2647)) * radius;\n        float2 param_7 = uv + (dir * (_2419_fa_shadow_bias.zw * _2666));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2666 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2647);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2712 = max(_2419_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2717 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2723 = sqrt(1.0f - (_2717 * _2717));\n    float _2731 = min(_2723 / max(_2717, 0.20000000298023223876953125f), 4.0f);\n    float _2736;\n    if (_2419_fa_shadow_bias.y > 0.0f)\n    {\n        _2736 = _2419_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2736 = 1.5f * _2419_fa_shadow_info[ci].x;\n    }\n    float4 _2761 = mul(float4(world + (n * (_2736 * _2723)), 1.0f), _2419_fa_shadow_mat[ci]);\n    float _2768 = _2761.x;\n    bool _2771 = _2768 < _2419_fa_shadow_rect[ci].x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > _2419_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2761.y < _2419_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2761.y > _2419_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    bool _2805;\n    if (!_2798)\n    {\n        _2805 = _2761.z > 1.0f;\n    }\n    else\n    {\n        _2805 = _2798;\n    }\n    if (_2805)\n    {\n        return -1.0f;\n    }\n    float _2813;\n    if (_2419_fa_shadow_bias.x > 0.0f)\n    {\n        _2813 = _2419_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2813 = 1.5f * _2419_fa_shadow_info[ci].x;\n    }\n    float2 param = _2761.xy;\n    float4 param_1 = _2419_fa_shadow_rect[ci];\n    float param_2 = _2761.z - ((_2813 * (1.0f + (0.5f * _2731))) / _2712);\n    float param_3 = _2419_fa_shadow_info[ci].x;\n    float param_4 = _2712;\n    float param_5 = _2712 * 0.25f;\n    float param_6 = ((_2419_fa_shadow_info[ci].x * min(_2731, 3.0f)) * 0.5f) / _2712;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2419_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2419_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_725_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3191 = int(_2419_fa_shadow_cfg.x + 0.5f);\n    if (_3191 < 1)\n    {\n        return 1.0f;\n    }\n    float _3206 = dot(world - _2419_fa_shadow_eye.xyz, _2419_fa_shadow_fwd.xyz);\n    int param = _3191 - 1;\n    if (_3206 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3218 = _3191 > 1;\n    bool _3225;\n    if (_3218)\n    {\n        _3225 = _3206 > _2419_fa_shadow_split.x;\n    }\n    else\n    {\n        _3225 = _3218;\n    }\n    if (_3225)\n    {\n        ci = 1;\n    }\n    bool _3229 = _3191 > 2;\n    bool _3236;\n    if (_3229)\n    {\n        _3236 = _3206 > _2419_fa_shadow_split.y;\n    }\n    else\n    {\n        _3236 = _3229;\n    }\n    if (_3236)\n    {\n        ci = 2;\n    }\n    bool _3240 = _3191 > 3;\n    bool _3247;\n    if (_3240)\n    {\n        _3247 = _3206 > _2419_fa_shadow_split.z;\n    }\n    else\n    {\n        _3247 = _3240;\n    }\n    if (_3247)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3258 = min(_3191, 4);\n    float _3299;\n    for (int c = ci; c < _3258; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3278 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3278;\n            break;\n        }\n        if (_3278 < 0.0f)\n        {\n            continue;\n        }\n        s = _3278;\n        ci = c;\n        if (_2419_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3299 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3299 = _2419_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3318 = _2419_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3299, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3206 - (fa_shadow_split_at(param_7) - _3318)) / _3318, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3350;\n        if ((ci + 1) < _3191)\n        {\n            _3350 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3350 = 1.0f;\n        }\n        s = lerp(s, _3350, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    bool tinted = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3477 = _725_fa_ct_b.y > 0.5f;\n    bool _3483;\n    if (_3477)\n    {\n        _3483 = _725_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3483 = _3477;\n    }\n    if (_3483)\n    {\n        float _3497 = dot(_725_fa_ct_fwd.xyz, fa_world_pos) + _725_fa_ct_fwd.w;\n        float4 _3505 = float4(fa_world_pos, 1.0f);\n        float _3511 = dot(_725_fa_ct_vpw, _3505);\n        if (_3511 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3530 = float2(dot(_725_fa_ct_vpx, _3505), dot(_725_fa_ct_vpy, _3505)) / _3511.xx;\n            float _3535 = (_3530.x * 0.5f) + 0.5f;\n            float _3539;\n            if (_725_fa_ct_a.y > 0.5f)\n            {\n                _3539 = (_3530.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3539 = 0.5f - (_3530.y * 0.5f);\n            }\n            bool _3555 = _3535 >= 0.0f;\n            bool _3561;\n            if (_3555)\n            {\n                _3561 = _3535 < 1.0f;\n            }\n            else\n            {\n                _3561 = _3555;\n            }\n            bool _3567;\n            if (_3561)\n            {\n                _3567 = _3539 >= 0.0f;\n            }\n            else\n            {\n                _3567 = _3561;\n            }\n            bool _3573;\n            if (_3567)\n            {\n                _3573 = _3539 < 1.0f;\n            }\n            else\n            {\n                _3573 = _3567;\n            }\n            if (_3573)\n            {\n                int2 _3589 = clamp(int2(float2(_3535, _3539) * _725_fa_ct_a.zw), int2(0, 0), int2(_725_fa_ct_a.zw) - int2(1, 1));\n                float4 _3597 = fa_screen_tex.Load(int3(_3589, 0));\n                bool _3600 = _3597.w > 0.5f;\n                bool _3616;\n                if (_3600)\n                {\n                    _3616 = abs(_3497 - _3597.x) <= (((0.00200000009499490261077880859375f * _3497) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3616 = _3600;\n                }\n                if (_3616)\n                {\n                    rt_hit = true;\n                    rt_vis = _3597.y;\n                    if (_725_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _3636 = fa_screen_tex.Load(int3(_3589 + int2(int(_725_fa_ct_a.z), 0), 0));\n                        float _3637 = _3636.x;\n                        if (_3637 < 16777214.0f)\n                        {\n                            tinted = true;\n                            float param = _3637;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3653 = (_725_fa_ct_b.z > 0.5f) && (!tinted);\n    if ((!rt_hit) || _3653)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3671;\n        if (_3653)\n        {\n            _3671 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3671 = rt_vis;\n        }\n        return _3671;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _3689 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3696 = fa_screen_tex.Load(int3(_3689, 0));\n    bool _3699 = _3696.w > 0.5f;\n    bool _3709;\n    if (_3699)\n    {\n        _3709 = abs(d - _3696.x) <= tol;\n    }\n    else\n    {\n        _3709 = _3699;\n    }\n    if (_3709)\n    {\n        best = min(best, mod(floor(_3696.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _3689;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2871 = _725_fa_pbr.z < 0.5f;\n    bool _2878;\n    if (!_2871)\n    {\n        _2878 = _2419_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2878 = _2871;\n    }\n    if (_2878)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2891 = fa_light_texel(param);\n    float _2892 = _2891.x;\n    if (_2892 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2901 = int(_2892 + 0.5f);\n    int param_1 = _2901;\n    float4 _2905 = fa_light_texel(param_1);\n    int param_2 = _2901 + 1;\n    float4 _2910 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2913 = _2905.y;\n    if (_2913 > 0.0f)\n    {\n        float _2930 = 1.0f - smoothstep(0.75f * _2913, _2913, length(world - _2419_fa_shadow_eye.xyz));\n        fade = _2930;\n        if (_2930 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2905.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2954 = (_2901 + 2) + (face * 6);\n    int param_4 = _2954;\n    int param_5 = _2954 + 1;\n    int param_6 = _2954 + 3;\n    float4 _2968 = fa_light_texel(param_6);\n    int param_7 = _2954 + 4;\n    float4 _2973 = fa_light_texel(param_7);\n    int param_8 = _2954 + 5;\n    float4 _2978 = fa_light_texel(param_8);\n    float _2990 = _2978.x * max(dot(_2968, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _2995 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3018 = clamp(dot(n, _2968.xyz), -1.0f, 1.0f);\n    float _3037 = min(sqrt(1.0f - (_3018 * _3018)) / max(abs(dot(n, world - lpos)) / max(dot(_2968, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3040 = _2910.y;\n    float _3042;\n    if (_3040 > 0.0f)\n    {\n        _3042 = _3040;\n    }\n    else\n    {\n        _3042 = 1.5f * _2990;\n    }\n    float4 _3062 = float4(world + (n * (_3042 * sqrt(1.0f - (_2995 * _2995)))), 1.0f);\n    float _3066 = dot(_2968, _3062);\n    float _3069 = _2978.y;\n    if (_3066 < _3069)\n    {\n        return 1.0f;\n    }\n    float2 _3084 = float2(dot(fa_light_texel(param_4), _3062), dot(fa_light_texel(param_5), _3062)) / _3066.xx;\n    float _3086 = _3084.x;\n    bool _3089 = _3086 < _2973.x;\n    bool _3098;\n    if (!_3089)\n    {\n        _3098 = _3086 > _2973.z;\n    }\n    else\n    {\n        _3098 = _3089;\n    }\n    bool _3107;\n    if (!_3098)\n    {\n        _3107 = _3084.y < _2973.y;\n    }\n    else\n    {\n        _3107 = _3098;\n    }\n    bool _3116;\n    if (!_3107)\n    {\n        _3116 = _3084.y > _2973.w;\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        return 1.0f;\n    }\n    float _3122 = _2910.x;\n    float _3124;\n    if (_3122 > 0.0f)\n    {\n        _3124 = _3122;\n    }\n    else\n    {\n        _3124 = 1.5f * _2990;\n    }\n    float2 param_9 = _3084;\n    float4 param_10 = _2973;\n    float param_11 = _3066 - (_3124 * (1.0f + (0.5f * _3037)));\n    float param_12 = _2990;\n    float param_13 = 1.0f;\n    float param_14 = _2978.z * 0.25f;\n    float param_15 = (_2990 * min(_3037, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3069, _2978.z);\n    int param_17 = int(_2905.z + 0.5f);\n    float param_18 = _2905.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool tinted = false;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3730 = _725_fa_ct_b.w > 0.5f;\n    bool _3736;\n    if (_3730)\n    {\n        _3736 = _725_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3736 = _3730;\n    }\n    bool _3742;\n    if (_3736)\n    {\n        _3742 = _2419_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _3742 = _3736;\n    }\n    if (_3742)\n    {\n        int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _3754 = fa_light_texel(param);\n        float _3755 = _3754.z;\n        if (_3755 > 0.5f)\n        {\n            traced = true;\n            float _3768 = dot(_725_fa_ct_fwd.xyz, world) + _725_fa_ct_fwd.w;\n            float _3773 = fa_rt_slope;\n            float _3774 = ((0.00200000009499490261077880859375f * _3768) + 0.00999999977648258209228515625f) + _3773;\n            float4 _3780 = float4(world, 1.0f);\n            float _3785 = dot(_725_fa_ct_vpw, _3780);\n            if (_3785 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _3802 = float2(dot(_725_fa_ct_vpx, _3780), dot(_725_fa_ct_vpy, _3780)) / _3785.xx;\n                float _3807 = (_3802.x * 0.5f) + 0.5f;\n                float _3811;\n                if (_725_fa_ct_a.y > 0.5f)\n                {\n                    _3811 = (_3802.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _3811 = 0.5f - (_3802.y * 0.5f);\n                }\n                bool _3827 = _3807 >= 0.0f;\n                bool _3833;\n                if (_3827)\n                {\n                    _3833 = _3807 < 1.0f;\n                }\n                else\n                {\n                    _3833 = _3827;\n                }\n                bool _3839;\n                if (_3833)\n                {\n                    _3839 = _3811 >= 0.0f;\n                }\n                else\n                {\n                    _3839 = _3833;\n                }\n                bool _3845;\n                if (_3839)\n                {\n                    _3845 = _3811 < 1.0f;\n                }\n                else\n                {\n                    _3845 = _3839;\n                }\n                if (_3845)\n                {\n                    int2 _3852 = int2(_725_fa_ct_a.zw);\n                    int2 _3863 = clamp(int2(float2(_3807, _3811) * _725_fa_ct_a.zw), int2(0, 0), _3852 - int2(1, 1));\n                    bool _3866 = _3755 < 1.5f;\n                    float _3867;\n                    if (_3866)\n                    {\n                        _3867 = 1.0f;\n                    }\n                    else\n                    {\n                        _3867 = (_3755 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _3881 = fa_screen_tex.Load(int3(_3863, 0));\n                    bool _3884 = _3881.w > 0.5f;\n                    bool _3894;\n                    if (_3884)\n                    {\n                        _3894 = abs(_3768 - _3881.x) <= _3774;\n                    }\n                    else\n                    {\n                        _3894 = _3884;\n                    }\n                    if (_3894)\n                    {\n                        best = mod(floor(_3881.z / _3867), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _3863;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3863 + int2(-1, -1);\n                        int2 param_2 = _3852;\n                        float param_3 = _3768;\n                        float param_4 = _3774;\n                        float param_5 = _3867;\n                        float param_6 = best;\n                        float _3921 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3921;\n                        int2 param_7 = _3863 + int2(0, -1);\n                        int2 param_8 = _3852;\n                        float param_9 = _3768;\n                        float param_10 = _3774;\n                        float param_11 = _3867;\n                        float param_12 = _3921;\n                        float _3936 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3936;\n                        int2 param_13 = _3863 + int2(1, -1);\n                        int2 param_14 = _3852;\n                        float param_15 = _3768;\n                        float param_16 = _3774;\n                        float param_17 = _3867;\n                        float param_18 = _3936;\n                        float _3951 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3951;\n                        int2 param_19 = _3863 + int2(-1, 0);\n                        int2 param_20 = _3852;\n                        float param_21 = _3768;\n                        float param_22 = _3774;\n                        float param_23 = _3867;\n                        float param_24 = _3951;\n                        float _3966 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3966;\n                        int2 param_25 = _3863 + int2(1, 0);\n                        int2 param_26 = _3852;\n                        float param_27 = _3768;\n                        float param_28 = _3774;\n                        float param_29 = _3867;\n                        float param_30 = _3966;\n                        float _3981 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3981;\n                        int2 param_31 = _3863 + int2(-1, 1);\n                        int2 param_32 = _3852;\n                        float param_33 = _3768;\n                        float param_34 = _3774;\n                        float param_35 = _3867;\n                        float param_36 = _3981;\n                        float _3996 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3996;\n                        int2 param_37 = _3863 + int2(0, 1);\n                        int2 param_38 = _3852;\n                        float param_39 = _3768;\n                        float param_40 = _3774;\n                        float param_41 = _3867;\n                        float param_42 = _3996;\n                        float _4011 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4011;\n                        int2 param_43 = _3863 + int2(1, 1);\n                        int2 param_44 = _3852;\n                        float param_45 = _3768;\n                        float param_46 = _3774;\n                        float param_47 = _3867;\n                        float param_48 = _4011;\n                        float _4026 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4026;\n                    }\n                    if ((_725_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _4045 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_3852.x, 0), 0));\n                        float _4049;\n                        if (_3866)\n                        {\n                            _4049 = _4045.y;\n                        }\n                        else\n                        {\n                            float _4057;\n                            if (_3755 < 2.5f)\n                            {\n                                _4057 = _4045.z;\n                            }\n                            else\n                            {\n                                _4057 = _4045.w;\n                            }\n                            _4049 = _4057;\n                        }\n                        if (_4049 < 16777214.0f)\n                        {\n                            tinted = true;\n                            float param_49 = _4049;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4076 = !traced;\n    bool _4086;\n    if (!_4076)\n    {\n        _4086 = (_725_fa_ct_b.z > 0.5f) && (!tinted);\n    }\n    else\n    {\n        _4086 = _4076;\n    }\n    if (_4086)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6238 = _725_fa_ct_a.x < 0.5f;\n    bool _6245;\n    if (!_6238)\n    {\n        _6245 = _2419_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6245 = _6238;\n    }\n    if (_6245)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2419_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6258 = fa_light_texel(param);\n    float _6259 = _6258.y;\n    float len = _6259;\n    if (_6259 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6269 = _725_fa_stereo_px.x > 0.0f;\n    bool _6277;\n    if (_6269)\n    {\n        _6277 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _6277 = _6269;\n    }\n    float4 _6278;\n    if (_6277)\n    {\n        _6278 = _725_fa_camera_pos_r;\n    }\n    else\n    {\n        _6278 = _725_fa_camera_pos;\n    }\n    float _6289 = length(world - _6278.xyz);\n    float _6298 = 1.0f - smoothstep(0.5f * _725_fa_ct_b.x, _725_fa_ct_b.x, _6289);\n    if (_6298 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6304 = len;\n    float _6307 = min(_6304, 0.89999997615814208984375f * dist);\n    len = _6307;\n    float _6312 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6289);\n    float _6317 = _6312 + (0.5f * _6307);\n    float3 _6323 = world + (gn * _6312);\n    float _6325 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6386;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6340 = (float(k) + _6325) * 0.083333335816860198974609375f;\n        float3 _6348 = _6323 + (l * (_6340 * len));\n        float4 _6354 = float4(_6348, 1.0f);\n        float _6359 = dot(_725_fa_ct_vpw, _6354);\n        if (_6359 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6377 = float2(dot(_725_fa_ct_vpx, _6354), dot(_725_fa_ct_vpy, _6354)) / _6359.xx;\n        float _6381 = _6377.x * 0.5f;\n        float _6382 = _6381 + 0.5f;\n        if (_725_fa_ct_a.y > 0.5f)\n        {\n            _6386 = (_6377.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6386 = 0.5f - (_6377.y * 0.5f);\n        }\n        bool _6402 = _6382 < 0.0f;\n        bool _6409;\n        if (!_6402)\n        {\n            _6409 = _6382 >= 1.0f;\n        }\n        else\n        {\n            _6409 = _6402;\n        }\n        bool _6416;\n        if (!_6409)\n        {\n            _6416 = _6386 < 0.0f;\n        }\n        else\n        {\n            _6416 = _6409;\n        }\n        bool _6423;\n        if (!_6416)\n        {\n            _6423 = _6386 >= 1.0f;\n        }\n        else\n        {\n            _6423 = _6416;\n        }\n        if (_6423)\n        {\n            break;\n        }\n        float4 _6447 = fa_screen_tex.Load(int3(clamp(int2(float2(_6382, _6386) * _725_fa_ct_a.zw), int2(0, 0), int2(_725_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6447.w < 0.5f)\n        {\n            continue;\n        }\n        float _6465 = (dot(_725_fa_ct_fwd.xyz, _6348) + _725_fa_ct_fwd.w) - _6447.x;\n        if ((_6465 > _6312) && (_6465 < _6317))\n        {\n            occ = max(occ, (1.0f - (_6340 * _6340)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6382, 0.5f - _6381), min(_6386, 1.0f - _6386))));\n        }\n    }\n    return 1.0f - (occ * _6298);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7126 = fa_baked_keep(param);\n    if (_7126 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11595 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11595;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7152 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11597 = _7152.color;\n    float _11598 = _7152.attenuation;\n    float _11599 = _7152.shadow;\n    bool _7155 = _7152.type == 0;\n    if (_7155 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7152.direction;\n        float _7166 = fa_shadow_factor(param_5, param_6);\n        _11599 = _7166;\n        _11597 = (_11597 * _7166) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7179 = _7152.type != 0;\n        bool _7185;\n        if (_7179)\n        {\n            _7185 = _11598 > 0.0f;\n        }\n        else\n        {\n            _7185 = _7179;\n        }\n        if (_7185)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7152.direction;\n            float _7204 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11599 = _7204;\n            _11597 = (_11597 * _7204) * fa_rt_tint;\n        }\n    }\n    bool _7216 = _725_fa_ct_a.x > 0.5f;\n    bool _7222;\n    if (_7216)\n    {\n        _7222 = _11598 > 0.0f;\n    }\n    else\n    {\n        _7222 = _7216;\n    }\n    if (_7222)\n    {\n        float _7229;\n        if (_7155)\n        {\n            _7229 = 1000000000.0f;\n        }\n        else\n        {\n            _7229 = _7152._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7152.direction;\n        float param_18 = _7229;\n        float _7247 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11599 *= _7247;\n        _11597 *= _7247;\n    }\n    float _7260 = _11598;\n    float _7261 = _7260 * _7126;\n    _11598 = _7261;\n    float3 _7265 = _11597;\n    float3 _7266 = _7265 * _7126;\n    _11597 = _7266;\n    LightSample _11614 = { _7152.direction, _7266, _7261, _11599, _7152._distance, _7152.type };\n    return _11614;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7337 = v - (n * dot(v, n));\n    float3 t = _7337;\n    float _7341 = dot(_7337, _7337);\n    float l2 = _7341;\n    if (_7341 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7351;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7351 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7351 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7351;\n        l2 = dot(_7351, _7351);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _7738;\n    if ((j == 0) || (j == 7))\n    {\n        _7738 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7748;\n        if ((j == 3) || (j == 4))\n        {\n            _7748 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7748 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7738 = _7748;\n    }\n    float _7769;\n    if ((j == 1) || (j == 2))\n    {\n        _7769 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _7778;\n        if ((j == 5) || (j == 6))\n        {\n            _7778 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _7778 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _7769 = _7778;\n    }\n    return (pc + (ex * _7738)) + (ey * _7769);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7386 = dot(a, a);\n    float _7390 = dot(b, b);\n    if ((_7386 < 1.0000000195414813782625560981111e-24f) || (_7390 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7404 = a * rsqrt(_7386);\n    float3 _7409 = b * rsqrt(_7390);\n    float _7413 = dot(_7404, _7409);\n    float _7416 = abs(_7413);\n    float g = (((((((((((0.0416471660137176513671875f * _7416) - 0.1924748718738555908203125f) * _7416) + 0.4179156124591827392578125f) * _7416) - 0.616057217121124267578125f) * _7416) + 0.777722418308258056640625f) * _7416) - 0.999542415142059326171875f) * _7416) + 1.570791721343994140625f;\n    if (_7413 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7413 * _7413), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7404, _7409) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7473 = a.z > 0.0f;\n    bool _7477 = b.z > 0.0f;\n    if (_7473 && _7477)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7473 != _7477)\n        {\n            float3 _7512 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7512.z = 0.0f;\n            if (_7473)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7512;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7512;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7512;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7512;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7561 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7587 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7613 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7639 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7561;\n    float3 param_1 = _7587;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7587;\n    float3 param_7 = _7613;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7613;\n    float3 param_13 = _7639;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7639;\n    float3 param_19 = _7561;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _7807 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _7825;\n    for (int k = 0; k < (2 * _7807); k++)\n    {\n        bool _7822 = k >= _7807;\n        if (_7822)\n        {\n            _7825 = k - _7807;\n        }\n        else\n        {\n            _7825 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7807 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7871 = 2 * _7825;\n            int param_4 = _7871 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7871 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7871 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _7908 = _7822.xxxx;\n        float4 param_16 = float4(_7908.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _7908.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _7908.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _7908.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7919 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7822)\n        {\n            float2 _11872 = sum;\n            _11872.y = _11872.y + _7919;\n            sum = _11872;\n        }\n        else\n        {\n            float2 _11875 = sum;\n            _11875.x = _11875.x + _7919;\n            sum = _11875;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7943 = fa_light_base(param);\n    int param_1 = _7943;\n    int param_2 = _7943 + 1;\n    int param_3 = _7943 + 2;\n    int param_4 = _7943 + 4;\n    float4 _7965 = fa_light_texel(param_4);\n    int param_5 = _7943 + 5;\n    float4 _7970 = fa_light_texel(param_5);\n    int param_6 = _7943 + 6;\n    float4 _7975 = fa_light_texel(param_6);\n    float _7976 = _7975.w;\n    float3 _7981 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7983 = _7976 < 1.5f;\n    bool _7990;\n    if (_7983)\n    {\n        _7990 = dot(normalize(fa_light_texel(param_3).xyz), _7981) >= 0.0f;\n    }\n    else\n    {\n        _7990 = _7983;\n    }\n    if (_7990)\n    {\n        return 0.0f.xxx;\n    }\n    bool _7999 = (_7976 > 0.5f) && _7983;\n    float _8003 = _7999 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8006 = _7965.xyz;\n    float _8008 = _7965.w;\n    float3 _8014 = _7970.xyz;\n    float _8016 = _7970.w;\n    float3 up = _8014 * (_8016 * _8003);\n    float _8022;\n    if (_7999)\n    {\n        _8022 = (3.1415927410125732421875f * _8008) * _8008;\n    }\n    else\n    {\n        _8022 = (4.0f * _8008) * _8016;\n    }\n    if (_7976 > 1.5f)\n    {\n        float3 _8048 = cross(_8006, -_7981);\n        float3 perp = _8048;\n        float _8052 = dot(_8048, _8048);\n        float3 _8055;\n        if (_8052 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8055 = perp * rsqrt(_8052);\n        }\n        else\n        {\n            _8055 = _8014;\n        }\n        perp = _8055;\n        up = _8055 * _8016;\n    }\n    float _8076 = max(_8022, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8086 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8086;\n    float3 param_10 = n;\n    float3 param_11 = _7981;\n    float3 param_12 = _8086;\n    float3 param_13 = n;\n    float3 param_14 = _8006 * (_8008 * _8003);\n    float3 param_15 = _8086;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8117 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8117;\n    float2 param_21 = _8117 + float2(64.0f, 0.0f);\n    float4 _8127 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7976;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8139 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8139.x) + (((f0 * _8127.x) + ((f90.xxx - f0) * _8127.y)) * _8139.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_7981, _7981)) + _8076) / _8076) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5849 = 1.0f / alpha;\n    return ((2.0f + _5849) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _5849)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _5884 = max(dot(L.nc, l), 0.0f);\n    float _5890 = max(dot(L.nc, h), 0.0f);\n    float _5899 = ((_5890 * _5890) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _5899) * _5899)) * (0.5f / max(lerp((2.0f * _5884) * L.coat_ndv, _5884 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _5884)) * _5884;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8176;\n    if (L.sheen_on)\n    {\n        _8176 = L.sheen_scale;\n    }\n    else\n    {\n        _8176 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8176);\n    float3 _8189 = normalize(l + v);\n    int param = li;\n    float3 _8200 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8209 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8189), 0.0f);\n        float param_3 = _8209;\n        float param_4 = ndv;\n        result += ((L.sheen * _8200) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8209)) * _8209) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8189;\n        float param_8 = max(dot(v, _8189), 0.0f);\n        result += (_8200 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5752 = tdh / at;\n    float _5756 = bdh / ab;\n    float _5768 = ((_5752 * _5752) + (_5756 * _5756)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _5768) * _5768);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _5952 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _5956 = max(_5952 * 0.25f, 1.0f);\n    float _5978 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5982 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _5978) * pow(sqrt(max(1.0f - (_5978 * _5978), 0.0f)), _5952)) * (_5952 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _5982) * pow(sqrt(max(1.0f - (_5982 * _5982), 0.0f)), _5956)) * (_5956 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6029 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6042 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6108 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6108) * _6108);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6042 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6029);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6042;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6042 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6029, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6029));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5014 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5017 = _5014.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5017 * _5017, exp2((-9.27999973297119140625f) * ndv)) * _5017) + _5014.y)) + _5014.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4445 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4452 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4459 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4465 = dot(bx.xyz, d);\n    float _4469 = dot(by.xyz, d);\n    float _4473 = dot(bz.xyz, d);\n    float _4479;\n    if (_4465 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4479 = (1.0f - _4445) / _4465;\n    }\n    else\n    {\n        float _4493;\n        if (_4465 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4493 = ((-1.0f) - _4445) / _4465;\n        }\n        else\n        {\n            _4493 = 1000000015047466219876688855040.0f;\n        }\n        _4479 = _4493;\n    }\n    float tx = _4479;\n    float _4510;\n    if (_4469 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4510 = (1.0f - _4452) / _4469;\n    }\n    else\n    {\n        float _4523;\n        if (_4469 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4523 = ((-1.0f) - _4452) / _4469;\n        }\n        else\n        {\n            _4523 = 1000000015047466219876688855040.0f;\n        }\n        _4510 = _4523;\n    }\n    float ty = _4510;\n    float _4539;\n    if (_4473 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4539 = (1.0f - _4459) / _4473;\n    }\n    else\n    {\n        float _4552;\n        if (_4473 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4552 = ((-1.0f) - _4459) / _4473;\n        }\n        else\n        {\n            _4552 = 1000000015047466219876688855040.0f;\n        }\n        _4539 = _4552;\n    }\n    float _4564 = tx;\n    float _4567 = (_4564 > 0.0f) ? _4564 : 1000000015047466219876688855040.0f;\n    tx = _4567;\n    float _4568 = ty;\n    float _4571 = (_4568 > 0.0f) ? _4568 : 1000000015047466219876688855040.0f;\n    ty = _4571;\n    float _4581 = min(_4567, min(_4571, (_4539 > 0.0f) ? _4539 : 1000000015047466219876688855040.0f));\n    if (_4581 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4597 = (fa_world_pos + (d * _4581)) - posw.xyz;\n    float3 _4602;\n    if (dot(_4597, _4597) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4602 = normalize(_4597);\n    }\n    else\n    {\n        _4602 = d;\n    }\n    return _4602;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4277;\n    if (lv == 0)\n    {\n        _4277 = 0.0f;\n    }\n    else\n    {\n        _4277 = res + 2.0f;\n    }\n    float _4287;\n    if (lv == 0)\n    {\n        _4287 = 0.0f;\n    }\n    else\n    {\n        _4287 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4277, _4287)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4333;\n    if (res > 64.5f)\n    {\n        _4333 = 5.0f;\n    }\n    else\n    {\n        _4333 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4348 = clamp(rough, 0.0f, 1.0f) * (_4333 - 1.0f);\n    int _4355 = int(min(floor(_4348), _4333 - 2.0f));\n    float _4360 = _4348 - float(_4355);\n    float3 param = d;\n    float2 _4364 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4355;\n    float2 param_4 = _4364;\n    float3 _4374 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4360 < 0.00200000009499490261077880859375f)\n    {\n        return _4374;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4355 + 1;\n    float2 param_8 = _4364;\n    return lerp(_4374, fa_probe_level(param_5, param_6, param_7, param_8), _4360.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4628 = (1.0f - _725_fa_rpa_tile.w) - _725_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4632 = _4628 > 0.0005000000237487256526947021484375f;\n    bool _4639;\n    if (_4632)\n    {\n        _4639 = _725_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4639 = _4632;\n    }\n    if (_4639)\n    {\n        float _4645 = rough * rough;\n        float _4676 = 0.60000002384185791015625f * _4645;\n        outc = lerp(lerp(_725_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_725_fa_env_horizon.xyz, _725_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4645)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4676, 0.0500000007450580596923828125f + _4676, d.y).xxx), ((_725_fa_env_sky.xyz + _725_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4645 * 0.60000002384185791015625f).xxx) * _4628;\n    }\n    float4 _4740;\n    float4 _4761;\n    float4 _4775;\n    float4 _4789;\n    float4 _4803;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _725_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4628;\n        bool _4730;\n        if (_4632)\n        {\n            _4730 = _725_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _4730 = _4632;\n        }\n        bool run = _4730;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4740 = _725_fa_rpa_tile;\n            }\n            else\n            {\n                _4740 = _725_fa_rpb_tile;\n            }\n            origin = _4740.xy;\n            res = _4740.z;\n            wgt = _4740.w;\n            run = _4740.w > 0.0f;\n            if (t == 1)\n            {\n                _4761 = _725_fa_rpa_pos;\n            }\n            else\n            {\n                _4761 = _725_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4775 = _725_fa_rpa_bx;\n            }\n            else\n            {\n                _4775 = _725_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4789 = _725_fa_rpa_by;\n            }\n            else\n            {\n                _4789 = _725_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4803 = _725_fa_rpa_bz;\n            }\n            else\n            {\n                _4803 = _725_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4761;\n                float4 param_2 = _4775;\n                float4 param_3 = _4789;\n                float4 param_4 = _4803;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5572 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5572, _5572) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5572), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5600;\n            if (L.aniso >= 0.0f)\n            {\n                _5600 = L.b;\n            }\n            else\n            {\n                _5600 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5600, v), _5600), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5631 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5631.x) + (L.f90.xxx * _5631.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5701 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _5701.x) + _5701.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_725_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_725_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6569 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6573 = fa_xm_origin(param_1);\n    float2 _6579 = (uv * _6569) - 0.5f.xx;\n    float2 _6582 = frac(_6579);\n    float2 _6585 = floor(_6579);\n    float2 param_2 = _6569;\n    float2 param_3 = _6573;\n    float2 param_4 = _6585;\n    float2 param_5 = _6569;\n    float2 param_6 = _6573;\n    float2 param_7 = _6585 + float2(1.0f, 0.0f);\n    float2 param_8 = _6569;\n    float2 param_9 = _6573;\n    float2 param_10 = _6585 + float2(0.0f, 1.0f);\n    float2 param_11 = _6569;\n    float2 param_12 = _6573;\n    float2 param_13 = _6585 + 1.0f.xx;\n    float3 _6627 = _6582.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6627), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6627), _6582.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6646 = max(_725_fa_tr_b.w - 1.0f, 0.0f);\n    float _6650 = clamp(lod, 0.0f, _6646);\n    int _6654 = int(floor(_6650));\n    int param = _6654;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6664 = float(_6654);\n    float _6665 = _6650 - _6664;\n    bool _6667 = _6665 > 0.001000000047497451305389404296875f;\n    bool _6674;\n    if (_6667)\n    {\n        _6674 = _6664 < _6646;\n    }\n    else\n    {\n        _6674 = _6667;\n    }\n    if (_6674)\n    {\n        int param_2 = _6654 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6665.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6700 = fa_env_brdf(param, param_1);\n    float3 _6724 = ((1.0f.xxx - clamp((f0 * _6700.x) + (f90.xxx * _6700.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _6724;\n    float _6730 = max(s.thickness, 0.0f);\n    bool _6735 = _6730 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _6735)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _6730);\n    }\n    bool _6760 = _725_fa_tr_a.w > 1.5f;\n    bool _6766;\n    if (_6760)\n    {\n        _6766 = _725_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _6766 = _6760;\n    }\n    bool _6773;\n    if (!_6766)\n    {\n        _6773 = _725_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _6773 = _6766;\n    }\n    if (_6773)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _6788 = float4(fa_world_pos, 1.0f);\n    float _6793 = dot(_725_fa_ct_vpw, _6788);\n    float2 uv0 = 0.5f.xx;\n    if (_6793 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _6811 = float2(dot(_725_fa_ct_vpx, _6788), dot(_725_fa_ct_vpy, _6788)) / _6793.xx;\n        float _6819;\n        if (_725_fa_ct_a.y > 0.5f)\n        {\n            _6819 = (_6811.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6819 = 0.5f - (_6811.y * 0.5f);\n        }\n        uv0 = float2((_6811.x * 0.5f) + 0.5f, _6819);\n    }\n    if (_725_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _6840 = fa_xm_size(param_2);\n        float2 _6848 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _6840);\n        if (fa_screen_tex.Load(int3(int2(_6848), 0)).w > 0.5f)\n        {\n            int _6868 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6891 = abs(dx) > _6868;\n                    bool _6899;\n                    if (!_6891)\n                    {\n                        _6899 = abs(dy) > _6868;\n                    }\n                    else\n                    {\n                        _6899 = _6891;\n                    }\n                    if (_6899)\n                    {\n                        continue;\n                    }\n                    float4 _6920 = fa_screen_tex.Load(int3(int2(clamp(_6848 + float2(float(dx), float(dy)), 0.0f.xx, _6840 - 1.0f.xx)), 0));\n                    if (_6920.w > 0.5f)\n                    {\n                        acc += _6920.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _6724 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_6735)\n    {\n        float4 _6968 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _6730), 1.0f);\n        float _6973 = dot(_725_fa_ct_vpw, _6968);\n        uv = 0.5f.xx;\n        if (_6973 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _6990 = float2(dot(_725_fa_ct_vpx, _6968), dot(_725_fa_ct_vpy, _6968)) / _6973.xx;\n            float _6998;\n            if (_725_fa_ct_a.y > 0.5f)\n            {\n                _6998 = (_6990.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _6998 = 0.5f - (_6990.y * 0.5f);\n            }\n            uv = float2((_6990.x * 0.5f) + 0.5f, _6998);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_725_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2419_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3378 = int(_2419_fa_shadow_cfg.x + 0.5f);\n    float _3388 = dot(world - _2419_fa_shadow_eye.xyz, _2419_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3393 = _3378 > 0;\n    bool _3402;\n    if (_3393)\n    {\n        int param = _3378 - 1;\n        _3402 = _3388 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3402 = _3393;\n    }\n    if (_3402)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3408 = _3378 > 1;\n        bool _3415;\n        if (_3408)\n        {\n            _3415 = _3388 > _2419_fa_shadow_split.x;\n        }\n        else\n        {\n            _3415 = _3408;\n        }\n        if (_3415)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3421 = _3378 > 2;\n        bool _3428;\n        if (_3421)\n        {\n            _3428 = _3388 > _2419_fa_shadow_split.y;\n        }\n        else\n        {\n            _3428 = _3421;\n        }\n        if (_3428)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3434 = _3378 > 3;\n        bool _3441;\n        if (_3434)\n        {\n            _3441 = _3388 > _2419_fa_shadow_split.z;\n        }\n        else\n        {\n            _3441 = _3434;\n        }\n        if (_3441)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8345 = int2(frag) & int2(3, 3);\n    int _8348 = _8345.x;\n    int _8351 = _8345.y;\n    int _8352 = _8351 & 1;\n    int _8365 = _8351 >> 1;\n    return (float((4 * ((2 * ((_8348 & 1) ^ _8352)) + _8352)) + ((2 * ((_8348 >> 1) ^ _8365)) + _8365)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8388 = _725_fa_retro.z > 0.5f;\n    if (_8388)\n    {\n        float3 param = c;\n        float3 _8393 = fa_linear_to_srgb(param);\n        c = _8393;\n    }\n    float _8398 = exp2(_725_fa_retro.x) - 1.0f;\n    float _8403;\n    if (_725_fa_retro.y > 0.5f)\n    {\n        float _8413;\n        if (gl_FragCoord.x >= _725_fa_stereo_px.x)\n        {\n            _8413 = _725_fa_stereo_px.x;\n        }\n        else\n        {\n            _8413 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8413, 0.0f);\n        _8403 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8403 = 0.5f;\n    }\n    c = floor((c * _8398) + _8403.xxx) / _8398.xxx;\n    if (_8388)\n    {\n        float3 param_2 = c;\n        float3 _8443 = fa_srgb_to_linear(param_2);\n        c = _8443;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11118 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11118 = -_11118;\n    }\n    float2 param = fa_uv;\n    float2 _10260 = fa_retro_uv(param);\n    bool _10267 = _725_fa_stereo_px.x > 0.0f;\n    bool _10275;\n    if (_10267)\n    {\n        _10275 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n    }\n    else\n    {\n        _10275 = _10267;\n    }\n    float4 _10276;\n    if (_10275)\n    {\n        _10276 = _725_fa_camera_pos_r;\n    }\n    else\n    {\n        _10276 = _725_fa_camera_pos;\n    }\n    float3 _10288 = normalize(_10276.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11131 = { fa_world_pos, _11118, fa_world_tangent, _10260, fa_vertex_color, _10288, gl_FrontFacing };\n    SurfaceInput param_2 = _11131;\n    Surface _10296 = fa_standard_surface(param_2);\n    float3 _11149 = _10296.albedo;\n    float _11150 = _10296.alpha;\n    float3 _11151 = _10296.normal;\n    float _11152 = _10296.metallic;\n    float _11153 = _10296.roughness;\n    float _11154 = _10296.occlusion;\n    float3 _11155 = _10296.emission;\n    float _11156 = _10296.clearcoat;\n    float _11157 = _10296.clearcoat_roughness;\n    float3 _11158 = _10296.sheen_color;\n    float _11159 = _10296.sheen_roughness;\n    float _11160 = _10296.anisotropy;\n    float _11161 = _10296.anisotropy_rotation;\n    float _11162 = _10296.specular;\n    float _11163 = _10296.ior;\n    float3 _11164 = _10296.specular_color;\n    float _11165 = _10296.transmission;\n    float _11166 = _10296.thickness;\n    float3 _11167 = _10296.attenuation_color;\n    float _11168 = _10296.attenuation_distance;\n    float _11169 = _10296.hair;\n    float _11170 = _10296.hair_shift;\n    float _11171 = _10296.hair_secondary_shift;\n    float3 _11172 = _10296.hair_secondary_color;\n    float _11173 = _10296.hair_wrap;\n    float2 _11174 = _10296.hair_flow;\n    SurfaceInput _11139 = { fa_world_pos, _11118, fa_world_tangent, _10260, fa_vertex_color, _10288, gl_FrontFacing };\n    SurfaceInput param_3 = _11139;\n    Surface param_4 = _10296;\n    surface(param_3, param_4);\n    _11149 = param_4.albedo;\n    _11150 = param_4.alpha;\n    _11151 = param_4.normal;\n    _11152 = param_4.metallic;\n    _11153 = param_4.roughness;\n    _11154 = param_4.occlusion;\n    _11155 = param_4.emission;\n    _11156 = param_4.clearcoat;\n    _11157 = param_4.clearcoat_roughness;\n    _11158 = param_4.sheen_color;\n    _11159 = param_4.sheen_roughness;\n    _11160 = param_4.anisotropy;\n    _11161 = param_4.anisotropy_rotation;\n    _11162 = param_4.specular;\n    _11163 = param_4.ior;\n    _11164 = param_4.specular_color;\n    _11165 = param_4.transmission;\n    _11166 = param_4.thickness;\n    _11167 = param_4.attenuation_color;\n    _11168 = param_4.attenuation_distance;\n    _11169 = param_4.hair;\n    _11170 = param_4.hair_shift;\n    _11171 = param_4.hair_secondary_shift;\n    _11172 = param_4.hair_secondary_color;\n    _11173 = param_4.hair_wrap;\n    _11174 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11118;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11149 = param_7;\n    _11151 = param_8;\n    if (_725_fa_emissive.w < 0.5f)\n    {\n        Surface _11280 = { _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173, _11174 };\n        Surface param_9 = _11280;\n        float3 param_10 = _11118;\n        fa_apply_weather(param_9, param_10);\n        _11149 = param_9.albedo;\n        _11150 = param_9.alpha;\n        _11151 = param_9.normal;\n        _11152 = param_9.metallic;\n        _11153 = param_9.roughness;\n        _11154 = param_9.occlusion;\n        _11155 = param_9.emission;\n        _11156 = param_9.clearcoat;\n        _11157 = param_9.clearcoat_roughness;\n        _11158 = param_9.sheen_color;\n        _11159 = param_9.sheen_roughness;\n        _11160 = param_9.anisotropy;\n        _11161 = param_9.anisotropy_rotation;\n        _11162 = param_9.specular;\n        _11163 = param_9.ior;\n        _11164 = param_9.specular_color;\n        _11165 = param_9.transmission;\n        _11166 = param_9.thickness;\n        _11167 = param_9.attenuation_color;\n        _11168 = param_9.attenuation_distance;\n        _11169 = param_9.hair;\n        _11170 = param_9.hair_shift;\n        _11171 = param_9.hair_secondary_shift;\n        _11172 = param_9.hair_secondary_color;\n        _11173 = param_9.hair_wrap;\n        _11174 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_725_fa_emissive.w > 0.5f)\n    {\n        result = _11149;\n    }\n    else\n    {\n        float3 _10348 = normalize(_11151);\n        float _10355 = clamp(_11152, 0.0f, 1.0f);\n        float _10359 = clamp(_11153, 0.0500000007450580596923828125f, 1.0f);\n        float _10363 = _10359 * _10359;\n        float _10367 = _10363 * _10363;\n        float _10372 = max(dot(_10348, _10288), 9.9999997473787516355514526367188e-05f);\n        float _10378 = 1.0f - _10355;\n        float _10379 = clamp(_11165, 0.0f, 1.0f) * _10378;\n        float3 _10388 = (_11149 * _10378) * (1.0f - _10379);\n        float3 _10395 = lerp(0.039999999105930328369140625f.xxx, _11149, _10355.xxx);\n        float3 f0 = _10395;\n        SurfaceInput _11147 = { fa_world_pos, _11118, fa_world_tangent, _10260, fa_vertex_color, _10288, gl_FrontFacing };\n        SurfaceInput param_11 = _11147;\n        Surface _11333 = { _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173, _11174 };\n        Surface param_12 = _11333;\n        float3 param_13 = _10348;\n        float3 param_14 = _10288;\n        float param_15 = _10355;\n        float param_16 = _10359;\n        float3 param_17 = _10395;\n        FaLayers _10411 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10348;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10388) * _11154;\n        if (_10411.on)\n        {\n            lit *= _10411.base_scale;\n        }\n        int _10433 = fa_cl_ndir + fa_cl_local;\n        float _10521;\n        for (int ln = 0; ln < _10433; ln++)\n        {\n            int param_19 = ln;\n            int _10446 = fa_cl_light(param_19);\n            int param_20 = _10446;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _11118;\n            bool _10459 = _725_fa_leaf_a.x > 0.0f;\n            bool _10466;\n            if (_10459)\n            {\n                int param_21 = _10446;\n                _10466 = fa_light_type(param_21) < 2.5f;\n            }\n            else\n            {\n                _10466 = _10459;\n            }\n            if (_10466)\n            {\n                int param_22 = _10446;\n                float3 param_23 = fa_world_pos;\n                float3 param_24 = _11118;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _10446;\n            float3 param_26 = fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _10485 = fa_light_shadowed(param_25, param_26, param_27);\n            float _10492 = dot(_10348, _10485.direction);\n            float _10493 = max(_10492, 0.0f);\n            float _10499 = _10485.attenuation * _10485.shadow;\n            float3 _10504 = normalize(_10485.direction + _10288);\n            float _10509 = max(dot(_10348, _10504), 0.0f);\n            float _10514 = max(dot(_10288, _10504), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10411.on)\n                {\n                    _10521 = _10411.f90;\n                }\n                else\n                {\n                    _10521 = 1.0f;\n                }\n                int param_28 = _10446;\n                float3 param_29 = fa_world_pos;\n                float3 param_30 = _10348;\n                float3 param_31 = _10288;\n                float3 param_32 = _10388;\n                float3 param_33 = f0;\n                float param_34 = _10521;\n                float param_35 = _10359;\n                float param_36 = _10372;\n                float param_37 = _10499;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10411.on)\n                {\n                    FaLayers param_38 = _10411;\n                    float3 param_39 = area;\n                    int param_40 = _10446;\n                    float3 param_41 = _10348;\n                    float3 param_42 = _10288;\n                    float3 param_43 = _10485.direction;\n                    float param_44 = _10372;\n                    float param_45 = _10499;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10411.on)\n                {\n                    FaLayers param_46 = _10411;\n                    float3 param_47 = _10388;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10348;\n                    float3 param_50 = _10288;\n                    float3 param_51 = _10485.direction;\n                    float3 param_52 = _10504;\n                    float param_53 = _10493;\n                    float param_54 = _10372;\n                    float param_55 = _10509;\n                    float param_56 = _10514;\n                    float param_57 = _10363;\n                    float param_58 = _10367;\n                    int param_59 = _10446;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _10499));\n                }\n                else\n                {\n                    float _10623 = ((_10509 * _10509) * (_10367 - 1.0f)) + 1.0f;\n                    int param_60 = _10446;\n                    lit += (((_10388 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10514, 5.0f))) * (((_10367 / ((3.1415927410125732421875f * _10623) * _10623)) * (0.5f / max(lerp((2.0f * _10493) * _10372, _10493 + _10372, _10363), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10493))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_10493 * _10499));\n                }\n            }\n            if (_10459 && (!fa_light_is_area))\n            {\n                float _10691 = clamp(-_10492, 0.0f, 1.0f);\n                if (_10691 > 0.0f)\n                {\n                    int param_61 = _10446;\n                    lit += (((_10388 * _725_fa_leaf_b.xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_10499 * _10691) * pow(clamp(dot(_10288, -_10485.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _725_fa_leaf_a.y)) * _725_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10411;\n        float3 param_63 = _10348;\n        float3 param_64 = _10288;\n        float3 param_65 = f0;\n        float param_66 = _10359;\n        float param_67 = _11154;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10379 > 0.0f)\n        {\n            float _10752;\n            if (_10411.on)\n            {\n                _10752 = _10411.f90;\n            }\n            else\n            {\n                _10752 = 1.0f;\n            }\n            float _10760;\n            if (_10411.on)\n            {\n                _10760 = _10411.base_scale;\n            }\n            else\n            {\n                _10760 = 1.0f;\n            }\n            Surface _11360 = { _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164, _11165, _11166, _11167, _11168, _11169, _11170, _11171, _11172, _11173, _11174 };\n            Surface param_68 = _11360;\n            float3 param_69 = _10348;\n            float3 param_70 = _10288;\n            float param_71 = _10359;\n            float3 param_72 = f0;\n            float param_73 = _10752;\n            float param_74 = _10760;\n            float param_75 = _10379;\n            float param_76 = fa_tr_blend;\n            float3 _10784 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _10784;\n        }\n        result = lit;\n    }\n    float3 _10791 = result;\n    float3 _10792 = _10791 + _11155;\n    result = _10792;\n    float3 param_77 = _10792;\n    float3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _10801 = _725_fa_fog.w > 0.0f;\n    bool _10808;\n    if (!_10801)\n    {\n        _10808 = _725_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _10808 = _10801;\n    }\n    if (_10808)\n    {\n        bool _10824;\n        if (_10267)\n        {\n            _10824 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n        }\n        else\n        {\n            _10824 = _10267;\n        }\n        float4 _10825;\n        if (_10824)\n        {\n            _10825 = _725_fa_camera_pos_r;\n        }\n        else\n        {\n            _10825 = _725_fa_camera_pos;\n        }\n        float3 _10835 = fa_world_pos - _10825.xyz;\n        float _10841 = dot(_10835, _725_fa_fog_c.xyz);\n        bool _10845 = _725_fa_fog_c.w > 0.5f;\n        float _10846;\n        if (_10845)\n        {\n            _10846 = _10841;\n        }\n        else\n        {\n            _10846 = length(_10835);\n        }\n        float _10858 = _10846 - _725_fa_fog_b.x;\n        if (_10858 > 0.0f)\n        {\n            float _10867 = _725_fa_fog.w * _10858;\n            float tau = _10867 * _10867;\n            if (_725_fa_fog_b.y > 0.0f)\n            {\n                float _10883;\n                if (_10845)\n                {\n                    _10883 = fa_world_pos.y - (_725_fa_fog_c.y * _10841);\n                }\n                else\n                {\n                    bool _10903;\n                    if (_10267)\n                    {\n                        _10903 = gl_FragCoord.x >= _725_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10903 = _10267;\n                    }\n                    float4 _10904;\n                    if (_10903)\n                    {\n                        _10904 = _725_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10904 = _725_fa_camera_pos;\n                    }\n                    _10883 = _10904.y;\n                }\n                float _10923 = lerp(_10883, fa_world_pos.y, clamp(_725_fa_fog_b.x / _10846, 0.0f, 1.0f));\n                float _10927 = fa_world_pos.y - _10923;\n                float _10932 = _10923 - _725_fa_fog_b.z;\n                float _10937 = fa_world_pos.y - _725_fa_fog_b.z;\n                bool _10940 = _10932 <= 0.0f;\n                bool _10941 = !_10940;\n                bool _10947;\n                if (_10941)\n                {\n                    _10947 = _725_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10947 = _10940;\n                }\n                float _10948;\n                if (_10947)\n                {\n                    _10948 = _725_fa_fog_b.y;\n                }\n                else\n                {\n                    _10948 = _725_fa_fog_b.y * exp(-min(_725_fa_fog_b.w * _10932, 80.0f));\n                }\n                bool _10975;\n                if (_10941)\n                {\n                    _10975 = _725_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10975 = _10940;\n                }\n                float _10976;\n                if (_10975)\n                {\n                    _10976 = _725_fa_fog_b.y * _10932;\n                }\n                else\n                {\n                    _10976 = (_725_fa_fog_b.y * (1.0f - exp(-min(_725_fa_fog_b.w * _10932, 80.0f)))) / _725_fa_fog_b.w;\n                }\n                bool _11001 = _10937 <= 0.0f;\n                bool _11008;\n                if (!_11001)\n                {\n                    _11008 = _725_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11008 = _11001;\n                }\n                float _11009;\n                if (_11008)\n                {\n                    _11009 = _725_fa_fog_b.y * _10937;\n                }\n                else\n                {\n                    _11009 = (_725_fa_fog_b.y * (1.0f - exp(-min(_725_fa_fog_b.w * _10937, 80.0f)))) / _725_fa_fog_b.w;\n                }\n                float _11036;\n                if (abs(_10927) < 0.001000000047497451305389404296875f)\n                {\n                    _11036 = _10948;\n                }\n                else\n                {\n                    _11036 = (_11009 - _10976) / _10927;\n                }\n                tau += (_10858 * max(_11036, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_725_fa_retro.w > 0.5f)\n            {\n                f = clamp((_10846 - _725_fa_retro_b.x) / max(_725_fa_retro_b.y - _725_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _725_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _11089 = 1.0f - fa_tr_blend;\n        result /= _11089.xxx;\n        _11150 *= _11089;\n    }\n    if (_725_fa_retro.x > 0.0f)\n    {\n        float3 param_79 = result;\n        float3 _11106 = fa_retro_depth(param_79);\n        result = _11106;\n    }\n    fa_frag_color = float4(result, _11150);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_725",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8266",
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
            "inst_name": "_725",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8266",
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
            "inst_name": "_725",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8266",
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
            "inst_name": "_725",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2419",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8266",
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
